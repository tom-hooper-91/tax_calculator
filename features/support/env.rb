# frozen_string_literal: true

# Wires the four acceptance layers together:
#   specifications (features/*.feature, Gherkin)
#   -> step definitions (features/step_definitions/, thin glue)
#   -> DSL (features/support/dsl/)
#   -> protocol driver (features/support/drivers/), returning Results
#   -> system under test (bin/tax_calculator, run as a separate process)

require 'rspec/expectations'
require_relative 'dsl/tax_estimation_dsl'
require_relative 'drivers/cli_driver'

World(RSpec::Matchers)
World(TaxEstimationDsl)

# The channel the specifications run against: DRIVER=cli (the default) runs
# them against the command line. A web driver would be added here, and every
# specification and the DSL would run against it unchanged.
PROTOCOL_DRIVERS = { 'cli' => CliDriver }.freeze

Before do
  self.protocol_driver = PROTOCOL_DRIVERS.fetch(ENV.fetch('DRIVER', 'cli')).new
end

ParameterType(
  name: 'money',
  regexp: /\$[\d,]+(?:\.\d{2})?/,
  transformer: ->(amount) { amount }
)

ParameterType(
  name: 'tax_year',
  regexp: %r{\d{4}/\d{2}},
  transformer: ->(tax_year) { tax_year }
)

ParameterType(
  name: 'percentage',
  regexp: /[\d.]+%/,
  transformer: ->(percentage) { percentage }
)
