# frozen_string_literal: true

require_relative 'acceptance_helper'

RSpec.describe 'Tax to pay on the published IRD examples' do
  [
    { income: '10,000', tax_to_pay: '1,050.00' },
    { income: '35,000', tax_to_pay: '5,033.00' },
    { income: '100,000', tax_to_pay: '22,877.50' },
    { income: '220,000', tax_to_pay: '64,877.50' }
  ].each do |example|
    it "is $#{example[:tax_to_pay]} on an income of $#{example[:income]}" do
      estimate_tax(income: example[:income])

      confirm_tax_to_pay(example[:tax_to_pay])
    end
  end
end
