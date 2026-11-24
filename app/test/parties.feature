Feature: Parties

  Scenario: Added vehicles and people stay after a reopen
    Given the app remembers a draft claim {'AS-7K3QXM'}
    When the app starts
    And I tap {'Next'}
    And I add the vehicle {'CA 123-456'}
    And I add the driver {'Sam Dlamini'}
    And the app starts again
    Then I see {'CA 123-456'} text
    And I see {'Sam Dlamini'} text
