# Agent tooling

AI agent tooling for this repo, kept apart from the application code.

| Skill | Source | Licence | How it's included | Used for |
|---|---|---|---|---|
| `atdd` | Author's personal skill, Farley's four-layer ATDD | — | Snapshot in `.claude/skills/atdd/` (the canonical copy lives in the author's `~/.claude/skills/`) | The acceptance-test-driven loop and PR review gate |
| `grill-with-docs` (`grilling` + `domain-modeling`) | [mattpocock/skills](https://github.com/mattpocock/skills) v1.3.1 | MIT | Referenced: `mattpocock-skills` plugin enabled in `.claude/settings.json` | Requirements interview, writing `GLOSSARY.md` and `docs/adr/` |
| `research` | [mattpocock/skills](https://github.com/mattpocock/skills) v1.3.1 | MIT | Referenced, as above | Primary-source research into IRD's rounding rules |
| `writing-for-agents` | [mattpocock/skills](https://github.com/mattpocock/skills) v1.3.1 | MIT | Referenced, as above | Writing the `atdd` skill |

| Plugin | Source | Licence | How it's included | Used for |
|---|---|---|---|---|
| `ruby-lsp` | Anthropic's official plugin marketplace, wrapping [Shopify's Ruby LSP](https://github.com/Shopify/ruby-lsp) | Apache 2.0 (plugin) | Referenced: enabled in `.claude/settings.json`, with the `ruby-lsp` gem in the Gemfile | Live diagnostics and RuboCop warnings for the agent while editing |

When you open the repo in Claude Code, it offers to install the referenced plugins.

Ruby best practice is enforced by RuboCop (with `rubocop-rspec`) rather than by a skill. A linter applies the community style guide deterministically, and no Ruby style skill from a source we trusted was available.
