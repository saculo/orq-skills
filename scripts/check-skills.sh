#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

python3 - <<'PY'
import json, pathlib, re, sys

root = pathlib.Path('.')
errors = []

# 1. Validate JSON manifests
for manifest in ('.claude-plugin/plugin.json', '.claude-plugin/marketplace.json'):
    p = root / manifest
    if not p.exists():
        errors.append(f"Missing manifest: {manifest}")
    else:
        try:
            json.loads(p.read_text())
        except Exception as e:
            errors.append(f"Invalid JSON in {manifest}: {e}")

# 2. Validate every skill
skills_dir = root / 'skills'
skill_names = set()
for skill_dir in sorted(skills_dir.iterdir()):
    if not skill_dir.is_dir():
        continue
    skill_md = skill_dir / 'SKILL.md'
    if not skill_md.exists():
        errors.append(f"Missing SKILL.md in {skill_dir}")
        continue
    text = skill_md.read_text()
    m = re.match(r'^---\n(.*?)\n---\n', text, re.S)
    if not m:
        errors.append(f"Missing YAML frontmatter in {skill_md}")
        continue
    fm = m.group(1)
    name_m = re.search(r'^name:\s*(\S+)\s*$', fm, re.M)
    if not name_m:
        errors.append(f"Missing name in {skill_md}")
    elif name_m.group(1) != skill_dir.name:
        errors.append(f"Skill name {name_m.group(1)} != folder {skill_dir.name}")
    else:
        skill_names.add(skill_dir.name)
    if not re.search(r'^description:', fm, re.M):
        errors.append(f"Missing description in {skill_md}")
    if skill_dir.name != 'orq':
        if not re.search(r'^disable-model-invocation:\s*true\s*$', fm, re.M):
            errors.append(f"Non-router skill missing disable-model-invocation: true -> {skill_md}")
    else:
        if re.search(r'^disable-model-invocation:\s*true\s*$', fm, re.M):
            errors.append(f"Router skill {skill_md} must NOT set disable-model-invocation: true")

# 3. Validate router playbooks & references
router_text = (skills_dir / 'orq' / 'SKILL.md').read_text()
for ref in re.findall(r'`((?:playbooks|references)/[a-z0-9-]+\.md)`', router_text):
    if not (skills_dir / 'orq' / ref).exists():
        errors.append(f"Router references missing file: skills/orq/{ref}")

# 4. Validate agents frontmatter and no stale paths
for agent_md in sorted((root / 'agents').glob('*.md')):
    text = agent_md.read_text()
    if not re.match(r'^---\n(.*?)\n---\n', text, re.S):
        errors.append(f"Missing YAML frontmatter in {agent_md}")
    if 'skills/principles/' in text:
        errors.append(f"Stale path skills/principles/ in {agent_md}")

# 5. Ensure no stale orq:task or orq:playbook-feature references anywhere
for md in list(skills_dir.rglob('*.md')) + list((root / 'agents').glob('*.md')):
    text = md.read_text()
    if 'orq:task' in text or 'playbook-feature' in text:
        errors.append(f"Stale orqestrai reference in {md}")

if errors:
    for e in errors:
        print(f"ERROR: {e}", file=sys.stderr)
    sys.exit(1)

print(f"OK: {len(skill_names)} skills, {len(list((skills_dir / 'orq' / 'playbooks').glob('*.md')))} playbooks, {len(list((root / 'agents').glob('*.md')))} agents validated.")
PY
