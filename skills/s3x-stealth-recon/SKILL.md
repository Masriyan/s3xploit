---
name: s3x-stealth-recon
description: Reconnaissance without being noticed — passive-first sourcing, TLS/JA3-JA4 and TCP-option blending, rate maths over -T, distributed careful enumeration, scanner-signature removal. Use to map hosts, ports, services and tech while staying out of the alert queue. Skip T3 drills where detection is irrelevant.
version: 1.0.0
author: Masriyan (sudo3rs)
license: MIT
tags: [recon, enumeration, opsec, nmap, httpx, fingerprint, stealth]
---

# 👻 Stealth Reconnaissance

> Find everything. Leave the NetFlow looking like a tourist.

## When to use

- External or internal discovery where the tier is T1/T2 (see [OPSEC.md](../../OPSEC.md)).
- You already have scope and an objective from `s3x-engagement-orchestrator`.

When detection does not matter (T3 drill), use vanilla `nmap -T4` and move on.

## Preconditions

Sourced egress (VPS or cloud, never home), a rate budget in the scope file, and
a scraper cache from a passive pass. If you do not have the passive pass, do it
first — 60–80% of a black-box external surface is derivable with zero packets.

## Phase 0 — Passive soak (T0)

```bash
# certificate transparency + passive DNS, no target packets
curl -s "https://crt.sh/?q=%25.$T&output=json" | jq -r '.[].name_value' | sort -u
subfinder -d $T -all -silent -recursive | tee subs_passive.txt
# historical URLs and JS
gau --subs $T | cut -d'?' -f1 | sort -u > hist_paths.txt
waybackurls $T | anew hist_paths.txt
# infra neighbours from an IP, not from the domain
amass intel -asn $(whois -h whois.cymru.com " -v $(dig +short $T | head -1)" | awk '{print $3}')
```

Then dedupe, resolve, and only *then* consider a packet:

```bash
dnsx -l subs_passive.txt -a -resp -silent | tee resolved.txt
```

## Phase 1 — Discovery with a human shape

### Choice of technique

| Situation | Technique | Why |
|-----------|-----------|-----|
| Cloud/CDN fronted | `httpx` on passive list only | Full sweep drowns in CDN noise |
| Flat hosting /24 | `nmap -sn` ARP-free ICMP+TCP ping, `--randomize-hosts` | Fewer per-host packets |
| Known services | Banner grab on the 5 probable ports | Minimal footprint |
| Need sub-second wide sweep | `masscan --rate 50` then `nmap -sV` on hits | Two-phase keeps 1 pps/host |

```bash
# host discovery that does not look like -sn defaults
nmap -sn -PE -PS21,22,80,443,3389,8080 --randomize-hosts --max-retries 1 \
     --host-timeout 30s -oA disc_$T 203.0.113.0/24

# targeted service scan, one port at a time, T2, with decoys off
nmap -sS -p 80,443,8080,8443,22,3389 --version-light --max-rate 120 \
     -T2 --max-retries 2 --data-length 24 -oA svc_$T -iL live.txt
```

Notes that matter:
- `--max-rate` beats `-T` for stealth: it bounds packets regardless of RTT.
- `--data-length` changes TCP option padding; default Nmap window/option
  layout is a p0f-detectable signature.
- `-sS` from a privileged socket, never `-sT` into a proxy chain.
- No `-D` decoys on cloud egress — they mostly add SYNs, and cloud egress IPs
  already look friendly.
- `--reason` output feeds the report's evidence column.

### TLS that matches the population

```bash
# curl looks like curl; use a browser-shaped profile for fronted hosts
curl -s --tlsv1.3 --ciphers 'TLS_AES_128_GCM_SHA256:TLS_AES_256_GCM_SHA384:TLS_CHACHA20_POLY1305_SHA256' \
     -H 'User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0 Safari/537.36' \
     -H 'sec-ch-ua: "Chromium";v="131", "Not_A Brand";v="24"' \
     -H 'sec-ch-ua-mobile: ?0' -H 'sec-ch-ua-platform: "Windows"' \
     -H 'Accept: text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,*/*;q=0.8' \
     -H 'Accept-Language: en-US,en;q=0.9' --compressed -D headers.txt https://$T/
```

For anything behind Akamai/Cloudflare bot management, drive Playwright with a
persistent context instead of hand-rolled requests; JA4 + h2 settings will match
because they *are* a browser.

Useful fingerprint sources after headers arrive:

```bash
whatweb -a 3 --no-errors https://$T/            # tech + versions
cat headers.txt | grep -Ei 'server|x-powered-by|via|x-aspnet|x-generator'
curl -s https://$T/favicon.ico -o f.ico && python3 -c "
import mmh3,codecs,requests
b=codecs.encode(open('f.ico','rb').read(),'base64')
print(mmh3.hash(b))"   # -> shodan http.favicon.hash:<n>
```

## Phase 2 — Human-scale content work

Crawl slowly, in browser order, respecting `robots.txt` unless authorized
otherwise:

```bash
katana -u https://$T -jc -kf all -d 3 -c 5 -p 1 -rl 20 -o crawl.txt
cat crawl.txt | grep -E '\.(js|json|map)$' | httpx -silent -mc 200 -o js.txt
# extract endpoints + secrets from bundles offline
while read -r u; do curl -s "$u" | linkfinder -i /dev/stdin -o cli; done < js.txt | anew endpoints.txt
```

## Phase 3 — WAF/ratelimit discovery (deliberately cheap)

```bash
# 20 requests, +30% over baseline, watch for 429/403 shapes and challenge pages
seq 1 20 | xargs -P4 -I{} curl -so /dev/null -w "%{http_code} %{time_total}\n" \
  "https://$T/?s3x={}" | sort | uniq -c
```

Record: threshold, window length, response shape (403 vs 429 vs JS challenge),
and whether the counter is per-IP or per-session. That record is the throttle
budget for every later phase.

## Telemetry map — what your activity looks like

| Source | Your artifact | Blending measure |
|--------|---------------|------------------|
| Firewall/NetFlow | SYN bursts, port order | `--max-rate`, `--randomize-hosts` |
| IDS (Suricata) | signatures `ET SCAN *` | low rate, real UA, no default wordlist order |
| Zeek `conn`/`ssl` | JA3/JA4 divergence | browser stack or Playwright |
| WAF | UA rules, path enumeration | real browser headers, `robots.txt` paths |
| Web access log | `/.git/`, `/.env`, `/admin` probing | tier-one wordlist only |
| p0f/passive OS | TCP option layout | `--data-length`, avoid `-O` |
| DNS | resolution bursts for `*.domain` | resolver-side caching, `--wildcard` pre-check |

## Failure modes

| Symptom | Cause | Fix |
|---------|-------|-----|
| All hosts return 403 + JS | Bot management | Playwright, cookie jar, `--headless=new` |
| Nmap 40% loss | Cloud provider rate shaping | drop to `--max-rate 40`, `-T2`, add RTT margin |
| Wildcard DNS | `*.target` answers everything | `dnsx -wd`, filter by unique IP + body hash |
| Every port "open" | Intercepting proxy (Zscaler) | compare with `curl -v` timing, trust app layer only |
| Subdomain list explodes 10x | Recursive wildcard | cap depth, validate with body hash dedupe |

## Checklist

- [ ] Passive sources exhausted before first packet
- [ ] Egress source differs from exploit source
- [ ] Rate budget derived from measured threshold
- [ ] TLS/UA language matches the target's user population
- [ ] Wildcards and honeypots identified (see `s3x-detection-evasion-validation`)
- [ ] Hosts bucketed: auth / API / upload / admin / staging / static
- [ ] Evidence: `-oA` outputs + header captures + timestamps

## Handoff

→ `s3x-web-app-assault`, `s3x-dns-infrastructure`, or `s3x-network-pivot-tunnel`.
Pass buckets, WAF notes, rate budget, and any honeypot guesses. Never re-scan
what this phase already proved.
