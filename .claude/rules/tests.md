---
paths:
  - "tests/**"
---

<!-- Example path-scoped rule. Claude Code loads this file only when it reads
or edits a file matching `paths` above, so it costs no context otherwise.
Codex does not read .claude/rules/, so never put anything here that both tools
must follow: that belongs in AGENTS.md. Use rules for extra, file-type-specific
detail only. Adapt or delete this file. -->

# Writing tests

- Plain pytest functions and fixtures; no `unittest.TestCase` classes.
- Name files `test_<module>.py` and mirror the `src/` layout.
- Keep tests fast and deterministic: fixed seeds, tiny synthetic data, no
  network access.
- Write files under the `tmp_path` fixture, never into `data/` or
  `checkpoints/`.
- Mark slow or GPU-only tests with `@pytest.mark.slow` or `@pytest.mark.gpu`
  (registered in `pyproject.toml`) so `uv run pytest -m "not slow"` stays quick.
