# Codex CLI in Codespaces

The dev container installs Codex CLI automatically if it is missing. It also
links `~/.codex/auth.json` to
`/workspaces/.codex-auth/auth.json`. The `/workspaces` mount survives container
rebuilds, while the credential stays outside the repository.

For an existing Codespace, preserve the current login before the first rebuild:

```bash
bash .devcontainer/setup-codex.sh
```

Then run **Codespaces: Rebuild Container**. If no login existed before the
rebuild, run `codex login` once afterward.

The persisted login belongs only to this Codespace. Deleting the Codespace also
deletes it.
