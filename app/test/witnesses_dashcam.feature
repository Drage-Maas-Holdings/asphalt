Feature: Witnesses and dashcam references

  Scenario: A witness is saved and the driver is asked about another
    Given the witness question
    When I answer {'Lee Naidoo'} on the witness question
    Then the API stored the witness {'Lee Naidoo'}
    And I see {'Anyone else?'} with {'Yes, add one'} and {'No, continue'}

  Scenario: A dashcam reference is saved and the driver is asked about another
    Given the dashcam question
    When I answer {'SD card in the glovebox'} on the dashcam question
    Then the API stored the dashcam reference {'SD card in the glovebox'}
    And I see {'Anyone else?'} with {'Yes, add one'} and {'No, continue'}

  Scenario: Skip moves past the witnesses and the dashcam
    Given the witness question
    When I tap {'Skip'}
    Then I see {'Anyone else?'} with {'Yes, add one'} and {'No, continue'}
    When I tap {'No, continue'}
    Then I see {'Where is the dashcam footage kept?'} text
    When I tap {'Skip'}
    Then I see {'Anyone else?'} with {'Yes, add one'} and {'No, continue'}
    When I tap {'No, continue'}
    Then I see {'What is the police case number?'} text
