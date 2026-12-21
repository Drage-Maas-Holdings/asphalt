Feature: Claim steps

  Scenario: A new claim walks through the five steps
    Given the API has no claims
    And a new journey
    When I fill in step 1
    And I tap {'Save & continue'}
    Then I see {'Step 2 of 5'} text
    When I tap {'Continue to evidence'}
    Then I see {'Step 3 of 5'} text
    When I tap {'Continue to cover'}
    Then I see {'Step 4 of 5'} text
    When I tap {'Review claim'}
    Then I see {'Step 5 of 5'} text

  Scenario: The header names the claim once it is saved
    Given a new journey
    Then I see {'New claim'} text
    And {'Your safety comes first'} starts with the danger icon
    When I fill in step 1
    And I tap {'Save & continue'}
    Then I see {'Claim'} text
    And I see {'AS-7K3QXM'} text
    And I see {'Saved'} text

  Scenario: Step 1 opens with the accident date and time set to now
    Given a new journey
    Then the accident date and time are now
    And {'Your safety comes first'} is above {'Accident date'}

  Scenario: The action button and progress bar use the logo green
    Given a new journey
    Then the action button is logo green with black text
    And the filled part of the progress bar is logo green

  Scenario: A failed save keeps the answers and drops the Saved badge
    Given a draft claim on step 1 and the API cannot be reached
    When I type {'M1 North, Grayston exit'}
    And I tap {'Save & continue'}
    Then I see {'The server could not be reached'} text
    And the location field holds {'M1 North, Grayston exit'}
    And I don't see {'Saved'}

  Scenario: The back arrow opens the previous step
    Given a complete draft claim
    When I tap the back arrow in the header until step 3
    And I tap the back arrow in the header
    Then I see {'Step 2 of 5'} text

  Scenario: Swiping moves between steps
    Given a draft claim on step 3
    When I swipe {'left'}
    Then I see {'Step 4 of 5'} text
    When I swipe {'right'}
    Then I see {'Step 3 of 5'} text

  Scenario: The button stays in view with the keyboard open
    Given step 1 on a 360 x 640 screen with the keyboard 300 high
    Then {'Save & continue'} is inside the visible area
    And the step has a scroll view

  Scenario Outline: Only step 4 says progress is saved
    Given a complete draft claim on step <step>
    Then the saved line {'Your progress is saved automatically'} is <shown>

    Examples:
      | step | shown     |
      | 1    | "absent"  |
      | 4    | "present" |

  Scenario: Empty required fields show errors
    Given a new journey
    When I tap {'Save & continue'}
    Then I see {'Enter the location'} text
    And I see {'Choose what happened'} text
    And the API received no request

  Scenario Outline: The incident pills fill each row
    Given a new journey at text scale <scale> on a 360 x 640 screen
    Then I see the five pills
    And no pill fits in the space left in an earlier row

    Examples:
      | scale |
      | 1.0   |
      | 2.0   |

  Scenario: Step 1 creates the claim once and then updates it
    Given the API has no claims
    And a new journey
    When I fill in step 1
    And I tap {'Save & continue'}
    And I tap the back arrow in the header
    And I type {'M1 North, Grayston exit'}
    And I tap {'Save & continue'}
    Then the API received one claim creation
    And the API received one update with location {'M1 North, Grayston exit'}
    And I see {'Step 2 of 5'} text

  Scenario: The brief description is saved with the claim
    Given the API has no claims
    And a new journey
    When I fill in step 1
    And I type {'Rear-ended at the traffic light'} into the {'Brief description'} box
    And I tap {'Save & continue'}
    Then the API received one claim creation with the description {'Rear-ended at the traffic light'}
