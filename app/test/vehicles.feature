Feature: Vehicles

  Scenario: A vehicle is saved and the driver is asked about another
    Given a draft claim on the registration question
    When I answer {'CA 123-456'} and {'Toyota Corolla'}
    Then the API stored that vehicle
    And I see {'Any other vehicle?'} with {'Yes, add one'} and {'No, continue'}

  Scenario: Yes adds another vehicle
    Given the driver sees {'Any other vehicle?'}
    When I tap {'Yes, add one'}
    Then I see the registration question

  Scenario: No moves on to the people
    Given the driver sees {'Any other vehicle?'}
    When I tap {'No, continue'}
    Then I see the role question

  Scenario: Skipping an empty registration sends no vehicle
    Given the registration question
    When I tap {'Skip'}
    Then the API received no vehicle request

  Scenario: The make and model cannot be skipped after a registration
    Given the registration question
    When I type {'CA 123-456'} and tap Next
    Then I see the make and model question, I don't see {'Skip'}, and Next is off

  Scenario: Back returns to the registration
    Given the make and model question
    When I tap {'Back'}
    Then I see the registration question, and the registration question shows no {'Back'}
