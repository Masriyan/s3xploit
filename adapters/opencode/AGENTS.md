# AGENTS.md — S3xPloit (OpenCode)

Skills are auto-discovered from `.opencode/skill/` and `~/.config/opencode/skill/`.
Load one with the `skill` tool by id, e.g. `s3x-stealth-recon`.

## Read order

`OPSEC.md` (doctrine) → `SKILLS.md` (catalog + tiers) → `docs/WORKFLOW.md` (order).

## Hard rules

1. Scope and tier before any packet.
2. Lowest tier that works; jitter recurring traffic; bound volume per phase.
3. Non-destructive first (shadow creds > reset, ESC6 > template edit).
4. Cleanup line for every artifact, written before creation.
5. Stealth claims need a verdict table (GHOST/QUIET/NOISY/BURNED).

## Validation

`python3 scripts/validate.py` must pass for any skill edit. It checks frontmatter,
required sections, dead links, index parity and secret shapes.

## Do not

- Run a full-port sweep at T1 "just to be safe".
- Reset a password when a shadow credential exists.
- Claim detection coverage without the scorecard.
- Leave artifacts without a removal command.
