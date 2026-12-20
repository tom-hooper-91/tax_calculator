# frozen_string_literal: true

# Wires the four acceptance layers together:
#   executable specifications (spec/acceptance/*_spec.rb)
#   -> DSL (spec/acceptance/dsl/)
#   -> protocol driver (spec/acceptance/drivers/)
#   -> system under test (bin/tax_calculator, run as a separate process)
#
# Specs call only DSL methods, so they never mention the CLI.

require_relative 'dsl/tax_estimation_dsl'
require_relative 'drivers/cli_driver'

RSpec.configure do |config|
  config.define_derived_metadata(file_path: %r{/spec/acceptance/}) do |metadata|
    metadata[:type] = :acceptance
  end
  config.include TaxEstimationDsl, type: :acceptance
end
