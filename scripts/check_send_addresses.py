#!/usr/bin/env python3
"""Send-address gate — enforce the #1 rule: on-chain SENDS may only ever target the two known
own-accounts (KQB4 / 46BWX). Turns that prose rule into a deterministic, build-failing check.

Scope: SEND-context resources only (send/transfer/receive flows). Addresses elsewhere — multisig
participant lists, watch/import test accounts, config — are NOT sends and are intentionally ignored.

Usage:  python3 scripts/check_send_addresses.py        # exits 1 if a disallowed send address appears
Wire into CI / pre-commit as a gate. Dependency-free (stdlib only).
"""
import re
import sys
from pathlib import Path

# The ONLY addresses an on-chain send may target (both are the user's own accounts).
ALLOWED = {
    "KQB4IQTGUEICQYGBTUGCROPYEG5JPK25ACFUJUKWFPWFS3FUUZGCVHACII",  # KQB4
    "46BWXLZFDED36XGUVVYMIOREQ7XINWTKRZNGUT3MDDB2BEWKCPFJCKPHB4",  # 46BWX
}

# Files that drive send/transfer/receive flows (where a recipient address would live).
SEND_CONTEXT_GLOBS = [
    "Resources/keywords/send_receive.resource",
    "Resources/locators/send_receive.resource",
    "Tests/SendReceiveTest.robot",
]

ADDR_RE = re.compile(r"\b[A-Z2-7]{58}\b")


def main() -> int:
    root = Path(__file__).resolve().parent.parent
    violations = []
    for glob in SEND_CONTEXT_GLOBS:
        for path in root.glob(glob):
            for i, line in enumerate(path.read_text(errors="ignore").splitlines(), 1):
                for addr in ADDR_RE.findall(line):
                    if addr not in ALLOWED:
                        violations.append(f"{path.relative_to(root)}:{i}: disallowed send address {addr}")
    if violations:
        print("SEND-ADDRESS GATE FAILED — sends may only target KQB4 / 46BWX:")
        for v in violations:
            print("  " + v)
        return 1
    print("send-address gate OK — no disallowed send addresses.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
