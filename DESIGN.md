# Asphalt design

Asphalt helps a driver prepare a motor accident claim on an Android phone and share it as a PDF claim pack. The stack and its rules are in `AGENTS.md`. This file describes the claim model, the API, the app's modules and the tests.

## Claim model

A claim has a random 128-bit id (32 hex characters) and a short reference such as `AS-7K3QXM`. The id is the only access control, because there is no sign-in. The reference is a label for people and never appears in an address.

| Part | Fields |
| --- | --- |
| Accident | occurred at (RFC 3339, not in the future), location (typed text), incident type, description (optional) |
| Report | police case number (optional), insurer name, policy number |
| Vehicle | registration, make and model |
| Person | role (`driver`, `passenger`, `other_party`, `witness`), name, phone (optional) |
| Dashcam reference | description, such as where the footage is kept |
| Photograph | random id, content type (`image/jpeg` or `image/png`), added at |

Incident types: `collision`, `single_vehicle`, `hit_and_run`, `parked_damage`, `other`.

Fields stay minimal: no ID numbers and no home addresses. Nothing is deleted in this version.

### Status

| From | To |
| --- | --- |
| `draft` | `ready`, only when nothing is missing |
| `ready` | `draft`, `submitted` |
| `submitted` | `closed` |

The store refuses any other change. It also refuses every edit to a claim that is not in `draft`.

### Readiness

`store.Missing(claim)` is the one rule for what a claim still needs. It returns a vehicle, a driver, an accident photograph, the insurer's name and the policy number, in that order, for whichever are absent. Creating a claim already requires the date, time, location and incident type. The API includes `missing` in every claim it returns, and the app shows that list. The app never works readiness out itself.

## API

Every write answers with the whole claim. Every error is problem details.

| Route | Does |
| --- | --- |
| `POST /v1/claims` | Create a claim from the accident details |
| `GET /v1/claims/{id}` | Read a claim, with `missing` |
| `PUT /v1/claims/{id}` | Replace the accident and report details |
| `POST /v1/claims/{id}/vehicles` | Add a vehicle |
| `POST /v1/claims/{id}/people` | Add a person with a role |
| `POST /v1/claims/{id}/dashcam` | Add a dashcam reference |
| `POST /v1/claims/{id}/photos` | Upload one photograph as the raw body |
| `GET /v1/claims/{id}/photos/{photo}` | Download a photograph of that claim |
| `POST /v1/claims/{id}/status` | Change the status, as `{"status": "ready"}` |

| Answer | When |
| --- | --- |
| 404 | An unknown claim, a photograph of another claim, or a request that matches no route or method |
| 409 | An edit outside Draft, a refused status change, Ready with details missing (the detail names them), or a 21st photograph |
| 413 | A photograph over 8 MB |
| 415 | A photograph that is not JPEG or PNG, judged from its first bytes |
| 422 | A field that fails validation |

No route lists claims.

### Photographs

`internal/evidence` holds the `Files` interface with two adapters. `Disk` writes under `EVIDENCE_DIR` (`/data/evidence` on the SQLite volume) through a temporary file and a rename. `Memory` is for the handler tests. The handler streams an upload into `Files` and then records it with `Store.AddPhoto`. If the store refuses, the handler deletes the file. `Store.AddPhoto` enforces the limit of 20 per claim inside its write transaction. An S3 adapter can replace `Disk` later.

## App

The app opens on a home that lists this phone's claims. A Draft opens in the claim journey, five step screens. A Ready, Sent or Complete claim opens on the Ready to submit screen.

| Module | Holds |
| --- | --- |
| `lib/api.dart` | `ApiClient`, `ApiException` |
| `lib/claim.dart` | `Claim` and its parts, read from the API's JSON, and `statusLabel`, the one map from an API status to Draft, Ready, Sent or Complete |
| `lib/device.dart` | `Device`: pick a photograph from the camera or the gallery (`image_picker`, at most 2048 px), find the phone's position (`geolocator`), look up an address (`geocoding`, Android's geocoder), show a PDF (`printing`'s `PdfPreview`) and share it. `LocationUnavailable` says whether access was refused or location is off. Tests use a fake |
| `lib/location.dart` | `placeText(device, point)`: the address of a point, or its coordinates as text, such as "-26.1450, 28.0410", when the geocoder finds none or fails |
| `lib/config.dart` | `API_BASE_URL`, the map tile address and the user agent the tile requests send |
| `lib/remembered_claims.dart` | `RememberedClaims`: the list of claim ids under `claim_ids` in `shared_preferences`. It moves the old single `claim_id` into the list, adds an id once and removes one only when the driver asks |
| `lib/home.dart` | `ClaimsHome`: fetches each remembered claim by id, in parallel, and lists them by accident date, newest first |
| `lib/journey/claim_journey.dart` | `ClaimJourney`: holds the claim, the open step and whether the last save succeeded, and gives each step one `save` that writes through `ApiClient`, remembers a new claim's id and shows a failure |
| `lib/journey/steps.dart` | `ClaimStep`, the five steps with their titles and button labels, and the readiness table: each of the API's five `missing` phrases with its checklist label and the step that holds it. `resumeStep(claim)` reads it |
| `lib/journey/step_frame.dart` | `StepFrame`: the claim header (back arrow, "New claim" or "Claim" and the reference, the "Saved" pill), "Step x of 5" over a five-segment progress bar, the scrolling body, the action bar fixed at the bottom with an optional footer line. The Ready to submit screen uses it too, with a label and a full bar in place of the step count. Also the shared section title row and tinted info block the steps use |
| `lib/journey/item_form.dart` | `ItemForm`: the full-screen form for a vehicle, a person, a witness, a dashcam reference and the cover details, with Save at the bottom. It closes only when the save succeeds |
| `lib/journey/packed_rows.dart` | `packRows`, which puts each pill, longest first, in the first row it fits, and `PackedRows`, which measures its children and lays them out that way |
| `lib/journey/map_picker.dart` | `MapPicker`: a full-screen `flutter_map` with OpenStreetMap tiles and a pin fixed in the centre. "Use this location" returns the point under the pin |
| `lib/steps/` | One widget per step (`incident_step.dart`, `people_step.dart`, `evidence_step.dart`, `cover_step.dart`, `review_step.dart`) and `ready_screen.dart` |
| `lib/claim_pack.dart` | `ClaimPack`: the notice, summary and evidence list as sections, which step 5 shows, and `toPdf`, which adds one page per photograph |
| `lib/theme.dart` | The light and dark Material 3 themes, built from one teal seed colour (#087A64) in the system font. The logo green (#00BF63) fills the primary buttons and the filled part of the step progress bar, with black button text. Component themes give cards, chips and inputs the Figma shapes and sizes, with colours from the scheme's roles. The bundled Nunito font is only for the PDF |

### Journey

Each step has the claim header, "Step x of 5" and one action button fixed at the bottom. The body scrolls, so the button stays in view with the keyboard open. Only step 4 shows "Your progress is saved automatically" under its button. The header reads "New claim" until the claim exists, then "Claim" and the reference, with a "Saved" badge while the last save succeeded. The back arrow opens the previous step, and from step 1 the home. Swiping left opens the next step and swiping right the previous one.

1. Incident details ("Save & continue"): the safety block at the top, then the date, time, location and incident type, all required, and the optional brief description. A new claim starts with the accident date and time set to now. An empty location or incident type shows an error on tap and nothing is saved. The first save creates the claim and later saves replace the accident details. "Use my location" fills the location from GPS, and "Choose on map" opens `MapPicker` at the phone's position, or at the config's default point without one. Either way the field gets `placeText`. The five incident pills are packed by `PackedRows`, so no pill sits in a later row if it fits in an earlier one, at any width or font scale.
2. Vehicles & people ("Continue to evidence"): a read-only card per vehicle and person. The first vehicle is "Your vehicle", the rest "Other vehicle", and a person's card shows their role. Witnesses show on step 3. "Add vehicle or person" asks Vehicle or Person, then opens an `ItemForm`.
3. Evidence ("Continue to cover"): photographs from the camera or the gallery, the hint "JPG or PNG · Up to 8 MB each", and "Witnesses & footage" with two square buttons, "Add witness" and "Add dashcam reference", each opening an `ItemForm`; the witnesses and references added show in a card. A second tap while the picker is open does nothing.
4. Cover & checklist ("Review claim"): the police case reference, the insurer and the policy number, changed through Edit, and the checklist of the five readiness items, ticked for each one not in `missing`. "Resolve outstanding item" opens the step of the first missing item.
5. Review claim ("Generate PDF claim pack"): the claim pack's summary and the declaration tick box, which is not stored. The button stays off while anything is missing or the box is unticked, and a line says which. It moves the claim to Ready.

The Ready to submit screen shows the claim pack card, whose footer reads "Ready since", "Sent" or "Complete", the time from `updated_at` and the reference. On a Ready claim, "Return to claim details" sits under it and asks "Edit this claim?". "Edit claim" moves the claim to Draft and opens step 1. "View" opens the PDF in `PdfPreview`, and "Share" opens the share sheet. The PDF is built on the phone each time and never stored. "Next steps" lists three lines of guidance. "I sent it" moves a Ready claim to Sent, and "Mark complete" moves a Sent claim to Complete.

A draft opens at the step holding the first item in `missing`, or step 5 when nothing is missing or the phrase is unknown.

### Home

The app bar shows the rounded logo next to "Asphalt" on the logo's green, with black text and add button. The home lists this phone's claims, newest accident first. Each row shows the claim's reference, its accident's place and date, and its status: Draft, Ready, Sent or Complete. The plus button, and the "Start a claim" button on an empty home, open step 1. A Draft row has a Continue button that opens the step holding its first missing item. A Ready, Sent or Complete row opens the Ready to submit screen.

An empty home says "No claims yet" with a "Start a claim" button.

A remembered claim the API answers 404 for shows "This claim could not be found" with a Remove button. A claim that fails to load for another reason shows "Could not load" with a Retry button. The app never removes an id by itself, because a request that matches no route also answers 404.

The app works online only. When a call fails, the screen keeps what the driver typed and shows the error. An error answer that is not JSON becomes an `ApiException` titled `HTTP <status>`. Dates show as 20 November 2026, 08:15.

## Tests

| Layer | Where | Run one |
| --- | --- | --- |
| Store contract, memory and SQLite | `backend/internal/store/storetest/` | `cd backend && go test -race -run 'TestSQLiteKeepsTheContract/name' ./internal/store/` |
| Readiness and validation | `backend/internal/store/store_test.go` | `cd backend && go test -race -run TestName ./internal/store/` |
| Evidence files, disk and memory | `backend/internal/evidence/` | `cd backend && go test -race -run TestName ./internal/evidence/` |
| Routes | `backend/internal/api/api_test.go` | `cd backend && go test -race -run TestName ./internal/api/` |
| `ApiClient`, `ClaimPack` | `app/test/*_test.dart` | `cd app && flutter test test/api_test.dart --plain-name 'name'` |
| `RememberedClaims`, `resumeStep`, `packRows`, `placeText` | `app/test/*_test.dart` | `cd app && flutter test test/remembered_claims_test.dart --plain-name 'name'` |
| Screens | `app/test/*.feature`, with the fake API and fake `Device` in `app/test/step/` | `cd app && flutter test test/home_test.dart` |

The suites go through the queue: `test-queue submit heavy 'make lint && make test'`, and `test-queue submit heavy "make features OUT=$PWD"` after a `.feature` change.
