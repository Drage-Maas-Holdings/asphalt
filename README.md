<p align="center">
  <img src="docs/logo.png" alt="Asphalt logo" width="96" height="96">
</p>

<h1 align="center">Asphalt</h1>

<p align="center">An Android app that walks a driver through preparing a motor accident insurance claim and produces a PDF claim pack.</p>

## What it does

Asphalt takes the driver through five steps: incident details, vehicles and people, evidence, cover and checklist, and review. It then builds a PDF claim pack that the driver sends through their insurer's usual process. Asphalt does not submit claims to insurers, assess them or authorise payments.

- Each claim gets a random id and a short reference such as `AS-7K3QXM`.
- The home screen lists the claims this phone remembers, and a draft reopens at the step that holds its first missing item.
- The driver records the accident's date, time, place, type and a short description, then vehicles, drivers, passengers, other parties and witnesses.
- The location can be typed, filled in from the phone's GPS or picked on an OpenStreetMap map.
- The driver uploads up to 20 JPEG or PNG photographs of 8 MB or less, and notes where dashcam footage is kept.
- A checklist names what is still missing: a vehicle, a driver, an accident photograph, the insurer or the policy number.
- The driver confirms the details on the review step, then views or shares the claim pack, a PDF with one page per photograph.
- Claims move through Draft, Ready, Sent and Complete, and the API refuses any other change of status.

## How it fits together

- `app/` is the Flutter app for Android. It talks to the API through one client class and builds the PDF on the phone.
- `backend/` is the Go API. It stores claims in SQLite in WAL mode and photographs on disk, and checks every status change.
- `deploy/k8s/` holds the Kubernetes manifests for the API.
- `resources/` holds the original project brief.

## Run it

Requirements:

- Go 1.27.4
- Flutter on the stable channel, with Dart 3.14.0 or later
- An Android phone or emulator
- An HTTPS address in front of the API, because the app only calls `https://` URLs

Start the API. `DATABASE_PATH` and `EVIDENCE_DIR` are required, and `LISTEN` sets the address, which defaults to `:8080`. The server applies its migrations when it starts.

```bash
cd backend
mkdir -p data/evidence
DATABASE_PATH=data/asphalt.db EVIDENCE_DIR=data/evidence go run ./cmd/server
```

Run the app against it. `API_BASE_URL` sets the API's address.

```bash
cd app
flutter pub get
flutter run --dart-define=API_BASE_URL=https://<your dev host>:<port>
```

To build a debug APK instead:

```bash
cd app
flutter build apk --debug --dart-define=API_BASE_URL=https://<your dev host>:<port>
```

## Tests

```bash
make test           # the Go tests with the race detector, then the Flutter tests
make test-backend   # only the Go tests
make test-app       # only the Flutter unit, widget and Gherkin scenario tests
make lint           # gofmt, go vet, dart format and flutter analyze
make vuln           # govulncheck on the Go code
make features       # regenerate the widget tests after a .feature file changes
```

## Drive the app with an agent

`make run-agent` starts the app on the phone with Flutter Driver's extension on. An agent then reads the widget tree and acts on widgets through the Dart MCP server in `.mcp.json`. It reads `DEV_PORT` from `.env`, as `make run` does.

## Built with

- Flutter and Dart, with `material_ui`, `pdf`, `printing`, `image_picker`, `flutter_map`, `geolocator`, `geocoding` and `shared_preferences`
- Go, using the standard library's `net/http`
- SQLite through `modernc.org/sqlite`
- `bdd_widget_test` for Gherkin scenarios
- Docker and Kubernetes for the API

## Licence

MIT. See [LICENSE](LICENSE).
