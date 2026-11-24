Feature: Claim review

  Scenario: The review lists what is missing
    Given a draft claim missing {'the policy number'}
    When I open the review step
    And I tap {'Mark ready'}
    Then I see {'the policy number'} text
    And I see {'Draft'} text

  Scenario: A complete claim becomes ready and locked
    Given a complete draft claim
    When I open the review step
    And I tap {'Mark ready'}
    Then I see {'Ready'} text
    And I don't see {'Mark ready'}

  Scenario: Editing a ready claim moves it back to draft
    Given a ready claim
    When I tap {'Edit again'}
    Then I see {'Draft'} text

  Scenario: The claim pack goes to the share sheet
    Given a ready claim named {'AS-7K3QXM'}
    When I tap {'Make claim pack'}
    Then the phone shared {'asphalt-AS-7K3QXM.pdf'}

  Scenario: A sent claim can be closed
    Given a ready claim
    When I tap {'I sent it'}
    Then I see {'Sent'} text
    When I tap {'Mark complete'}
    Then I see {'Complete'} text

  Scenario: A Sent claim shares the pack again
    Given a sent claim named {'AS-7K3QXM'}
    When I tap {'Make claim pack'}
    Then the phone shared {'asphalt-AS-7K3QXM.pdf'}
    And I don't see {'Back'}

  Scenario: A Complete claim shares the pack again
    Given a complete claim named {'AS-7K3QXM'}
    When I tap {'Make claim pack'}
    Then the phone shared {'asphalt-AS-7K3QXM.pdf'}
    And I don't see {'Back'}

  Scenario: A draft opens at the first missing item
    Given a draft claim missing {"the insurer's name"}
    Then I see {'Who is your insurer?'} text

