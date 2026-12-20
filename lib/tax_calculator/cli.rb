# frozen_string_literal: true

module TaxCalculator
  # Command-line entry point: bin/tax_calculator <income>
  # Prints the tax estimate and exits 0, or prints an error and exits 1.
  class Cli
    USAGE = 'Usage: bin/tax_calculator <income>   e.g. bin/tax_calculator 100000'

    def initialize(out: $stdout, err: $stderr, rates_source: RatesSource.load)
      @out = out
      @err = err
      @rates_source = rates_source
    end

    def run(argv)
      return fail_with(USAGE) unless argv.size == 1

      taxable_income = Income.taxable_income(argv.first)
      schedule = @rates_source.schedule(jurisdiction: 'nz')
      @out.puts EstimateReport.new(schedule.estimate(taxable_income))
      0
    rescue InvalidIncomeError => e
      fail_with("Error: #{e.message}")
    end

    private

    def fail_with(message)
      @err.puts message
      1
    end
  end
end
