#!/usr/bin/env bash
# Fails if the Grok port drifts back toward Cursor-only APIs or drops the 0.15.2 contracts.
set -euo pipefail
root="$(cd "$(dirname "$0")/../../.." && pwd)"
cd "$root"
fail=0
say() { printf 'FAIL %s\n' "$1"; fail=1; }
need() {
	local file="$1" needle="$2"
	if ! grep -F -q -- "$needle" "$file"; then
		say "$file missing [$needle]"
	fi
}
ban() {
	local file="$1" needle="$2"
	if grep -F -q -- "$needle" "$file"; then
		say "$file still has [$needle]"
	fi
}
need skills/principle-attack-the-premise/SKILL.md "Attack the Premise"
need skills/principle-test-behavior-not-implementation/SKILL.md "Test Behavior, Not Implementation"
need skills/poteto-mode/SKILL.md "principle-attack-the-premise"
need skills/poteto-mode/SKILL.md "principle-test-behavior-not-implementation"
need skills/poteto-mode/SKILL.md "Every claim carries its evidence or its label"
need docs/guide/08-principles.md "23 principles"
need docs/guide/08-principles.md "Attack the Premise"
need docs/guide/08-principles.md "Test Behavior, Not Implementation"
need README.md "principle-attack-the-premise"
need README.md "principle-test-behavior-not-implementation"
need skills/how/SKILL.md "disable-model-invocation: true"
need skills/why/SKILL.md "disable-model-invocation: true"
need skills/unslop/SKILL.md "disable-model-invocation: true"
need skills/unslop/SKILL.md "Mannered prose"
need skills/unslop/SKILL.md "Over-compression"
need skills/typescript-best-practices/SKILL.md "disable-model-invocation: true"
need skills/typescript-best-practices/references/patterns.md "Schemas before hand-rolled guards"
need skills/poteto-mode/playbooks/opening-a-pr.md "about 40 lines"
need skills/poteto-mode/playbooks/shipping.md "gh pr merge"
need skills/poteto-mode/playbooks/multi-phase-plan.md "scheduler_create"
need skills/poteto-mode/playbooks/multi-phase-plan.md "post a status message to the operator in chat"
need skills/poteto-mode/playbooks/bug-fix.md "grok-pstack:poteto-agent"
need skills/poteto-mode/playbooks/perf-issue.md "grok-pstack:poteto-agent"
need skills/poteto-mode/playbooks/hillclimb.md "grok-pstack:poteto-agent"
need skills/poteto-mode/references/spawn.md "bug-fix, perf, hillclimb"
ban skills/how/SKILL.md "Critique Mode"
ban skills/how/SKILL.md "how_critics"
ban skills/poteto-mode/playbooks/investigation.md "Critique mode"
ban skills/architect/SKILL.md "Critique mode"
ban docs/guide/03-understand.md "Critique mode"
ban skills/poteto-mode/playbooks/bug-fix.md "poteto-judge"
ban skills/poteto-mode/playbooks/perf-issue.md "poteto-judge"
ban skills/poteto-mode/playbooks/hillclimb.md "poteto-judge"
ban skills/poteto-mode/references/bugbot-triage.md 'gt ls -s'
ban skills/unslop/SKILL.md "Adding soul"
ban skills/poteto-mode/playbooks/multi-phase-plan.md "pstack-heartbeat"
ban skills/poteto-mode/playbooks/multi-phase-plan.md "On her go"
ban skills/setup-pstack/SKILL.md "how_critics"
if [[ -f skills/how/references/critic-prompt.md || -f skills/how/references/critique-rubric.md ]]; then
	say "critique reference files still exist"
fi
if grep -E -q 'claude-fable|generalPurpose' skills/how/SKILL.md skills/poteto-mode/SKILL.md skills/poteto-mode/playbooks/shipping.md; then
	say "Cursor model or Task stand-in leaked into how, poteto-mode, or shipping"
fi
if grep -E -n 'grok-4\.5' skills/how/SKILL.md skills/poteto-mode/SKILL.md skills/poteto-mode/playbooks/shipping.md | grep -E -v 'Never|no `|Refuse' | grep -q .; then
	say "grok-4.5 is recommended rather than banned"
fi
if grep -F -q 'Task`' skills/poteto-mode/playbooks/opening-a-pr.md; then
	say "opening-a-pr tells the agent to call Task"
fi
if [[ "$fail" -ne 0 ]]; then
	exit 1
fi
printf 'PASS check-grok-port\n'
