# 🎯 ATT&CK Coverage

Technique IDs each skill operates, with the skill that owns the *execution* and the
one that owns the *verdict*. Coverage is intentionally offensive-side: this map
answers "which techniques can this arsenal run", not "which rules exist".

`V` = the validation skill measures the verdict for this technique.

## Reconnaissance (TA0043)

| ID | Technique | Skill |
|----|-----------|-------|
| T1595.001 | Active Scanning: IP Blocks | `s3x-stealth-recon` |
| T1595.002 | Active Scanning: Vulnerability Scanning | `s3x-stealth-recon`, `s3x-network-service-exploitation` |
| T1594 | Search Victim-Owned Websites | `s3x-osint-attack-surface` |
| T1592.001/.002 | Hardware / Software info | `s3x-stealth-recon` |
| T1590.001/.002/.005 | DNS / Domains / IP addresses | `s3x-dns-infrastructure` |
| T1589.001/.002 | Credentials / Email addresses | `s3x-osint-attack-surface` |
| T1593.001/.002/.003 | Social media, code repos, business relations | `s3x-osint-attack-surface` |
| T1596.001/.002/.005 | DNS records, WHOIS, scan databases | `s3x-osint-attack-surface` |
| T1598.003 | Phishing: Spearphishing Link | `s3x-phishing-initial-access` |

## Initial Access (TA0001)

| ID | Technique | Skill |
|----|-----------|-------|
| T1190 | Exploit Public-Facing Application | `s3x-web-app-assault`, `s3x-injection-mastery`, `s3x-cve-to-poc` |
| T1133 | External Remote Services | `s3x-network-service-exploitation` |
| T1078 | Valid Accounts | `s3x-auth-token-bypass`, `s3x-cloud-attack-paths` |
| T1566.001/.002 | Phishing attachment / link | `s3x-phishing-initial-access` |
| T1195.002 | Compromised software supply chain | `s3x-cloud-attack-paths` (CI/CD) |

## Execution (TA0002)

| ID | Technique | Skill |
|----|-----------|-------|
| T1059.001/.003/.004/.007 | PowerShell / Unix shell / bash / JS | `s3x-windows-stealth-tradecraft`, `s3x-linux-post-exploitation` |
| T1203 | Exploitation for Client Execution | `s3x-exploit-development` |
| T1204.002 | User Execution: Malicious File | `s3x-phishing-initial-access` |
| T1047 | WMI | `s3x-living-off-the-land` |
| T1053.005 | Scheduled Task | `s3x-ad-persistence-tier0`, `s3x-living-off-the-land` |

## Persistence (TA0003)

| ID | Technique | Skill |
|----|-----------|-------|
| T1098.001/.002/.005 | Account manipulation, extra cloud creds, device registration | `s3x-ad-persistence-tier0`, `s3x-cloud-attack-paths` |
| T1136.002 | Create domain account | `s3x-active-directory-assault` |
| T1505.003 | Web shell | `s3x-injection-mastery` |
| T1543.002 | Systemd service | `s3x-linux-post-exploitation` |
| T1546.003/.004 | WMI subscription / event trigger | `s3x-ad-persistence-tier0` |
| T1547.014 | Active Setup | `s3x-windows-stealth-tradecraft` |
| T1556.001/.002/.003 | PAM / password filter / modify auth process | `s3x-linux-post-exploitation`, `s3x-ad-persistence-tier0` |

## Privilege Escalation (TA0004)

| ID | Technique | Skill |
|----|-----------|-------|
| T1548.001/.002/.003 | SUID/SGID, bypass UAC, sudo | `s3x-linux-post-exploitation` |
| T1068 | Exploitation for privilege escalation | `s3x-exploit-development`, `s3x-cve-to-poc` |
| T1134.005 | SID-History Injection | `s3x-ad-persistence-tier0` |
| T1484.001/.002 | GPO modification, domain trust modification | `s3x-active-directory-assault` |
| T1649 | Steal or forge authentication certificates | `s3x-adcs-pki-exploitation` |
| T1611 | Escape to host | `s3x-cloud-attack-paths` |
| T1574.006 | Dynamic linker hijacking | `s3x-linux-post-exploitation` |

## Credential Access (TA0006)

| ID | Technique | Skill |
|----|-----------|-------|
| T1110.003 | Password spraying | `s3x-network-service-exploitation` |
| T1003.001/.002/.003/.004/.006 | LSASS, SAM, LSA secrets, NTDS, DCSync | `s3x-active-directory-assault` |
| T1558.001/.003/.004 | Golden, Kerberoast, AS-REP | `s3x-ad-persistence-tier0`, `s3x-active-directory-assault` |
| T1557.001 | LLMNR/NBT-NS poisoning, NTLM relay | `s3x-network-service-exploitation` |
| T1552.001/.004/.005 | Files, private keys, cloud instance metadata | `s3x-linux-post-exploitation`, `s3x-cloud-attack-paths` |
| T1555.003/.005 | Browser credentials, keychain | `s3x-windows-stealth-tradecraft` |
| T1528 | Steal application access token | `s3x-auth-token-bypass`, `s3x-phishing-initial-access` |

## Discovery (TA0007)

| ID | Technique | Skill |
|----|-----------|-------|
| T1018 | Remote system discovery | `s3x-network-service-exploitation` |
| T1087.002 | Account discovery: domain | `s3x-active-directory-assault` |
| T1482 | Domain trust discovery | `s3x-active-directory-assault` |
| T1046 | Network service scanning | `s3x-stealth-recon` |
| T1615 | Group policy discovery | `s3x-active-directory-assault` |

## Lateral Movement (TA0008)

| ID | Technique | Skill |
|----|-----------|-------|
| T1021.001/.002/.003/.004/.006 | RDP, SMB, WinRM, SSH, LDAP | `s3x-network-service-exploitation` |
| T1550.002/.003 | Pass the hash, pass the ticket | `s3x-active-directory-assault` |
| T1090.001/.002/.003 | Internal proxy, external proxy, multi-hop | `s3x-network-pivot-tunnel` |
| T1572 | Protocol tunneling | `s3x-network-pivot-tunnel` |

## Collection & Exfiltration (TA0009 / TA0010)

| ID | Technique | Skill |
|----|-----------|-------|
| T1005 | Data from local system | `s3x-covert-exfil` |
| T1039 | Data from network share | `s3x-network-service-exploitation` |
| T1041 | Exfil over C2 channel | `s3x-c2-infrastructure-opsec`, `s3x-covert-exfil` |
| T1048.001/.002/.003 | Exfil over sym/asym channel, alternate protocol | `s3x-covert-exfil` |
| T1567.002 | Exfil to cloud storage | `s3x-covert-exfil` |
| T1029 / T1030 | Scheduled / size-limited transfer | `s3x-covert-exfil` |
| T1001.001/.002/.003 | C2 data obfuscation | `s3x-c2-infrastructure-opsec` |

## Command & Control (TA0011)

| ID | Technique | Skill |
|----|-----------|-------|
| T1071.001/.004 | Web protocols, DNS | `s3x-c2-infrastructure-opsec` |
| T1573.001/.002 | Encrypted channel | `s3x-c2-infrastructure-opsec` |
| T1008 / T1105 | Fallback channels, ingress tool transfer | `s3x-c2-infrastructure-opsec`, `s3x-living-off-the-land` |
| T1090 | Proxy | `s3x-c2-infrastructure-opsec` |

## Defense Evasion (TA0005)

| ID | Technique | Skill |
|----|-----------|-------|
| T1070.001/.002/.003/.004/.006 | Log clearing, timestomp, shell history, file deletion, indicator removal | `s3x-windows-stealth-tradecraft`, `s3x-linux-post-exploitation` |
| T1562.001/.004/.006 | Disable tools, disable/modify logging, indicator blocking | `s3x-windows-stealth-tradecraft`, `s3x-detection-evasion-validation` |
| T1218.001/.003/.005/.008/.010/.011/.014 | Signed binary proxy execution family | `s3x-living-off-the-land` |
| T1027.002/.005/.009/.012 | Obfuscation, software packing, XSL, dll | `s3x-payload-engineering`, `s3x-loader-shellcode-dev` |
| T1055.001/.002/.003/.004/.012 | Process injection family | `s3x-payload-engineering` |
| T1140 | Deobfuscate/decode files | `s3x-living-off-the-land` |
| T1497.001/.003 | Virtualization/sandbox evasion | `s3x-payload-engineering` (timing) |
| T1207 | Rogue domain controller | `s3x-ad-persistence-tier0` |

## Impact (TA0040)

| ID | Technique | Skill |
|----|-----------|-------|
| T1486 | Data encrypted for impact | `s3x-fuzzing-triage` (DoS proof) |
| T1499.002 | Service exhaustion | `s3x-exploit-development`, `s3x-api-graphql-abuse` |

---
Maintained alongside `skills.json`. A PR that adds a technique here must also add
it to the skill's telemetry section.
