# Truncate income to whole dollars and tax to whole cents

Cents are dropped from income before the tax brackets are applied, the tax is calculated exactly with no rounding along the way, and the tax to pay is truncated (not rounded) to whole cents. For $15,603 the exact tax is $1,638.525, so the tax to pay is $1,638.52, not $1,638.53.

No IRD source states how fractions of a cent are handled in an individual's annual tax (see [`docs/research/ird-tax-rounding.md`](../research/ird-tax-rounding.md)). IRD's payroll specification is the only place it states rules, and it truncates at every step: "DROP CENTS to truncate to whole dollar - no rounding required" and "Truncate amounts to whole cents". The Income Tax Act applies rates "for each dollar" of taxable income. We follow that convention rather than inventing one.

## Considered options

- **Round half up:** the everyday expectation, and Ruby BigDecimal's default. Rejected because IRD never uses it.
- **Banker's rounding (round half to even):** C#'s `Math.Round` default. No IRD source mentions it.

## Consequences

Income entered with cents is accepted, but the tax estimate shows the whole-dollar taxable income it was calculated on. This is NZ's rounding rule, held in NZ's jurisdiction config (ADR 0004); other jurisdictions declare their own. If IRD confirms a different rule for annual assessments, the change is confined to that one place.
