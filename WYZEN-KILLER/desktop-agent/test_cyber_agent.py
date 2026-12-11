import hashlib
import tempfile
import unittest
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import wyzen_cyber_agent as agent


class AgentSecurityTests(unittest.TestCase):
    def test_private_and_vpn_bind_addresses_are_allowed(self):
        for address in ("127.0.0.1", "192.168.1.20", "10.0.0.8", "172.20.1.4", "100.100.20.1", "::1", "fd00::20"):
            with self.subTest(address=address):
                self.assertTrue(agent._is_allowed_bind(address))

    def test_public_and_invalid_bind_addresses_are_rejected(self):
        for address in ("8.8.8.8", "1.1.1.1", "0.0.0.0", "example.com", "203.0.113.10"):
            with self.subTest(address=address):
                self.assertFalse(agent._is_allowed_bind(address))

    def test_hash_is_limited_to_permitted_root(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "allowed"
            root.mkdir()
            inside = root / "evidence.txt"
            inside.write_text("authorized evidence", encoding="utf-8")
            result = agent.sha256_file(str(inside), str(root))
            self.assertEqual(result["sha256"], hashlib.sha256(b"authorized evidence").hexdigest())
            outside = Path(temp) / "outside.txt"
            outside.write_text("outside", encoding="utf-8")
            with self.assertRaises(ValueError):
                agent.sha256_file(str(outside), str(root))


if __name__ == "__main__":
    unittest.main()
