# 🏗️ Architecture

## Design goals

1. **Model-portable.** One `SKILL.md` format that Claude Code, Codex, OpenCode,
   Gemini CLI and rule-based editors all read.
2. **Progressive.** Description in context, body on demand, scripts only when reached.
3. **Decision-first.** Every skill branches; none is a command list.
4. **Measured.** Each skill carries a telemetry map so stealth is falsifiable.
5. **Composable.** Explicit handoffs, no implicit dependencies.

## Layers

```
┌─────────────────────────────────────────────────────────┐
│ doctrine      OPSEC.md — tiers, laws, rate maths        │
├─────────────────────────────────────────────────────────┤
│ spine         orchestrator → (domains) → validation → report │
├─────────────────────────────────────────────────────────┤
│ skills        skills/<name>/SKILL.md (+ scripts/, references/) │
├─────────────────────────────────────────────────────────┤
│ adapters      .claude/ .agents/ .opencode/ adapters/gemini/ │
├─────────────────────────────────────────────────────────┤
│ tooling       scripts/install.sh, validate.py, CI        │
└─────────────────────────────────────────────────────────┘
```

The doctrine constrains every skill. The spine constrains ordering. Adapters only
map paths — they never alter content, so a skill behaves the same everywhere.

## Why folders, not one big file

- Context cost: only matching descriptions are loaded.
- Review cost: a PR touches one folder.
- Script locality: a skill's helpers live beside the instructions that use them.

## Naming

`s3x-<domain>-<job>`, domains: `recon`, `web`, `ad`, `pwn`, `win`, `linux`, `net`,
`cloud`, `ops`, `meta`. The prefix groups by domain in any alphabetical listing
and makes collisions with other packs obvious.

## Progressive disclosure rules

| Tier of content | Loaded |
|-----------------|--------|
| `name` + `description` | always (session start) |
| `SKILL.md` body | when the skill is selected |
| `scripts/`, `references/` | when the body points at them |

So a body must name the script it needs and say *why*, and never paste a whole
script inline.

## Adapters

| Path | Agent | Mechanism |
|------|-------|-----------|
| `.claude/skills/` | Claude Code | native discovery |
| `.agents/skills/` | Codex, generic SDK | native discovery |
| `.opencode/skill/` | OpenCode | native discovery |
| `adapters/gemini/` | Gemini CLI | extension manifest + `skills/` |
| `adapters/cursor/rules.mdc` | Cursor | generated rules file |
| `adapters/codex/AGENTS.md` | Codex | repo context |
| `adapters/opencode/AGENTS.md` | OpenCode | repo context |

Symlinks are used in the tracked directories so content has exactly one home.
Codex follows symlinked *folders*; a symlinked `SKILL.md` file is skipped — that is
why the links point at directories.

## Validator contract

`scripts/validate.py` is the merge gate. It never calls a model; every check is
deterministic:

- frontmatter parse, required keys, `name` == folder, kebab-case, description length,
- required sections present,
- description contains both a use and a skip clause,
- internal links resolve,
- `skills.json` and `SKILLS.md` cover every folder,
- ATT&CK IDs in a skill appear in the coverage map,
- secret-shaped strings flagged.

Exit code 1 on any failure, with a file:line list.

## Extension points

- New domain: add the prefix to this document and to the validator allowlist.
- New agent: add a path row here, a `--target` branch in `install.sh`, and an
  entry in `INSTALL.md`. No skill changes.
- New content class: put it in `references/` and mention it from the body; the
  validator only checks that referenced files exist.
