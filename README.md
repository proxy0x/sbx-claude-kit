# sbx-claude-kit

A centralized plugin/skill kit for [sbx](https://code.claude.com) sandboxes. It exists so that
spinning up a new sandbox doesn't require manually running `/plugin marketplace add` and
`/plugin install` for every tool, one by one.

## How it works

This repo is an **sbx v3 kit** (`sbx-claude-kit.yaml` at the root, `schemaVersion: "3"`,
`kind: mixin`, declaration-only — no dockerfile recipe). On startup the kit's
`lifecycle@1` capability writes `/home/agent/.claude/settings.json` — a snapshot of the sandbox's
default settings (sbx hooks, status line, permissions) plus our plugin keys — which Claude Code
reads automatically and uses to:

1. Register every marketplace listed under `extraKnownMarketplaces`
2. Resolve and enable every plugin listed under `enabledPlugins`

The `network-policy@2` capability bounds `github.com` at runtime to `GET`/`POST` on the repo paths
the marketplaces and plugins need (`/DietrichGebert/ponytail.git/**`, `/proxy0x/**`, `/anthropics/**`);
every other github.com path returns 403. Check `sbx policy log <sandbox> --json` and add a path when a
new marketplace or plugin repo is needed. The sbx part is a snapshot: refresh it when sbx changes its defaults (see the comment in the
descriptor).

No manual plugin setup is needed per sandbox — the plugin set just follows this repo.

> **Why v3?** `sbx run claude` now resolves to a v3 kit, and sbx refuses to mix v3 and v1/v2
> kits in one sandbox. The previous `spec.yaml` (`schemaVersion: "2"`) kit was replaced.

## Usage

Invoke over HTTPS:

```bash
sbx run claude --kit "git+https://github.com/proxy0x/sbx-claude-kit.git"
```

Or over SSH:

```bash
sbx run claude --name proxy --kit "git+ssh://git@github.com/proxy0x/sbx-claude-kit.git"
```

> **Status:** the v3 conversion is untested against a live sbx. Validate with
> `docker buildx build . -f sbx-claude-kit.yaml --output type=cacheonly`, and if git URLs are not
> accepted for v3 kits, publish the kit to a registry and pass its OCI reference to `--kit`.

## Registered marketplaces

| Marketplace | Source |
|---|---|
| `ponytail` | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail/tree/7801d061243d7b753bad0e0b3c057cd250b11755) (pinned SHA `7801d06`) |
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

1. Edit the JSON under `content:` in `sbx-claude-kit.yaml` — add/remove an entry in
   `enabledPlugins` (format: `"<plugin>@<marketplace>": true`), and register any new
   marketplace under `extraKnownMarketplaces` if needed.
2. Review the change — confirm the source repo/marketplace is trusted, and pin its `ref` to
   an immutable 40-char commit SHA (not a branch or mutable tag) before enabling.
3. Commit and push.

Every sandbox that subsequently opens this repo picks up the current plugin set automatically —
no per-sandbox action required.

## Descriptor fields

`# syntax=docker/sandbox-kit:3`, `schemaVersion: "3"`, `kind: mixin`, `displayName`,
`description`, `sourceUrl`, `licenses`, `version`, `provides`, and two capabilities
(`network-policy@2`, `lifecycle@1`). There is no `name` field in v3.

Recreate the sandbox (`sbx rm -f <name>`) after changes: `--kit` only applies on creation.

## License

MIT — see [LICENSE](LICENSE).
