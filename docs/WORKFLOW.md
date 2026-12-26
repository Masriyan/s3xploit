# 🗺️ Workflow

The intended order of operations, and where the branch points are.

## External path

```
orchestrator ─ gates: scope.yml, objective, tier, kill switch
      │
      ├─ T0  osint-attack-surface ─┐
      │                            ├─> stealth-recon ─> shortlist
      └─ T1  dns-infrastructure ───┘         │
                                             ├─ web/app ──> web-app-assault
                                             │                 ├─> injection-mastery
                                             │                 ├─> client-side-exploitation
                                             │                 ├─> api-graphql-abuse
                                             │                 ├─> http-desync-cache
                                             │                 └─> auth-token-bypass
                                             ├─ host ─────> network-service-exploitation
                                             │                 └─> windows/linux post
                                             └─ cloud ────> cloud-attack-paths
```

`phishing-initial-access` is the alternative first hop when the RoE allows mail and
the external surface is bare.

## Internal path

```
foothold ─> windows-stealth-tradecraft | linux-post-exploitation
      ├─ low priv ─> network-service-exploitation (spray, relay, hosts)
      ├─ domain cred ─> active-directory-assault
      │                      ├─> adcs-pki-exploitation
      │                      └─> ad-persistence-tier0 (only if the objective needs dwell)
      ├─ second NIC ─> network-pivot-tunnel
      └─ cloud token ─> cloud-attack-paths
```

## Product path

```
advisory / crash ─> cve-to-poc | fuzzing-triage ─> exploit-development
      └─> payload-engineering ─> loader-shellcode-dev ─> c2-infrastructure-opsec
```

## Always

```
every objective ─> detection-evasion-validation ─> report-deliverable
```

## Branch rules

| Condition | Branch |
|-----------|--------|
| Target behind WAF, tier T1 | encode + slow, never full wordlists |
| Template vulnerable to ESC6 | take ESC6 before ESC4 (no template write) |
| Local admin on a server | survey with it, do not re-exploit |
| Second NIC found | confirm scope before tunnelling |
| Alert confirmed | drop a tier, rotate source, log it |
| Objective met | stop; extra work is extra noise |

## Stop conditions

- Objective proven and evidenced → `detection-evasion-validation` → report.
- Time-box exceeded by 2× on a phase → orchestrator re-plan.
- Scope violation discovered → halt the branch, re-gate.
- Production impact → abort per the RoE contact tree.

## Recorded at every step

UTC time · source IP/identity · command · result digest · tier · artifact hash ·
cleanup task. The report is generated from this, never from memory.
