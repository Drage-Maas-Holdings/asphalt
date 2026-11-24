Feature: Report

  Scenario: Report details are kept
    Given a draft claim on the report step
    When I enter insurer {'Example Insure'}
    And I enter policy number {'POL-0042'}
    And I tap {'Next'}
    And I tap {'Back'}
    Then I see {'Example Insure'} text
    And I see {'POL-0042'} text
