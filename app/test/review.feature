Feature: Review claim

  Scenario: The confirm block has the declaration
    Given a complete draft claim on step {5}
    Then I see the tick box {'I confirm these details are accurate to the best of my knowledge.'} unticked

  Scenario Outline: Generate stays off until the claim is ready
    Given a draft claim missing {'<missing>'} on step 5
    When the box is {'<ticked>'}
    Then {'Generate PDF claim pack'} is off
    And I see {'<line>'} text

    Examples:
      | missing           | ticked     | line                             |
      | the policy number | ticked     | Missing: the policy number       |
      | nothing missing   | not ticked | Tick the declaration to continue |

  Scenario: Generate moves the claim to Ready
    Given a complete draft claim on step {5}
    When I tick the declaration
    And I tap {'Generate PDF claim pack'}
    Then the API holds the claim as ready
    And I see {'Ready to submit'} text
