Feature: Evidence

  Scenario: A photograph from the gallery is added
    Given a draft claim on step 3
    And the phone has a photograph
    When I tap {'Add accident & damage photos'}
    And I tap {'Gallery'}
    Then the phone picked from the gallery
    And step 3 shows 1 photograph

  Scenario: Step 3 shows the upload hint and the recordings note
    Given a draft claim on step 3
    Then I see {'JPG or PNG · Up to 8 MB each'} text
    And {'Keep your original recordings'} starts with the information icon

  Scenario: The add buttons are square and sit side by side
    Given a draft claim on step 3
    Then the add buttons are square and side by side

  Scenario: A witness and a dashcam reference are added
    Given a draft claim on step 3
    When I add the witness {'Lee Naidoo'} through its form
    And I add the dashcam reference {'SD card in the glovebox'} through its form
    Then I see {'Witnesses & footage'} text
    And I see {'Lee Naidoo'} text
    And I see {'SD card in the glovebox'} text
    And the API stored a witness {'Lee Naidoo'} and the dashcam reference {'SD card in the glovebox'}

  Scenario: A second tap while the picker is open opens no second picker
    Given a draft claim on step 3
    And the photo picker has not answered yet
    When I tap {'Add accident & damage photos'}
    And I tap {'Camera'}
    And I tap {'Add accident & damage photos'}
    Then the picker was opened once
