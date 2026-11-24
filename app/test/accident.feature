Feature: Accident questions

  Scenario: The claim is created at the third accident question
    Given the API has no claims
    When I answer where with {'N1 Bellville off-ramp'} and choose {'Hit and run'}
    Then the API received one claim creation
    And I see {'AS-7K3QXM'} text

  Scenario: Nothing is saved before the third question
    Given a new journey
    When I answer when and where
    Then the API received no request

  Scenario: Next stays off until the location is typed
    Given the where question
    When nothing is typed
    Then Next is off

  Scenario: The third accident question leads to the vehicle
    Given the API has no claims
    When I answer where with {'N1 Bellville off-ramp'} and choose {'Hit and run'}
    Then I see {'What is the registration?'} text

  Scenario: No signal keeps what I typed
    Given the API cannot be reached
    When I answer all three questions
    Then I see {'The server could not be reached'} text
    And after Back I see {'N1 Bellville off-ramp'}
