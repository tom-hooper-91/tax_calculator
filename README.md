# NZ Income Tax Calculator

A command-line tool that estimates NZ income tax for an individual, using IRD's progressive tax brackets. It shows the tax to pay, how each bracket contributes, and the effective rate, so leads and support teams can explain the figure as well as quote it.

## Setup

Requires Ruby (version in [`.ruby-version`](.ruby-version)) and Bundler.

```bash
bundle install
```

## Usage

Pass any income. `100000`, `100,000`, `$100,000` and `$100,000.50` all work.

```
$ bin/tax_calculator 100000
Tax estimate (NZ, 2025/26 tax year rates)

Taxable income   $100,000.00

Bracket                Rate   Income in bracket          Tax
$0 – $15,600          10.5%          $15,600.00    $1,638.00
$15,601 – $53,500     17.5%          $37,900.00    $6,632.50
$53,501 – $78,100     30.0%          $24,600.00    $7,380.00
$78,101 – $180,000    33.0%          $21,900.00    $7,227.00

Tax to pay       $22,877.50
Effective rate   22.88%
```

Invalid input is refused with a clear message and exit code 1:

```
$ bin/tax_calculator 100k
Error: "100k" is not a valid income. Enter an amount like 100000 or $100,000.50
```

## Tests

```bash
bundle exec cucumber    # acceptance specifications (Gherkin), run against the real CLI
bundle exec rspec       # unit tests
bundle exec rubocop     # lint
```

| Suite | What it covers |
|---|---|
| **Acceptance** ([`features/`](features/)) | The five behaviours a user would name: IRD's published examples, the rates used, the tax breakdown and effective rate, cents dropped from income, invalid income refused. Written in Gherkin, so they read as plain English. |
| **Unit** ([`spec/`](spec/)) | Every bracket edge, truncation of fractions of a cent, each accepted and rejected income format, config validation, report formatting, and an independent cross-check against IRD's payroll shortcut formulas for incomes from $0 to $400,000. |

CI runs `lint`, `test` (unit) and `acceptance` as separate checks on every pull request.

## How the tax is calculated

- **Each bracket taxes only its own slice of income.** For $100,000: 10.5% of the first $15,600, 17.5% of the next $37,900, and so on.
- **Cents are dropped from income** before the brackets are applied, and the tax to pay is **truncated to whole cents**, not rounded. This follows IRD's own published convention ([ADR 0003](docs/adr/0003-truncate-to-whole-dollars-and-cents.md), [research](docs/research/ird-tax-rounding.md)).
- **Money is exact:** `BigDecimal` throughout and no floats, so there are no binary rounding errors. The only rounding is one deliberate step at the end.
- **Rates are data, not code.** They live in [`config/tax_rates.yml`](config/tax_rates.yml), keyed by jurisdiction and tax year, and are checked when loaded so a typo fails loudly ([ADR 0004](docs/adr/0004-tax-rates-as-validated-config.md)). Each estimate says which rates it used.

## Code layout

```
bin/tax_calculator          CLI entry point
lib/tax_calculator/
  income.rb                 parses and validates the typed income, drops cents
  rates_source.rb           loads and checks config/tax_rates.yml
  rounding.rb               rounding rules by name (NZ: truncate to whole cents)
  tax_schedule.rb           one jurisdiction's brackets for one tax year; builds the estimate
  tax_bracket.rb            income within a bracket and the tax on it
  tax_estimate.rb           the estimate: breakdown, tax to pay, effective rate
  estimate_report.rb        renders the estimate as text
  money.rb                  "$22,877.50" formatting
  cli.rb                    arguments, output, exit codes

features/                   acceptance tests in Dave Farley's four layers:
  *.feature                   1. specifications (Gherkin)
  step_definitions/              glue: one DSL call per step
  support/dsl/                2. DSL: domain vocabulary, no knowledge of the CLI
  support/drivers/            3. protocol driver: runs bin/tax_calculator as a process
  support/results.rb             what any driver returns: an estimate or a refusal
  support/env.rb                 chooses the driver (DRIVER=cli by default)
                              4. the system under test, run exactly as shipped
```

A web UI would need only a new protocol driver. Every specification and the DSL would run against it unchanged.

## Approach

1. **Requirements first, written down.** Before any code, the requirements were tested in a structured interview ("grill with docs"). The domain language is in [`GLOSSARY.md`](GLOSSARY.md), and decisions with real trade-offs are in [`docs/adr/`](docs/adr/).
2. **Claims checked against primary sources.** The rounding rule came from IRD's own publications and legislation, not assumption. The findings, and their verification against the source PDF, are in [`docs/research/ird-tax-rounding.md`](docs/research/ird-tax-rounding.md).
3. **Acceptance-test driven, Farley style.** Every behaviour started as a failing executable specification, reviewed and merged on its own before any code was written to satisfy it.

### Workflow

Each behaviour went through two pull requests, visible in the PR history:

1. **Acceptance PR** (`test(acceptance): …`): the specification and any DSL or driver changes, shown failing for the right reason. I reviewed and merged each one before implementation started.
2. **Feature PR** (`feat: …`): the change that turns the specification green, with unit tests. Merged by the agent once CI passed.

Acceptance and system changes never share a commit or a PR, so every change to the contract was reviewed on its own. Commits follow [Conventional Commits](https://www.conventionalcommits.org/).

### How AI was used

AI (Claude Code) was used throughout: for the requirements interview, research, drafting documents, and writing code. Key points where the direction changed or the output was checked:

- **Methodology:** Claude proposed plain TDD. I chose ATDD with Farley's four layers, and had Claude write a skill for it rather than install an unvetted community one. I added a human review gate: every acceptance change gets its own PR, which I merge before any implementation.
- **Rounding:** Claude recommended rounding half up. I questioned it, and research into IRD sources reversed the decision to truncation. I then had every quoted source checked against the original PDF.
- **Extensibility:** Claude proposed a hard-coded rate table. I pushed for configurable rates and support for other jurisdictions, which shaped the config design (ADR 0004).
- **Readable specifications:** on review of the first acceptance PR, I asked for Gherkin so the specs read as given / when / then.
- **Verifying the tests themselves:** each new protocol driver change was run against a throwaway fake CLI before the real one existed. This caught a regex bug that would have kept a specification red forever. A deliberate wrong rate (31% instead of 30%) was confirmed to fail both the unit and acceptance suites.
- **Corrections:** Claude stated an unverified historical tax figure, which was caught and withdrawn. Scope I judged unnecessary was cut.

The full log is in [`docs/ai-log.md`](docs/ai-log.md).

## Next steps

- **An application layer, before a second channel.** `Cli#run` currently orchestrates: it picks the jurisdiction, loads the schedule and runs the estimate, as well as handling arguments and output. A use case named after the user's goal, `EstimateTax#call(income:, jurisdiction:, tax_year:)`, would take that over and leave `Cli` as a thin adapter (argv in; report and exit code out). A web or API adapter would then reuse it, and each user behaviour would have one acceptance spec and one use case. Parsing typed text like `$100,000.50` would move to each adapter, with the use case applying the whole-dollar rule (ADR 0003). Not built yet: with one channel it would be indirection with a single caller.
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
| `atdd` | Author's personal skill, Farley's four-layer ATDD | — | Snapshot in `.claude/skills/atdd/` (the canonical copy lives in the author's `~/.claude/skills/`) | The acceptance-test-driven loop and PR review gate |
| `grill-with-docs` (`grilling` + `domain-modeling`) | [mattpocock/skills](https://github.com/mattpocock/skills) v1.3.1 | MIT | Referenced: `mattpocock-skills` plugin enabled in `.claude/settings.json` | Requirements interview, writing `GLOSSARY.md` and `docs/adr/` |
| `research` | [mattpocock/skills](https://github.com/mattpocock/skills) v1.3.1 | MIT | Referenced, as above | Primary-source research into IRD's rounding rules |
| `writing-for-agents` | [mattpocock/skills](https://github.com/mattpocock/skills) v1.3.1 | MIT | Referenced, as above | Writing the `atdd` skill |

| Plugin | Source | Licence | How it's included | Used for |
|---|---|---|---|---|
| `ruby-lsp` | Anthropic's official plugin marketplace, wrapping [Shopify's Ruby LSP](https://github.com/Shopify/ruby-lsp) | Apache 2.0 (plugin) | Referenced: enabled in `.claude/settings.json`, with the `ruby-lsp` gem in the Gemfile | Live diagnostics and RuboCop warnings for the agent while editing |

When you open the repo in Claude Code, it offers to install the referenced plugins.

Ruby best practice is enforced by RuboCop (with `rubocop-rspec`) rather than by a skill. A linter applies the community style guide deterministically, and no Ruby style skill from a source we trusted was available.
