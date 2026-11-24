Feature: Start a claim

  Scenario: Starting a claim opens step 2 with its reference
    Given the API has no claims
    When the app starts
    And I start a claim at {'N1 Bellville off-ramp'} as a {'Collision with another vehicle'}
    Then I see {'AS-7K3QXM'} text
    And I see {'Step 2 of 5'} text

  Scenario: Reopening the app opens the current claim
    Given the app remembers a draft claim {'AS-7K3QXM'}
    When the app starts
    Then I see {'AS-7K3QXM'} text

  Scenario: Starting a new claim leaves the old one
    Given the app remembers a draft claim {'AS-7K3QXM'}
    When the app starts
    And I tap {'Start a new claim'}
    Then I see {'Step 1 of 5'} text
    And the API received no delete

  Scenario: No signal keeps what I typed
    Given the API cannot be reached
    When the app starts
    And I start a claim at {'N1 Bellville off-ramp'} as a {'Hit and run'}
    Then I see {'The server could not be reached'} text
    And I see {'N1 Bellville off-ramp'} text

  Scenario: Back returns to the previous step
    Given the app remembers a draft claim {'AS-7K3QXM'}
    When the app starts
    And I tap {'Next'}
    And I tap {'Back'}
    Then I see {'Step 2 of 5'} text

  Scenario: A remembered claim that is gone lets me start a new one
    Given the app remembers a draft claim {'AS-7K3QXM'}
    And the API no longer has the remembered claim
    When the app starts
    And I tap {'Start a new claim'}
    Then I see {'Step 1 of 5'} text
