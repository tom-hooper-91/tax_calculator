# frozen_string_literal: true

RSpec.describe TaxCalculator::TaxEstimate do
  let(:schedule) { TaxCalculator::RatesSource.load.schedule(jurisdiction: 'nz', tax_year: '2025/26') }

  describe '#effective_rate' do
    {
      0 => '0',
      35_000 => '14.38', # 5,033.00 / 35,000 = 14.38%
      15_603 => '10.5', # 1,638.52 / 15,603 = 10.50093…%
      220_000 => '29.49' # 64,877.50 / 220,000 = 29.4897…%, rounded half up
    }.each do |taxable_income, expected|
      it "is #{expected}% on $#{taxable_income}" do
        expect(schedule.estimate(taxable_income).effective_rate).to eq BigDecimal(expected)
      end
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
