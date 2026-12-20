# frozen_string_literal: true

RSpec.describe TaxCalculator::EstimateReport do
  def report_for(taxable_income)
    schedule = TaxCalculator::RatesSource.load.schedule(jurisdiction: 'nz', tax_year: '2025/26')
    described_class.new(schedule.estimate(taxable_income)).to_s
  end

  it 'labels brackets in IRD\'s wording, including the open-ended top bracket' do
    report = report_for(220_000)

    expect(report).to include('$0 – $15,600', '$15,601 – $53,500', '$78,101 – $180,000', '$180,001 and over')
  end

  it 'leaves out brackets the income does not reach' do
    expect(report_for(35_000)).not_to include('$53,501')
  end

  it 'shows each bracket\'s rate, income in bracket and tax' do
    expect(report_for(35_000)).to match(/\$15,601 – \$53,500\s+17\.5%\s+\$19,400\.00\s+\$3,395\.00/)
  end

  it 'shows the effective rate to two decimal places' do
    expect(report_for(35_000)).to include('Effective rate   14.38%')
  end

  it 'rounds the effective rate half up for display' do
    expect(report_for(220_000)).to include('Effective rate   29.49%') # exact: 29.4897…%
  end

  it 'shows a zero effective rate for no income' do
    expect(report_for(0)).to include('Effective rate   0.00%')
  end
end
