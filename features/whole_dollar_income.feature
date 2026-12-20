Feature: Tax is worked out on whole dollars of income
  IRD applies tax rates to each whole dollar of taxable income, so any cents
  in an income are dropped before the tax is worked out.

  Scenario: Cents are dropped from the income
    Given an income of $100,000.99
    When I estimate the tax
    Then the taxable income is $100,000.00
    And the tax to pay is $22,877.50
