---
name: s3x-c2-infrastructure-opsec
description: Design and run C2 that blends in — redirector tiers, domain and certificate hygiene, CDN fronting, JA3/JA4 and TLS profile mimicry, malleable HTTP profiles, DNS/DoH and WebSocket fallbacks, sleep and jitter tuning, killswitch, operator deconfliction. Use when an implant must survive scrutiny for more than a day. Skip one-shot command execution.
version: 1.0.0
author: Masriyan (sudo3rs)
license: MIT
tags: [c2, opsec, redirector, ja3, malleable-profile, dns, beacon, infrastructure]
---

# 🛰️ C2 Infrastructure & OPSEC

> The implant is the part the EDR sees. The channel is the part the network team
> sees. Both must look like something the business already has.

## When to use

- Any engagement longer than a day, or any implant that must survive scrutiny.
- Before the first beacon, not after the first alert.

## Preconditions

- An operation with an implant that will live longer than a day.
- A domain you control, already aged and categorised.
- Cloud or VPS capacity with a provider whose ASN the client's egress allows.
- Access to the client's TLS/network baseline to clone (JA4, header shape).

## Tier model (build top-down, never flat)

```
[implant] -> [CDN/categorised domain] -> [redirector #n] -> [team server]
```

| Tier | Job | Rules |
|------|-----|-------|
| Front | TLS termination, cover domain | aged domain, valid cert, fits the client's industry |
| Redirector | filters, hides the team server IP | one per operation, disposable, `nft`/`iptables` allowlist |
| Team server | beacon handling | no direct exposure, no default port, rotated per op |

Never let the implant talk to the team server directly. Never reuse an operation's
domain on the next engagement.

## Domain and certificate hygiene

- Age the domain ≥ 2-4 weeks, classify it (Bluecoat/Sophos/Fortiguard) into a
  plausible category, add `A`, `MX`, `SPF`, `DMARC`, and a real-looking site.
- Certificates: short-lived, real ACME, matching the domain and a plausible
  `subjectAltName` set. Self-signed `CN=localhost` is a detection.
- Avoid keywords in the name (`c2`, `payload`, `beacon`). Prefer the client's
  sector vocabulary.
- Keep DNS at a distinct provider, private WHOIS, and note the registrar in the report.

## TLS profile mimicry

JA3/JA4 hashing catches tool defaults. Fix in this order:

1. Use a profile that **clones a real browser** (Chrome build-specific), including
   h2 settings (`SETTINGS_MAX_CONCURRENT_STREAMS`, window sizes, header order,
   pseudo-header order).
2. Enable GREASE, HTTP/2 push-order, and realistic ALPN (`h2,http/1.1`).
3. Terminate TLS at the redirector with a real Chrome-serving nginx config, not the
   framework default.
4. Verify your own handshake against a baseline capture:

```bash
# capture both and compare JA4 (suricata/zeek produce ja4 by default in 7.x+)
tcpdump -i eth0 -w mine.pcap 'tcp port 443' &
curl -s https://<your-domain>/ >/dev/null
curl -s https://www.google.com/ >/dev/null
zeek -r mine.pcap ja4   # compare ja4 fingerprints pairwise
```

Mismatch of *claimed* UA vs actual JA4 is exactly what modern detection uses.

## HTTP profile design

- URLs shaped like the cover app: `/api/v2/sync`, `/cdn/assets/<hex>.js`, `/updates/check`.
- Response to a wrong path: a real 404 from nginx, **not** a framework error page.
- Metadata in `Cookie` or a `POST` body of `application/x-www-form-urlencoded` when
  the cover app is form-based; JSON only if the cover returns JSON.
- Full browser header set on the beacon, in browser order, with `Referer` and
  `Origin` set to the cover domain.
- `Accept-Encoding: gzip, deflate, br` and actually compress.

## Fallbacks (never one channel)

| Primary | Fallback |
|---------|----------|
| HTTPS | WS over the same redirector |
| HTTPS | DoH to a large resolver (blends into browser traffic) |
| All HTTP | DNS TXT/A over the client's own resolvers |

DNS fallback costs volume — 1 query per poll. Use A/TXT with short labels and
keep the polling rate below the resolver's cache TTL so you do not multiply lookups.

## Beacon tuning

| Phase | Sleep | Jitter | Why |
|-------|-------|--------|-----|
| Initial check-in | 10-30 s | 40% | confirm before the window closes |
| Established, passive | 300-900 s | 30-50% | operator work happens through the session |
| Dormant | 1800-3600 s | 50% | overnight |
| On alarm | 60 s | 20% | short window |

Uniform intervals are the single easiest detection. Also randomise the *size* of
the check-in by padding a request body, and never beacon at an exact minute.

## Operator discipline

- One operator, one session log, UTC timestamps.
- Deconfliction token in the `Host`/path where possible.
- Never run two simultaneous taskings on one beacon (interleaved output = lost evidence).
- Record every command in the runbook as it happens, not after.
- Separate infrastructure per engagement; never one team server for two clients.

## Killswitch and teardown

```bash
# redirector: drop everything except the team server, then stop the listener
sudo nft flush ruleset
# revoke/expire instead of only stopping: a stopped beacon still retries
# implant side: schedule exit-at date, or a one-shot task that unregisters
```

Order: check-in stop → persistence removal (`s3x-ad-persistence-tier0` cleanup) →
listener stop → DNS to parked → cert revoke → domain to parked. Log the sequence.

## Telemetry map

| Element | What a defender sees | Mitigation |
|---------|----------------------|------------|
| Check-in cadence | beacon analysis (RITA, Zeek) | jitter 30%+, size padding |
| JA4 | Zeek/Suricata `ja4`, EDR TLS telemetry | browser profile clone |
| Domain age | category/reputation feeds | age 2-4 weeks, categorise |
| Cert issuer/CN | CT logs, cert telemetry | real ACME, plausible CN |
| URI shape | proxy logs (`/api/...`) | mirror the cover app |
| Long connections | flow duration | `Connection: close` where the cover app does |
| DNS polling | resolver logs | DoH, low rate, cached TTL |

## Failure modes

| Symptom | Cause | Fix |
|---------|-------|-----|
| Beacon never checks in | firewall drops hosting ASN | front with CDN, change ASN |
| Checks in, then dies | proxy needs auth/inspection | mimic a permitted app, use the corporate proxy explicitly |
| Detected after days | JA4 mismatch or fixed cadence | rebuild profile, re-jitter, new redirector |
| Domain blocked on day 1 | aged < 24 h or bad category | park it, age it, recategorise, then use |
| Certificate errors | ACME challenge blocked by the redirector allowlist | issue on the team server before filtering |

## Checklist

- [ ] Three-tier topology, no direct implant→team server
- [ ] Domain aged, categorised, with full DNS hygiene
- [ ] Certificate real, short-lived, sensible CN/SAN
- [ ] JA4 verified against Chrome, profile cloned
- [ ] URI/header/body shapes mirror the cover app
- [ ] Fallback channel configured and tested
- [ ] Sleep/jitter table agreed, padding in place
- [ ] Killswitch written and rehearsed
- [ ] Infra registered in the deconfliction sheet

## Handoff

→ `s3x-payload-engineering` (implant matching the profile), `s3x-covert-exfil`
(data channel), `s3x-detection-evasion-validation`, `s3x-report-deliverable`
(infra appendix).
