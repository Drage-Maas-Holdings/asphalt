Feature: Vehicles and people

  Scenario: A vehicle is added through its form
    Given a draft claim on step 2
    When I tap {'Add vehicle or person'}
    And I tap {'Vehicle'}
    And I enter {'CA 123-456'} as the registration
    And I enter {'Toyota Corolla'} as the make and model
    And I tap {'Save'}
    Then I see {'Your vehicle'} text
    And I see {'CA 123-456'} text
    And the API stored the vehicle {'CA 123-456'} with make and model {'Toyota Corolla'}

  Scenario: A person is added through their form
    Given a draft claim on step 2
    When I tap {'Add vehicle or person'}
    And I tap {'Person'}
    And I choose {'Driver'}
    And I enter {'Sam Dlamini'} as the name
    And I tap {'Save'}
    Then I see {'Driver'} text
    And I see {'Sam Dlamini'} text
    And the API stored a driver named {'Sam Dlamini'} with no phone

  Scenario: Cards name the driver's vehicle and each role
    Given a draft claim on step 2 with these vehicles and people
    When step 2 opens
    Then the {'CA 123-456'} card reads {'Your vehicle'}
    And the {'GP 987-654'} card reads {'Other vehicle'}
    And I see {'Driver'} text
    And I see {'Passenger'} text
    And I don't see {'Lee Naidoo'}
    And the text under {'Add vehicle or person'} starts with the information icon

  Scenario: A failed save keeps the form
    Given a draft claim on step 2 and the API cannot be reached
    When I tap {'Add vehicle or person'}
    And I tap {'Vehicle'}
    And I enter {'CA 123-456'} as the registration
    And I enter {'Toyota Corolla'} as the make and model
    And I tap {'Save'}
    Then I see {'The server could not be reached'} text
    And the form holds {'CA 123-456'} as the registration
