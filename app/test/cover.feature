Feature: Cover and checklist

  Scenario: The cover details are edited
    Given a draft claim missing {"the insurer's name"} and {'the policy number'} on step 4
    When I tap {'Edit'}
    And I enter {'CAS 123/11/2026'} in the {'police-case-field'} field
    And I enter {'Example Insure'} in the {'insurer-field'} field
    And I enter {'POL-0042'} in the {'policy-field'} field
    And I tap {'Save'}
    Then I see {'CAS 123/11/2026'} text
    And I see {'Example Insure'} text
    And I see {'POL-0042'} text
    And the API stored {'CAS 123/11/2026'}, {'Example Insure'} and {'POL-0042'} with the location {'N1 Bellville off-ramp'}

  Scenario: The checklist ticks what the claim has
    Given a draft claim missing {"the insurer's name"} and {'the policy number'} on step 4
    Then the checklist ticks {'Vehicle'}
    And the checklist ticks {'Driver'}
    And the checklist ticks {'Accident photograph'}
    And the checklist does not tick {"Insurer's name"}
    And the checklist does not tick {'Policy number'}

  Scenario: Review claim opens step 5 with items missing
    Given a draft claim missing {'the policy number'} on step 4
    When I tap {'Review claim'}
    Then I see {'Step 5 of 5'} text

  Scenario: Resolve opens the first missing item
    Given a draft claim missing {'an accident photograph'} and {'the policy number'} on step 4
    When I tap {'Resolve outstanding item'}
    Then I see {'Step 3 of 5'} text
