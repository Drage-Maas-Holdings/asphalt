Feature: Claims home

  Scenario: The home lists claims newest accident first
    Given the app remembers {'AS-AAAAAA'} with an accident on {'12 November 2026'}
    And the app remembers {'AS-BBBBBB'} with an accident on {'20 November 2026'}
    When the app starts
    Then {'AS-BBBBBB'} is above {'AS-AAAAAA'}
    And each row shows its place, date and {'Draft'}

  Scenario: An empty phone shows the empty home
    Given the API has no claims
    When the app starts
    Then I see {'No claims yet'} text
    And I see {'Start a claim'} text

  Scenario: The app bar shows the logo and the brand green
    Given the API has no claims
    When the app starts
    Then I see the logo next to {'Asphalt'}
    And the app bar is logo green with black text

  Scenario: Start a claim adds it to the home
    Given the API has no claims
    When the app starts
    And I tap {'Start a claim'}
    And I fill in step 1
    And I tap {'Save & continue'}
    And I go back to the home
    Then I see {'AS-7K3QXM'} text

  Scenario: The back arrow on step 1 opens the home
    Given the API has no claims
    When the app starts
    And I tap {'Start a claim'}
    And I tap the back arrow in the header
    Then I see {'No claims yet'} text

  Scenario: Continue opens the step of the first missing item
    Given the app remembers a draft claim missing {"the insurer's name"}
    When the app starts
    And I tap {'Continue'}
    Then I see {'Cover & checklist'} text

  Scenario: A Ready claim opens Ready to submit
    Given the app remembers a Ready claim {'AS-7K3QXM'}
    When the app starts
    And I tap {'AS-7K3QXM'}
    Then I see {'Ready to submit'} text
    When I tap the back arrow in the header
    Then I see {'AS-7K3QXM'} text

  Scenario: A claim the API cannot find stays until Remove
    Given the app remembers a draft claim {'AS-7K3QXM'}
    And the API no longer has the remembered claim
    When the app starts
    Then I see {'This claim could not be found'} text
    When the app starts again
    Then I see {'This claim could not be found'} text
    When I tap {'Remove'}
    Then I see {'No claims yet'} text

  Scenario: An unreachable API shows Retry
    Given the app remembers a draft claim {'AS-7K3QXM'}
    And the API cannot be reached
    When the app starts
    Then I see {'Could not load'} text
    When the API is back
    And I tap {'Retry'}
    Then I see {'AS-7K3QXM'} text
