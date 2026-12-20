# frozen_string_literal: true

# Glue between the Gherkin specifications and the DSL: each step is one DSL
# call, with no logic of its own.

Given('an income of {money}') do |income|
  @income = income
end

Given('an income of {string}') do |income|
  @income = income
end

When('I estimate the tax') do
  estimate_tax(income: @income)
end

Then('the tax to pay is {money}') do |tax_to_pay|
  confirm_tax_to_pay(tax_to_pay)
end

Then('the estimate uses {word} rates for the {tax_year} tax year') do |jurisdiction, tax_year|
  confirm_rates_used(jurisdiction: jurisdiction, tax_year: tax_year)
end

Then('the tax breakdown is:') do |table|
  confirm_tax_breakdown(table.hashes)
end

Then('the effective rate is {percentage}') do |effective_rate|
  confirm_effective_rate(effective_rate)
end

Then('the taxable income is {money}') do |taxable_income|
  confirm_taxable_income(taxable_income)
end

Then('the estimate is refused because the income is not valid') do
  confirm_refused_as_invalid_income
end
