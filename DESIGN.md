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

| Module | Holds |
| --- | --- |
| `lib/api.dart` | `ApiClient`, `ApiException` |
| `lib/claim.dart` | `Claim` and its parts, read from the API's JSON |
| `lib/device.dart` | `Device`: pick a photograph (`image_picker`, at most 2048 px) and share a PDF (`printing`). Tests use a fake |
| `lib/claim_flow.dart` | The five-step flow, with Next, Back and the progress bar, and the remembered claim id in `shared_preferences` |
| `lib/steps/` | One file per step: start, parties, evidence, report, review |
| `lib/claim_pack.dart` | `ClaimPack`: the notice, summary and evidence list as sections, which the review step shows, and `toPdf`, which adds one page per photograph |
| `lib/theme.dart` | The light theme and the bundled Nunito font, which the PDF also uses |

The app works online only. When a call fails, the step keeps what the driver typed and shows the error. An error answer that is not JSON becomes an `ApiException` titled `HTTP <status>`, so it still reaches the step. The app bar offers "Start a new claim" whenever the phone remembers an id, including when the remembered claim fails to load. Dates show as 20 November 2026, 08:15.

## Tests

| Layer | Where | Run one |
| --- | --- | --- |
| Store contract, memory and SQLite | `backend/internal/store/storetest/` | `cd backend && go test -race -run 'TestSQLiteKeepsTheContract/name' ./internal/store/` |
| Readiness and validation | `backend/internal/store/store_test.go` | `cd backend && go test -race -run TestName ./internal/store/` |
| Evidence files, disk and memory | `backend/internal/evidence/` | `cd backend && go test -race -run TestName ./internal/evidence/` |
| Routes | `backend/internal/api/api_test.go` | `cd backend && go test -race -run TestName ./internal/api/` |
| `ApiClient`, `ClaimPack` | `app/test/*_test.dart` | `cd app && flutter test test/api_test.dart --plain-name 'name'` |
| Screens | `app/test/*.feature`, with the fake API and fake `Device` in `app/test/step/` | `cd app && flutter test test/start_claim_test.dart` |

The suites go through the queue: `test-queue submit heavy 'make lint && make test'`, and `test-queue submit heavy "make features OUT=$PWD"` after a `.feature` change.
