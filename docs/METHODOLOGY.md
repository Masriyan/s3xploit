# 🧭 Methodology

The reasoning behind the ordering in [`WORKFLOW.md`](WORKFLOW.md). Read this when
you need to justify a sequence, or to argue with one.

## 1. Cheapest-first is a measurement rule, not a virtue

T0/T1 come before T2/T3 for one reason: each tier spends an irreplaceable budget
(attention, source reputation, time). A passive pass that costs nothing can
eliminate 70 % of a target's surface, which means the loud phase has 70 % less to
cover. Cheap-first is not politeness — it is throughput.

## 2. Depth over breadth in every domain

300 `/admin` 403s rarely beat one working IDOR. So:

- recon ranks hosts, then **stops** — exploitation goes deep on the top few.
- web goes per-object and per-verb, not per-path.
- AD goes per-ACL-edge, not per-object.
- exploit dev goes per-primitive, not per-crash.

## 3. Non-destructive before destructive

Order that holds across domains:

| Non-destructive | Destructive |
|-----------------|-------------|
| shadow credential | password reset |
| ESC6 (no change) | ESC4 (template write) |
| editing a scheduled script | creating a new root cron |
| SPN-add kerberoast | forcing a re-enumeration |
| session reuse | new logon |

A reset breaks the owner's workflow and pages someone. A shadow credential does not.

## 4. Volume is the primary detection vector

Not tool names, not payload shape. Volume: unique hosts touched, unique accounts
authenticated, log lines per minute. Every skill sets a volume ceiling, and the
tier is the global ceiling. When in doubt, halve it.

## 5. One variable at a time

Changing host, payload and timing together turns a diagnosis into a guess. This is
why `detection-evasion-validation` runs exactly one action per measurement, and why
the failure doctrine says stop → identify → decide → resume.

## 6. Shell is not a result

Results are: data read, identity obtained, write performed, persistence proven,
detection verdict. A shell with nothing after it is a footnote. Every skill states
what "done" looks like before starting.

## 7. Evidence is a first-class artifact

Hash at creation, log the command verbatim, timestamp in UTC, store the pre-state
of anything you change. Evidence gathered afterwards is reconstruction, and
reconstruction loses arguments.

## 8. Clean hands-off

Every artifact gets an owner and a removal line *before* creation. If you cannot
write the removal command, reconsider the artifact. Sticky artifacts (auto
re-applying, certificates, keys) are flagged first in the cleanup appendix.

## 9. The report is written to three audiences

Executive (decisions), engineer (reproduction), auditor (evidence + cleanup).
Missing any one makes the deliverable unusable. See `s3x-report-deliverable`.

## 10. Stop when the objective is done

Extra depth after the objective is not free: it converts a `QUIET` engagement into
a `BURNED` one, and adds cleanup debt the client never budgeted.

## Common arguments and their answers

| Argument | Answer |
|----------|--------|
| "Full scan is easier" | Measure the window first; a /24 at T1 costs 4 h of SIEM noise |
| "We should test everything" | Coverage is in the report as *not tested + why* |
| "Faster is better" | Faster is louder; pick tier per phase, not per mood |
| "Persistence proves value" | Only if it survives remediation; three mechanisms is noise |
| "The tool said undetectable" | The verdict table says what the environment saw |
