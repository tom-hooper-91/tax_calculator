# How IRD rounds income tax for individuals

Researched 2026-12-21. Primary sources only (ird.govt.nz, legislation.govt.nz).

**Verified 2026-12-21:** every payroll-spec quote below was checked against text extracted from the PDF (v0.8, dated 9 December 2026, covering 1 April 2027 to 31 March 2028). The §4.2 quotes are on p.23, and the spec's bracket table matches the rates used here. The legislation and IR3G quotes have not been re-checked.

## Answer

No IRD document or Act we found uses banker's rounding (round-half-to-even), and no IRD rule we found rounds tax half up. "Banker's rounding" is a general numeric term, not an NZ tax rule. Wherever IRD states a rule (in the payroll specification), it **truncates**: income goes to whole dollars ("DROP CENTS … no rounding required"), intermediate tax is left unrounded ("Do not round this figure"), and the deduction is truncated to whole cents ("do not round up or down"). The Income Tax Act applies the rates "for each dollar" of taxable income, which fits whole-dollar income. But no primary source states how the *annual* tax figure (e.g. $1,638.525 on $15,603) is rounded. **Recommendation for the calculator:** (1) drop cents from income before applying brackets; (2) do the bracket maths in exact decimal (BigDecimal/Rational, no rounding); (3) truncate the final tax to whole cents (toward zero; tax is never negative here). Record (3) as an assumption in an ADR. It copies IRD's payroll convention because there is no annual-assessment rule.

## 1. Rounding income before tax is applied

- **Payroll (explicit):** the first step of the PAYE calculation for M/M SL tax codes annualises pay and then says "DROP CENTS to truncate to whole dollar - no rounding required". Source: IRD, *Payroll Calculations & Business Rules Specification, 1 April 2027 to 31 March 2028* (dated 9 Dec 2026, draft), §4.2, p.23. https://www.ird.govt.nz/-/media/project/ir/home/documents/digital-service-providers/software-providers/payroll-calculations-business-rules-specifications/payroll-calculations-and-business-rules-specification.pdf (listed at https://www.ird.govt.nz/digital-service-providers/services-catalogue/returns-and-information/payday-filing/payroll-calculations-and-business-rules)
  - The same spec says "Truncate pay period amount to whole dollars, $457.89 becomes $457" (e.g. pp.11, 41ff) and "Drop cents from the grossed-up amount (truncate to whole dollars)" for extra pays.
- **Annual liability (legislation):** Income Tax Act 2007, Schedule 1, Part A, clause 1 (version as at 4 Sep 2026) defines "*taxable income* means the number of dollars in the person's taxable income". It also says: "Find the range in the second column for each dollar in the person's taxable income, and apply the relevant rate for the dollar in the third column." The table's ranges are whole dollars ($0 – $15,600; $15,601 – $53,500; …). https://www.legislation.govt.nz/act/public/2007/97/en/latest/ (Schedule 1)
  - *Interpretation, not stated in the text:* rates apply per whole dollar, which fits income in whole dollars. The clause has no explicit "ignore cents" sentence.
- IRD's rates page also frames the brackets as "For each dollar of income". https://www.ird.govt.nz/income-tax/income-tax-for-individuals/tax-codes-and-tax-rates-for-individuals/tax-rates-for-individuals

## 2. PAYE per-pay-period deductions (explicit rules)

From the same payroll spec, §4.2 (p.23):
- Step 3, tax on annual income (17.5% band: "multiply annual income by 17.5% and subtract $1092.00"): "Do not round this figure."
- Steps 4–5 (ACC earners' levy, total annual amount): "Do not round this figure."
- Step 6.1: "Truncate amounts to whole cents e.g. $75.678 becomes $75.67."
- Step 7.1: "Truncate figures to whole cents e.g. $327.903333 becomes $327.90."
- Elsewhere in the spec: payroll-giving credits: "The amount is truncated to whole cents i.e. calculate to 2 decimal places, do not round up or down." (§ on Payroll Giving, ~p.75). Schedular/WT payments: "truncate the tax amount to whole dollars and cents" (~p.70). FBT: "The tax amount is truncated to the second decimal place" (p.82).
- So with income $15,603 under PAYE, the annual tax figure $1,638.525 stays unrounded. Truncation happens only after the per-period division.

## 3. Annual income tax assessment / end-of-year calculation

- **IR3G 2026** (individual return guide), "Calculating your tax", pp.43–44: a worksheet with no rounding instruction. "Subtract Box 2 from Box 1… Multiply Box 3 by Box 4. Print the answer in Box 5… Add Box 5 and Box 6." Bands: "$15,601 to $53,500 | $15,600 | .1750 | $1,638.00". https://www.ird.govt.nz/-/media/project/ir/home/documents/forms-and-guides/ir1---ir99/ir3g/ir3g-2026.pdf
- **Income Tax Act 2007:** we searched the whole Act for "rounded", "truncated", "nearest cent", "whole dollar" and "cents". The only truncation rules are for *provisional tax* (e.g. "An instalment calculated under this section is truncated to whole dollars, for example $10.98 equals $10."; "An amount of residual income tax calculated under this section is truncated to whole dollars"). Rounding rules elsewhere cover depreciation rates and abatements. **None covers tax on an individual's taxable income.**
- **Tax Administration Act 1994** (version as at 1 Oct 2026): the same search found only one rounding provision, about tax-rate elections ("rounding the figure up or down to the nearest rate specified in Schedule 11 or 12"). **None covers assessments.** https://www.legislation.govt.nz/act/public/1994/166/en/latest/

## Open questions / not found

- **No primary source says how IRD rounds the annual tax figure** on an individual assessment when it has a fraction of a cent. We have not inferred one. The truncate-to-cents recommendation is an assumption based on the payroll spec.
- No IRD source we found mentions banker's rounding / round-half-to-even. Some payroll vendors say they use it themselves, but that is their own choice (secondary source; not cited as evidence).
- We could not render the IR3 form images to check whether Box 32 (taxable income) has preprinted "00" cents. The IR3G worksheet's Box 1 text extraction shows "1 00", which may mean whole dollars. Unverified.
- The payroll spec cited is the 2027–28 draft, the version IRD currently publishes. Its brackets match the ones used here. Earlier years' specs were not checked.
- IRD's online tax calculator has no published documentation of its rounding method (not found).
