---
name: s3x-phishing-initial-access
description: Land the first credential by mail — pretext design, aged lookalike infrastructure with SPF/DKIM/DMARC, safe attachment and link forms, MotW removal, reverse-proxy AiTM for MFA, device-code phishing, QR codes, campaign metrics. Use when the RoE allows mail and the external surface is thin. Skip cohorts under five people.
version: 1.0.0
author: Masriyan (sudo3rs)
license: MIT
tags: [phishing, initial-access, pretext, aitm, evilginx, device-code, gophish, dmark]
---

# 🎣 Phishing & Initial Access

> The click is not the objective. The session token is.

## When to use

- External engagement with phish allowed in the RoE (check `phish: true`).
- Credential paths are exhausted and a human is the shortest hop to the objective.

## Preconditions

- `phish: true` in the RoE and named cohorts (not "all staff").
- An aged, categorised sending domain with SPF/DKIM/DMARC aligned and PTR set.
- Mail-tester score ≥ 9/10 on a seed list.
- Cookie-replay tooling tested before the first send.

## Phase 0 — Pretext selection

Choose from evidence in `s3x-osint-attack-surface`: the helpdesk process, the
HR/benefits vendor, a real signature block, an internal naming convention, a
current event (payroll cycle, audit season, ISO recert).

Rules that decide success:
- One action only (click **or** open), never both.
- Sender domain must match the pretext's plausibility.
- The landing page must look like the *exact* system named in the body.
- Send from a weekday, in the target's timezone, 09:30-11:00 local.

## Phase 1 — Infrastructure

```bash
# lookalike domain checks: homoglyph, hyphen, TLD swap, missing letter
dnstwist --registered --tld com,net,co,id "$ORG" | grep -v '^\s*$'
# SPF/DKIM/DMARC for the sending domain, before sending anything
dig +short TXT "selector1._domainkey.$D"; dig +short TXT "_dmarc.$D"
```

- Aged domain (≥ 2 weeks), category set, landing page live, `MX` with a real
  provider (or SMTP relay with aligned SPF).
- DKIM key 2048-bit, aligned `d=` with the From domain, DMARC `p=none` while
  testing, then `quarantine`.
- Reverse DNS (PTR) matching the HELO name, otherwise Gmail scores you down.
- Test with `mail-tester.com` and a seed list of Gmail/Outlook/Exchange Online
  before the campaign — score ≥ 9/10 or do not send.

## Phase 2 — Payload forms

| Form | Strength | Weakness |
|------|----------|----------|
| Link to a fake login | fast, no attachment scanning | requires a click through |
| Reverse proxy (AiTM) | steals session cookie + MFA | needs a domain + TLS |
| HTML smuggled attachment (`.html`) | no macros, opens locally | Mimecast/Proofpoint rewrite it |
| `.lnk` inside a ZIP | 1 click, runs `cmd` | SmartScreen on some builds |
| `.iso`/`.img` | no MotW on Win10 (pre-22H2), no SmartScreen | size, blocked by some gateways |
| `.one` (OneNote) | no MotW prompt on old builds | patched in newer builds |
| `.library-ms` / `.url` | WebDAV pull, tiny | needs WebDAV egress |
| Password-protected ZIP | container bypass | user friction |

Mark-of-the-Web removal for archives:

```powershell
# inside an ISO/IMG or after extracting, strip the zone identifier
Get-ChildItem -Recurse | Unblock-File
# or in the payload itself: remove :Zone.Identifier
```

## Phase 3 — AiTM (MFA does not save them)

A reverse proxy in front of the real IdP passes the credentials through and
captures the session cookie — the MFA prompt is answered by the real user on the
real service.

```bash
# evilginx-style: phishlet for the tenant, then the lure domain
./evilginx -p ./phishlets
# -> session cookie captured; import into the browser or replay it
```
Replay is time-critical (minutes). Have the cookie importer ready *before* the
campaign starts, and the target app open in a clean profile.

Cookie replay works because the service validates the cookie, not the device —
this defeats "MFA enforced" claims and belongs in the report as such.

## Phase 4 — Device-code phishing

Abuse the OAuth device flow: send a code, the user enters it on the *real*
Microsoft/Google page, and you poll for the token.

```bash
# request a device code and a verification URL for the victim
# then poll while they approve
```
Advantages: no domain, no landing page, the URL is genuinely the vendor's.
Works on users trained to "check the domain".

## Phase 5 — QR codes

QR moves the click to a personal phone (no proxy, no EDR, often no MDM):
`qrencode -o qr.png "https://$D/lure?id=$TOKEN"` embedded in the PDF/HTML. Track
by per-recipient `id`.

## Phase 6 — Campaign operator discipline

- Per-recipient unique link → who clicked, who submitted, which token.
- **Throttle**: 20-40 mails per minute max; Exchange Online throttles hard.
- One retry wave only (24-48 h later); a third wave is diminishing returns.
- Stop the campaign the moment the objective (a working session) is achieved —
  every extra mail is a new alert.
- Have a kill switch: pull the DNS/landing page, sessions already captured stay valid.

## Phase 7 — Metrics for the report

Delivered, opened, clicked, submitted, MFA-passed, session valid. Report *cohort*
size and the time-to-first-submit. Note which control failed: gateway, SPF/DKIM,
user training, MFA (if AiTM), conditional access.

## Telemetry map

| Element | Defender visibility | Mitigation |
|---------|---------------------|------------|
| New domain | gateway reputation, category feeds | age it, categorise |
| SPF/DKIM alignment | gateway headers | full alignment, real PTR |
| Bulk send rate | Exchange Online throttling | 20-40/min |
| AiTM proxy | JA4/TLS, cookie mismatch, `login.<something>` | clone the IdP's stack |
| Device code | AAD sign-in log, `Authentication Broker` | blend with normal app IDs |
| Attachment | attachment sandbox detonation | MotW stripped, non-executable form |

## Failure modes

| Symptom | Cause | Fix |
|---------|-------|-----|
| Lands in spam | SPF/DKIM misaligned, new domain | fix alignment, age domain, warm it |
| All links rewritten and dead | gateway rewriting | use the rewrapped URL, or a `.html` attachment |
| AiTM cookie invalid on replay | IP/UA binding | replay from an IP in the target's region, same UA |
| No submits on a good pretext | wrong time, wrong cohort | re-check the cohort, resend to 20 % only |
| SmartScreen blocks the LNK | unsigned, MotW present | ISO form, or sign the binary |

## Checklist

- [ ] RoE confirms phishing and named cohorts
- [ ] Pretext grounded in collected OSINT
- [ ] Domain aged, categorised, SPF/DKIM/DMARC aligned, PTR set
- [ ] Mail-tester ≥ 9/10 on a seed list
- [ ] Landing page mirrors the real system pixel-for-pixel
- [ ] Cookie replay tooling tested before the first send
- [ ] Per-recipient tracking IDs, throttled send
- [ ] Kill switch and cleanup (DNS, page, forwarded mail note) ready
- [ ] Metrics captured with cohort size and timestamps

## Handoff

→ `s3x-auth-token-bypass` (session/token weaknesses), `s3x-cloud-attack-paths`
(captured cloud identity), `s3x-active-directory-assault` (with the landed creds),
`s3x-report-deliverable`.
