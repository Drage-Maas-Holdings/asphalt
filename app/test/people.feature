Feature: People

  Scenario: A person is saved without a phone number
    Given the role question
    When I choose {'Driver'}, answer {'Sam Dlamini'} and tap {'Skip'} on the phone
    Then the API stored a driver with that name and no phone, and I see {'Anyone else?'}

  Scenario: Skipping an empty name drops the person
    Given the name question
    When I tap {'Skip'}
    Then the API received no person request

  Scenario: Back and Next stay in view on the role question
    Given the role question on a phone-sized screen and the keyboard open
    Then Back and Next are inside the visible area
    And the screen has no list

  Scenario: No after the last person leads to the photographs
    Given the role question
    When I choose {'Driver'}, answer {'Sam Dlamini'} and tap {'Skip'} on the phone
    And I tap {'No, continue'}
    Then I see the photograph question
