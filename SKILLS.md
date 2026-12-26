# 📚 Skill Catalog

> 29 skills, six domains, one engagement spine. Every row states the **lowest
> tier** it can run at and **where it hands off**. Read the hand-off column to
> understand the intended chain.

Tier legend: **T0** zero packets · **T1** slow single source · **T2** distributed ·
**T3** loud · **T4** bind-on-noise. Full definitions: [`OPSEC.md`](OPSEC.md#1-stealth-tiers--pick-the-lowest-number-that-still-completes-the-mission).

> [!TIP]
> Start at `s3x-engagement-orchestrator` on any engagement longer than one phase.
> It gates scope, tier and abort conditions before the first packet.

---

## 1. Engagement spine

| # | Skill | Purpose | Min tier | Hands off to |
|---|-------|---------|----------|--------------|
| 01 | [`s3x-engagement-orchestrator`](skills/s3x-engagement-orchestrator/SKILL.md) | RoE parsing, gates, phase map, evidence chain, hand-off contract | T0 | `s3x-stealth-recon`, `s3x-osint-attack-surface` |
| 02 | [`s3x-report-deliverable`](skills/s3x-report-deliverable/SKILL.md) | BLUF, findings, scorecard, cleanup appendix, read-out | — | client |

## 2. Reconnaissance & attack surface

| # | Skill | Purpose | Min tier | Hands off to |
|---|-------|---------|----------|--------------|
| 03 | [`s3x-stealth-recon`](skills/s3x-stealth-recon/SKILL.md) | Passive-first discovery, fingerprint blending, WAF threshold mapping | T1 | `s3x-web-app-assault` |
| 04 | [`s3x-osint-attack-surface`](skills/s3x-osint-attack-surface/SKILL.md) | Entity graph, buckets, secrets, people/process intel | T0 | `s3x-stealth-recon` |
| 05 | [`s3x-dns-infrastructure`](skills/s3x-dns-infrastructure/SKILL.md) | AXFR, takeover proofs, rebinding, ADIDNS, resolver discipline | T0 | `s3x-cloud-attack-paths` |

## 3. Web & API

| # | Skill | Purpose | Min tier | Hands off to |
|---|-------|---------|----------|--------------|
| 06 | [`s3x-web-app-assault`](skills/s3x-web-app-assault/SKILL.md) | Access control, uploads, SSRF, traversal, logic, races | T1 | `s3x-injection-mastery` |
| 07 | [`s3x-injection-mastery`](skills/s3x-injection-mastery/SKILL.md) | Payload craft + 10-step WAF bypass per injection class | T1 | `s3x-linux-post-exploitation` |
| 08 | [`s3x-client-side-exploitation`](skills/s3x-client-side-exploitation/SKILL.md) | mXSS, clobbering, CSP bypass, postMessage, SW | T1 | `s3x-auth-token-bypass` |
| 09 | [`s3x-api-graphql-abuse`](skills/s3x-api-graphql-abuse/SKILL.md) | BOLA/BFLA, mass assignment, GraphQL/gRPC/WS abuse | T1 | `s3x-auth-token-bypass` |
| 10 | [`s3x-http-desync-cache`](skills/s3x-http-desync-cache/SKILL.md) | Smuggling classes, cache poison/deception, pause-based desync | T1 | `s3x-covert-exfil` |
| 11 | [`s3x-auth-token-bypass`](skills/s3x-auth-token-bypass/SKILL.md) | JWT/OAuth/SAML/MFA/session breaks | T1 | `s3x-active-directory-assault` |
| 12 | [`s3x-phishing-initial-access`](skills/s3x-phishing-initial-access/SKILL.md) | Pretext, mail hygiene, AiTM, device-code, QR | T3 | `s3x-auth-token-bypass` |

## 4. Exploit development

| # | Skill | Purpose | Min tier | Hands off to |
|---|-------|---------|----------|--------------|
| 13 | [`s3x-exploit-development`](skills/s3x-exploit-development/SKILL.md) | Primitive selection, leaks, ROP/heap/FSOP, reliability | — | `s3x-payload-engineering` |
| 14 | [`s3x-payload-engineering`](skills/s3x-payload-engineering/SKILL.md) | Syscalls, unhooking, AMSI/ETW, spoofing, sleep crypto | — | `s3x-loader-shellcode-dev` |
| 15 | [`s3x-loader-shellcode-dev`](skills/s3x-loader-shellcode-dev/SKILL.md) | Reflective loaders, sRDI/Donut/BOF, signature reduction | — | `s3x-windows-stealth-tradecraft` |
| 16 | [`s3x-fuzzing-triage`](skills/s3x-fuzzing-triage/SKILL.md) | Harnesses, dedup, exploitability ranking | — | `s3x-exploit-development` |
| 17 | [`s3x-cve-to-poc`](skills/s3x-cve-to-poc/SKILL.md) | Patch diffing, reachability, hardened PoC, noise profile | T1 | `s3x-exploit-development` |

## 5. Active Directory & Windows

| # | Skill | Purpose | Min tier | Hands off to |
|---|-------|---------|----------|--------------|
| 18 | [`s3x-active-directory-assault`](skills/s3x-active-directory-assault/SKILL.md) | Low-volume enum → ACL/RBCD/coercion → DCSync | T1 | `s3x-adcs-pki-exploitation` |
| 19 | [`s3x-adcs-pki-exploitation`](skills/s3x-adcs-pki-exploitation/SKILL.md) | ESC1-15, relay enrollment, CA theft, forge, fix | T1 | `s3x-ad-persistence-tier0` |
| 20 | [`s3x-ad-persistence-tier0`](skills/s3x-ad-persistence-tier0/SKILL.md) | Tier-0 survival with cleanup and detection cost | T1 | `s3x-report-deliverable` |
| 21 | [`s3x-windows-stealth-tradecraft`](skills/s3x-windows-stealth-tradecraft/SKILL.md) | Telemetry map, hygiene, exclusions, timestomp, exit | T1 | `s3x-active-directory-assault` |
| 22 | [`s3x-living-off-the-land`](skills/s3x-living-off-the-land/SKILL.md) | LOLBAS/GTFOBins by job + the signature each leaves | T1 | `s3x-windows-stealth-tradecraft` |

## 6. Linux, network & cloud

| # | Skill | Purpose | Min tier | Hands off to |
|---|-------|---------|----------|--------------|
| 23 | [`s3x-linux-post-exploitation`](skills/s3x-linux-post-exploitation/SKILL.md) | Privesc classes, escapes, memfd, log hygiene | T1 | `s3x-network-pivot-tunnel` |
| 24 | [`s3x-network-service-exploitation`](skills/s3x-network-service-exploitation/SKILL.md) | Spray discipline, relay, RDP/WinRM/MSSQL/Redis/Docker | T1 | `s3x-active-directory-assault` |
| 25 | [`s3x-network-pivot-tunnel`](skills/s3x-network-pivot-tunnel/SKILL.md) | ligolo/chisel/DNS, LLMNR, IPv6, teardown | T1 | `s3x-active-directory-assault` |
| 26 | [`s3x-c2-infrastructure-opsec`](skills/s3x-c2-infrastructure-opsec/SKILL.md) | Redirectors, domain hygiene, JA4, beacon tuning | T1 | `s3x-covert-exfil` |
| 27 | [`s3x-covert-exfil`](skills/s3x-covert-exfil/SKILL.md) | Channel math, crypto envelope, stego, canaries | T1 | `s3x-report-deliverable` |
| 28 | [`s3x-cloud-attack-paths`](skills/s3x-cloud-attack-paths/SKILL.md) | IMDS, IAM chains, OIDC, container escape, audit cost | T1 | `s3x-linux-post-exploitation` |
| — | [`s3x-detection-evasion-validation`](skills/s3x-detection-evasion-validation/SKILL.md) | Capture rig, verdicts, coverage, purple loop | T1 | owning skill, report |

---

## Common chains

```
orchestrator → osint-attack-surface → stealth-recon → web-app-assault
             → injection-mastery → linux-post-exploitation → report

orchestrator → phishing-initial-access → auth-token-bypass → network-service-exploitation
             → active-directory-assault → adcs-pki-exploitation → ad-persistence-tier0 → report

orchestrator → stealth-recon → cve-to-poc → fuzzing-triage → exploit-development
             → payload-engineering → loader-shellcode-dev → c2-infrastructure-opsec → covert-exfil
```

Every chain passes through `detection-evasion-validation` before the report.

## Choosing a skill in one line

| You have… | Load |
|-----------|------|
| Nothing but a company name | `s3x-osint-attack-surface` |
| A live host and a tier | `s3x-stealth-recon` |
| A form field that errors | `s3x-injection-mastery` |
| A JS bundle with `innerHTML` | `s3x-client-side-exploitation` |
| A CDN in front of an origin | `s3x-http-desync-cache` |
| A valid domain credential | `s3x-active-directory-assault` |
| `SYSTEM` on a Windows box | `s3x-windows-stealth-tradecraft` |
| A crash and a core dump | `s3x-exploit-development` |
| An advisory and no PoC | `s3x-cve-to-poc` |
| A second NIC | `s3x-network-pivot-tunnel` |
| An IMDS answer | `s3x-cloud-attack-paths` |
| A DA hash and a deadline | `s3x-ad-persistence-tier0` |
| A technique that "works" | `s3x-detection-evasion-validation` |
