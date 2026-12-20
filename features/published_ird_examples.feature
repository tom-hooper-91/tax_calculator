Feature: Tax to pay on the published IRD examples
  Leads and support teams need tax estimates that match IRD's published examples.

  Scenario Outline: Tax to pay matches IRD
    Given an income of <income>
    When I estimate the tax
    Then the tax to pay is <tax to pay>

    Examples:
      | income   | tax to pay |
      | $10,000  | $1,050.00  |
      | $35,000  | $5,033.00  |
      | $100,000 | $22,877.50 |
      | $220,000 | $64,877.50 |
