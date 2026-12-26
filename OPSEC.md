# 🕶️ The Ghost Doctrine — OPSEC Rules for Every S3xPloit Skill

> **Read this once, then every skill in this repo is written to obey it.**
> Stealth here is not a plugin or a flag. It is a set of habits applied to every
> packet, every process, every artifact.

The promise of this arsenal: *the target's telemetry should read like ordinary
Tuesday traffic, and the evidence left behind should be explainable as noise.*

---

## 0. The four laws

1. **Assume full telemetry until proven otherwise.** NetFlow, TLS metadata,
   DNS, EDR, authentication logs, cloud audit trails. Design as if all of it is
   being shipped to a SIEM with a competent owner.
2. **Change one variable at a time.** If a technique fails, you must know whether
   it failed because of the technique, the timing, or the source. Uncontrolled
   changes make "undetectable" an opinion instead of a measurement.
3. **Prefer the boring path.** Signed binaries, native protocols, existing
   credentials, default ports, business hours. Novelty is detectable.
4. **Clean as you go.** Every artifact gets an owner and a removal time *before*
   it is created. Leave-behinds are authorized only when documented.

---

## 1. Stealth tiers — pick the lowest number that still completes the mission

| Tier | Name | Signature level | When |
|------|------|-----------------|------|
| **T0** | Passive / cached | Zero packets to the target | Opening hours, when the blue team is watching a live drill |
| **T1** | Single-source soak | Low, slow, one origin, jittered | Standard black-box external work |
| **T2** | Distributed quiet | Spread across many sources, blended with real user agents | When the target runs WAF/ratelimit + UEBA |
| **T3** | Loud but fast | Full-rate scan with `-T4`, parallel exploitation | Time-boxed windows, active/purple drills |
| **T4** | Bind-on-noise | Exploit + implant simultaneously, accept alerts | Objective is domain admin, not dwell |

Every skill states which tiers it can run in. If the RoE says "no alerts to the
SOC", anything above T2 is a violation — even if it works.

---

## 2. Network-layer hygiene

**Rate math before you touch a target.**

```
requests_per_second = concurrent / avg_latency
```

Keep human-shaped concurrency: 5–20 rps for web, 100–300 pps for SYN scans on
a /24, `-T2`–`-T3` for Nmap, `--rate 50`-ish for masscan on a single /24.

**Jitter is mandatory.** Uniform intervals are the single easiest thing for a
detection engineer to baseline. Use 15–40% jitter on any recurring request.

**Port and protocol discipline**
- Default source ports for RPC-ish traffic (`-p 32768-60999`), random high ports
  read as a scanner.
- SYN scan for discovery, connect scan only where an L7 proxy matters.
- Never SYN-scan from the same IP you will exploit from.
- `--data-length` on ICMP-mapped work, `--randomize-hosts` on wide sweeps.
- Respect `Retransmission` signals: 2x RTO means the middlebox is throttling you.

**TLS fingerprint (JA3/JA4)**
Every tool has a TLS handshake shape. `curl` ≠ `python-requests` ≠ Chrome ≠
`nuclei`. If you are blending into a browser population:
- drive real browsers (Playwright) or a C2 with a malleable TLS profile,
- send full Chrome cipher ordering, GREASE values, `h2` with realistic settings,
- avoid Go's default TLS stack against mature targets.

`clienthello` ordering, extension set and ALPN grammar are checked by JA3/JA4,
`tcp` stack shape by p0f. Mismatched stack + claimed UA is a classic tell.

**HTTP layer**
- Full browser header set, in browser order, including `sec-ch-ua` and
  `Accept-Language` matching geo.
- Cookies: keep the jar; a session that skips a CSRF token is obviously scripted.
- `Keep-Alive` + HTTP/2 where the origin supports it. Connection churn is a tell.
- Randomize `case` and parameter order; don't alphabetize, servers don't care but
  fingerprints do.

---

## 3. Identity and source separation

- **Never** touch production from your home IP. VPS + provider diversity, one
  provider per phase, minimum 2 hops for T2+.
- ASN matters: a `/24` in a hosting ASN is instantly "scanner". Cloud egress
  (Azure/AWS/GCP) is treated as benign infrastructure by many rulesets — use it
  for T1/T2, not for loud scans (those have per-region reputation).
- Residential proxies for anything that lands in front of Cloudflare/Akamai bot
  management.
- Rotate *between* phases, not during, or your evidence chain breaks.
- Keep a source-IP ledger: `phase | ip | asn | first_seen | last_seen | purpose`.
  It goes in the report appendix.

---

## 4. Timing and calendar awareness

- Map the target's timezone from `Date` headers, certificate `notBefore` cadence
  or job postings. Work in their local business hours for T1 work.
- Avoid 02:00–05:00 local for exploitation (maintenance windows and batch jobs
  make your artifacts look like batch noise — good for you, bad for evidence).
- Avoid Monday morning and month-end for AD work: log volume hides you, but so
  does your evidence.
- Never start a multi-hour chain 90 minutes before a change freeze.

---

## 5. Host-layer hygiene (once you land)

Order of operations is a stealth control:

1. **Recon the defenses first** — `Get-MpComputerStatus`, EDR process list, audit
   policy via `auditpol /get /category:*`, Sysmon service presence.
2. **Stage in a directory that already receives writes** (`C:\ProgramData\Microsoft\`,
   `%LOCALAPPDATA%\Temp\`, `/var/tmp`, `/dev/shm`) instead of `C:\temp`.
3. **Prefetch, shimcache, amcache, SRUM all remember you.** Prefer in-memory
   execution; if you must drop a file, match the naming conventions of neighbours.
4. **Timestomp to a neighbouring file** (`Set-ItemProperty` + `\\.\` handles), and
   remember `$MFT` `$STANDARD_INFORMATION` vs `$FILE_NAME` divergence.
5. **Match the parent process** to the child. `winword.exe → powershell.exe` is
   normal; `services.exe → cmd.exe` is not.
6. **One tool, one purpose, one cleanup task.** No "misc utils" folders.

On Linux: prefer `memfd_create` execution, `/dev/shm`, existing writable dirs that
are already noisy (`/tmp` is fine on most boxes but not on hardened ones), and
match the distro's packaging paths if you persist.

---

## 6. Anti-attribution

- Strip metadata: `exiftool -all=`, PE timestamps, Go build IDs (`-trimpath -ldflags "-s -w"`).
- Randomize internal names — no `s3x_loader_v3.exe` unless the story allows it.
- Avoid reusing the same mutated payload across engagements; EDR vendors ship
  signatures fast. Rebuild from source per operation.
- Never let a public sandbox see the payload before the engagement
  (or accept that it's public: build *after* the sandbox run).
- Domain hygiene: aged domains, real WHOIS privacy, MX + SPF + DMARC, category the
  domain before use, and keep the TLS cert issuance cadence normal.

---

## 7. Measurement — "impossible to detect" is a claim you must prove

Every technique gets a verdict from the validator skill
([`s3x-detection-evasion-validation`](skills/s3x-detection-evasion-validation/SKILL.md)):

| Verdict | Meaning |
|---------|---------|
| `GHOST` | No telemetry generated on the target |
| `QUIET` | Telemetry exists, no rule or baseline fires |
| `NOISY` | Telemetry exists and a generic rule could fire |
| `BURNED` | Confirmed alert in this environment |

A skill's `Stealth playbook` section lists the expected verdict per telemetry
source. If the real verdict is worse than documented, the skill is not finished
being read — go back to the tuning table.

---

## 8. Failure doctrine

When something breaks in a stealthy run, in this order:

1. Stop the current task, keep the session.
2. Identify the last *observable* state change.
3. Decide: retry quietly, retry differently, or abandon and clean.
4. Only after the decision, resume.

Panic-retrying with the same parameters is how a `QUIET` technique becomes
`BURNED`.

---

*Stealth is a budget. Spend it where the objective is.*
