Feature: Journey layout

  Scenario: Back and Next stay in view with the keyboard open
    Given the where question on a phone-sized screen and the keyboard open
    Then Back and Next are inside the visible area
    And the screen has no list

  Scenario: Back returns to the previous question
    Given the where question
    When I tap {'Back'}
    Then I see {'When did it happen?'} text
