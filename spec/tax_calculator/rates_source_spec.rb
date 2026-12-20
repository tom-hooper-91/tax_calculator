# frozen_string_literal: true

RSpec.describe TaxCalculator::RatesSource do
  def source_with(brackets, rounding: 'truncate')
    described_class.new('nz' => { 'rounding' => rounding, 'tax_years' => { '2025/26' => brackets } })
  end

  def bracket(upper_limit, rate)
    { 'upper_limit' => upper_limit, 'rate' => rate }
  end

  describe 'the shipped config' do
    subject(:schedule) { described_class.load.schedule(jurisdiction: 'nz') }

    it 'defaults to the latest NZ tax year' do
      expect(schedule.tax_year).to eq '2025/26'
    end

    it 'loads the five IRD brackets' do
      expect(schedule.brackets.map { |b| [b.lower_limit, b.upper_limit, b.rate.to_s('F')] }).to eq [
        [0, 15_600, '10.5'], [15_600, 53_500, '17.5'], [53_500, 78_100, '30.0'],
        [78_100, 180_000, '33.0'], [180_000, nil, '39.0']
      ]
    end
  end

  it 'rejects an unknown jurisdiction' do
    expect { described_class.load.schedule(jurisdiction: 'xx') }
      .to raise_error(TaxCalculator::InvalidRatesError, /jurisdiction xx/)
  end

  it 'rejects an unknown tax year' do
    expect { described_class.load.schedule(jurisdiction: 'nz', tax_year: '1999/00') }
      .to raise_error(TaxCalculator::InvalidRatesError, /tax year 1999/)
  end

  describe 'validation' do
    {
      'an open-ended bracket before the last' => [[nil, '10'], [100, '20']],
      'a last bracket with an upper limit' => [[100, '10'], [200, '20']],
      'upper limits that do not ascend' => [[100, '10'], [100, '20'], [nil, '30']],
      'a rate above 100%' => [[100, '10'], [nil, '101']],
      'a negative rate' => [[100, '-1'], [nil, '10']],
      'no brackets' => []
    }.each do |problem, rows|
      it "rejects #{problem}" do
        source = source_with(rows.map { |upper_limit, rate| bracket(upper_limit, rate) })

        expect { source.schedule(jurisdiction: 'nz') }.to raise_error(TaxCalculator::InvalidRatesError)
      end
    end

    it 'rejects a bracket without a rate' do
      source = source_with([{ 'upper_limit' => nil }])

      expect { source.schedule(jurisdiction: 'nz') }.to raise_error(TaxCalculator::InvalidRatesError, /rate/)
    end

    it 'rejects a jurisdiction without tax years' do
      source = described_class.new('nz' => { 'rounding' => 'truncate' })

      expect { source.schedule(jurisdiction: 'nz') }.to raise_error(TaxCalculator::InvalidRatesError, /tax years/)
    end

    it 'rejects an unknown rounding rule' do
      source = source_with([bracket(nil, '10')], rounding: 'bankers')

      expect { source.schedule(jurisdiction: 'nz') }.to raise_error(TaxCalculator::InvalidRatesError, /rounding/)
    end
  end
end
