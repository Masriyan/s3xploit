---
name: s3x-detection-evasion-validation
description: Prove a technique is invisible — build a capture rig (Sysmon, ETW-TI, Zeek, proxy, cloud audit), run one action at a time, verdict GHOST/QUIET/NOISY/BURNED, map to ATT&CK, measure coverage, run the purple loop. Use after every objective and before any stealth claim. Skip when nobody asked for a detection verdict.
version: 1.0.0
author: Masriyan (sudo3rs)
license: MIT
tags: [purple-team, detection, telemetry, sysmon, attack-mapping, coverage, validation]
---

# 🔬 Detection & Evasion Validation

> "Undetectable" is a measurement. Build the rig, run the action, read the log.

## When to use

- After each objective, before writing any stealth claim into the report.
- At engagement end, to produce the ghost scorecard the client actually bought.

## Preconditions

- A capture rig (Sysmon + ETW-TI, Zeek/ja4, proxy, cloud audit) proven with a control action.
- A snapshot or quiet period between measurements.
- One action per run, with the marker time written to the evidence log.
- Access to the client SOC for BURNED confirmation, or their SIEM export.

## Phase 0 — Capture rig (build before the technique, never after)

| Layer | Source | Purpose |
|-------|--------|---------|
| Host (Windows) | Sysmon (SwiftOnSecurity + Olaf Hartong modules), 4688 with command line, PowerShell 4104, Defender operational | process/file/net/registry artifacts |
| Host (Linux) | auditd execve, `eBPF` (Tetragon/Falco), journald | process and file events |
| Kernel | ETW-TI (Windows), `bpf` tracepoints | direct syscalls, memory ops |
| Network | Zeek (`conn`, `dns`, `ssl`, `ja4`), Suricata ET rules, proxy access log | beacon shape, JA4, URI |
| Identity | 4624/4625/4768/4769, Entra sign-in log | auth artifacts |
| Cloud | CloudTrail, Azure Activity, GCP Admin Activity | API artifacts |

A minimal Windows rig, one command per item, on a **snapshot** VM:

```powershell
# Sysmon with a real config, not the default
sysmon64.exe -accepteula -i sysmonconfig.xml
# ETW-TI via SilkETW or EtwExplorer, provider Microsoft-Windows-Threat-Intelligence
SilkETW.exe -t kernel -kk 0x10 -p Microsoft-Windows-Threat-Intelligence -ot file -o ti.json
# command line auditing on
auditpol /set /subcategory:"Process Creation" /success:enable
```

Verify the rig produces *something* for a known-noisy action before trusting it.
A rig that logs nothing is worse than no rig.

## Phase 1 — Execute one action per measurement

One technique, one variable, one run. Between runs:
- snapshot revert or a 10-minute quiet period,
- clear the read cursor (offset/marker in the log),
- record the marker time (UTC).

```bash
# marker so the window is unambiguous
date -u +%FT%TZ | tee -a evidence/windows.txt
```

## Phase 2 — Read the evidence against the action's expectation

For each telemetry source in the skill's `Telemetry map`, record: `present?` /
`fields captured` / `would a rule fire?`.

| Verdict | Rule |
|---------|------|
| `GHOST` | source produced nothing at all |
| `QUIET` | event present, no field lets a generic rule fire |
| `NOISY` | event + a plausible generic rule (e.g. `certutil -urlcache`) |
| `BURNED` | an alert actually fired (confirm with the SOC or the SIEM) |

Only `GHOST`/`QUIET` may be described as stealthy in the report.

## Phase 3 — Tuning table (turn NOISY into QUIET)

| Signal class | Tuning |
|--------------|--------|
| Command-line string | shorten, drop `-enc`, use a `.dll` export instead of a script |
| Binary name | swap to a different LOLBin the baseline already contains |
| Parent process | different execution host, PPID spoof |
| Path | write where neighbours write, match naming |
| Timing | off-peak, jitter, single burst instead of loops |
| Volume | one call instead of a sweep |
| Registry/file key | choose a key the environment already writes in bulk |
| Network | move behind a proxy, change JA4 profile, reduce size |
| Auth | use an existing session instead of a new logon |

Then **re-run** the same action and re-verdict. If it is still NOISY, note the
residual cost — that is a legitimate deliverable.

## Phase 4 — ATT&CK mapping and coverage

Map each executed action to a technique ID and record the verdict beside it.

```bash
# layer for the Navigator, built from the recorded verdicts
jq -n '{name:"ACME validation",versions:{attack:"16",navigator:"5"},domain:"enterprise-attack",
  techniques:[{techniqueID:"T1059.001",score:3,comment:"4104 + 4688 fired — NOISY"}]}' > layer.json
```

Coverage maths for the report: `techniques executed | GHOST | QUIET | NOISY |
BURNED` per tactic. A percentage without the per-verdict breakdown is marketing.

## Phase 5 — Purple loop

1. Pick the highest-value BURNED technique.
2. Hand the exact artifact to the defender (one event, one sample).
3. They write or tune one rule.
4. Re-run the technique *after* the rule is deployed.
5. If it fires: the rule works, close it. If not: the rule is wrong, iterate.

Bound the loop to 2 iterations per technique — after that, log the gap.

## Phase 6 — Artifact review before teardown

```powershell
# everything you created, with times, compared to the marker list
Get-ChildItem C:\ -Recurse -Force -Include 'S3X*','*.s3x' -ea 0 | select FullName,LastWriteTime
wevtutil qe Security /q:"*[System[TimeCreated[@SystemTime>='2026-01-12T09:00:00']]]" /c:200 /rd:true /f:text | findstr /i s3x
schtasks /query /fo LIST /v | findstr /i "S3X-"
reg query HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run
```

Any leftover without a cleanup line in the report is an unfinished task.

## Deliverable — the ghost scorecard

```markdown
| # | Technique | ATT&CK | Tier | Verdict | Residual cost | Note |
|---|-----------|--------|------|---------|---------------|------|
| 1 | Kerberoast (RC4, 3 accts) | T1558.003 | T1 | NOISY | 4769 x3, etype 0x17 | tuned: spaced 30 s |
| 2 | Template shadow creds | T1098.005 | T1 | QUIET | 5136 x2 | — |
| 3 | ICMP exfil 400 KB | T1048.003 | T1 | GHOST | none | pcap only |
```

## Failure modes

| Symptom | Cause | Fix |
|---------|-------|-----|
| Verdicts look impossibly clean | rig not running | test with a known-loud action first |
| Everything `BURNED` | you are running against the real SIEM with baseline rules only | confirm with the SOC, discard false positives |
| Cannot reproduce a verdict | environment changed (patches/AV updates) | snapshot revert, re-baseline |
| Defender tunes mid-test | live purple | that is the point — record both states |

## Checklist

- [ ] Rig covers host, kernel, network, identity, cloud
- [ ] Rig verified with a known-noisy control action
- [ ] One action per run, marker time recorded
- [ ] Verdict per telemetry source, not per tool
- [ ] Tuning applied and re-measured where NOISY
- [ ] ATT&CK IDs mapped, layer.json built
- [ ] Coverage table with breakdown
- [ ] Artifact review done, leftovers tied to a cleanup line

## Handoff

→ `s3x-report-deliverable` (scorecard becomes an appendix), the owning skill for
re-tuning, and the client SOC for the purple loop.
