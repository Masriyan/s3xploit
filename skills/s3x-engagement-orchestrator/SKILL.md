---
name: s3x-engagement-orchestrator
description: Plan and run an engagement end to end — RoE parsing, scope and tier gates, phase sequencing, deconfliction, evidence chain, hand-off contract. Use at the start of any pentest or red-team op, or when you have lost the objective mid-chain. Skip single-lookup tasks.
version: 1.0.0
author: Masriyan (sudo3rs)
license: MIT
tags: [pentest, red-team, orchestration, methodology, opsec, scoping]
---

# 🧠 Engagement Orchestrator

> One brain above 25 specialists. Nothing gets touched until scope, tier and
> abort conditions exist on paper.

## When to use

- Start of any authorized engagement (pentest, red team, bug bounty with rules).
- Whenever you are deep in a chain and no longer sure what the *objective* is.
- Before a phase change that raises blast radius (scan → exploit → AD → persistence).

Skip when the job is a single isolated lookup; go straight to the specialist.

## Preconditions

- A signed authorization reference and a scope definition.
- A falsifiable objective and a time box.
- An agreed stealth tier and deconfliction token scheme.
- Contact tree and kill-switch procedure for aborts.

## Hard gates (run in order, do not skip)

### Gate 1 — Scope object

Build a machine-readable scope file and keep it open all engagement:

```yaml
# scope.yml
client: ACME
engagement_id: ACME-2026-014
window: 2026-01-12T09:00Z/2026-01-23T18:00Z
in_scope:
  domains: [acme.example, "*.acme.example"]
  cidrs: [203.0.113.0/24]
  accounts: [redteam-svc@acme.example]
out_of_scope:
  - "*.payments-vendor.example"      # third party, separate RoE
  - 203.0.113.200                    # production DB, read-only
technique_limits:
  password_spray: true
  adcs_template_edit: false
  destructive: false                 # no resets, no GPO edits
  phish: true
  data_access: canary-only
abort_conditions:
  - production outage > 5 min
  - SOC declares incident
contacts: [soc@acme.example, +62-xxx]
```

Anything not listed is out of scope. Ambiguity → ask, then record the answer.

### Gate 2 — Objective

State it as a falsifiable sentence: *"prove that a low-privileged external user
can reach `finance` file shares without domain admin, within 5 days."* An
objective you cannot fail is not an objective. Then decompose it into
kill-chain phases and assign a skill to each.

### Gate 3 — Stealth tier

Pick from [OPSEC.md](../../OPSEC.md#1-stealth-tiers--pick-the-lowest-number-that-still-completes-the-mission).
Write the tier down. Every phase inherits it unless the client lifts it. If the
client asks for "undetectable", that is **T1 max** and the report must include
the ghost scorecard.

### Gate 4 — Abort and deconfliction

- Deconfliction token naming: `S3X-<engagement_id>-<phase>` on every artifact,
  file, account, and scheduled task you create.
- Announce windows to the SOC when the RoE allows.
- Kill switch: how you tear down every implant/pivot in <10 minutes.

## Phase map

```
T0  osint-attack-surface ─┐
T1  stealth-recon ────────┤
T2  dns-infrastructure ───┤   ┌─ web-app-assault ─ injection-mastery ─ client-side
                          ├──>┤   api-graphql-abuse ─ http-desync-cache ─ auth-token-bypass
T3  network-pivot-tunnel ─┘   └─ active-directory-assault ─ adcs-pki ─ ad-persistence
                                   │
                                   ├─ windows-stealth-tradecraft ─ linux-post-exploitation
                                   ├─ payload-engineering ─ loader-shellcode-dev
                                   ├─ c2-infrastructure-opsec ─ covert-exfil
                                   └─ cloud-attack-paths
T4  detection-evasion-validation (after each objective) ─ report-deliverable
```

Specialists that pre-empt the map: `exploit-development`, `fuzzing-triage`,
`cve-to-poc` when a target ships a bespoke binary or a fresh CVE lands in scope.

## Decision rules

| Situation | Action |
|-----------|--------|
| Two hours with no progress on a host | Park it, log hypothesis, switch |
| One credential works on 3+ hosts | Stop exploiting, survey with it |
| Found domain admin but objective is data | Do the objective, then stop |
| Detection confirmed | Downgrade tier, rotate source, re-plan, notify if RoE requires |
| Out-of-scope host answers | Record it, do not build on it |
| Client changes scope mid-op | Re-run all four gates |

## Evidence chain

For every action store: UTC timestamp, source IP/identity, command (verbatim),
result digest, artifact hash, skill name, tier. Then:

```bash
# every artifact gets hashed at creation time
sha256sum loot/* >> evidence/hashes.txt
# and every command gets appended to the runbook as it happens
echo "$(date -u +%FT%TZ) | $(hostname) | $BASH_COMMAND" >> evidence/runbook.log
```

The report is generated from the runbook, not from memory. If it is not in the
runbook, it did not happen.

## Hand-off contract

Each skill ends by writing a handoff block so the next phase never re-derives:

```yaml
handoff:
  from: s3x-stealth-recon
  to: s3x-web-app-assault
  verified: [list of live hosts, tech, auth surfaces]
  unverified: [what you could not confirm]
  creds: [paths to valid creds, never inline]
  traps: [honeytokens, WAF rules, rate limits observed]
  tier_spend: "2 of 5 host budget used"
```

## Stealth playbook

- Keep a *noise ledger*: every action that could alert, with the telemetry it
  produces. Review it before each escalation.
- Batch passive work (T0) while active windows are closed.
- Never run two loud phases from the same source IP in parallel.
- Time-box every phase; a phase that overruns by 2x is a planning failure.

## Telemetry map

The orchestrator does not touch hosts; it keeps the *aggregate* of what does.

| Phase | Source consumed | Budget holder |
|-------|-----------------|---------------|
| Recon | firewall/Zeek | `s3x-stealth-recon` |
| Web | WAF + access log | `s3x-web-app-assault` |
| AD | 4624/4768/4769/5136 | `s3x-active-directory-assault` |
| Host | Sysmon/4688/USN | `s3x-windows-stealth-tradecraft` |
| Cloud | CloudTrail/Activity | `s3x-cloud-attack-paths` |

Keep the noise ledger here: phase, action, expected artifact, verdict, source IP.
Review it before each escalation and hand it to the validator at the end.

## Failure modes (anti-patterns)

| Anti-pattern | Why it hurts |
|--------------|--------------|
| Scanning the whole /24 to find one app | 3 days of SIEM noise, one usable host |
| Building tooling mid-engagement | Untested code under time pressure |
| "Just a quick nmap from home" | Home IP burned for the rest of the op |
| Persistence before objective | More cleanup than value |
| Running exploitation at 08:55 local | Collides with user login baseline |

## Checklist

- [ ] scope.yml complete, signed authorization referenced
- [ ] objective falsifiable and time-boxed
- [ ] tier recorded, inherited by all phases
- [ ] deconfliction token scheme agreed
- [ ] kill switch tested
- [ ] evidence dir + hash log initialised
- [ ] SOC notified (if RoE requires)
- [ ] handoff written at each phase end

## Handoff

Always → the phase specialist, with the handoff block above. Termination →
`s3x-report-deliverable`, never directly to the client.
