# sbx-claude-skills

## Purpose

This repo is a **centralized plugin/skill kit** for sbx sandboxes. It exists so that
spinning up a new sandbox doesn't require manually running `/plugin marketplace add`
and `/plugin install` for every tool, one by one.

The mechanism: `.claude/settings.json` is checked into this repo. Whenever a sandbox's
working directory is this repo, Claude Code reads that file on startup and automatically:

1. Registers every marketplace listed under `extraKnownMarketplaces`
2. Resolves and enables every plugin listed under `enabledPlugins`

No manual plugin setup is needed per sandbox — the plugin set just follows this repo.

## Currently registered marketplaces

| Marketplace | Source |
|---|---|
| `ponytail` | `github:DietrichGebert/ponytail` @ `v5.0.0` |
| `custom-skills` | `github:proxy0x/custom-skills` |

## Currently enabled plugins

| Plugin | Marketplace | Notes |
|---|---|---|
| `ponytail` | `ponytail` | Lazy-senior-dev-mode coding workflow |
| `skill-creator` | `claude-plugins-official` | Create/iterate on custom skills |
| `commit-commands` | `claude-plugins-official` | Commit / commit-push-pr / clean_gone |
| `code-simplifier` | `claude-plugins-official` | Simplifies recently modified code |
| `claude-md-management` | `claude-plugins-official` | Audit/improve CLAUDE.md files |
| `security-guidance` | `claude-plugins-official` | Security review of pending changes |
| `code-review` | `claude-plugins-official` | PR/diff code review |
| `feature-dev` | `claude-plugins-official` | Guided feature development |
| `git-skills` | `custom-skills` | Conventional branch naming, commit messages, changelog generation |

## Maintaining this repo

To add, remove, or update a plugin for all future sandboxes:

1. Edit `.claude/settings.json` — add/remove an entry in `enabledPlugins`
   (format: `"<plugin>@<marketplace>": true`), and register any new marketplace
   under `extraKnownMarketplaces` if needed.
2. Review the change — confirm the source repo/marketplace is trusted before enabling.
3. Commit and push.

Every sandbox that subsequently opens this repo picks up the current plugin set
automatically — no per-sandbox action required.
