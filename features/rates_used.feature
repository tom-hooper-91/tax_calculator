Feature: The tax estimate states which rates it used
  Tax rates change over time, so leads and support teams need to see which
  jurisdiction and tax year an estimate is based on.

  Scenario: The estimate uses the current NZ rates
    Given an income of $50,000
    When I estimate the tax
    Then the estimate uses NZ rates for the 2025/26 tax year
