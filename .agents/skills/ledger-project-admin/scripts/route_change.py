#!/usr/bin/env python3
"""Suggest project skills from request context; never execute agents or mutate files."""
import argparse
import json
import re

ORDER = ['ledger-project-admin', 'ledger-fullstack', 'ledger-infrastructure', 'ledger-db-engineer', 'ledger-ux-ui', 'ledger-material-ui', 'ledger-backend', 'ledger-frontend', 'ledger-code-reviewer', 'ledger-qa', 'ledger-devops']

def recommend(request, kind='change', files=(), impacts=()):
    selected = {'ledger-project-admin'}
    reasons = {'ledger-project-admin': ['Project entry point and integration owner']}
    domains = set(impacts)
    text = request.casefold()
    def match(pattern):
        return bool(re.search(pattern, text))
    def add(skill, reason):
        selected.add(skill)
        if reason not in reasons.setdefault(skill, []):
            reasons[skill].append(reason)
    if kind in ('status', 'docs'):
        return result(selected, reasons, domains, kind)
    rules = [
        ('ui', r'\b(screen|component|react|frontend|form field|dashboard|browser|profile field)\b'),
        ('ux', r'\b(layout|redesign|navigation|sidebar|usability|accessibility|mobile layout|user flow)\b'),
        ('mui', r'\b(mui|material[ -]ui|themeprovider|cssbaseline|emotion cache|createtheme|theme tokens)\b'),
        ('api', r'\b(api|endpoint|backend|server validation|business logic|serialize)\b'),
        ('persistence', r'\b(persist|persisted|persistence|saved field|save.*field|store.*field)\b'),
        ('schema', r'\b(schema|migration|postgresql|index|indexes|foreign key|tenant isolation)\b'),
        ('finance', r'\b(tax|ni|national insurance|rounding|ledger(?!\s+malta\b)|balance sheet|calculation|taxable|deduction)\b'),
        ('forms', r'\b(pdf|template|autofill|auto.fill|form population|form mapping)\b'),
        ('time', r'\b(timezone|time zone|dst|timestamp display|date.only)\b'),
        ('api', r'\b(store.*timestamp|utc timestamp|timestamptz|timestamp serialization)\b'),
        ('security', r'\b(authorization|authentication|tenant isolation|access control|data leak)\b'),
        ('infrastructure', r'\b(infrastructure|terraform|network|database connectivity|hosting configuration|storage binding|recovery topology)\b'),
        ('devops', r'\b(ci/cd|pipeline|build failure|github actions|release automation|rollback|observability|docker|dockerfile)\b'),
        ('infrastructure', r'\bdocker(?:\s+|[-/])compose\b|\bcompose\.ya?ml\b|\bcontainer (?:network|topology|volumes)\b'),
        ('deployment', r'\b(deploy|deployment|publish|private release)\b'),
        ('review', r'\b(code review|review code|pull request|pr review|code quality)\b'),
        ('testing', r'\b(test suites?|unit test(?:s|ing)?|integration test(?:s|ing)?|regression test(?:s|ing)?|test failure|test strategy)\b'),
    ]
    for domain, pattern in rules:
        if match(pattern): domains.add(domain)
    for file in files:
        p = file.replace('\\', '/').casefold().lstrip('./')
        if p.endswith(('.tsx', '.jsx', '.css')): domains.add('ui')
        if p.startswith(('src/theme/', 'theme/', 'src/components/', 'components/')): domains.add('ui')
        if p.startswith(('tests/', 'evals/')): domains.add('testing')
        if p.endswith(('.py', '.sh', '.js', '.ts')) and not p.endswith('.d.ts'): domains.add('code')
        if '/api/' in '/'+p or p.startswith(('lib/calculations/', 'lib/services/')): domains.add('api')
        if p.endswith('.sql') or p.startswith(('db/', 'migrations/')): domains.add('schema')
        if p.startswith('.github/workflows/') or p.startswith('github/workflows/'): domains.add('devops')
        if p.endswith('.tf') or p.startswith(('infra/', 'infrastructure/')): domains.add('infrastructure')
        if p.rsplit('/', 1)[-1] in {'compose.yaml', 'compose.yml', 'docker-compose.yaml', 'docker-compose.yml'}:
            domains.update({'infrastructure', 'devops'})
        if p.rsplit('/', 1)[-1].startswith('dockerfile') or p.endswith('.dockerignore'):
            domains.add('devops')
        if p.startswith('resources/forms/') or p.endswith('forms_manifest.json'): domains.add('forms')
    if domains & {'ux', 'mui'}: domains.add('ui')
    if domains & {'schema', 'persistence'}:
        add('ledger-db-engineer', 'Stored shape, migration, constraints or isolation impact')
        domains.add('api')
    if domains & {'api', 'finance', 'forms', 'security'}:
        add('ledger-backend', 'API, domain calculation, form service or authorization impact')
    if 'ui' in domains or 'time' in domains:
        add('ledger-frontend', 'Client behavior or browser presentation impact')
    if 'ux' in domains:
        add('ledger-ux-ui', 'Interaction, hierarchy, accessibility or layout impact')
    if 'ledger-frontend' in selected or 'ledger-ux-ui' in selected:
        add('ledger-material-ui', 'Required shared MUI component, theme and UI integration guidance')
    if 'ledger-frontend' in selected and 'ledger-backend' in selected:
        add('ledger-fullstack', 'Cross-layer contract and integration ownership')
    if 'infrastructure' in domains:
        add('ledger-infrastructure', 'Hosting, connectivity, storage or environment impact')
        add('ledger-devops', 'Infrastructure rollout and operational verification')
    if domains & {'devops', 'deployment'}:
        add('ledger-devops', 'Build, CI, release or deployment impact')
    if 'testing' in domains:
        add('ledger-qa', 'Test-suite creation, maintenance or test behavior impact')
    if kind == 'review' or 'review' in domains:
        add('ledger-code-reviewer', 'Explicit code review or quality inspection')
    code_surfaces = {'ui', 'ux', 'mui', 'api', 'persistence', 'schema', 'finance', 'forms', 'time', 'security', 'infrastructure', 'devops', 'testing', 'code'}
    if kind == 'change' and domains & code_surfaces:
        add('ledger-code-reviewer', 'Material source or test changes require code/test quality review')
    implementation_roles = {'ledger-fullstack', 'ledger-infrastructure', 'ledger-db-engineer', 'ledger-backend', 'ledger-frontend', 'ledger-devops'}
    if 'code' in domains and kind == 'change' and not selected & implementation_roles and 'testing' not in domains:
        add('ledger-fullstack', 'Inspect the unspecified source-code surface before implementation')
    if len(selected) == 1 and kind in ('change', 'review'):
        add('ledger-fullstack', 'Inspect the unspecified change surface before implementation')
    if len(selected) > 1:
        add('ledger-qa', 'Select proportional acceptance and regression checks')
    return result(selected, reasons, domains, kind)

def result(selected, reasons, domains, kind):
    ordered = [s for s in ORDER if s in selected]
    return {
        'advisory': True,
        'kind': kind,
        'execution_scope': 'planning-only' if kind == 'planning' else kind,
        'skills': ordered,
        'skill_paths': ['.agents/skills/'+s+'/SKILL.md' for s in ordered],
        'reasons': {s: reasons[s] for s in ordered},
        'detected_impacts': sorted(domains),
        'notes': ['Project Admin must inspect actual files and correct keyword-based suggestions.',
                  'The host executes selected role passes; this helper never launches agents or writes files.',
                  'Authorization for public access, spending, destructive changes, filing and payments is independent of role selection.'],
    }

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--request', required=True)
    p.add_argument('--kind', choices=['change', 'review', 'planning', 'docs', 'status'], default='change')
    p.add_argument('--file', dest='files', action='append', default=[])
    p.add_argument('--impact', action='append', default=[], choices=['ui','ux','mui','api','persistence','schema','finance','forms','time','security','infrastructure','devops','deployment','review','testing','code'])
    a = p.parse_args()
    print(json.dumps(recommend(a.request, a.kind, a.files, a.impact), indent=2))

if __name__ == '__main__':
    main()
