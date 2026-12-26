---
name: s3x-report-deliverable
description: Turn an engagement into a defensible deliverable — BLUF summary, attack narrative, findings with reproducible evidence, impact-based scoring, ghost scorecard, cleanup appendix, remediation verification, read-out. Use when the objective completes or the time box closes. Skip for solo lab notes nobody else reads.
version: 1.0.0
author: Masriyan (sudo3rs)
license: MIT
tags: [reporting, deliverable, risk, evidence, remediation, cleanup]
---

# 📋 Report & Deliverable

> The report is the product. Everything else was preparation for it.

## When to use

- Objective achieved, time-box closed, or engagement aborted.
- Never write from memory — write from the runbook (`s3x-engagement-orchestrator`).

## Preconditions

- A completed runbook with UTC timestamps, commands and result digests.
- The ghost scorecard from the validator.
- The cleanup ledger, including every sticky artifact.
- Classification marking and the distribution list.

## Structure (fixed, top to bottom)

```
0. Cover + classification + version history
1. Executive summary (BLUF) — max 1 page
2. Scope, rules of engagement, stealth tier, limitations
3. Ghost scorecard (measurements) ← s3x-detection-evasion-validation
4. Attack narrative — the story, with the graph
5. Findings — severity ordered, each self-contained
6. Remediation roadmap — 30/90 day, owner-agnostic
7. Cleanup appendix — every artifact and its removal
8. Coverage matrix — ATT&CK, what was tested vs not
9. Appendices — evidence index, command log, source-IP ledger
```

## Executive summary

Three paragraphs, no jargon, no tool names:
1. What we were asked to prove and whether it is now proven.
2. The shortest path we walked, in business terms ("a mailbox, then a file
   server, then finance").
3. The three decisions that would most reduce risk, and what changes if they are
   not made.

Every claim must trace to a finding ID. If a sentence cannot, cut it.

## Finding template (copy verbatim, fill all fields)

```markdown
### F-03 — Kerberoastable service account grants Domain Admin

| | |
|---|---|
| Severity | Critical (CVSS 8.8 / AV:N/AC:L/PR:L/UI:N/S:U/C:H/I:H/A:H) |
| ATT&CK | T1558.003 Steal or Forge Kerberos Tickets: Kerberoasting |
| Affected | svc_backup (10.10.10.24), DC01 |
| Stealth verdict | NOISY — 4769 etype 0x17 on DC01 |

**Summary.** `svc_backup` has an SPN, a 2019-era password and Domain Admin via
group nesting. Any authenticated user can request its TGS and crack it offline.

**Evidence.**
- `F-03/req.txt` — GetUserSPNs output (UTC 2026-01-13T10:22:41Z)
- `F-03/hash.txt` — `$krb5tgs$23$*svc_backup$...`
- `F-03/crack.txt` — plaintext recovered in 4m12s on 1x RTX 4090
- `F-03/proof.txt` — `nxc smb DC01 -u svc_backup -p ...` → `Pwn3d!`

**Impact.** Full domain compromise from any user credential; no interaction.

**Remediation.**
1. Rotate to a 40-char random password in a gMSA (removes the crack surface).
2. If gMSA is not possible: AES-only + 25+ char password.
3. Alert on `4769` with `TicketEncryptionType 0x17` outside the baseline.

**Verification.** Re-run `GetUserSPNs` and confirm no crackable RC4 TGS; confirm
`svc_backup` is a gMSA (`Get-ADServiceAccount`).
```

Rules: one finding per root cause, no bundling. Severity from impact achieved,
not from the tool's alert. Evidence files by relative path, timestamps in UTC,
secrets partially masked but enough to reproduce (or in a separate secrets file).

## Scoring

Score the **achieved** impact. A finding you could not escalate stays at its
proven level and says so in one line ("DoS proven; RCE plausible, not achieved").

| Band | Test |
|------|------|
| Critical | domain/tenant admin, or data of the crown-jewel class |
| High | authenticated access to sensitive data, or RCE as a service account |
| Medium | valid credential reuse, info leak with a clear next step |
| Low | hygiene with a plausible chain |
| Info | observations, hardening notes |

## Ghost scorecard

Insert the table from `s3x-detection-evasion-validation` unchanged. Add one
sentence: which tier the engagement ran at and whether the client's stated
detection goal was met.

## Cleanup appendix

```markdown
| # | Artifact | Location | Created (UTC) | Removal | Verified |
|---|----------|----------|---------------|---------|----------|
| 1 | Computer object S3XPC | CN=Computers | 2026-01-13T11:02Z | `Remove-ADComputer S3XPC` | yes |
| 2 | Cert (ESC1, 10y) | CA01 | 2026-01-13T12:40Z | revoke + delete | no — expires 2036 |
```

Sticky artifacts (auto re-applying, certs, keys) are flagged and listed first.
Anything unverified is explicitly unverified.

## Coverage matrix

Per tactic: `tested / found / not tested + why`. A blank "not tested" cell is a
scope question the client will ask — pre-answer it.

## Read-out

1. Narrative in 5 minutes, no slides of tool output.
2. Findings by severity, evidence on demand.
3. Two decisions the client can take this week.
4. Cleanup status and what they must do themselves (cert revocation, key rotation).

## Telemetry map

The report consumes telemetry rather than producing it. Each finding carries the
verdict row from `s3x-detection-evasion-validation`:

| Finding | Verdict | Residual cost | Owner |
|---------|---------|---------------|-------|
| F-03 | NOISY | 4769 x3, etype 0x17 | `s3x-active-directory-assault` |

Aggregate into the coverage table per tactic; totals per verdict band belong in
the executive summary only if the client asked for a detection goal.

## Failure modes

| Symptom | Cause | Fix |
|---------|-------|-----|
| Exec summary is a tool list | written by the operator, not for the reader | rewrite in business terms, cut tool names |
| Finding cannot be reproduced | missing command or timestamp | pull from the runbook, not memory |
| Severity inflated | scored on alert class | rescore on achieved impact |
| Cleanup appendix empty | artifacts never tracked | reconstruct from the runbook before the read-out |
| Client argues the ghost claim | no scorecard | attach the verdict table, per technique |

## Checklist

- [ ] Structure followed exactly
- [ ] BLUF ≤ 1 page, jargon-free, every claim traceable
- [ ] Every finding has evidence, impact, remediation, verification
- [ ] Severity scored on achieved impact
- [ ] Ghost scorecard and tier statement included
- [ ] Cleanup appendix complete, sticky items flagged
- [ ] Coverage matrix with reasons for gaps
- [ ] Secrets file separated from the main report
- [ ] Classification marking and distribution list set

## Handoff

→ client read-out; back to `s3x-engagement-orchestrator` for the next wave.
