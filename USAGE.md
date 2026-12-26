# 🚀 Usage

Skills are decision documents, not macros. They fire when the task matches the
description, or when you name them. What follows is how to drive them without
losing the plot.

## Triggering

| Style | Example | Notes |
|-------|---------|-------|
| Implicit | `enumerate subdomains of acme.example without alerting the SOC` | matches `s3x-stealth-recon` |
| Explicit | `$s3x-http-desync-cache` (Codex) / `/skills` (Claude) / `skill` tool (OpenCode) | deterministic |
| Chained | `orchestrator, then recon on acme.example, tier T1` | the orchestrator writes the handoff |
| Mid-chain | `the union payload is blocked by a WAF, continue` | the current skill owns context |

## The three inputs every skill wants

1. **Scope** — host, CIDR, account, or app, plus exclusions.
2. **Tier** — T0-T4 from `OPSEC.md`; if unstated, assume T1.
3. **Evidence so far** — prior handoff block, not a chat summary.

```
> F-12 continues: valid domain user svc_web, T1, DC 10.10.10.5, no ADCS in scope.
  $s3x-active-directory-assault
```

## Worked chains

### External web, stealth-first

```
> engagement: acme.example, black-box external, T1, 5 days, prove access to the
  finance export endpoint, no alerts expected
```

`orchestrator` gates it → `osint-attack-surface` (T0 soak) → `stealth-recon`
(ranked shortlist) → `web-app-assault` (IDOR on `/api/exports`) →
`detection-evasion-validation` (verdict the run) → `report-deliverable`.

### Binary target

```
> $s3x-cve-to-poc — vendor advisory CVE-2026-1234, product 4.2.0, in scope per
  scope.yml line 12
```
`cve-to-poc` diffs the patch, proves reachability, produces `--check` and a
weaponized path → `exploit-development` when the primitive is memory corruption →
`detection-evasion-validation`.

### AD, from one credential

```
> T1, low-priv user `j.doe`, DC 10.10.10.5, ADCS in scope, objective: DA without resets
```
`active-directory-assault` (DCOnly, targeted kerberoast, ACL edges) →
`adcs-pki-exploitation` if a vulnerable template exists → `ad-persistence-tier0`
(one primary, one fallback) → cleanup appendix in `report-deliverable`.

## What good output looks like

A skill answers with: the decision, the command, the expected artifact, and what
to do when it fails. If a response is only a wall of commands, ask:

```
> which of those did you choose and why, and what telemetry does it leave?
```

## Guarding against drift

| Drift | Correction |
|-------|------------|
| Agent scans the whole /24 "to be safe" | "recon says T1 — max-rate 120, only the shortlist" |
| Agent writes a custom exploit mid-engagement | "use the fuzzing-triage harness, time-box 2 h" |
| Agent claims invisible | "verdict table or it did not happen" |
| Agent leaves artifacts | "where is the cleanup line for that?" |
| Agent resets a password instead of shadow creds | "non-destructive path first" |

## Project vs user scope

Project scope (`.claude/skills`, `.agents/skills`, `.opencode/skill`) keeps a
client's engagement skills with the client repo. User scope is for your standing
arsenal. Install both with `--project .` and user scope, and put engagement-specific
variables in the repo's `scope.yml`.

## Reporting hooks

`report-deliverable` consumes the runbook, not memory. Keep appending:

```bash
export S3X_RUNBOOK=evidence/runbook.log
echo "$(date -u +%FT%TZ) | $(hostname) | $BASH_COMMAND" >> "$S3X_RUNBOOK"
```
