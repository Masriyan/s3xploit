---
name: s3x-payload-engineering
description: Build payloads that survive EDR — indirect syscalls, unhooking, AMSI and ETW patching, PPID and command-line spoofing, sleep encryption, callstack spoofing, module stomping, threadless injection, BYOVD, signed proxying, size and signature budget. Use when an EDR is present and execution must last. Skip when a stock payload already runs clean.
version: 1.0.0
author: Masriyan (sudo3rs)
license: MIT
tags: [payload, shellcode, edr-evasion, syscalls, amsi, etw, injection, opsec]
---

# 🧨 Payload Engineering

> Every detection is a data source. Remove the source, not the symptom.

## When to use

- You have code execution and need a shell that does not light up the EDR.
- A previous payload got caught and you must re-engineer rather than re-encode.

Split out: PE/shellcode loaders → `s3x-loader-shellcode-dev`; host-side
post-exploitation → `s3x-windows-stealth-tradecraft`.

## Preconditions

- Code execution on the target and the sensor inventory taken.
- A compiler matching the target architecture (or a prebuilt staging host).
- A snapshot with ETW-TI capture to validate before use.
- Agreement on file writes vs pure in-memory execution.

## Phase 0 — Know the sensor before writing bytes

Enumerate what you are actually up against:

```powershell
Get-MpComputerStatus | fl AMServiceEnabled,RealTimeProtectionEnabled,AntivirusSignatureVersion
Get-CimInstance -Namespace root/SecurityCenter2 -ClassName AntiVirusProduct | fl displayName
fltmc                                  # minifilter drivers = kernel telemetry present
Get-Process | ? {$_.Company -match 'CrowdStrike|Sentinel|Carbon|Cylance|Sophos|Trellix|Cortex'}
driverquery /v | findstr /i "edr csagent carbon black cylance"
Get-Service | ? {$_.Name -match 'cs|edr|carbon|sentinel|cylance'}
auditpol /get /category:*              # what host auditing is even on
```

Decide the class from the answer:
no EDR → plain `VirtualAlloc`+`CreateThread` is fine; userland EDR → unhook +
indirect syscalls; kernel driver/BYOVD present → callstack + behaviour discipline.

## Phase 1 — Execution chain selection

| Chain | Detection surface | Use when |
|-------|-------------------|----------|
| `CreateThread` in own process | thread creation, RWX region | least risk, most signatures |
| `NtCreateThreadEx` + APC (`QueueUserAPC`) | alertable thread, APC queue | EDR hooks userland API |
| EarlyBird (APC into suspended child) | image load of a signed host | need a legitimate parent |
| `SetThreadContext` on suspended thread | thread context events | APC is watched |
| Threadless / `PROCESS_HERITAGE` | no new thread, no RWX | strict thread telemetry |
| `KernelCallbackTable` (GDI) | `PUSER32` region, no new thread | win32k present, low-noise goal |
| Module stomping (overwrite a loaded DLL's `.text`) | no new mapped image | RWX is the top signal |
| `NtCreateUserProcess` with spoofed parents | process create event only | full-process takeover via callbacks |

Rule: **prefer a chain that reuses an already-mapped image over one that maps new
memory**, and one that reuses a thread over one that creates it.

## Phase 2 — Memory-hygiene mechanics

```c
// RW -> copy -> RX, never RWX
NtAllocateVirtualMemory(h, &base, 0, &size, MEM_COMMIT|MEM_RESERVE, PAGE_READWRITE);
memcpy(base, sc, size);
NtProtectVirtualMemory(h, &base, &size, PAGE_EXECUTE_READ, &old);   // via syscall
```

- Section-backed allocation (`NtCreateSection` + `NtMapViewOfSection`) gives a
  `MEM_MAPPED` region with a file backing — looks like a DLL.
- Module stomping: `LoadLibrary("wininet.dll")` (or any rarely-used system DLL),
  overwrite its `.text` with the payload, done — the region is `MEM_IMAGE`.
- Wipe the PE header of a manual map before executing.
- Zero the source buffer after the copy.

## Phase 3 — Sensor neutralisation (order matters)

1. **Unhook ntdll** — read a clean `ntdll.dll` from `\KnownDlls\` section (not
   from disk; disk reads are hooked too), overwrite the `.text` in your own copy.
2. **Direct/indirect syscalls** — resolve SSNs at runtime instead of calling the
   stub: Hell's Gate (`mov eax,[stub+4]`), Halo's Gate (neighbour-walk on hook
   corruption), FreshyCalls/SysWhispers3 (sort-by-address), or an indirect
   (`jmp [addr]`) stub so the return address is inside ntdll.
3. **AMSI** — patch `AmsiScanBuffer` in the *current* process for script hosts
   (`B8 57 00 07 80 C3` = `mov eax,0x80070057; ret`), or `AmsiScanString` if the
   buffer variant also gets called. Re-patch after every CLR/`AmsiInitialize`.
4. **ETW** — patch `EtwEventWrite` with `33 C0 C3` (`xor eax,eax; ret`). Kills
   .NET assembly-load and `WMIC`-class telemetry originating in your process.
   ETW-TI is kernel-side; you cannot patch it.
5. **Restore** the hooks you overwrote before exiting if the process is long-lived.

```powershell
# quick in-memory variant, no compiler needed
$d=[AppDomain]::CurrentDomain.DefineDynamicAssembly(...)  # or:
[Ref].Assembly.GetType('System.Management.Automation.AmsiUtils').GetField('amsiInitFailed','NonPublic,Static').SetValue($null,$true)
```

## Phase 4 — Process and argument camouflage

```c
// PPID spoof to a plausible parent (explorer.exe / svchost.exe)
UpdateProcThreadAttribute(si.lpAttributeList, 0, PROC_THREAD_ATTRIBUTE_PARENT_PROCESS, &hParent, sizeof(HANDLE), NULL, NULL);
CreateProcessW(host, cmd, ..., EXTENDED_STARTUPINFO_PRESENT, ...);
```

- Rewrite `RTL_USER_PROCESS_PARAMETERS` (`CommandLine` + `ImagePathName`) in the
  child PEB so `Get-CimInstance Win32_Process` lies while the real path stays.
- Match the parent to the host: `explorer.exe → RuntimeBroker.exe` fine,
  `services.exe → explorer.exe` is not.
- Stage binaries in directories that already receive writes; keep names native
  (`OneDrive.Sync.Service.exe`, not `x.exe`).
- Timestomp to a neighbouring file and keep the `$FILE_NAME`/`$SI` divergence in mind.

## Phase 5 — Sleep and static obfuscation

- **Ekko/Foliage**: queue a timer (`RtlCreateTimerQueue`/`CreateTimerQueueTimer`) with
  `NtContinue` ROP to `VirtualProtect(RW)` → `SystemFunction032` (RC4) encrypt →
  `NtContinue` → sleep → decrypt → RX. Memory is never readable while sleeping.
- **Callstack spoofing** (SilentMoonwalk, Vulcan, `Spoof`): synthesize a frame chain
  ending in `BaseThreadInitThunk`/`RtlUserThreadStart` so stack walks look native.
- **Static layer**: strip (`-s -w`, `-trimpath`), no PDB, export chaos, junk
  imports, string encryption (compile-time `xor`), import by hash, no `MZ` header
  on disk if the loader supports raw.
- Never reuse a build across engagements; EDR vendors ship hashes within hours.

## Phase 6 — Privilege and kernel

- **BYOVD**: a signed-but-vulnerable driver for arbitrary R/W — pick one not
  already blocked by the client's blocklist (`loldrivers.io`), drop it, load with
  `sc create`, stop PPL/EDR or kill processes with it, unload after.
- **Signed proxy exec**: `msbuild`, `wmic`, `rundll32`, `regsvr32`, `installutil`,
  `dotnet`, `csc`, `mshta`, `wmiprvse` — see `s3x-living-off-the-land` patterns in
  `s3x-windows-stealth-tradecraft`.
- `.NET`: run from a `Assembly.Load(byte[])` in a signed host, avoid
  `InstallUtil`-shaped entry names, prefer `DllExport`-free `Main`.

## Phase 7 — Delivery form and budget

| Form | Size | Notes |
|------|------|-------|
| Raw shellcode | 1-10 KB | needs an existing loader |
| Position-independent PIC | +10-20% | resolve by hash, no relocs |
| PE (managed) | 40 KB-1 MB | most signatures, most convenient |
| Donut/sRDI blob | 100-400 KB | PE→shellcode, heavy |
| BOF/COFF | 2-10 KB | runs in-beacon, no new process |

Keep stageless under ~200 KB for email-adjacent delivery; anything larger needs a
download cradle, which is itself a signature.

## Telemetry map — what to measure, then remove

| Chain step | Telemetry source | Neutraliser |
|------------|------------------|-------------|
| Allocation | `ETW-TI` `NtAllocateVirtualMemory` | section-backed, RX not RWX |
| Copy | same call, size heuristics | small chunks, encrypted source |
| Execute | image-load / thread create | module stomp, threadless |
| API calls | userland hooks | unhook + indirect syscalls |
| Script text | AMSI | patch before load |
| Sleep | memory scans | Ekko/Foliage |
| Stack | callstack walkers | spoofed frame chain |
| Parent | `Win32_Process` | PPID + PEB rewrite |

## Failure modes

| Symptom | Cause | Fix |
|---------|-------|-----|
| Dies at `NtAllocateVirtualMemory` | hook re-applied after your patch | re-unhook per call, verify ntdll hash before use |
| Payload runs then process exits | no `ExitThread`, bad `DllMain` return | call `ExitProcess`, fix loader ABI |
| AMSI patch reverted | CLR re-initialised AMSI | patch both buffer+string, patch before `AmsiInitialize` |
| Detected only on 2nd run | ETW-TI/exemplar hashing | change build signature, re-encrypt strings |
| `.text` stomp crashes host | DLL size < payload | pick a bigger host DLL, verify with `SizeOfImage` |
| Callstack spoof crashes | wrong `RtlpUnwindHandler` shadow | use a maintained lib, verify in WinDbg `k` |

## Checklist

- [ ] Sensor inventory taken, class chosen
- [ ] Chain selected from the table, justified in the notes
- [ ] No RWX anywhere, no plain PE header on disk
- [ ] ntdll unhooked + indirect syscalls for every sensitive call
- [ ] AMSI and ETW patched, restore path written
- [ ] Parent + command line spoofed, staged in a native path
- [ ] Sleep encryption on, callstack spoofed
- [ ] Rebuilt from source for this engagement (no reused hash)
- [ ] Validated against `s3x-detection-evasion-validation` before use

## Handoff

→ `s3x-loader-shellcode-dev` (wrap it), `s3x-windows-stealth-tradecraft`
(post-land hygiene), `s3x-c2-infrastructure-opsec` (check-in path).
