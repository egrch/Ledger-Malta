#!/usr/bin/env python3
"""Run independent project-role routing acceptance cases without writing results."""
import importlib.util
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
script = ROOT / '.agents/skills/ledger-project-admin/scripts/route_change.py'
spec = importlib.util.spec_from_file_location('ledger_route_change', script)
router = importlib.util.module_from_spec(spec)
spec.loader.exec_module(router)


def main():
    cases = json.loads((ROOT / 'evals/project_admin_routes.json').read_text())
    results = []
    for case in cases:
        actual = router.recommend(case['request'], case.get('kind', 'change'),
                                  case.get('files', ()), case.get('impacts', ()))
        passed = actual['skills'] == case['skills']
        passed = passed and all((ROOT / p).is_file() for p in actual['skill_paths'])
        passed = passed and actual['advisory'] is True
        if case.get('kind') == 'planning':
            passed = passed and actual['execution_scope'] == 'planning-only'
        results.append({'name': case['name'], 'passed': passed,
                        'expected': case['skills'], 'actual': actual['skills']})
    report = {'cases': len(results), 'passed': sum(r['passed'] for r in results),
              'failed': sum(not r['passed'] for r in results), 'results': results}
    print(json.dumps(report, indent=2))
    return 1 if report['failed'] else 0


if __name__ == '__main__':
    raise SystemExit(main())
