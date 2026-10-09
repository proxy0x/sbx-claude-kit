# sbx-claude-kit

A centralized plugin/skill kit for [sbx](https://code.claude.com) sandboxes. It exists so that
spinning up a new sandbox doesn't require manually running `/plugin marketplace add` and
`/plugin install` for every tool, one by one.

## How it works

This repo is an **sbx kit** (`spec.yaml` at the root, `kind: mixin`). Files under
`files/workspace/` are copied into the sandbox's mounted project directory on startup —
including `files/workspace/.claude/settings.local.json`, which Claude Code reads automatically
and uses to:

1. Register every marketplace listed under `extraKnownMarketplaces`
2. Resolve and enable every plugin listed under `enabledPlugins`

No manual plugin setup is needed per sandbox — the plugin set just follows this repo.

## Usage

Invoke over HTTPS:

```bash
sbx run claude --kit "git+https://github.com/proxy0x/sbx-claude-kit.git"
```

Or over SSH:

```bash
sbx run claude --name proxy --kit "git+ssh://git@github.com/proxy0x/sbx-claude-kit.git"
```

> **Note:** skills/settings must live under `files/workspace/`, not a top-level `.claude/` —
> sandboxes don't pick up user-level agent configuration from the host, only what the kit
> copies into the workspace. Because `files/workspace/` is copied into the mounted project,
> `.claude/` will also show up inside the consuming project's working directory on the host;
> add it to that project's `.gitignore` if it shouldn't be committed there.

## Registered marketplaces

| Marketplace | Source |
|---|---|
| `ponytail` | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail/tree/9cc65d03aa2da1db7121b912d03596409ee340b8) @ `v5.1.0` (pinned SHA) |
| `custom-skills` | [proxy0x/custom-skills](https://github.com/proxy0x/custom-skills) |

## Enabled plugins

| Plugin | Marketplace |
|---|---|
| `ponytail` | `ponytail` |
| `skill-creator` | `claude-plugins-official` |
| `commit-commands` | `claude-plugins-official` |
| `code-simplifier` | `claude-plugins-official` |
| `claude-md-management` | `claude-plugins-official` |
| `security-guidance` | `claude-plugins-official` |
| `code-review` | `claude-plugins-official` |
| `feature-dev` | `claude-plugins-official` |
| `git-skills` | `custom-skills` |

## Maintaining this repo

To add, remove, or update a plugin for all future sandboxes:

1. Edit `files/workspace/.claude/settings.local.json` — add/remove an entry in
   `enabledPlugins` (format: `"<plugin>@<marketplace>": true`), and register any new
   marketplace under `extraKnownMarketplaces` if needed.
2. Review the change — confirm the source repo/marketplace is trusted, and pin its `ref` to
   an immutable 40-char commit SHA (not a branch or mutable tag) before enabling.
3. Commit and push.

Every sandbox that subsequently opens this repo picks up the current plugin set automatically —
no per-sandbox action required.

## `spec.yaml` fields

`schemaVersion: "2"`, `kind: mixin`, `name`, `displayName`, `description`. No
`setup`/`permissions`/`environment` block is needed — this kit only copies static files, it
doesn't install anything or need network access.

## License

MIT — see [LICENSE](LICENSE).
