# Containers

## Personal development images

Both images are published for `linux/amd64` and `linux/arm64` and run as the non-root `vscode` user.
They are intended for DevPod and Kubernetes development environments; neither
includes desktop packages, project-specific runtimes, host Podman, credentials,
or agent sessions.

| Image | Purpose |
| --- | --- |
| `ghcr.io/kevindurb/dev-base` | Ubuntu 24.04 devcontainer base with Linuxbrew, Fish/Fisher for interactive shells, Neovim/tree-sitter, tmux/sesh, terminal navigation tools, Git tooling, formatters, linters, and a C build toolchain. |
| `ghcr.io/kevindurb/dev-agents` | `dev-base` plus an isolated Node 24 runtime and pinned OpenCode 2.4.6, Claude Code 2.1.340, and Pi coding agent 1.8.0 CLIs. |

On pushes to `main`, each image receives `latest`, `YYYY.MM.DD`, and
`sha-<commit>` tags. Pull requests build and smoke test both images without
publishing them. The development workflow builds `dev-agents` against the exact
local `dev-base` produced earlier in the same job, avoiding a stale-`latest`
race.

```sh
podman pull ghcr.io/kevindurb/dev-base:latest
podman pull ghcr.io/kevindurb/dev-agents:latest
```

### Agent state

`dev-agents` defaults `AGENT_STATE_HOME` to `/workspaces/.agent-state` and sets
`CLAUDE_CONFIG_DIR`, `PI_CODING_AGENT_DIR`, and
`PI_CODING_AGENT_SESSION_DIR` below it. These are defaults only: no state
directory, credentials, configuration, or sessions are created in the image.
The workspace Chezmoi setup creates and links per-workspace state as needed.
Claude's automatic updater and Pi's version check are disabled.

### Local builds and smoke tests

With [Task](https://taskfile.dev/) and rootless Podman:

```sh
task build:dev-base
task smoke:dev-base
task build:dev-agents  # uses localhost/dev-base:local
task smoke:dev-agents
```

`task dev-images` runs those four steps sequentially. To test against another
base image:

```sh
task build:dev-agents DEV_BASE_IMAGE=ghcr.io/kevindurb/dev-base:latest
```

The base smoke test verifies the user, login shell, Homebrew path, headless
Neovim startup without user configuration, and installed tool versions. The
agent smoke test checks only CLI versions and help output; it never makes model
calls.
