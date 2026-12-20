# Tax rates as validated config, keyed by jurisdiction and tax year

Tax brackets and rates live in `config/tax_rates.yml`, keyed by jurisdiction and then by tax year. Each jurisdiction also carries its rounding rule; a currency is added when a second jurisdiction needs one. Only NZ, 2025/26 onwards, is populated. The file is validated on load (brackets ascending and contiguous, only the last one open-ended, rates between 0 and 100%), so a typo fails loudly rather than producing a wrong tax figure. The calculator reads rates through a small rates source, never the file directly, so the storage can change later (database, admin UI, an official API) without touching the calculation. Every tax estimate states the jurisdiction and tax year whose rates it used.

## Why keyed by tax year, not by date

Annual tax uses one set of rates per tax year, even when thresholds change mid-year. When NZ thresholds changed on 31 July 2024, 2024/25 was assessed on averaged annual rates set by the Taxation (Annual Rates for 2024–25, Emergency Response, and Remedial Measures) Act 2025.

## Considered options

- **Constant in code:** cheapest, and the rates-source seam would still allow change. Rejected because rates change every few years and are data, not behaviour; a config file makes the yearly change a reviewable data diff.
- **Pulled live from IRD:** there is no public rates API. IRD Gateway Services require organisational registration and offer no income-tax-rate endpoint, and scraping ird.govt.nz would break silently. Rates are legislated and change rarely, with months of notice, so a manual update is the safer and cheaper source of truth.

## Consequences

- A second jurisdiction whose income tax is purely bracketed (e.g. Australia's core income tax) needs only data.
- Rules that brackets cannot express are out of scope and need jurisdiction-specific calculation logic in future: the UK personal allowance taper (brackets depend on income), Australia's Medicare levy, Scotland's separate bands.
