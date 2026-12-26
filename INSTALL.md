# 📥 Install

S3xPloit is plain `SKILL.md` folders. No runtime, no dependency, no build step —
only the right directory for your agent.

## Quick start

```bash
git clone https://github.com/masriyan/s3xploit.git
cd s3xploit
./scripts/install.sh --list              # show every target and path
./scripts/install.sh --target claude     # one agent, user scope
./scripts/install.sh --target all        # all supported agents
```

`install.sh` **symlinks** by default, so `git pull` updates every agent at once.
Use `--copy` for a frozen copy and `--project <dir>` for repo scope.

## Target matrix

| Agent | `--target` | User scope | Project scope |
|-------|-----------|------------|---------------|
| Claude Code | `claude` | `~/.claude/skills/` | `<repo>/.claude/skills/` |
| Codex CLI | `codex` | `~/.agents/skills/` ¹ | `<repo>/.agents/skills/` |
| OpenCode | `opencode` | `~/.config/opencode/skill/` | `<repo>/.opencode/skill/` |
| Gemini CLI | `gemini` | `~/.gemini/extensions/s3xploit/skills/` | — |
| Cursor | `cursor` | `~/.cursor/rules/` | `<repo>/.cursor/rules/` |
| Windsurf | `windsurf` | `~/.codeium/windsurf/rules/` | `<repo>/.windsurf/rules/` |
| Cline | `cline` | — | `<repo>/.clinerules/` |
| Generic `SKILL.md` | `agents` | `~/.agents/skills/` | `<repo>/.agents/skills/` |

¹ Codex still reads the deprecated `~/.codex/skills/`; `install.sh --target codex`
writes `~/.agents/skills/` and mirrors into `~/.codex/skills/` only if that folder
already exists.

## Manual install (per agent)

### Claude Code

```bash
mkdir -p ~/.claude/skills
cp -r skills/* ~/.claude/skills/
# project scope
mkdir -p .claude/skills && cp -r /path/to/s3xploit/skills/* .claude/skills/
```

Claude Code discovers `.claude/skills/*/SKILL.md` automatically. Invoke with
`/skills` or let the description trigger.

### Codex CLI

```bash
mkdir -p ~/.agents/skills && cp -r skills/* ~/.agents/skills/
```
Codex lists `name` + location at session start; mention a skill with `$name`.
A *folder* symlink works, a symlinked `SKILL.md` file does not.

### OpenCode

```bash
mkdir -p ~/.config/opencode/skill && cp -r skills/* ~/.config/opencode/skill/
# or project scope: .opencode/skill/
```
Skills appear in the `skill` tool listing, and the `skill` tool can load them by id.

### Gemini CLI (extension)

Gemini needs a manifest. The adapter is in `adapters/gemini/`:

```bash
mkdir -p ~/.gemini/extensions/s3xploit
cp adapters/gemini/gemini-extension.json adapters/gemini/GEMINI.md ~/.gemini/extensions/s3xploit/
ln -s "$PWD/skills" ~/.gemini/extensions/s3xploit/skills
gemini extensions list
```
`skills/` inside an extension is read natively; `GEMINI.md` gives the agent the
doctrine and the catalog so it can pick correctly.

### Cursor / Windsurf / Cline

Rules formats are single-file, so the adapter concatenates frontmatter into one
rules document:

```bash
./scripts/install.sh --target cursor --project .
# writes .cursor/rules/s3xploit.mdc (from adapters/cursor/rules.mdc)
```

## Verify

```bash
./scripts/install.sh --verify --target claude     # prints resolved paths + counts
python3 scripts/validate.py --installed ~/.claude/skills
```

Then in your agent:

```
> what S3xPloit skills do you have?
```
You should see 29 names. If you see none, the path is wrong, not the skill.

## Update

```bash
cd /path/to/s3xploit && git pull
```
Symlinked installs are already updated. `--copy` installs need
`./scripts/install.sh --target <t> --copy --force`.

## Uninstall

```bash
./scripts/uninstall.sh                 # every target
./scripts/uninstall.sh --target codex   # one
```

`uninstall.sh` removes only paths recorded in `~/.config/s3xploit/installed.json`,
never a directory it did not create.

## Troubleshooting

| Symptom | Cause | Fix |
|---------|-------|-----|
| Agent sees 0 skills | wrong directory for that agent | check the matrix, re-run `--verify` |
| Codex ignores one skill | `SKILL.md` is a symlinked *file* | symlink the folder, or `--copy` |
| Name collision with another pack | same `name` in two places | both load, disambiguate with `$s3x-...` |
| Gemini shows no commands | extension not trusted | `gemini extensions list`, enable the folder trust |
| Skills load but never trigger | description not matched | name it explicitly (`$s3x-...` or `skill` tool) |
