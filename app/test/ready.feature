Feature: Ready to submit

  Scenario Outline: The card footer shows the status
    Given a {'<status>'} claim named {'AS-7K3QXM'}
    Then I see {'<footer>'} text
    And I see {'Return to claim details'} {'<times>'}

    Examples:
      | status    | footer                                          | times |
      | ready     | Ready since 20 November 2026, 08:16 · AS-7K3QXM | once  |
      | submitted | Sent 20 November 2026, 08:16 · AS-7K3QXM        | never |
      | closed    | Complete 20 November 2026, 08:16 · AS-7K3QXM    | never |

  Scenario: Next steps lists three lines
    Given a ready claim named {'AS-7K3QXM'}
    Then I see {'Next steps'} text
    And {'Download your pack'} starts with the information icon
    And {"Send it through your insurer's preferred channel"} starts with the information icon
    And {'This app has not submitted your claim'} starts with the information icon

  Scenario: View and Share hand the PDF to the phone
    Given a ready claim named {'AS-7K3QXM'}
    When I tap {'View'}
    Then the phone showed {'asphalt-AS-7K3QXM.pdf'}
    When I tap {'Share'}
    Then the phone shared {'asphalt-AS-7K3QXM.pdf'}

  Scenario: Return to claim details moves the claim back to Draft
    Given a ready claim named {'AS-7K3QXM'}
    When I tap {'Return to claim details'}
    And I tap {'Cancel'}
    Then the API received no request
    When I tap {'Return to claim details'}
    And I tap {'Edit claim'}
    Then the API holds the claim as draft
    And I see {'Step 1 of 5'} text
    And the location field holds {'N1 Bellville off-ramp'}

  Scenario: A sent claim can be completed
    Given a ready claim named {'AS-7K3QXM'}
    When I tap {'I sent it'}
    Then I see {'Sent 20 November 2026, 08:16 · AS-7K3QXM'} text
    When I tap {'Mark complete'}
    Then I see {'Complete 20 November 2026, 08:16 · AS-7K3QXM'} text
