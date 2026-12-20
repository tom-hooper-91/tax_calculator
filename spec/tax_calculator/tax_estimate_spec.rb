# frozen_string_literal: true

RSpec.describe TaxCalculator::TaxEstimate do
  let(:schedule) { TaxCalculator::RatesSource.load.schedule(jurisdiction: 'nz', tax_year: '2025/26') }

  describe '#effective_rate' do
    it 'is zero for no income' do
      expect(schedule.estimate(0).effective_rate).to eq 0
    end

    it 'is the tax to pay as an exact percentage of taxable income' do
      expect(schedule.estimate(35_000).effective_rate).to eq BigDecimal('14.38') # 5,033.00 / 35,000
    end

    it 'is not rounded: rounding is left to the display' do
      expect(schedule.estimate(220_000).effective_rate).to eq BigDecimal('64877.50') * 100 / 220_000 # 29.4897…
    end
  end

  describe 'the tax breakdown' do
    subject(:breakdown) { schedule.estimate(100_000).tax_breakdown }

    it 'has a line for each bracket the income reaches' do
      expect(breakdown.map { |line| line.tax_bracket.upper_limit }).to eq [15_600, 53_500, 78_100, 180_000]
    end

    it 'adds up to the tax to pay' do
      expect(breakdown.sum(&:tax)).to eq schedule.tax_to_pay(100_000)
    end
  end
end
