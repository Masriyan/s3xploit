# 🤝 Contributing

The bar is not "more text". It is **better decisions and a telemetry map**.

## What gets accepted

| Change | Acceptable when |
|--------|-----------------|
| New skill | covers a domain gap, or beats an existing skill on decisions |
| Skill improvement | adds a real branch, a real failure mode, a measured verdict |
| Script | removes a manual step and is safe by default |
| Fix | corrects a command, an offset, an event ID, a path |
| Docs | clarifies a chain, an install path, a precondition |

## What gets rejected

- Tool tours ("run tool X, then tool Y") with no decision logic.
- Claims of "undetectable" with no telemetry section.
- Copy-paste from other repos without attribution (add a link in the skill).
- Screenshots instead of commands.
- Anything destructive without a precondition and a revert line.
- A skill with no `Handoff` — every skill must say where it goes next.

## Adding a skill

1. Pick the domain prefix: `s3x-<domain>-<job>` (`web`, `ad`, `pwn`, `net`,
   `cloud`, `win`, `linux`, `recon`, `ops`, `meta`).
2. Create `skills/s3x-<domain>-<job>/SKILL.md`. The folder name **is** the skill
   name; kebab-case, lowercase, ≤ 64 chars.
3. Frontmatter:

```yaml
---
name: s3x-domain-job
description: One sentence on what it does, then when to use it, then when to skip it. Max 1024 chars.
version: 0.1.0
author: your-handle
license: MIT
tags: [domain, technique, opsec]
---
```

The description is the trigger. An agent that reads only the description must be
able to decide correctly.

4. Body sections, in this order (the validator enforces the bolded ones):

   - title + one-line mission (`>`),
   - **When to use** / when not to,
   - **Preconditions** (scope, tier, access, tools),
   - **Methodology** — phases, with commands and decision points,
   - **Failure modes** table,
   - **Telemetry map** — source, artifact, blending measure,
   - **Checklist**,
   - **Handoff**.

5. Add the row to `SKILLS.md`, the JSON entry to `skills.json`, and the ATT&CK
   IDs to `mappings/ATTACK_COVERAGE.md`.
6. Run `python3 scripts/validate.py` and `shellcheck scripts/*.sh`.
7. Open the PR with: what gap it fills, the closest existing skill, and one real
   command you executed.

## Style

- Imperative, second person, no marketing.
- Real values: ports, event IDs, offsets, flag names. No `your-target-here`
  inside a command unless it is genuinely variable.
- Tables for decision matrices and failure modes.
- 150-400 lines. Under 120 lines is usually a stub; over 500 belongs in two skills.
- British or American English, consistent per file.
- Code fences with a language tag. `bash`/`powershell`/`python`/`sql` as appropriate.
- Cite the source of a non-obvious constant (event ID, CVE, offset) inline.

## Scripts

- `bash` with `set -euo pipefail`, `shellcheck`-clean.
- `--dry-run` for anything that writes.
- No `sudo` assumption unless the skill says so.
- Python: stdlib unless a skill already lists the dependency; `argparse`; no
  interactive prompts.
- Never hardcode a credential or a host.

## Commits

`<domain>: <what changed>` — e.g. `ad: add ESC13 issuance-policy path`.
One logical change per commit. PRs are squashed.

## Review

The validator runs in CI. A maintainer then reads for accuracy on the *technique*
and on the *telemetry* claims. Expect pushback on anything that cannot be
reproduced on a lab.

## Licensing

Contributions are MIT. By opening a PR you confirm you wrote the text or that it
is compatible and attributed.
