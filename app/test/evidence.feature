Feature: Evidence

  Scenario: A photograph from the phone shows on the claim
    Given a draft claim on the evidence step
    And the phone has a photograph
    When I tap {'Add photograph'}
    Then I see {'1 photograph'} text

  Scenario: A refused photograph shows the reason
    Given a draft claim on the evidence step
    And the API refuses photographs with {'only JPEG and PNG photographs are accepted'}
    When I tap {'Add photograph'}
    Then I see that text

  Scenario: Witnesses and dashcam references show on the claim
    Given a draft claim on the evidence step
    When I add the witness {'Lee Naidoo'}
    And I add the dashcam reference {'SD card in the glovebox'}
    Then I see {'Lee Naidoo'} text
    And I see {'SD card in the glovebox'} text
