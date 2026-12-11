#!/usr/bin/env python3
"""Offline classic-PCAP metadata analyzer. No packets are transmitted."""
import argparse
import collections
import json
import socket
import struct
from datetime import datetime, timezone
from pathlib import Path

MAGIC = {
    b"\xd4\xc3\xb2\xa1": ("<", 1_000_000),
    b"\xa1\xb2\xc3\xd4": (">", 1_000_000),
    b"\x4d\x3c\xb2\xa1": ("<", 1_000_000_000),
    b"\xa1\xb2\x3c\x4d": (">", 1_000_000_000),
}
MAX_CAPTURE = 512 * 1024 * 1024
MAX_PACKETS = 2_000_000

def _dns_name(data, offset):
    labels = []
    cursor = offset
    jumped = False
    end_offset = None
    visited = set()
    for _ in range(128):
        if cursor >= len(data):
            raise ValueError("Truncated DNS name")
        length = data[cursor]
        if length & 0xC0 == 0xC0:
            if cursor + 1 >= len(data):
                raise ValueError("Truncated DNS compression pointer")
            pointer = ((length & 0x3F) << 8) | data[cursor + 1]
            if pointer in visited or pointer >= len(data):
                raise ValueError("Invalid DNS compression pointer")
            visited.add(pointer)
            if not jumped:
                end_offset = cursor + 2
            cursor = pointer
            jumped = True
            continue
        if length & 0xC0:
            raise ValueError("Unsupported DNS label encoding")
        cursor += 1
        if length == 0:
            return ".".join(labels), (end_offset if jumped else cursor)
        if length > 63 or cursor + length > len(data):
            raise ValueError("Invalid DNS label")
        labels.append(data[cursor:cursor + length].decode("ascii", "replace"))
        cursor += length
    raise ValueError("DNS compression depth exceeded")

def _dns_queries(payload):
    if len(payload) < 12:
        return []
    flags = struct.unpack_from("!H", payload, 2)[0]
    if flags & 0x8000:
        return []
    count = struct.unpack_from("!H", payload, 4)[0]
    if count > 64:
        return []
    offset = 12
    found = []
    for _ in range(count):
        try:
            name, offset = _dns_name(payload, offset)
            if offset + 4 > len(payload):
                break
            qtype, qclass = struct.unpack_from("!HH", payload, offset)
            offset += 4
            found.append({"name": name, "qtype": qtype, "qclass": qclass})
        except (ValueError, struct.error):
            break
    return found

def analyze_pcap(path):
    source = Path(path).expanduser().resolve(strict=True)
    if not source.is_file() or source.stat().st_size > MAX_CAPTURE:
        raise ValueError("Capture must be a regular file no larger than 512 MiB.")
    with source.open("rb") as stream:
        header = stream.read(24)
        if len(header) != 24 or header[:4] not in MAGIC:
            raise ValueError("Unsupported or invalid classic PCAP file (PCAPNG is not supported).")
        endian, fraction_scale = MAGIC[header[:4]]
        major, minor, _, _, snaplen, linktype = struct.unpack(endian + "HHIIII", header[4:24])
        if major != 2 or linktype != 1:
            raise ValueError("Only classic PCAP v2 with Ethernet link type is supported.")
        protocols = collections.Counter()
        endpoints = collections.Counter()
        conversations = collections.Counter()
        dns_queries = collections.Counter()
        packet_count = 0
        truncated = 0
        timestamps = []
        while True:
            record = stream.read(16)
            if not record:
                break
            if len(record) != 16:
                raise ValueError("Truncated packet record header.")
            sec, fraction, included, original = struct.unpack(endian + "IIII", record)
            if included > snaplen or included > 16 * 1024 * 1024:
                raise ValueError("Invalid packet length in capture.")
            frame = stream.read(included)
            if len(frame) != included:
                raise ValueError("Truncated packet data.")
            packet_count += 1
            if packet_count > MAX_PACKETS:
                raise ValueError("Capture exceeds 2 million packet limit.")
            timestamps.append(sec + fraction / fraction_scale)
            if original > included:
                truncated += 1
            if len(frame) < 14:
                protocols["short_ethernet"] += 1
                continue
            ethertype = struct.unpack_from("!H", frame, 12)[0]
            if ethertype != 0x0800 or len(frame) < 34:
                protocols["non_ipv4_or_short"] += 1
                continue
            ip = frame[14:]
            version_ihl = ip[0]
            if version_ihl >> 4 != 4:
                protocols["non_ipv4_or_short"] += 1
                continue
            ihl = (version_ihl & 0x0F) * 4
            if ihl < 20 or len(ip) < ihl:
                protocols["invalid_ipv4_header"] += 1
                continue
            total_len = struct.unpack_from("!H", ip, 2)[0]
            if total_len < ihl:
                protocols["invalid_ipv4_length"] += 1
                continue
            proto = ip[9]
            src = socket.inet_ntoa(ip[12:16])
            dst = socket.inet_ntoa(ip[16:20])
            payload_end = min(len(ip), total_len)
            transport = ip[ihl:payload_end]
            if proto == 6 and len(transport) >= 20:
                sport, dport = struct.unpack_from("!HH", transport, 0)
                offset = (transport[12] >> 4) * 4
                if offset < 20 or offset > len(transport):
                    protocols["invalid_tcp"] += 1
                    continue
                name = "TCP"
                payload = transport[offset:]
            elif proto == 17 and len(transport) >= 8:
                sport, dport, udp_len = struct.unpack_from("!HHH", transport, 0)
                if udp_len < 8:
                    protocols["invalid_udp"] += 1
                    continue
                name = "UDP"
                payload = transport[8:min(len(transport), udp_len)]
            else:
                protocols["IP_" + str(proto)] += 1
                continue
            protocols[name] += 1
            endpoints[src + ":" + str(sport) + " -> " + dst + ":" + str(dport)] += 1
            conversations[" <-> ".join(sorted([src + ":" + str(sport), dst + ":" + str(dport)]))] += 1
            if name == "UDP" and (sport == 53 or dport == 53):
                for query in _dns_queries(payload):
                    dns_queries[query["name"]] += 1
        return {
            "schema": "wyzen.cyberops.pcap-summary.v1",
            "operation": "offline_pcap_metadata_analysis",
            "timestamp_utc": datetime.now(timezone.utc).isoformat(),
            "file": source.name,
            "file_size_bytes": source.stat().st_size,
            "pcap_version": str(major) + "." + str(minor),
            "link_type": "Ethernet",
            "packets": packet_count,
            "truncated_frames": truncated,
            "capture_time_epoch": {"first": min(timestamps), "last": max(timestamps)} if timestamps else None,
            "protocol_counts": dict(protocols.most_common()),
            "top_endpoint_flows": [{"flow": key, "packets": value} for key, value in endpoints.most_common(30)],
            "top_conversations": [{"conversation": key, "packets": value} for key, value in conversations.most_common(30)],
            "dns_query_names": [{"name": key, "queries": value} for key, value in dns_queries.most_common(100)],
            "scope": "Offline metadata only. No packets sent; no payload contents retained.",
        }

def main():
    parser = argparse.ArgumentParser(description="Offline classic-PCAP metadata analyzer")
    parser.add_argument("capture", help="Classic PCAP Ethernet capture file")
    args = parser.parse_args()
    print(json.dumps(analyze_pcap(args.capture), indent=2, ensure_ascii=False))
if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, struct.error) as exc:
        raise SystemExit("PCAP analysis failed: " + str(exc))
