Feature: Location from GPS or the map

  Scenario: Use my location fills in the address
    Given a new journey and the phone is at -26.1450, 28.0410 on {'Jan Smuts Avenue, Rosebank'}
    When I tap {'Use my location'}
    Then the location field holds {'Jan Smuts Avenue, Rosebank'}

  Scenario: The map pin chooses the place
    Given a new journey and the phone is at -26.1450, 28.0410 on {'Jan Smuts Avenue, Rosebank'}
    When I tap {'Choose on map'}
    And I drag the map 100 px left
    And I tap {'Use this location'}
    Then the location field holds {'Jan Smuts Avenue, Rosebank'}
    And the phone was asked for the address of a point east of -26.1450, 28.0410

  Scenario: Refused location access leaves the field to type in
    Given a new journey and the phone refuses location access
    When I type {'N1 Bellville off-ramp'}
    And I tap {'Use my location'}
    Then I see {'Location access is off for Asphalt. Type the location instead.'} text
    And the location field holds {'N1 Bellville off-ramp'}
    And typing {'N1 Bellville off-ramp south'} changes it
