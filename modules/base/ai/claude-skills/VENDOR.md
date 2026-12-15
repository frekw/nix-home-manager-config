# Vendored skills

Every skill here is vendored as source rather than installed as a plugin.
`modules/base/ai/claude.nix` maps each directory onto `~/.claude/skills/<name>/` through
`programs.claude-code.skills`, and `modules/base/ai/opencode.nix` links the whole directory to
`~/.config/opencode/skills`. A skill has to work in both Claude Code and opencode, or say which
parts are harness-specific.

The first set comes from the `pstack` plugin in
[cursor/plugins](https://github.com/cursor/plugins/tree/main/pstack), MIT licensed
(`pstack/LICENSE` upstream). The other sources are listed further down.

## Pin

- Upstream path: `pstack/skills`
- Commit: `6fecddba65801f9b9c08b8b328d998ee5b09d290` (2026-08-27, the last commit touching `pstack/skills`)

## What was taken

Four workflow skills (`blast-radius`, `how`, `unslop`, `why`) with their `references/`
subdirectories.

Deliberately left behind: `poteto-mode`, `swarm`, `reflect`, `recall`, `tdd`, `teach`, `bro`,
`figure-it-out`, `automate-me`, `no-comments`, `setup-pstack`, `technical-writing`,
`typescript-best-practices`, `make-bot-ui`, `create-verification-skill`,
`maintain-verification-skill`, and the plugin's `agents/` and `automations/` directories.

Vendored at first, then removed on 2026-12-07 after three months without a single invocation:
`architect`, `arena`, `interrogate`, `show-me-your-work`, and all 21 `principle-*` skills. The
principles restate what current models already do, and every one of these carried
`disable-model-invocation: true`, so the cross-skill calls between them (`architect` into `arena`,
`blast-radius` into `arena`, "per the X principle skill") were blocked and never ran. Don't re-add
them on a re-sync.

## What was changed

Upstream targets Cursor. The prose, phase structure, and rubrics are untouched; only the runtime
mechanics were translated. Every file under `why/references/sources/` is a byte-for-byte copy.

Upstream names Cursor's subagent settings and model ids in each step. Here the steps name a role
instead, and `how` and `why` end with a **Runtimes** table that maps each role to Claude Code and to
opencode. `blast-radius` uses only one of them and says it inline.

The opencode column targets opencode 2.x from nixpkgs unstable (`modules/base/ai/default.nix`).
Code Mode's `agent()` and `llm()` arrived in 2.4.3, and opencode, like Claude Code's Workflow tool,
only starts script-driven agents when the user asked for multi-agent work. So the skills use the
plain `subagent` tool by default and mention Code Mode only where it adds per-call model choice.
`tools.opencode.models` and `#variant` model suffixes need 2.4.5, so the skills point at the
`opencode models` CLI instead.

| Upstream (Cursor) | Role in the steps | Claude Code | opencode |
| --- | --- | --- | --- |
| `readonly: true` | read-only subagent | Agent tool, `Explore` | `subagent` tool, `explore` |
| `readonly: false`, `generalPurpose` | subagent with MCP access | Agent tool, `general-purpose` | `subagent` tool, `general` |
| `model: grok-4.6-fast-xhigh` | fast model | `sonnet` | the agent's configured model |
| `model: claude-fable-5-thinking-max` | strong model | `fable` | the agent's configured model |
| four-vendor roster from `~/.cursor/rules/pstack-models.mdc` | different models per runner | `opus`, `fable`, `sonnet` | Code Mode `agent({ model })`, ids from `opencode models` |
| "spawn a Task subagent" | spawn a subagent | Agent tool | `subagent` tool |
| "run the **<name>** skill" | load the `<name>` skill | Skill tool | `skill` tool |
| "inspect the `mcps/` directory Cursor exposes" | enumerate MCP servers | `mcp__*` tools, deferred ones via `ToolSearch` | namespaces in the `execute` catalog |

Changes beyond substitution:

- **Runner diversity.** Upstream fans `how` critique mode and `blast-radius` step 6 out across four
  vendors. Here both use different models where the harness allows it, and say the framing has to
  carry the diversity too: give every runner a distinct angle, or same-family models converge for
  the wrong reason.
- **No `arena` or `interrogate`.** `blast-radius` step 6 called `arena`, and `how` critique mode
  pointed at `interrogate` for its judgment framework. With both removed, step 6 fans out with plain
  subagents, and `how` keeps its inline act on / consider / noted / dismissed buckets.

## Additional skills

- `improve-codebase-architecture` & `codebase-design`: Vendored from `mattpocock/skills` (MIT licensed).
  Surface architectural friction, propose deepening opportunities as an HTML visual report, and design deep module interfaces.
- `grill-me`, `grilling`, `grill-with-docs`, & `domain-modeling`: Vendored from `mattpocock/skills` (MIT licensed).
  Relentless interview loops to stress-test designs and plans, with active domain modeling (glossaries in CONTEXT.md and decision records in docs/adr/).

## Kit Langton's skills

`api-design`, `catch-up`, `decisions`, `first-principles`, `pr-brief`, `simplify`, and `swarm` come
from [skills.kitlangton.com](https://skills.kitlangton.com/). The first six were fetched on
2026-12-07 and checked again on 2026-12-15, with no upstream changes. `pr-brief` was added on
2026-12-15. The site states no license. The skills are not in
[kitlangton/skills](https://github.com/kitlangton/skills), whose MIT license covers only the
`effect` skill there. Credit goes to Kit Langton.

`effect` (an Effect v4 TypeScript guide with nine reference files) is left out on purpose. Skip it
on a re-sync.

The site serves each skill at `https://skills.kitlangton.com/skills/<slug>/SKILL.md`, with any
reference files beside it, and indexes them in `/.well-known/skills.json`.

What was changed:

- **`swarm`** was written for opencode's Code Mode (`execute` with `agent()` and `llm()`). The
  pipeline and rules are Kit's. The runtime mechanics moved into a **Runtimes** section with three
  entries: Kit's Code Mode setup for opencode 2.4.3+, the Workflow tool for Claude Code, and plain
  subagents in either harness. The first two need the user's go-ahead for multi-agent work; the
  third covers everything else, including opencode before 2.4.3. Kit's `#low` variant and
  `tools.opencode.models` became a pointer to `opencode models`, since both need 2.4.5.
- **`first-principles`** dropped a pointer to an `autoresearch` skill that Kit hasn't published.
- **`simplify`** is unchanged. It replaces Claude Code's bundled `/simplify`, on purpose.
- The rest (`api-design`, `catch-up`, `decisions`, `pr-brief`) are byte-for-byte copies. None of
  them names a harness tool, so they work in Claude Code and opencode without changes.

To re-sync, run this from the repo root:

```sh
tmp=$(mktemp -d)
site=https://skills.kitlangton.com
curl -fsSL "$site/.well-known/skills.json" -o "$tmp/skills.json"
for slug in $(jq -r '.skills[].slug | select(. != "effect")' "$tmp/skills.json"); do
  curl -fsSL "$site/skills/$slug/SKILL.md" -o "$tmp/$slug.md"
  diff -u "modules/base/ai/claude-skills/$slug/SKILL.md" "$tmp/$slug.md"
done
jq -r '.skills[] | select(.slug != "effect") | .files[].url' "$tmp/skills.json"
```

Expect diffs only where this section says something changed. A new skill shows up as a missing
local file, and the last line prints any reference file a skill has gained.

## Re-syncing

```sh
tmp=$(mktemp -d)
git clone --depth 1 https://github.com/cursor/plugins "$tmp"
for d in modules/base/ai/claude-skills/*/; do
  diff -ru "$tmp/pstack/skills/$(basename "$d")" "$d"
done
```

Expect diffs only in the files named in the table above. Anything else is a genuine upstream change
worth pulling. Bump the pinned commit here when you do.
