# frozen_string_literal: true

# What a protocol driver hands back to the DSL, whatever the channel: either
# the estimate the user was shown, in domain values, or a refusal with the
# message the user saw.
module Results
  Estimate = Data.define(:jurisdiction, :tax_year, :taxable_income, :tax_breakdown, :effective_rate, :tax_to_pay)
  BreakdownLine = Data.define(:tax_bracket, :tax_rate, :income_in_bracket, :tax)
  Refusal = Data.define(:message)
end
