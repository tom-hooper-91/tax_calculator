Feature: The tax estimate explains itself
  Leads and support teams need to see how the tax to pay was worked out,
  bracket by bracket, and what share of the income it amounts to.

  Scenario: An income reaching two tax brackets
    Given an income of $35,000
    When I estimate the tax
    Then the tax breakdown is:
      | tax bracket       | tax rate | income in bracket | tax       |
      | $0 – $15,600      | 10.5%    | $15,600.00        | $1,638.00 |
      | $15,601 – $53,500 | 17.5%    | $19,400.00        | $3,395.00 |
    And the effective rate is 14.38%
