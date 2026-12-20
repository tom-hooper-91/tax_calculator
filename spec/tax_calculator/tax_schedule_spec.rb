# frozen_string_literal: true

RSpec.describe TaxCalculator::TaxSchedule do
  subject(:schedule) { TaxCalculator::RatesSource.load.schedule(jurisdiction: 'nz', tax_year: '2025/26') }

  def tax_to_pay(taxable_income)
    schedule.tax_to_pay(taxable_income)
  end

  it 'charges no tax on no income' do
    expect(tax_to_pay(0)).to eq BigDecimal('0')
  end

  describe 'at every bracket edge' do
    {
      15_600 => '1638.00',
      15_601 => '1638.17',
      53_500 => '8270.50',
      53_501 => '8270.80',
      78_100 => '15650.50',
      78_101 => '15650.83',
      180_000 => '49277.50',
      180_001 => '49277.89'
    }.each do |taxable_income, expected|
      it "is $#{expected} on $#{taxable_income}" do
        expect(tax_to_pay(taxable_income)).to eq BigDecimal(expected)
      end
    end
  end

  it 'truncates fractions of a cent rather than rounding (ADR 0003)' do
    expect(tax_to_pay(15_603)).to eq BigDecimal('1638.52') # exact: 1638.525
  end

  # IRD's payroll specification (section 4.2, step 3) gives a shortcut formula per
  # bracket. It is derived independently of our bracket-by-bracket sum, so
  # agreement across a wide range of incomes cross-checks the calculation.
  describe 'agreement with IRD\'s shortcut formulas' do
    # [up to and including this income, multiply by, then subtract]
    let(:ird_shortcuts) do
      [
        [15_600, '0.105', '0'],
        [53_500, '0.175', '1092.00'],
        [78_100, '0.30', '7779.50'],
        [180_000, '0.33', '10122.50'],
        [Float::INFINITY, '0.39', '20922.50']
      ]
    end

    def ird_shortcut(income)
      _, multiplier, subtract = ird_shortcuts.find { |upper_limit, *| income <= upper_limit }
      ((income * BigDecimal(multiplier)) - BigDecimal(subtract)).truncate(2)
    end

    it 'matches for incomes from $0 to $400,000' do
      incomes = (0..400_000).step(997).to_a + [15_600, 15_601, 53_500, 53_501, 78_100, 78_101, 180_000, 180_001]

      mismatches = incomes.reject { |income| tax_to_pay(income) == ird_shortcut(income) }

      expect(mismatches).to be_empty
    end
  end
end
