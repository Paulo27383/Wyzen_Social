import importlib.util
import struct
import tempfile
import unittest
from pathlib import Path

MODULE = Path(__file__).with_name("pcap_analyzer.py")
spec = importlib.util.spec_from_file_location("pcap_analyzer", MODULE)
pcap = importlib.util.module_from_spec(spec)
spec.loader.exec_module(pcap)

class PcapAnalyzerTests(unittest.TestCase):
    def test_empty_ethernet_pcap(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "empty.pcap"
            path.write_bytes(b"\xd4\xc3\xb2\xa1" + struct.pack("<HHIIII", 2, 4, 0, 0, 65535, 1))
            result = pcap.analyze_pcap(str(path))
            self.assertEqual(result["packets"], 0)
            self.assertEqual(result["link_type"], "Ethernet")
            self.assertEqual(result["protocol_counts"], {})

    def test_rejects_non_pcap(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "bad.pcap"
            path.write_bytes(b"not a pcap")
            with self.assertRaises(ValueError):
                pcap.analyze_pcap(str(path))

if __name__ == "__main__":
    unittest.main()
