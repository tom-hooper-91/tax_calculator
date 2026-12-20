# frozen_string_literal: true

module TaxCalculator
  # Command-line entry point: bin/tax_calculator <income>
  class Cli
    def initialize(out: $stdout, rates_source: RatesSource.load)
      @out = out
      @rates_source = rates_source
    end

    def run(argv)
      taxable_income = Income.taxable_income(argv.fetch(0))
      schedule = @rates_source.schedule(jurisdiction: 'nz')

      @out.puts EstimateReport.new(schedule.estimate(taxable_income))
      0
    end
  end
end
