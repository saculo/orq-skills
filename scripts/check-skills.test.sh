#!/usr/bin/env bash
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
FAILED=0

report() { # name ok
  if [ "$2" = 0 ]; then echo "PASS: $1"; else echo "FAIL: $1"; FAILED=1; fi
}

make_copy() { # prints path of a fresh copy (tracked + untracked, no .git)
  local d; d="$(mktemp -d -p "$TMP")"
  (cd "$REPO" && git ls-files -co --exclude-standard -z | while IFS= read -r -d '' f; do
    [ -e "$f" ] && printf '%s\0' "$f"; done | tar --null -T - -cf -) | tar -xf - -C "$d"
  echo "$d"
}

# expect_reject <name> <dir> <stderr pattern>
expect_reject() {
  local rc=0 err
  err="$("$2/scripts/check-skills.sh" 2>&1 >/dev/null)" || rc=$?
  if [ "$rc" = 1 ] && grep -qF -- "$3" <<<"$err"; then report "$1" 0
  else echo "  exit=$rc, stderr: $err"; report "$1" 1; fi
}

first_skill() { ls "$1/skills" | grep -vx orq | grep -x -e feature -e plan -e impl | head -1; }

# B1
rc=0; out="$("$REPO/scripts/check-skills.sh" 2>&1)" || rc=$?
if [ "$rc" = 0 ] && grep -q 'skills,.*entry commands,.*references,.*agents' <<<"$out"; then report "B1 lint passes on the repository" 0
else echo "  $out"; report "B1 lint passes on the repository" 1; fi

# B2 skill
d="$(make_copy)"; s="$(first_skill "$d")"
printf '\nRun `orq set-state done`.\n' >> "$d/skills/$s/SKILL.md"
expect_reject "B2 rejects banned orq call in a skill" "$d" "skills/$s/SKILL.md"

# B2 agent
d="$(make_copy)"; a="$(ls "$d/agents" | head -1)"
printf '\nRun `orq set-state done`.\n' >> "$d/agents/$a"
expect_reject "B2 rejects banned orq call in an agent" "$d" "agents/$a"

# B3
d="$(make_copy)"; s="$(first_skill "$d")"
sed -i '/^disable-model-invocation:/d' "$d/skills/$s/SKILL.md"
expect_reject "B3 rejects a skill that can trigger by itself" "$d" "skills/$s/SKILL.md"

# B4
d="$(make_copy)"; s="$(first_skill "$d")"
printf '\nSee [x](../../references/missing.md).\n' >> "$d/skills/$s/SKILL.md"
expect_reject "B4 rejects a link to a missing reference" "$d" "../../references/missing.md"

# B5
d="$(make_copy)"; mkdir -p "$d/skills/orq"
printf -- '---\nname: orq\ndescription: router\n---\n' > "$d/skills/orq/SKILL.md"
expect_reject "B5 rejects a router folder" "$d" "skills/orq"

exit "$FAILED"
