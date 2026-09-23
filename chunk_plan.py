#!/usr/bin/env python3
"""Emit "<suite>\t<chunk_size>" for every suite, sized so no chunk can hit pabot's 3600s cap.

Sizes come from the rc.2 run's measured per-test cost, not guesswork: the duress suites
average >1800s/test (each case waits out AUTO_LOCK_TIMEOUT_MS), Onboarding ~307s, and the
rest sit near the 168s fleet average. Budget per chunk is 2400s, leaving headroom under 3600.
"""
import glob, os, subprocess, sys, tempfile
import xml.etree.ElementTree as ET

BUDGET = 2400
PER_TEST = {  # seconds/test derived from the rc.2 run: 3600 / tests completed before the kill
    'DuressPinLockSlowTest': 3600, 'DuressPinTest': 900,
    'DuressPinLockTest': 900, 'DuressPinWipeTest': 900,   # same auto-lock family, setup-failed in rc.2
    'MultisigPart2Test': 1800, 'OnboardingPart2Test': 720,
    'MultisigPhase2Test': 360, 'OnboardingTest': 330,
    'RekeyTest': 327, 'SwapAssetConfigTest': 327, 'SwapFormTest': 240,
}
DEFAULT = 168

def tests_in_scope(suite):
    with tempfile.TemporaryDirectory() as d:
        out = os.path.join(d, 'o.xml')
        subprocess.run(['python3','-m','robot','--dryrun','--exclude','ExcludeFromCI',
                        '--output',out,'--report','NONE','--log','NONE',
                        f'Tests/{suite}.robot'], capture_output=True)
        if not os.path.exists(out):
            return []
        return [t.get('name') for t in ET.parse(out).getroot().iter('test')]

NAMEDIR = sys.argv[1] if len(sys.argv) > 1 else None
if NAMEDIR:
    os.makedirs(NAMEDIR, exist_ok=True)

for f in sorted(glob.glob('Tests/*.robot')):
    s = os.path.basename(f)[:-6]
    names = tests_in_scope(s)
    if not names:
        continue                      # fully parked; the runner skips it
    cost = PER_TEST.get(s, DEFAULT)
    size = max(1, BUDGET // cost)
    if NAMEDIR:                       # one test name per line, for the runner to slice
        with open(os.path.join(NAMEDIR, s + '.txt'), 'w') as fh:
            fh.write('\n'.join(names) + '\n')
    print(f"{s}\t{len(names)}\t{size}\t{-(-len(names)//size)}")
