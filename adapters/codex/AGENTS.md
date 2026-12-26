# AGENTS.md — S3xPloit (Codex)

This repository is an offensive-security skill arsenal. Skills live in `skills/*/SKILL.md`
and are also reachable via `.agents/skills/`.

## Start here

1. `OPSEC.md` — the doctrine every skill obeys (tiers T0-T4, four laws, rate maths).
2. `SKILLS.md` — catalog with minimum tier and hand-offs.
3. `docs/WORKFLOW.md` — the intended order and branch rules.

## Operating rules

- Confirm scope (hosts/CIDRs/accounts/window) and tier before the first packet.
- Pick the lowest tier that completes the mission; jitter any recurring request.
- One variable at a time; record UTC time, source, command, result.
- Non-destructive before destructive; cleanup line before artifact.
- Verification is a skill, not a vibe: `s3x-detection-evasion-validation`.

## Conventions

- Frontmatter `name` must equal the folder name.
- Each skill: when-to-use, preconditions, methodology, failure modes, telemetry
  map, checklist, handoff.
- Scripts get `--dry-run` when they write.
- Run `python3 scripts/validate.py` before finishing any edit to a skill.

## Chains

Every chain ends `… → s3x-detection-evasion-validation → s3x-report-deliverable`.
Handoff blocks carry `verified`, `unverified`, `creds`, `traps`, `tier_spend`.
