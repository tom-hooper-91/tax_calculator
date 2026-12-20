# NZ Income Tax Calculator

_Work in progress._

## Setup

Requires Ruby (version in [`.ruby-version`](.ruby-version)) and Bundler.

```bash
bundle install
bundle exec cucumber    # acceptance specifications (Gherkin)
bundle exec rspec       # unit tests
bundle exec rubocop     # lint
bin/tax_calculator 100000
```

CI runs RuboCop, the unit tests and the acceptance specifications as separate checks on every pull request. On acceptance PRs the `acceptance` check is red on purpose: each one adds a specification before the code that satisfies it.

## Approach

1. **Requirements first, written down.** Before any code, the requirements were tested in a structured interview ("grill with docs"). The domain language is in [`GLOSSARY.md`](GLOSSARY.md), and decisions with real trade-offs are in [`docs/adr/`](docs/adr/).
2. **Claims checked against primary sources.** The rounding rule came from IRD's own publications and legislation, not assumption. The findings, and their verification against the source PDF, are in [`docs/research/ird-tax-rounding.md`](docs/research/ird-tax-rounding.md).
3. **Acceptance-test driven, Farley style.** Every behaviour starts as an executable specification written in tax language, run against the real CLI through a protocol driver. Unit-level TDD builds the code underneath.

### How AI was used

AI (Claude Code) was used throughout: for the requirements interview, research, drafting documents and code. Key points where the direction changed:

- **Methodology:** Claude proposed plain TDD. I chose ATDD with Farley's four layers, and had Claude write a skill for it rather than install an unvetted community one.
- **Rounding:** Claude recommended rounding half up. I questioned it, and research into IRD sources reversed the decision to truncation. I then had every quoted source checked against the original PDF.
- **Extensibility:** Claude proposed a hard-coded rate table. I pushed for configurable rates and support for other jurisdictions, which shaped the config design (ADR 0004).
- **Corrections:** Claude stated an unverified historical tax figure, which was caught and withdrawn. Scope I judged unnecessary was cut.

The full log is in [`docs/ai-log.md`](docs/ai-log.md).

## Plan

### Workflow

Each behaviour goes through two pull requests:

1. **Acceptance PR** (`test(acceptance): …`): the executable specification and any DSL or driver changes it needs, shown failing for the right reason. A human reviews and merges it before any implementation starts.
2. **Feature PR** (`feat: …`): the change to the system that turns the spec green, with unit tests for the detail. The agent merges it once CI is green.

The two never mix, so every change to the contract is reviewed on its own. Every change reaches `main` through a PR; only acceptance PRs wait for a human, and the agent merges the rest (`feat`, `chore`, `docs`) once CI passes. Commits follow [Conventional Commits](https://www.conventionalcommits.org/).

### Acceptance specifications, in build order

1. **Published IRD examples:** $10,000 → $1,050.00, $35,000 → $5,033.00, $100,000 → $22,877.50, $220,000 → $64,877.50.
2. **The estimate states the rates used:** NZ, 2025/26 tax year.
3. **The estimate explains itself:** a tax breakdown by tax bracket and the effective rate (for $35,000: two brackets, 14.38%).
4. **Cents are dropped from income:** `$100,000.99` is taxed on a taxable income of $100,000, so tax to pay is $22,877.50.
5. **Invalid income is rejected clearly:** `100k` gets a one-line error and a non-zero exit code.

### Unit level

Every tax bracket edge, each accepted and rejected income format, zero income, truncation (e.g. $15,603 → $1,638.52), config validation, and IRD's per-bracket shortcut formula as an independent cross-check.

### Next steps

- **Web UI for leads and support teams:** add a web protocol driver, and every acceptance spec runs against it unchanged.
- **`--json` output**, for a future UI and more robust drivers.
- **Tax year selection**, e.g. to recheck 2024/25 on its averaged annual rates.
- **More jurisdictions:** Australia's core income tax needs only data; the UK personal allowance taper and Australia's Medicare levy need jurisdiction-specific calculation logic (ADR 0004).
- **Confirm IRD's rounding rule** for annual assessments (ADR 0003).
- **Out of scope for now:** ACC earners' levy, student loan, KiwiSaver, secondary tax codes.

## Agent tooling

AI agent tooling lives only under `.claude/`, kept apart from the application code.

| Skill | Source | Licence | How it's included | Used for |
|---|---|---|---|---|
| `atdd` | Author's personal skill, Farley's four-layer ATDD | — | Snapshot in `.claude/skills/atdd/` (the canonical copy lives in the author's `~/.claude/skills/`) | Acceptance-test-driven outer loop |
| `grill-with-docs` (`grilling` + `domain-modeling`) | [mattpocock/skills](https://github.com/mattpocock/skills) v1.3.1 | MIT | Referenced: `mattpocock-skills` plugin enabled in `.claude/settings.json` | Requirements interview, writing `GLOSSARY.md` and `docs/adr/` |
| `tdd` | [mattpocock/skills](https://github.com/mattpocock/skills) v1.3.1 | MIT | Referenced, as above | Inner red / green / refactor loop |
| `writing-for-agents` | [mattpocock/skills](https://github.com/mattpocock/skills) v1.3.1 | MIT | Referenced, as above | Writing the `atdd` skill |

| Plugin | Source | Licence | How it's included | Used for |
|---|---|---|---|---|
| `ruby-lsp` | Anthropic's official plugin marketplace, wrapping [Shopify's Ruby LSP](https://github.com/Shopify/ruby-lsp) | Apache 2.0 (plugin) | Referenced: enabled in `.claude/settings.json`, with the `ruby-lsp` gem in the Gemfile | Live diagnostics and RuboCop warnings while the agent edits |

When you open the repo in Claude Code, it offers to install the referenced plugins.

Ruby best practice is enforced by RuboCop (with `rubocop-rspec`) rather than by a skill. A linter applies the community style guide deterministically, and no Ruby style skill from a source we trusted was available.
