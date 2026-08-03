# Development container

The development-container image includes ripgrep (`rg`) and Codex CLI. Rebuild
the container after changing or first checking out this configuration.

## Codex CLI in Codespaces

The image installs Codex CLI as the `codespace` user during the container build.
The post-create setup links `~/.codex/auth.json` to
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

## CLI authentication and Codespaces secrets

Store access tokens in
[Codespaces secrets](https://docs.github.com/en/codespaces/managing-codespaces-for-your-organization/managing-development-environment-secrets-for-your-repository-or-organization),
not in this repository, `devcontainer.json`, a Dockerfile, or a committed
`.env` file. From the repository page on GitHub, open
**Settings → Security → Secrets and variables → Codespaces**, select
**New repository secret**, and enter the environment variable name and value.
Restart the Codespace after adding or changing a secret.

Check whether a secret is available without printing its value:

```bash
test -n "$SECRET_NAME" && echo "SECRET_NAME available"
```

### GitHub CLI and git push

Create a fine-grained GitHub personal access token restricted to this
repository. Grant **Contents: Read and write**, plus
**Pull requests: Read and write** if the CLI will create pull requests. Save it
as this Codespaces secret:

```text
GH_TOKEN=<fine-grained GitHub personal access token>
```

Use `GH_TOKEN`, not `GITHUB_TOKEN`. Codespaces provides `GITHUB_TOKEN`
automatically, and GitHub CLI gives `GH_TOKEN` precedence over it. A stale or
invalid `GITHUB_TOKEN` can otherwise mask a valid stored CLI login.

Verify authentication and configure git to use GitHub CLI credentials:

```bash
test -n "$GH_TOKEN" && echo "GH_TOKEN available"
gh auth status
gh auth setup-git
```

### Netlify CLI

Create a Netlify personal access token and add these Codespaces secrets:

```text
NETLIFY_AUTH_TOKEN=<Netlify personal access token>
NETLIFY_SITE_ID=8c774171-8365-48a4-b503-148bd67e7a01
```

The site ID links this repository to `chanheelee-dev-preview`. Verify it with:

```bash
test -n "$NETLIFY_AUTH_TOKEN" && echo "Netlify token available"
netlify status
```

The Netlify CLI also supports an interactive `netlify login`, but its saved
login can be lost during a container rebuild. Codespaces secrets are preferable
for persistent, non-interactive use.

### Other services

Use the provider's standard environment variable name for other credentials,
for example:

```text
OPENAI_API_KEY
SLACK_BOT_TOKEN
AWS_ACCESS_KEY_ID
AWS_SECRET_ACCESS_KEY
```

Limit each token to the minimum permissions and repositories required. Never
print token values, place them in Git remote URLs, or commit them.
