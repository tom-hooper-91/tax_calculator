Feature: Invalid income is rejected clearly
  A mistyped income must never produce a tax estimate. The user is told that
  the income they typed is not valid, so they can correct it.

  Scenario: An income that is not an amount
    Given an income of "100k"
    When I estimate the tax
    Then the estimate is refused because the income is not valid
