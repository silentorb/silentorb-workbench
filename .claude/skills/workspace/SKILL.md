---
name: workspace
description: Load a workbench workspace (tome, imp, aura, marloth-rogue, compuquest) into this session — its repos, runners, verify matrix and rules. Use when the user runs /workspace [name], or before editing a sibling repo whose workspace isn't loaded yet (routing table in the workbench AGENTS.md).
---

# Load a workspace

Workspaces are focus areas of this workbench. Each is one file: `workspaces/<name>/AGENTS.md` under the workbench root (this skill's directory is `<root>/.claude/skills/workspace`, so the root is three levels up).

## With a name (`/workspace aura`)

1. Read `<root>/workspaces/<name>/AGENTS.md` in full.
2. Follow it for the rest of the session, on top of the root `AGENTS.md`. Its verify matrix and rules apply to every repo it lists.
3. Reply with one line: the workspace loaded and its repos.

If no such directory exists, list the available workspaces instead (below).

## Without a name (`/workspace`)

List each `<root>/workspaces/*/` directory with the first heading line of its `AGENTS.md`, and say which (if any) are already loaded in this session.

## Switching

Loaded guidance can't be unloaded. Loading a second workspace adds to the first, which is fine for a task that spans both. For a clean switch, tell the user to run `/clear` and then `/workspace <other>`.
