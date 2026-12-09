# sbx-claude-kit

## Purpose

This repo is a **centralized plugin/skill kit** for sbx sandboxes. It exists so that
spinning up a new sandbox doesn't require manually running `/plugin marketplace add`
and `/plugin install` for every tool, one by one.

The mechanism: this repo is an **sbx v3 kit** (`sbx-claude-kit.yaml` at the root,
`schemaVersion: "3"`, `kind: mixin`, declaration-only, no dockerfile). The kit's
`lifecycle@1` capability writes `/home/agent/.claude/settings.json`: a snapshot of the sandbox's
default settings (sbx hooks, status line, permissions) plus our plugin keys, which
Claude Code reads automatically and uses to:

1. Register every marketplace listed under `extraKnownMarketplaces`
2. Resolve and enable every plugin listed under `enabledPlugins`

v3 is required because `sbx run claude` is now a v3 kit and sbx cannot mix v3 with v1/v2 kits.
No manual plugin setup is needed per sandbox — the plugin set just follows this repo. Invoke
with:

```bash
sbx run claude --kit "git+https://github.com/proxy0x/sbx-claude-kit.git"
```

It can also be invoked over SSH instead of HTTPS:

```bash
sbx run claude --name proxy --kit "git+ssh://git@github.com/proxy0x/sbx-claude-kit.git"
```

Note: v3 kits can't copy a `files/` tree into the workspace; settings are written through
`lifecycle@1` `files:` with inline content. The sbx keys in it are a snapshot of sbx's defaults:
refresh them when sbx updates. Avoid `${{ kit.env.WORKSPACE_DIR }}` in paths (sbx kit inspect then showed no policies). Network egress uses `network-policy@2`: github.com is bounded to the repo paths we need (the ponytail path must end in `.git`, matching its marketplace URL). It is enforced on sbx even though `sbx kit inspect` shows no `Network:` line for `@2`; check `sbx policy log <sandbox> --json` for 403s after adding a marketplace or plugin from a new repo, and add its path. Validate with
`docker buildx build . -f sbx-claude-kit.yaml --output type=cacheonly`.

## Node.js

Node is installed at sandbox creation by a `lifecycle@1` `install` hook in the yaml (declaration-only,
no dockerfile): as root, it downloads the official tarball from nodejs.org, verifies a pinned per-arch
sha256 and unpacks it into `/usr/local`. node needs `libatomic.so.1`, which the sbx claude base
lacks, so the hook apt-installs `libatomic1` when missing. `network-policy@2` opens nodejs.org and the
ubuntu mirrors for the install phase only. To bump: change the `node_version` default AND both sha256
values in the hook (from `https://nodejs.org/dist/v<ver>/SHASUMS256.txt`, the `.tar.gz` lines).
Existing sandboxes keep their old node: recreate to pick up a change. Untested until run in sbx:
check `sbx policy log <sandbox> --json` for 403s (the mirror hosts depend on the base distro).

## Currently registered marketplaces

| Marketplace | Source |
|---|---|
| `ponytail` | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail/tree/7801d061243d7b753bad0e0b3c057cd250b11755) (pinned SHA `7801d06`) |
| `custom-skills` | [proxy0x/custom-skills](https://github.com/proxy0x/custom-skills) |

## Currently enabled plugins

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

Every sandbox that subsequently opens this repo picks up the current plugin set
automatically — no per-sandbox action required.
