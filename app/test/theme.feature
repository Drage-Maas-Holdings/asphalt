Feature: Theme

  Scenario: A dark phone gets the dark scheme
    Given the phone is set to dark
    When the app starts
    Then the app shows the dark Material 3 scheme

  Scenario: A light phone gets the light scheme in the system font
    Given the phone is set to light
    When the app starts
    Then the scheme is light and no text style uses Nunito
