# frozen_string_literal: true

# Glue between the Gherkin specifications and the DSL: each step is one DSL
# call, with no logic of its own.

Given('an income of {money}') do |income|
  @income = income
end

When('I estimate the tax') do
  estimate_tax(income: @income)
end

Then('the tax to pay is {money}') do |tax_to_pay|
  confirm_tax_to_pay(tax_to_pay)
end
