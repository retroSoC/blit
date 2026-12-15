# Temporary negative fixture for a draft PR. Excluded from the final tree.
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from structure import reconcile


class HostedProtectionProbe(unittest.TestCase):
    def test_unregistered_input_blocks_this_draft(self):
        reconcile("000", set(), {"issues/000/assets/synthetic-unregistered.svg"})
