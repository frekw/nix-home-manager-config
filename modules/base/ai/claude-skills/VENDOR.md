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

| Upstream (Cursor) | Here (Claude Code) |
| --- | --- |
| `subagent_type: generalPurpose` | `subagent_type: general-purpose` |
| `readonly: true` | `subagent_type: Explore`, the read-only search agent |
| `readonly: false` "agent mode, keeps MCP access" | `general-purpose`, with a note that the subagent calls `ToolSearch` itself to load MCP schemas |
| `model: claude-fable-5-thinking-max` | `model: fable` |
| `model: claude-opus-5-thinking-xhigh` | `model: opus` |
| `model: grok-4.6-fast-xhigh` | `model: sonnet` |
| `model: gpt-5.6-sol-max` | dropped, no non-Anthropic models available |
| roster read from `~/.cursor/rules/pstack-models.mdc` | dropped, the roster is written inline |
| "spawn a Task subagent" | "call the Agent tool" |
| "run the **<name>** skill" | "invoke the `<name>` skill with the Skill tool" |
| "inspect the `mcps/` directory Cursor exposes" | enumerate `mcp__*` tools, pulling deferred schemas in with `ToolSearch` |

Changes beyond substitution:

- **Runner diversity.** Upstream fans `how` critique mode and `blast-radius` step 6 out across four
  vendors. Only Anthropic models are reachable here, so both now say the framing has to carry the
  diversity: give every runner a distinct angle, or the candidates converge for the wrong reason.
- **No `arena` or `interrogate`.** `blast-radius` step 6 called `arena`, and `how` critique mode
  pointed at `interrogate` for its judgment framework. With both removed, step 6 fans out with the
  Agent tool directly, and `how` keeps its inline act on / consider / noted / dismissed buckets.

## Additional skills

- `improve-codebase-architecture` & `codebase-design`: Vendored from `mattpocock/skills` (MIT licensed).
  Surface architectural friction, propose deepening opportunities as an HTML visual report, and design deep module interfaces.
- `grill-me`, `grilling`, `grill-with-docs`, & `domain-modeling`: Vendored from `mattpocock/skills` (MIT licensed).
  Relentless interview loops to stress-test designs and plans, with active domain modeling (glossaries in CONTEXT.md and decision records in docs/adr/).

## Kit Langton's skills

`api-design`, `catch-up`, `decisions`, `first-principles`, `simplify`, and `swarm` come from
[skills.kitlangton.com](https://skills.kitlangton.com/), fetched 2026-12-07. The site states no
license. They are not in [kitlangton/skills](https://github.com/kitlangton/skills), whose MIT
license covers only the `effect` skill there. Credit goes to Kit Langton.

The site has no download link. Each SKILL.md sits verbatim in the page's Next.js payload, and the
script below extracts them.

What was changed:

- **`swarm`** was written for opencode's Code Mode (`execute` with `agent()` and `llm()`). The
  pipeline and rules are Kit's. The runtime mechanics moved into a **Runtimes** section with three
  entries: Kit's original Code Mode setup for opencode, the Workflow tool for Claude Code when the
  user asked for a swarm, and plain Agent tool calls for Claude Code otherwise, since the Workflow
  tool needs an explicit opt-in.
- **`first-principles`** dropped a pointer to an `autoresearch` skill that Kit hasn't published.
- **`simplify`** is unchanged. It replaces Claude Code's bundled `/simplify`, on purpose.
- The rest are byte-for-byte copies, plus a trailing newline.

To re-sync, extract into a scratch directory and diff against the files here:

```sh
tmp=$(mktemp -d)
curl -sSL https://skills.kitlangton.com/ | python3 -c '
import json, re, sys, pathlib
html = sys.stdin.read()
pushes = re.findall(r"self\.__next_f\.push\(\[1,\"((?:[^\"\\]|\\.)*)\"\]\)", html)
stream = "".join(json.loads("\"" + p + "\"") for p in pushes).encode()
for m in re.finditer(rb"[0-9a-f]+:T([0-9a-f]+),", stream):
    body = stream[m.end():m.end() + int(m.group(1), 16)].decode()
    if name := re.match(r"---\nname: ([a-z0-9-]+)", body):
        pathlib.Path(sys.argv[1], name.group(1) + ".md").write_text(body.rstrip("\n") + "\n")
' "$tmp"
for f in "$tmp"/*.md; do diff -u "$f" "modules/base/ai/claude-skills/$(basename "$f" .md)/SKILL.md"; done
```

Expect diffs only where this section says something changed.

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
