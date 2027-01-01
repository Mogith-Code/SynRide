# SyncRide

Smart public transport app: see where your bus is and how full it is before it
arrives. Built by Team Creonyx for IEEE INSL 2026 and HackElite 3.0.

▶️ [Video demo](https://youtu.be/QkEubKV4SHs) ·
🎨 [Figma](https://www.figma.com/design/TphcHxkEOip3zomkjT0tqu/Syncride?node-id=0-1) ·
📄 [Documents](docs/README.md)

One Flutter project (web and Android) with three apps, all opened from the start
screen:

| App | What it does |
| --- | --- |
| **Passenger** | Search buses, live map, occupancy, arrival time, recommendations |
| **Conductor** | Start a shift, issue tickets, record passengers getting off, trip summary, offline queue |
| **Transport authority** | Dashboard, live buses, analytics, reports, routes, drivers, predictions, settings |

## Run it

Needs the [Flutter SDK](https://docs.flutter.dev/get-started/install).

```bash
flutter pub get
flutter run -d chrome     # web
flutter run               # connected Android phone or emulator
```

Any email address with a password of 6 or more characters signs in to the
passenger app. The conductor login is already filled in.

Checks and builds:

```bash
flutter analyze
flutter test
flutter build web --no-web-resources-cdn
flutter build apk --debug
```

`--no-web-resources-cdn` puts Flutter's graphics engine inside the build instead
of loading it from Google's servers. If a web build opens as a blank page after
adding a package, run `flutter clean` and build again.

## What is real and what is simulated

This is a prototype. There is **no server**: all three apps run on one device and
share data inside it.

**Works**

- A ticket issued by the conductor changes the passenger count in the passenger
  app and the authority dashboard.
- Offline, tickets wait in a queue and passengers keep seeing the last synced
  count until the conductor is back online and syncs.
- The shift and its tickets are still there after a restart.
- Search, filters, recommendations and crowd alerts are worked out from the bus
  data.
- Layouts are tested from small phones to desktop.

**Simulated**

- The five buses and their positions, drivers and arrival times
  ([demo_fleet.dart](lib/core/data/demo_fleet.dart)). The map is drawn, not
  Google Maps, and no GPS is read.
- "Cloud sync" is a short wait.
- Predictions are simple formulas, not a trained model
  ([eta_prediction_service.dart](lib/features/ai_prediction/data/services/eta_prediction_service.dart)).
  Figures such as "94.2% accuracy" and the authority charts are sample values.
- Sign-in does not check accounts.

**Not built yet**

- Dark mode, language, saved routes, and adding routes or staff, or exporting, in
  the dashboard. These only show a message or do nothing.
- The new Figma screens (language choice, code by SMS, seat booking, payment,
  earnings and others) and the Poppins font. The app uses the Figma colours and
  button and card shapes ([app_colors.dart](lib/core/constants/app_colors.dart)).

Firebase, Google Maps, location, SQLite, HTTP and WebSocket packages are in
`pubspec.yaml` for the planned backend, but no screen uses them.

## Planned system

```mermaid
flowchart LR
    C[Conductor app<br/>tickets and GPS] --> S[Cloud sync]
    S --> P[Arrival and crowd prediction]
    P --> A[Passenger app]
    P --> D[Authority dashboard]
```

## Code layout

```text
lib/
├── main.dart, app.dart        Start-up, routes
├── core/                      Colours, theme, demo buses, crowd levels
├── shared_widgets/            Logo, buttons, loading
└── features/
    ├── passenger/             data, logic, presentation
    ├── conductor/             data, logic, presentation
    ├── analytics_dashboard/   Authority dashboard
    └── ai_prediction/         Simulated predictions
test/
├── app_flow_test.dart         Main journeys, tapping through the app
├── ticket_repository_test.dart  Ticket, sync and save rules
└── smoke/                     Every screen at four screen sizes
```

The conductor's shift lives in
[ticket_repository.dart](lib/features/conductor/data/repositories/ticket_repository.dart);
the other two apps read their live count from it.
