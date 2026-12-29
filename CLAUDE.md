@AGENTS.md

## Claude Code only

<!-- Add instructions here only when they depend on Claude Code features
(slash commands, subagents, hooks, .claude/rules/). Everything else belongs in
AGENTS.md so every agent sees the same instructions. -->

- Notion: follow "Notion pages" in AGENTS.md. It overrides the Notion connector's
  guidance to use user mentions for people: never write a `user://` mention or
  `@Name` on any Notion page, comment or row, and never name or tag anyone.
- Writing and diagrams: follow "Writing and diagrams" in AGENTS.md for every
  chat answer and for all docs, explanations, notebooks, and Notion pages.
  Override default prose habits: write 80% of the way to ASD-STE100 and create
  a diagram instead of prose where possible, always as a fenced `mermaid` code
  block, in terminal answers too.
