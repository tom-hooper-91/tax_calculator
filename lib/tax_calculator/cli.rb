# frozen_string_literal: true

module TaxCalculator
  # Command-line entry point: bin/tax_calculator <income>
  class Cli
    def initialize(out: $stdout, rates_source: RatesSource.load)
      @out = out
      @rates_source = rates_source
    end

    def run(argv)
      taxable_income = Integer(argv.fetch(0).delete('$,'))
      schedule = @rates_source.schedule(jurisdiction: 'nz')

      @out.puts "Tax estimate (#{schedule.jurisdiction.upcase}, #{schedule.tax_year} tax year rates)"
      @out.puts
      @out.puts "Tax to pay       #{Money.display(schedule.tax_to_pay(taxable_income))}"
      0
    end
  end
end
