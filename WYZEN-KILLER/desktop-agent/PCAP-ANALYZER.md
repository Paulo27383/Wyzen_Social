# Offline PCAP analyzer

Run:

    python3 pcap_analyzer.py capture.pcap

Supports classic PCAP v2 with Ethernet link type, IPv4 TCP/UDP metadata, endpoint/conversation counts and DNS query names. It does not support PCAPNG, IPv6 or non-Ethernet link types in this initial version.

Safety and scope:
- Reads a capture file offline; sends no network traffic.
- Does not store packet payload contents.
- Caps input at 512 MiB and 2 million packets.
- DNS names and network endpoints may contain sensitive information; protect exported reports accordingly.
