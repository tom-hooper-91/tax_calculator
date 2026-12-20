# frozen_string_literal: true

# What a protocol driver hands back to the DSL, whatever the channel: either
# a tax estimate in domain values, or a refusal with the message the user saw.
module Results
  TaxEstimate = Data.define(:jurisdiction, :tax_year, :taxable_income, :tax_breakdown, :effective_rate, :tax_to_pay)
  Refusal = Data.define(:message)
end
