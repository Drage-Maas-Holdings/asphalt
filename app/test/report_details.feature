Feature: Report details

  Scenario: Report details are kept
    Given the police question
    When I tap {'Skip'}
    And I enter insurer {'Example Insure'}
    And I tap {'Next'}
    And I enter policy number {'POL-0042'}
    And I tap {'Next'}
    And I tap {'Back'}
    Then I see {'POL-0042'} text
    And the API stored the insurer {'Example Insure'} and the policy number {'POL-0042'}

  Scenario: Skipping the policy number still saves the insurer
    Given the police question
    When I tap {'Skip'}
    And I enter insurer {'Example Insure'}
    And I tap {'Next'}
    And I tap {'Skip'}
    Then I see {'the policy number'} text
    And the API stored the insurer {'Example Insure'}

  Scenario: Skip moves past the empty report questions
    Given the police question
    When I tap {'Skip'}
    Then I see {'Who is your insurer?'} text
    When I tap {'Skip'}
    Then I see {'What is the policy number?'} text
