# 🔐 Security Policy

## Scope of this policy

This repository ships *instructions and scripts*, not a service. The policy covers
the skill text, the shell/Python helpers in `scripts/` and `skills/*/scripts/`,
and the CI configuration.

## Reporting a problem

Open a private security advisory on GitHub
(`Security` → `Advisories` → `New draft advisory`) for:

- a helper script that is unsafe by default (writes outside CWD, needs root when
  it should not, destructive default flags),
- a skill step that is wrong in a way that damages a target (wrong `rm` target,
  reset where a non-destructive path exists, kernel exploit on a mismatched range),
- an installer path that overwrites files it does not own,
- a leaked secret in the tree.

Include: file, line, the exact command, the expected vs actual effect, and a
minimal reproduction. Non-security correctness bugs go to normal issues.

## Response expectation

Best effort, no SLA: acknowledgement in a few days, fix or reasoning in the next
release. Findings that change a skill's behaviour get a `CHANGELOG.md` entry.

## What is *not* a vulnerability here

- A technique that needs third-party tools installed.
- A command that fails on an unusual libc/OS build — open it as a bug instead.
- Destructive behaviour that is documented in the skill's preconditions.
- `pip install` / `apt` dependencies of the underlying tooling.

## Handling secrets

Skills never contain live credentials. Where a command needs one it uses a shell
variable (`$P`, `$AK`) and the skill says where the value comes from.
Engagement secrets belong in your scope file, not in a PR.

`scripts/validate.py` runs a light entropy/pattern scan (AWS key shape, `ghp_`,
`xox`, private key headers, long base64) and fails on hits unless allowlisted.

## Trust model of the installer

`install.sh` writes only to:

- the target skill directory for the chosen agent,
- `~/.config/s3xploit/installed.json` (rollback ledger).

`uninstall.sh` removes only paths recorded in that ledger. Both refuse to run as
root unless `--root` is passed, and `--dry-run` prints every action first.

## Reviewing a skill before use

Read the `Preconditions`, `Failure modes` and `Checklist` sections. Those three
say what breaks and how to avoid it. If a skill's preconditions do not match your
scope, the skill is the wrong choice — not a suggestion.
