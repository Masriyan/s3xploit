<div align="center">

<img src="assets/banner.png" alt="S3xPloit — offensive security skill arsenal" width="100%"/>

<br/>

**29 brutal skills for pentest, exploit development, web, Active Directory, servers,<br/>network, cloud and evasion — built on one rule: _the target must not notice._**

<br/>

[![Skills](https://img.shields.io/badge/Skills-29-070b0a?style=for-the-badge&logo=gnubash&logoColor=d7ff3c)](SKILLS.md)
[![Domains](https://img.shields.io/badge/Domains-6-070b0a?style=for-the-badge&logo=target&logoColor=8affd1)](SKILLS.md)
[![OPSEC](https://img.shields.io/badge/OPSEC-Ghost%20Mode-070b0a?style=for-the-badge&logo=ghost&logoColor=d7ff3c)](OPSEC.md)
[![ATT%26CK](https://img.shields.io/badge/MITRE%20ATT%26CK-Mapped-070b0a?style=for-the-badge&logo=mitre&logoColor=39e6ff)](mappings/ATTACK_COVERAGE.md)
[![Stealth](https://img.shields.io/badge/Ghost%20Scorecard-Measured-070b0a?style=for-the-badge&logo=checkmarx&logoColor=8affd1)](skills/s3x-detection-evasion-validation/SKILL.md)

![Claude Code](https://img.shields.io/badge/Claude%20Code-supported-d97757?style=flat-square&logo=anthropic&logoColor=white)
![Codex](https://img.shields.io/badge/Codex%20CLI-supported-10a37f?style=flat-square&logo=openai&logoColor=white)
![OpenCode](https://img.shields.io/badge/OpenCode-supported-0f172a?style=flat-square)
![Gemini CLI](https://img.shields.io/badge/Gemini%20CLI-supported-4285f4?style=flat-square&logo=googlegemini&logoColor=white)
![Cursor](https://img.shields.io/badge/Cursor-supported-000000?style=flat-square)
![Windsurf](https://img.shields.io/badge/Windsurf-supported-0ea5e9?style=flat-square)
![Cline](https://img.shields.io/badge/Cline-supported-1f2937?style=flat-square)

![Version](https://img.shields.io/badge/version-1.0.0-d7ff3c?style=flat-square)
![License](https://img.shields.io/badge/license-MIT-22c55e?style=flat-square)
![Python](https://img.shields.io/badge/python-3.10%2B-3776ab?style=flat-square&logo=python&logoColor=white)
![Platform](https://img.shields.io/badge/platform-linux%20%7C%20macOS%20%7C%20windows%20%7C%20wsl-4b5563?style=flat-square)
![Format](https://img.shields.io/badge/format-SKILL.md%20%2B%20progressive%20disclosure-7c3aed?style=flat-square)
![PRs](https://img.shields.io/badge/PRs-welcome-d7ff3c?style=flat-square)
![Stars](https://img.shields.io/github/stars/masriyan/s3xploit?style=flat-square&color=d7ff3c)
![Forks](https://img.shields.io/github/forks/masriyan/s3xploit?style=flat-square&color=39e6ff)
![Last commit](https://img.shields.io/github/last-commit/masriyan/s3xploit?style=flat-square&color=8affd1)
![Repo size](https://img.shields.io/github/repo-size/masriyan/s3xploit?style=flat-square&color=6b7280)

</div>

---

> [!CAUTION]
> **This repo is loud at the edges and quiet in the middle.** Every skill assumes
> a real adversary watching real telemetry. It ships commands that will crash a
> service if you point them at production without reading the preconditions.

> [!IMPORTANT]
> **Authorized testing only.** Written authorization naming hosts, CIDRs, accounts
> and the time window is the first gate of every engagement here. See
> [`s3x-engagement-orchestrator`](skills/s3x-engagement-orchestrator/SKILL.md).

---

## 🧭 Table of contents

| | |
|---|---|
| [What this is](#-what-this-is) | [Why it exists](#-why-it-exists) |
| [The Ghost Doctrine](#-the-ghost-doctrine) | [Skill catalog](#-skill-catalog) |
| [How skills work](#-how-skills-work) | [Install](#-install) |
| [Usage](#-usage) | [Proving "undetectable"](#-proving-undetectable) |
| [Architecture](#-architecture) | [Quality gates](#-quality-gates) |
| [Mapping & coverage](mappings/ATTACK_COVERAGE.md) | [Contributing](#-contributing) |
| [License](#-license) | [Acknowledgements](#-acknowledgements) |

---

## 🎯 What this is

**S3xPloit is a skill arsenal for command-line coding agents.** Drop it in, and
Claude Code, Codex, OpenCode, Gemini CLI, Cursor, Windsurf or Cline stop giving
you generic `nmap -sV` advice and start operating like an operator who has done
this before:

- an engagement brain that gates scope, tier and abort conditions before a packet flies,
- recon that considers JA3/JA4 and p50 latency before considering a wordlist,
- exploit development down to safe-linking arithmetic, `movaps` alignment and FSOP,
- Active Directory from a low-priv foothold to `--just-dc-ntlm`, including ADCS,
- and a validation skill that turns "undetectable" into a table of measurements.

29 skills. Six domains. One doctrine.

## 🩸 Why it exists

Most "security skills" are a tour of tool flags. They break the moment the target
is patched, WAF'd, EDR'd, or simply not the network from the blog post.

This arsenal is written the other way around:

| Typical skill pack | S3xPloit |
|--------------------|----------|
| Lists tools | Lists **decisions**, and what each decision costs in telemetry |
| "Run `nmap -A`" | Rate maths, TCP option padding, `--max-rate` over `-T` |
| "Exploit the CVE" | Root cause → trigger constraint → primitive → reliability ≥95 % |
| "Undetectable!" | Verdict per telemetry source: `GHOST` / `QUIET` / `NOISY` / `BURNED` |
| Ends at the shell | Ends at the clean hands-off, with a cleanup appendix the client can execute |

## 👻 The Ghost Doctrine

Every skill is written to obey [`OPSEC.md`](OPSEC.md). The short version:

| Tier | Name | Signature | Use |
|------|------|-----------|-----|
| **T0** | Passive / cached | zero packets | blue team is watching |
| **T1** | Single-source soak | low, slow, jittered | standard black-box |
| **T2** | Distributed quiet | many sources, blended | WAF + UEBA targets |
| **T3** | Loud but fast | `-T4`, parallel | time-boxed drills |
| **T4** | Bind-on-noise | exploit + implant at once | DA is the objective |

Four laws: assume full telemetry · change one variable at a time · prefer the
boring path · clean as you go.

## 🗂️ Skill catalog

<details open>
<summary><b>All 29 skills — click a domain to fold</b></summary>

### 🎼 Command & control of the engagement
| Skill | Mission | Tiers |
|-------|---------|-------|
| [`s3x-engagement-orchestrator`](skills/s3x-engagement-orchestrator/SKILL.md) | Scope gates, objective, phase map, evidence chain, hand-off contract | T0-T4 |
| [`s3x-report-deliverable`](skills/s3x-report-deliverable/SKILL.md) | BLUF, findings with evidence, ghost scorecard, cleanup appendix | — |

### 🛰️ Reconnaissance & attack surface
| Skill | Mission | Tiers |
|-------|---------|-------|
| [`s3x-stealth-recon`](skills/s3x-stealth-recon/SKILL.md) | Discovery with TLS/stack fingerprint blending and rate budgets | T1-T2 |
| [`s3x-osint-attack-surface`](skills/s3x-osint-attack-surface/SKILL.md) | Entity graph, cloud exposure, secret sprawl, pretext intel | T0 |
| [`s3x-dns-infrastructure`](skills/s3x-dns-infrastructure/SKILL.md) | AXFR, subdomain takeover with 4-point proof, rebinding, ADIDNS | T0-T2 |

### 🌐 Web & API
| Skill | Mission | Tiers |
|-------|---------|-------|
| [`s3x-web-app-assault`](skills/s3x-web-app-assault/SKILL.md) | Access control, uploads, SSRF, traversal, business logic, races | T1-T2 |
| [`s3x-injection-mastery`](skills/s3x-injection-mastery/SKILL.md) | SQLi/NoSQL/SSTI/CMDi/XXE/deser with a 10-step WAF bypass ladder | T1-T2 |
| [`s3x-client-side-exploitation`](skills/s3x-client-side-exploitation/SKILL.md) | mXSS, DOM clobbering, CSP bypass, postMessage, SW takeover | T1 |
| [`s3x-api-graphql-abuse`](skills/s3x-api-graphql-abuse/SKILL.md) | BOLA/BFLA, mass assignment, GraphQL cost abuse, gRPC, WebSocket | T1-T2 |
| [`s3x-http-desync-cache`](skills/s3x-http-desync-cache/SKILL.md) | CL.TE/TE.CL/TE.TE/H2 desync, cache poison and deception, pause-based | T1 |
| [`s3x-auth-token-bypass`](skills/s3x-auth-token-bypass/SKILL.md) | JWT ladder, OAuth redirect games, SAML XSW, MFA skip, session flaws | T1 |
| [`s3x-phishing-initial-access`](skills/s3x-phishing-initial-access/SKILL.md) | Pretext, SPF/DKIM/DMARC, MotW strip, AiTM, device-code, QR | T3 |

### 💥 Exploit development
| Skill | Mission | Tiers |
|-------|---------|-------|
| [`s3x-exploit-development`](skills/s3x-exploit-development/SKILL.md) | Triage → primitive → leak → ROP/SROP/heap/FSOP, seccomp ORW, reliability | — |
| [`s3x-payload-engineering`](skills/s3x-payload-engineering/SKILL.md) | Indirect syscalls, unhooking, AMSI/ETW, PPID spoof, sleep crypto, callstack spoof | — |
| [`s3x-loader-shellcode-dev`](skills/s3x-loader-shellcode-dev/SKILL.md) | Reflective loading, sRDI/Donut/BOF, hashed imports, signature reduction | — |
| [`s3x-fuzzing-triage`](skills/s3x-fuzzing-triage/SKILL.md) | AFL++/libFuzzer harnesses, dedup, exploitability ranking | — |
| [`s3x-cve-to-poc`](skills/s3x-cve-to-poc/SKILL.md) | Patch diffing, reachability, primitive assessment, hardened PoC | T1 |

### 🏰 Active Directory & Windows
| Skill | Mission | Tiers |
|-------|---------|-------|
| [`s3x-active-directory-assault`](skills/s3x-active-directory-assault/SKILL.md) | ACL/RBCD/coercion/DCSync chain, targeted kerberoast, minimal volume | T1-T2 |
| [`s3x-adcs-pki-exploitation`](skills/s3x-adcs-pki-exploitation/SKILL.md) | ESC1-ESC15, ESC8 relay, CA key theft, forge, remediation | T1-T3 |
| [`s3x-ad-persistence-tier0`](skills/s3x-ad-persistence-tier0/SKILL.md) | Golden/SIDHistory/AdminSDHolder/DCShadow, with detection + cleanup cost | T1 |
| [`s3x-windows-stealth-tradecraft`](skills/s3x-windows-stealth-tradecraft/SKILL.md) | Telemetry map, exclusions, timestomp, ADS, LOLBAS, clean exit | T1-T2 |
| [`s3x-living-off-the-land`](skills/s3x-living-off-the-land/SKILL.md) | LOLBAS/GTFOBins by job, with the signature each one still leaves | T1 |

### 🐧 Linux & network
| Skill | Mission | Tiers |
|-------|---------|-------|
| [`s3x-linux-post-exploitation`](skills/s3x-linux-post-exploitation/SKILL.md) | sudo/caps/systemd/PAM paths, container escape, memfd, log hygiene | T1-T2 |
| [`s3x-network-service-exploitation`](skills/s3x-network-service-exploitation/SKILL.md) | Spray discipline, relay, WinRM/RDP/MSSQL/Redis/Docker, appliances | T1-T3 |
| [`s3x-network-pivot-tunnel`](skills/s3x-network-pivot-tunnel/SKILL.md) | ligolo/chisel/DNS tunnels, LLMNR, IPv6, VLAN, teardown | T1-T2 |
| [`s3x-c2-infrastructure-opsec`](skills/s3x-c2-infrastructure-opsec/SKILL.md) | Redirector tiers, domain hygiene, JA4 mimicry, beacon tuning, killswitch | T1 |
| [`s3x-covert-exfil`](skills/s3x-covert-exfil/SKILL.md) | Channel math, chunking, envelope crypto, stego, canary discipline | T1 |
| [`s3x-cloud-attack-paths`](skills/s3x-cloud-attack-paths/SKILL.md) | IMDS, IAM chains, OIDC trust, container escape, audit cost | T1-T2 |

### 🔬 Verification
| Skill | Mission | Tiers |
|-------|---------|-------|
| [`s3x-detection-evasion-validation`](skills/s3x-detection-evasion-validation/SKILL.md) | Capture rig, GHOST/QUIET/NOISY/BURNED verdicts, coverage, purple loop | T1 |

</details>

Machine-readable catalog: [`skills.json`](skills.json) · Human detail: [`SKILLS.md`](SKILLS.md) ·
ATT&CK coverage: [`mappings/ATTACK_COVERAGE.md`](mappings/ATTACK_COVERAGE.md)

## 🧩 How skills work

Every skill is a folder with a `SKILL.md`: YAML frontmatter (`name`,
`description`) plus a body that opens with **when to use** and closes with
**failure modes**, a **checklist** and a **handoff** to the next skill. The
description is the trigger — it says when to load the skill *and* when to skip it.

Progressive disclosure: the frontmatter stays in context, the body loads on
demand, and heavier material lives in `scripts/` or `references/` and is read only
when reached.

```
skills/s3x-exploit-development/
├── SKILL.md                     # decisions, ladder, telemetry, checklists
└── scripts/
    ├── exploit_skeleton.py      # leak → calc → stage → retry harness
    ├── triage.sh                # one-pass mitigation/import triage
    └── gdb_hooks.py             # tcache/bin dumper for pwndbg
```

Claude Code, Codex and Gemini read `SKILL.md` directly. Nothing in a skill
requires a plugin runtime — the format is the one the ecosystem converged on, so
every agent reads the same files.

## 📥 Install

```bash
git clone https://github.com/masriyan/s3xploit.git
cd s3xploit

./scripts/install.sh --target claude      # one agent
./scripts/install.sh --target all         # every supported agent
./scripts/install.sh --target codex --project /path/to/repo   # repo-scoped
./scripts/install.sh --list               # what and where
```

| Agent | User scope | Project scope |
|-------|------------|---------------|
| Claude Code | `~/.claude/skills/` | `.claude/skills/` |
| Codex CLI | `~/.agents/skills/` (legacy `~/.codex/skills/`) | `.agents/skills/` |
| OpenCode | `~/.config/opencode/skill/` | `.opencode/skill/` |
| Gemini CLI | `~/.gemini/extensions/s3xploit/skills/` | — |
| Cursor / Windsurf / Cline | rules import | `.cursor/rules`, `.windsurf/rules`, `.clinerules` |

Full matrix, manual steps and the Gemini extension manifest: [`INSTALL.md`](INSTALL.md).
Remove everything with `./scripts/uninstall.sh`.

## 🚀 Usage

Skills trigger on their description; you can also name them explicitly.

```
> engage: acme external, roe says no alerts, 5 days, prove finance access
→ orchestrator gates scope/tier, then stealth-recon, then web-app-assault …
```

```
> $s3x-exploit-development — 64-bit ELF, full RELRO, no leak primitive, glibc 2.35
> load s3x-http-desync-cache and prove CL.TE against the staging CDN
> verdict the kerberoast run: was 4769 etype 0x17 visible in Sysmon or only Security?
```

Chains are explicit. Each skill ends by naming where to go next, and every one
accepts a tier from the scope file. See [`USAGE.md`](USAGE.md) for chained
examples and [`docs/WORKFLOW.md`](docs/WORKFLOW.md) for the full kill-chain map.

## 📏 Proving "undetectable"

A skill may only be called stealthy after `s3x-detection-evasion-validation` says so:

| Verdict | Meaning |
|---------|---------|
| `GHOST` | no telemetry produced |
| `QUIET` | telemetry exists, no rule or baseline fires |
| `NOISY` | telemetry exists, a generic rule could fire |
| `BURNED` | alert confirmed in this environment |

The scorecard lands in the report as an appendix, per technique, with the residual
cost. "Impossible to detect" becomes a claim with a page number.

## 🏗️ Architecture

```
s3xploit/
├── skills/              29 skills — SKILL.md + optional scripts/references
├── adapters/            per-agent manifests (Gemini extension, Codex, OpenCode)
├── docs/                workflow, methodology, threat model, evidence
├── mappings/            ATT&CK coverage + Navigator layer
├── scripts/             install, uninstall, validate, bootstrap
├── .claude/skills       → symlinks into skills/ (project scope)
├── .agents/skills       → symlinks into skills/ (Codex/SDK)
├── .opencode/skill      → symlinks into skills/ (OpenCode)
├── OPSEC.md             the doctrine every skill obeys
└── SKILLS.md            full catalog with tiers and hand-offs
```

Details: [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

## ✅ Quality gates

`python3 scripts/validate.py` must pass before a PR is merged. It enforces:

- frontmatter present, `name` == directory, kebab-case, `description` ≤ 1024 chars,
- description states *when to use* and *when to skip*,
- required sections: when-to-use, methodology, telemetry, failure modes, checklist, handoff,
- no dead wikilinks, no duplicate names, no secrets in the tree,
- every skill listed in `skills.json` and in the ATT&CK map.

CI runs it on PRs (`.github/workflows/validate.yml`) plus markdownlint, link
check, secret scan and a shellcheck pass on `scripts/`.

## 🤝 Contributing

Read [`CONTRIBUTING.md`](CONTRIBUTING.md). A skill is accepted when it beats the
existing one on *decisions and telemetry*, not on word count. Bug reports and
new-domain proposals use the issue templates.

## 🖼️ Assets

Recurring visual set, all vector-first so it stays sharp anywhere:

| File | Use |
|------|-----|
| `assets/banner.png` | README hero |
| `assets/logo.png` | Badge, avatar, social preview |

## 📄 License

MIT — see [`LICENSE`](LICENSE). Bundled third-party tools keep their own licenses.

## 🙏 Acknowledgements

Methodology shaped by ATT&CK, the offensive tooling ecosystem (Impacket, Certipy,
Sliver, ligolo-ng, chisel, AFL++, pwntools, BloodHound) and by the blue-team work
that keeps making it harder — Sysmon configs, Zeek JA4, Sigma. Special thanks to
every detection engineer whose rule forced a rewrite.

## ⚖️ Disclaimer

Techniques are documented for authorized testing. Every skill states its
preconditions; nothing here replaces a signed scope. Some steps (password resets,
template edits, kernel exploits) are destructive if run blind.

<div align="center">
<br/>
<img src="assets/logo.png" width="128" alt="S3xPloit"/>
<br/>
<sub><b>Stealth is a budget. Spend it where the objective is.</b></sub>
<br/>
<sub>© 2026 Masriyan (sudo3rs) · MIT</sub>
</div>
