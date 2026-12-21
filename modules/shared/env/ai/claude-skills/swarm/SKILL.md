---
name: swarm
description: "Run a multi-stage agent swarm: optional pre-scout, parallel cheap workers, one strong synthesis pass, and optional post-review spikes. Runs as an opencode Code Mode script or a Claude Code workflow."
---

# Swarm

Spend cheap parallel compute for breadth across **disjoint** angles, then one strong lossless pass for truth. Run the pipeline inside a single orchestration script (see **Runtimes**) so intermediate worker dumps stay out of the main session.

## Pipeline (Stage 0 and Stage 3 are optional; **never skip Stage 2**)

1. **Stage 0 — Optional pre-scout (walking in cold):** When you don't yet know what the real tracks are, run 3–5 quick read-only scouts on a fast, cheap model to map the terrain, then one structured call (with a schema) to produce the concrete list of disjoint tracks for Stage 1.
2. **Stage 1 — Parallel deep swarm (`0`–`30` workers):** Scale worker count to real unknowns (skip the swarm when a few files or one query settle it). Launch read-only workers on a fast, cheap model across non-overlapping lenses: prior art & postmortems, primary source & specs, correctness & edge cases, simplify / delete half, API & boundaries, adversarial / negative search, live data & economics, physical floor, hot-path perf & UX torture, or 1–2 wildcards. Keep every raw report (see **Runtimes** for where it lives).
3. **Stage 2 — One lossless strong pass:** Feed all raw worker reports straight into **one strong model** inside the same script without summarizing or pre-filtering them. Have it spot-check high-impact fast-worker claims against real files/numbers and emit the synthesis (plus, when relevant, a structured list of open hypotheses or spikes to test via a schema).
4. **Stage 3 — Optional post-review verification / prototype / profile swarm:** When Stage 2 surfaces load-bearing guesses, risky fixes, or performance claims, fan out another parallel swarm inside the script to run cheap spikes, prototypes, benchmarks, or profiles against the real system. If measurements contradict the synthesis, feed the results back to the strong model once to revise. Stop as soon as nothing real turns up.

## Runtimes

The pipeline is the same everywhere. Both harnesses run it as one script, but only start script-driven agents when the user asked for parallel agents, multi-agent work, or a workflow. Typing `/swarm` counts. Without that go-ahead, or without the script tools, use **plain subagents** instead.

**opencode 2.4.3+: Code Mode.** One `execute` script using `agent()` and `llm()` (see `codemode-agents`).

- Workers: `agent(prompt, { agent: "explore", model: "<providerID>/<modelID>" })` on a fast model. `opencode models` lists the ids.
- Stage 0 track list: `llm(prompt, { schema })`.
- Stage 2: one `agent()` on a strong model, so it has tools for the spot-checks.
- Write every raw report to disk (`artifacts/.../worker-<name>.md`).
- At most 16 concurrent `agent()` calls (100 total) and 32 concurrent `llm()` calls (500 total) per script. Use `Promise.allSettled` so one failure never drops the batch.

**Claude Code: Workflow tool.** Load the `workflow-authoring` skill before writing the script.

- Workers: `agent(prompt, { agentType: "Explore", model: "sonnet", effort: "low" })`.
- Stage 0 track list: an `agent()` call with a `schema`. There is no `llm()`.
- Stage 2: one `agent()` on a strong model (`model: "fable"` or `"opus"`, `effort: "high"`).
- Raw reports stay in the script as return values and in the run's `journal.jsonl`, so workers return the full report as text instead of writing files. Pass them to Stage 2 verbatim.
- Concurrent `agent()` calls are capped at min(16, CPUs - 2). `parallel()` resolves a failed agent to `null`, so `.filter(Boolean)` before use. `Date.now()` and `Math.random()` throw inside scripts.

**Plain subagents.** For a swarm nobody asked for directly (for example `simplify` composing it), or opencode before 2.4.3, which has no `agent()`. Run the same stages as ordinary subagent calls, launching each stage's workers in one message:

- Claude Code: Agent tool, `subagent_type: "general-purpose"`, `model: "sonnet"`, `run_in_background: true`.
- opencode: `subagent` tool, agent `general`. Subagents run in the background, so wait for every result before Stage 2.

Each worker stays read-only except for writing its raw report to a file in a scratch directory (Claude Code's scratchpad, or one from `mktemp -d`), and returns only that path plus a two-line summary. Then give every path to one strong-model subagent for Stage 2.

## Rules

- **Keep worker outputs compact:** Concrete numbers, `file:line` or URLs, and contradictions up front; leave raw dumps on disk or in the script.
- **Never pre-filter for the strong pass:** Pass the complete worker outputs so the synthesis catches contradictions.
- **Never report unverified fast-worker claims:** Even for a 1-worker lookup or scorecard, never echo a fast worker's numbers, quotes, or comparisons straight to the user without gating them through the strong pass or verifying the raw source files yourself.
