# Changelog

All notable changes. Format follows Keep a Changelog; versions follow SemVer.

## [1.0.0] — 2026-12-26

Initial public release: 29 skills across six domains.

### Added — engagement spine
- `s3x-engagement-orchestrator` — scope/tier/abort gates, phase map, evidence chain, hand-off contract.
- `s3x-report-deliverable` — BLUF, finding template, ghost scorecard, cleanup appendix, read-out.

### Added — reconnaissance
- `s3x-stealth-recon` — passive soak, `--max-rate` over `-T`, TLS/JA4 and TCP-option blending, WAF threshold measurement.
- `s3x-osint-attack-surface` — entity graph, bucket probing, secret sprawl, pretext intel.
- `s3x-dns-infrastructure` — AXFR, 4-point takeover proof, rebinding, ADIDNS, resolver discipline.

### Added — web & API
- `s3x-web-app-assault`, `s3x-injection-mastery`, `s3x-client-side-exploitation`,
  `s3x-api-graphql-abuse`, `s3x-http-desync-cache`, `s3x-auth-token-bypass`,
  `s3x-phishing-initial-access`.

### Added — exploit development
- `s3x-exploit-development` (+ skeleton harness, triage script, GDB tcache hooks),
  `s3x-payload-engineering`, `s3x-loader-shellcode-dev`, `s3x-fuzzing-triage`,
  `s3x-cve-to-poc`.

### Added — AD & Windows
- `s3x-active-directory-assault`, `s3x-adcs-pki-exploitation` (ESC1-ESC15),
  `s3x-ad-persistence-tier0`, `s3x-windows-stealth-tradecraft`, `s3x-living-off-the-land`.

### Added — Linux, network, cloud
- `s3x-linux-post-exploitation`, `s3x-network-service-exploitation`,
  `s3x-network-pivot-tunnel`, `s3x-c2-infrastructure-opsec`, `s3x-covert-exfil`,
  `s3x-cloud-attack-paths`.

### Added — verification
- `s3x-detection-evasion-validation` — capture rig, GHOST/QUIET/NOISY/BURNED verdicts, coverage, purple loop.

### Added — tooling and docs
- `scripts/install.sh` (symlink/copy, 8 agents, ledger, `--dry-run`), `scripts/uninstall.sh`.
- `scripts/validate.py` — frontmatter, section, link, secret and index checks.
- `OPSEC.md` doctrine, `docs/` workflow and methodology, `mappings/` ATT&CK coverage and Navigator layer.
- CI: validator, markdownlint, link check, secret scan, shellcheck.

### Known limits
- Tier and stealth claims are environment-dependent; each skill documents the
  residual cost instead of promising silence.
- Windows skills assume PowerShell 5.1+ unless stated.
