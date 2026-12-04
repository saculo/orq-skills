#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

python3 - <<'PY'
import json, pathlib, re, sys

root = pathlib.Path('.')
errors = []
ENTRY = ('feature', 'bugfix', 'investigate')
BANNED = [
    r'orq set-state', r'orq show', r'orq create-artifact', r'orq start',
    r'orq resume', r'orq clean', r'ORQ_TASK', r'ORQ_DATA',
    r'orq/references', r'orq:task', r'playbook-feature',
]
banned_re = [(b, re.compile(b + r'(?![A-Za-z0-9_-])')) for b in BANNED]

# 1. Manifests are valid JSON
for manifest in ('.claude-plugin/plugin.json', '.claude-plugin/marketplace.json'):
    p = root / manifest
    if not p.exists():
        errors.append(f"Missing manifest: {manifest}")
    else:
        try:
            json.loads(p.read_text())
        except Exception as e:
            errors.append(f"Invalid JSON in {manifest}: {e}")

# 2. Every skill: SKILL.md, frontmatter, name, description, typed-only
skills_dir = root / 'skills'
skill_names = set()
for skill_dir in sorted(skills_dir.iterdir()):
    if not skill_dir.is_dir():
        continue
    skill_md = skill_dir / 'SKILL.md'
    if skill_dir.name == 'orq':
        continue  # reported in rule 3
    if not skill_md.exists():
        errors.append(f"Missing SKILL.md in {skill_dir}")
        continue
    m = re.match(r'^---\n(.*?)\n---\n', skill_md.read_text(), re.S)
    if not m:
        errors.append(f"Missing YAML frontmatter in {skill_md}")
        continue
    fm = m.group(1)
    name_m = re.search(r'^name:\s*(\S+)\s*$', fm, re.M)
    if not name_m:
        errors.append(f"Missing name in {skill_md}")
    elif name_m.group(1) != skill_dir.name:
        errors.append(f"Skill name {name_m.group(1)} != folder {skill_dir.name} in {skill_md}")
    else:
        skill_names.add(skill_dir.name)
    if not re.search(r'^description:', fm, re.M):
        errors.append(f"Missing description in {skill_md}")
    if not re.search(r'^disable-model-invocation:\s*true\s*$', fm, re.M):
        errors.append(f"Skill {skill_dir.name} must set disable-model-invocation: true -> {skill_md}")

# 3. Layout: no router, three entry commands
if (skills_dir / 'orq').exists():
    errors.append("Router folder must not exist: skills/orq")
for name in ENTRY:
    if not (skills_dir / name / 'SKILL.md').exists():
        errors.append(f"Missing entry skill: skills/{name}/SKILL.md")

# 4. Linked references exist
skill_files = sorted(skills_dir.rglob('*.md'))
agent_files = sorted((root / 'agents').glob('*.md'))
for md in skill_files:
    for link in re.findall(r'\.\./\.\./references/[A-Za-z0-9_/.-]*[A-Za-z0-9_/-]', md.read_text()):
        if not (root / link.replace('../../', '', 1)).exists():
            errors.append(f"Missing reference link {link} in {md}")
for md in agent_files:
    for link in re.findall(r'\$\{CLAUDE_PLUGIN_ROOT\}/references/[A-Za-z0-9_/.-]*[A-Za-z0-9_/-]', md.read_text()):
        if not (root / link.replace('${CLAUDE_PLUGIN_ROOT}/', '', 1)).exists():
            errors.append(f"Missing reference link {link} in {md}")

# 5. Agents: frontmatter, no stale paths
for md in agent_files:
    text = md.read_text()
    if not re.match(r'^---\n(.*?)\n---\n', text, re.S):
        errors.append(f"Missing YAML frontmatter in {md}")
    if 'skills/principles/' in text:
        errors.append(f"Stale path skills/principles/ in {md}")

# 6. Ban list
ref_files = sorted((root / 'references').rglob('*.md'))
readme = [root / 'README.md'] if (root / 'README.md').exists() else []
for md in skill_files + agent_files + ref_files + readme:
    text = md.read_text()
    for word, rx in banned_re:
        if rx.search(text):
            errors.append(f"Banned text '{word}' in {md}")

if errors:
    for e in errors:
        print(f"ERROR: {e}", file=sys.stderr)
    sys.exit(1)

entry = sum(1 for n in ENTRY if n in skill_names)
print(f"OK: {len(skill_names)} skills, {entry} entry commands, {len(ref_files)} references, {len(agent_files)} agents validated.")
PY
