#!/usr/bin/env python3
"""Run the release checks and retain actual outputs, exit codes and source hashes."""
import hashlib
import json
import os
from pathlib import Path
import platform
import re
import subprocess
import sys
import time
from datetime import datetime, timezone
from zoneinfo import ZoneInfo

ROOT = Path(__file__).resolve().parents[1]
os.chdir(ROOT)
OUT = ROOT / 'results'
OUT.mkdir(exist_ok=True)


def run(label, args):
    print(f'Running {label}...', flush=True)
    start = time.monotonic()
    proc = subprocess.run(args, text=True, capture_output=True, timeout=600)
    result = dict(label=label, command=args, exit_code=proc.returncode,
                  elapsed_seconds=round(time.monotonic()-start, 3),
                  stdout=proc.stdout, stderr=proc.stderr)
    (OUT / f'{label}.log').write_text(proc.stdout + proc.stderr)
    if proc.returncode:
        raise RuntimeError(f'{label} failed ({proc.returncode}): {proc.stdout}\n{proc.stderr}')
    return result


def main():
    records = []
    records.append(run('certificate', ['bash', 'verify.sh']))
    certificate = records[-1]['stdout']
    assert certificate.count('ALL PROOFS CHECK') == 3, certificate
    expected = 'Finite certificate accepted: 33603 predecessors, 346015 rivals, 28206 branch nodes.'
    assert expected in certificate
    assert 'PASS seed certificate: 3 seeds, overlap mutation rejected' in certificate
    analytic = json.loads(next(line for line in certificate.splitlines() if line.startswith('{')))
    assert analytic == {
        'analyticComparisons': 29440, 'maxBandCount': 380,
        'worst': {'r': 11, 'gap': 8},
        'closestUnits': '16372449184192077',
        'leastBandEndpointUnits': '13785786751863710918',
        'mutation': 'FAIL overlap r=11 gap=8',
    }, analytic
    records.append(run('seed-python', [sys.executable, 'reference/seed_reference.py', '--compare-bend']))
    records.append(run('finite-python', [sys.executable, 'reference/finite_reference.py', '--compare-bend']))
    assert expected in records[-1]['stdout']
    assert 'Bend output matches the direct Python integer calculation.' in records[-1]['stdout']
    records.append(run('seed-javascript', ['node', 'reference/verify-quarter-seeds.js']))
    records.append(run('finite-javascript', ['node', 'reference/verify-quarter-finite.js']))
    finite = records[-1]['stdout']
    for name, value in [('checked',33603),('rivals',346015),('branches',28206)]:
        assert re.search(rf'\b{name}:\s*{value}\b', finite), finite
    assert re.search(r'failed:\s*\[\s*\]', finite), finite
    records.append(run('analytic-details', ['node', 'scripts/analytic_details.mjs']))
    # Expected-value assertions supplement the independent calculations; they do
    # not substitute for execution of either implementation.
    versions = {}
    for name, args in [('bend',['bend','version']),('node',['node','--version']),('python',[sys.executable,'--version'])]:
        versions[name] = subprocess.run(args,text=True,capture_output=True,check=True).stdout.strip()
    now = datetime.now(timezone.utc)
    summary = dict(status='PASS', time_utc=now.isoformat(),
                   time_denver=now.astimezone(ZoneInfo('America/Denver')).isoformat(),
                   platform=platform.platform(), versions=versions,
                   analytic=analytic, checks=records,
                   note='Elapsed times are reproduction observations, not a controlled benchmark. No C/GPU build or direct-beta pilot was run.')
    (OUT/'verification.json').write_text(json.dumps(summary,indent=2)+'\n')
    files = sorted([ROOT / 'verify.sh', ROOT / 'Makefile'] + [
        p for folder in ['src', 'tests', 'reference', 'scripts', 'experiments']
        for p in (ROOT / folder).rglob('*')
        if p.is_file() and p.suffix in {'.bend', '.py', '.sh', '.mjs', '.js'}
    ])
    manifest = {str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in files}
    (OUT/'source-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
    print('PASS: all certificate and independent-reference checks; evidence saved in results/.')


if __name__ == '__main__':
    main()
