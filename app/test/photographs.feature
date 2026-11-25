Feature: Photographs

  Scenario: A photograph is saved and the driver is asked for more
    Given the photograph question
    And the phone has a photograph
    When I tap {'Add photograph'}
    Then I see {'Any more photographs?'} with {'Yes, add one'} and {'No, continue'}

  Scenario: A refused photograph shows the reason
    Given the photograph question
    And the phone has a photograph
    And the API refuses photographs with {'only JPEG and PNG photographs are accepted'}
    When I tap {'Add photograph'}
    Then I see that text

  Scenario: Skip moves past the photographs
    Given the photograph question
    When I tap {'Skip'}
    Then I see {'Any more photographs?'} with {'Yes, add one'} and {'No, continue'}
    When I tap {'No, continue'}
    Then I see {"What is the witness's name?"} text

  Scenario: A second tap while the picker is open opens no second picker
    Given the photograph question
    And the photo picker has not answered yet
    When I tap {'Add photograph'}
    And I tap {'Add photograph'}
    Then the picker was opened once
