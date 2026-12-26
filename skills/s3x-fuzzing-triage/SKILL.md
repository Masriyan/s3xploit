---
name: s3x-fuzzing-triage
description: Fuzz with intent — AFL++/libFuzzer/honggfuzz harnesses, corpus and dictionary work, structure-aware mutators, sanitizer builds, crash dedup and minimization, root cause, exploitability ranking. Use on a parser, protocol or binary before hand-writing an exploit. Skip parsers under 1 KB of input, and skip auth or business logic.
version: 1.0.0
author: Masriyan (sudo3rs)
license: MIT
tags: [fuzzing, aflpp, libfuzzer, triage, coverage, crash-analysis]
---

# 🎯 Fuzzing & Crash Triage

> Fuzzing produces crashes. Triage produces bugs. Exploitability review produces
> findings.

## When to use

- A file/protocol/packet parser is in scope and manual review stopped paying.
- You need *any* memory-corruption foothold to feed `s3x-exploit-development`.

Not worth it for: auth logic, business rules, or anything with < 1 KB of parsing.

## Preconditions

- The parser reachable with a deterministic harness.
- Compiler toolchain with AFL++/libFuzzer support and ASAN.
- Real-world seed corpus captures for the same parser.
- Cores to spend and a time box per parser.

## Phase 0 — Instrumentation build

Build for coverage, then for sanitizers, always out of tree:

```bash
export CC=afl-clang-fast CXX=afl-clang-fast++
export AFL_USE_ASAN=1 AFL_HARDEN=1
./configure --disable-shared --enable-static CFLAGS="-O1 -g -fno-omit-frame-pointer"
make -j"$(nproc)"
# separate non-ASAN build for speed runs
```

`-O1` beats `-O2`/`-O3` for triage quality; ASAN needs `-fno-omit-frame-pointer`.
Run the ASAN build for correctness and the plain build for throughput.

## Phase 1 — Harness

A harness is a **contract**: bytes in, one code path, deterministic, no disk, no net.

```c
// persistent-mode libFuzzer/AFL harness
#include <stdint.h>
#include <stddef.h>
int LLVMFuzzerTestOneInput(const uint8_t *d, size_t n) {
    if (n < 4) return 0;                 // magic-check the header
    parser_ctx ctx = {0};
    parse_buffer(&ctx, d, n);            // the real entry point
    ctx_free(&ctx);
    return 0;
}
```

Rules that save days:
- **One** parse per input, no `fork` unless required (`__AFL_FUZZ_INIT` deferred fork).
- AFL persistent mode: `__AFL_LOOP(10000)` around the harness body.
- Seed the state from real captures (`tcpdump`/`mitmproxy` output), not from
  synthetic bytes.
- Skip checksums in the harness (fix them up), or they eat 99% of mutations.
- Network targets: `afl-fuzz -i in -o out -- ./harness @@` where the harness
  replays a recorded stream; use `boofuzz` only for protocol-state exploration,
  not raw coverage.

### Structure-aware aid

```bash
# grammar dictionary from the parser's keyword table
grep -oE '"[A-Za-z_]{3,12}"' src/parser.c | sort -u | awk '{print $1"=\""$1"\""}' > dict.txt
afl-fuzz -x dict.txt -i in -o out ./harness @@
```

For deep grammars feed AFL++ a custom mutator (`AFL_CUSTOM_MUTATOR_LIBRARY`) that
emits valid-ish containers with one mutated field.

## Phase 2 — Corpus discipline

```bash
# every known-good sample, then minimise
afl-cmin -i seeds/ -o min/ -- ./harness @@
afl-tmin -i min/case1 -o tiny/case1 -- ./harness @@
```

Empty → crash fast means the parser is shallow. Corpus that never grows past a
few hundred entries means the harness is fighting you (usually a checksum).

## Phase 3 — Run

```bash
afl-fuzz -M main   -i min/ -o out/ -x dict.txt -- ./harness @@
afl-fuzz -S second -i min/ -o out/ -- ./harness @@      # same box, second core
```

Scale on cores you own; note that each `afl-fuzz` is single-threaded. Time-box:
4-8 h of clean, low-crash-rate fuzzing before you switch to manual review.

## Phase 4 — Triage (the part people skip)

1. **Dedup** by normalized stack trace, not by file name:

```bash
for c in out/default/crashes/id:*; do
  ./harness "$c" 2>&1 | grep -E '^#[0-9]+ ' | head -6 | md5sum | cut -d' ' -f1
done | sort | uniq -c | sort -rn
```

2. **Reproduce** outside the fuzzer, exactly once, with `gdb`:
   `gdb -q ./harness -ex 'run crash' -ex 'bt 12' -ex 'info registers rdi rsi rdx' -ex 'x/8i $pc'`
3. **Classify**: `READ` overflow, `WRITE` overflow, `UAF`, type confusion,
   uninitialized, integer truncation (`-fsanitize=integer`), stack exhaustion,
   `assert`/abort (not a bug), timeout (maybe a bug).
4. **Minimize to the smallest input that still faults** (`afl-tmin`, `creduce`).
5. **Root cause**: read the disassembly at `$pc`, the struct offsets, and the
   copy that wrote out of bounds. Document `src → len → dst` with offsets.

### Exploitability filter

| Signal | Meaning |
|--------|---------|
| Write past a heap chunk, attacker data | high — reaches `s3x-exploit-development` |
| Read past bounds with a returned buffer | medium — info leak |
| Null-deref on `mov [rax+0x10], rcx` shape | low, unless `rax` is controllable |
| Crash only under ASAN (redzone) | often benign in release |
| Controlled indirect call / vtable overwrite | critical — direct RIP control |
| `SIGSEGV` at an address from your input | leak or control, verify both |

Answer explicitly: is the faulting address attacker-influenced? is the write value
attacker-controlled? is the fault *before* or *after* the dangerous copy?

## Phase 5 — Fuzzing families worth their cost

| Target | Tool |
|--------|------|
| C/C++ file or packet parser | AFL++ / libFuzzer + ASAN |
| JavaScript engine | Fuzzilli, `jsfunfuzz` |
| Protocol state machine | Boofuzz, `aflnet` (replays pcap, great for daemons) |
| Windows kernel driver | `kAFL`, `ioctlance`, `DriverFuzzer` |
| Linux syscall surface | syzkaller (needs a VM image) |
| Web API | `schemathesis` (OpenAPI), `restler` |
| Structured text (SQL/YAML) | grammar generator + `afl-custom-mutator` |

## Telemetry map

| Action | Artifact |
|--------|----------|
| Local fuzzing | nothing on target |
| Remote/daemon fuzzing | crash-restarts, `dmesg` oops, service log burst |
| Corpus growth over network | request-size distribution skew (a tell) |
| syzkaller/kernel | dmesg, `slabinfo` |

## Failure modes

- **0% coverage growth** — checksum, magic, or a harness that returns before parsing.
- **Huge crash count, all identical** — dedup before you drown.
- **Crashes only under ASAN** — build a release with `-D_FORTIFY_SOURCE=2` and retest
  before reporting.
- **`afl-cmin` never terminates** — harness is nondeterministic (time, RNG, disk).
- **Timeout storms** — target blocks on I/O; stub the network in the harness.

## Checklist

- [ ] Instrumented + ASAN builds, out of tree
- [ ] Harness deterministic, one parse, `@@` or persistent mode
- [ ] Dictionary and real-world corpus supplied, `cmin` applied
- [ ] Time-boxed run, coverage growing
- [ ] Every unique crash minimised and reproduced in `gdb`
- [ ] Fault address and write value classified as controlled/not
- [ ] Exploitability verdict written per crash
- [ ] Crash files + stacks hashed into evidence

## Handoff

→ `s3x-exploit-development` (any high/medium verdict), `s3x-cve-to-poc` (if a
patch appears while you work), `s3x-report-deliverable` for the low ones.
