# frozen_string_literal: true

# Wires the four acceptance layers together:
#   specifications (features/*.feature, Gherkin)
#   -> step definitions (features/step_definitions/, thin glue)
#   -> DSL (features/support/dsl/)
#   -> protocol driver (features/support/drivers/)
#   -> system under test (bin/tax_calculator, run as a separate process)

require 'rspec/expectations'
require_relative 'dsl/tax_estimation_dsl'
require_relative 'drivers/cli_driver'

World(RSpec::Matchers)
World(TaxEstimationDsl)

ParameterType(
  name: 'money',
  regexp: /\$[\d,]+(?:\.\d{2})?/,
  transformer: ->(amount) { amount }
)
