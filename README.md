<div align="center">

<img src="docs/design/media/cover.png" alt="SyncRide: know when your bus comes, and if it has a seat" width="100%">

# SyncRide

**See where your bus is and how full it is, before it reaches your stop.**

![Flutter](https://img.shields.io/badge/Flutter-Web%20%7C%20Android-1B4F9C?logo=flutter&logoColor=white)
![Apps](https://img.shields.io/badge/Apps-3%20in%201-0F9B8E)
![Languages](https://img.shields.io/badge/Design-English%20%7C%20Sinhala%20%7C%20Tamil-13293D)

[▶️ Watch the walkthrough](docs/design/media/syncride-walkthrough.mp4) ·
[🎬 Project video](https://youtu.be/QkEubKV4SHs) ·
[🎨 Click through the design](https://www.figma.com/proto/TphcHxkEOip3zomkjT0tqu/Syncride?node-id=1-11420&page-id=0%3A1&starting-point-node-id=1%3A11420&scaling=scale-down) ·
[🖌️ Figma file](https://www.figma.com/design/TphcHxkEOip3zomkjT0tqu/Syncride) ·
[🚀 Run it](#-run-it-yourself)

</div>

---

## 💡 The idea

People wait for buses without knowing when one will come, or whether they will
get a seat. SyncRide answers both questions using something every bus already
has: **ticket sales**. No cameras or sensors are needed.

```mermaid
flowchart LR
    C["🎫 Conductor<br/>sells a ticket"] --> S["🔄 SyncRide<br/>updates the seat count"]
    S --> P["🧍 Passenger<br/>sees how full the bus is"]
    S --> A["🏢 Authority<br/>sees the whole fleet"]
```

## 👀 Take a tour

Choose who you are, and open that part. The pictures show the full SyncRide
design.

<details open>
<summary><b>🧍 I'm a passenger</b>: find a bus with a seat and follow it live</summary>
<br>
<table>
<tr>
<td width="42%"><img src="docs/design/media/passenger.gif" alt="A passenger picks a stop, chooses a bus, follows it and sets an arrival alert"></td>
<td>

1. **Search** for your stop.
2. **Compare** buses by speed, crowd or price.
3. **Follow** your bus on the map.
4. **Get an alert** before it arrives.

Crowd levels are easy to read:

🟢 Seats available<br>
🟡 Filling up<br>
🔴 Standing only

</td>
</tr>
</table>

| Choose a bus | Follow it | Book a seat | Your ticket |
| :---: | :---: | :---: | :---: |
| <img src="docs/design/media/results.png" alt="Bus results with crowd levels" width="190"> | <img src="docs/design/media/live-tracking.png" alt="Live bus tracking" width="190"> | <img src="docs/design/media/seat-booking.png" alt="Seat booking" width="190"> | <img src="docs/design/media/ticket.png" alt="QR ticket" width="190"> |

</details>

<details>
<summary><b>🎫 I'm a conductor</b>: sell tickets and keep the count right</summary>
<br>
<table>
<tr>
<td width="42%"><img src="docs/design/media/conductor.gif" alt="A conductor starts a trip and sells a ticket"></td>
<td>

1. **Start** your trip.
2. **Sell** a ticket by choosing the stop.
3. **Watch** the passenger count update by itself.
4. **Keep working offline.** Tickets wait in a queue until you reconnect.

</td>
</tr>
</table>

| Your trip | Sell a ticket | Done |
| :---: | :---: | :---: |
| <img src="docs/design/media/conductor-trip.png" alt="Conductor trip screen with 42 of 54 on board" width="190"> | <img src="docs/design/media/issue-ticket.png" alt="Issue a ticket" width="190"> | <img src="docs/design/media/ticket-issued.png" alt="Ticket issued" width="190"> |

</details>

<details>
<summary><b>🏢 I run the transport authority</b>: see every bus on one screen</summary>
<br>

<img src="docs/design/media/authority.gif" alt="The authority dashboard, live map and conductor approvals" width="400">

- **Dashboard:** buses on the road, passengers, delays and alerts.
- **Live buses:** every bus on one map.
- **Predictions:** when extra buses will be needed.

<img src="docs/design/media/authority-dashboard.png" alt="Authority dashboard" width="100%">
<img src="docs/design/media/authority-live-buses.png" alt="Live bus map" width="100%">
<img src="docs/design/media/authority-predictions.png" alt="Crowd predictions" width="100%">

</details>

<details>
<summary><b>🌙 More</b>: three-language assistant and dark mode</summary>
<br>

| Ask in English, Sinhala or Tamil | Dark mode |
| :---: | :---: |
| <img src="docs/design/media/assistant.png" alt="SyncRide assistant" width="220"> | <img src="docs/design/media/dark-mode.png" alt="Dark mode home screen" width="220"> |

</details>

## 🚀 Run it yourself

You need [Git](https://git-scm.com/downloads) and the
[Flutter SDK](https://docs.flutter.dev/get-started/install).

```bash
git clone https://github.com/Mogith-Code/SynRide.git
cd SynRide
flutter pub get
flutter run -d chrome
```

For Android, connect a phone or start an emulator, then use `flutter run`.

### Then try this

See one ticket travel through the whole system:

1. On the start screen, choose **Open Conductor Portal**, then **Sign In as
   Conductor**. The details are already filled in.
2. Note the passenger count, then choose **Issue Ticket → Adult → Issue Adult
   Ticket → Done**.
3. Use the back arrow to return to the conductor dashboard. The count has gone
   up by one.
4. Press the back arrow twice more to reach the start screen, then choose
   **Launch Passenger App → Skip**. Sign in with any email address and a
   password of 6 or more characters.
5. Tap the search box, open **Bus 177**, then **Occupancy**. Your new passenger
   is already counted.

The authority sees it too, as how full the bus is. Choose **Open Admin Web
Portal** on the start screen, then **Live Buses**.

## 🗺️ Where the project is

| | |
| --- | --- |
| ✅ **In the app now** | All three apps in one project · bus search and filters · live map view · crowd levels and recommendations · ticket sales · offline ticket queue · trip summary · authority dashboard |
| 🎨 **Designed, coming next** | Seat booking and payment · arrival alerts · language choice · dark mode · assistant · conductor approvals |
| 🔭 **Planned** | Cloud server linking separate phones · real bus GPS · trained prediction model · secure accounts |

Until the server is added, all three apps share one set of sample buses on the
same device.

## 🛠️ For developers

<details>
<summary><b>Project structure</b></summary>

```text
lib/
├── main.dart, app.dart        Start-up, routes
├── core/                      Colours, theme, bus data, crowd levels
├── shared_widgets/            Logo, buttons, loading
└── features/
    ├── passenger/             data, logic, presentation
    ├── conductor/             data, logic, presentation
    ├── analytics_dashboard/   Authority dashboard
    └── ai_prediction/         Arrival and crowd estimates
test/
├── app_flow_test.dart         Main journeys, tapping through the app
├── ticket_repository_test.dart  Ticket, sync and save rules
└── smoke/                     Every screen at four screen sizes
```

The conductor's shift lives in
[ticket_repository.dart](lib/features/conductor/data/repositories/ticket_repository.dart);
the other two apps read their passenger count from it.

</details>

<details>
<summary><b>Test and build</b></summary>

```bash
flutter analyze
flutter test
flutter build web --no-web-resources-cdn
flutter build apk --debug
```

`--no-web-resources-cdn` puts Flutter's graphics engine inside the build instead
of loading it from Google's servers. If a web build opens as a blank page after
adding a package, run `flutter clean` and build again.

</details>

<details>
<summary><b>Built with</b></summary>

Flutter and Dart, `flutter_bloc` for app state and `shared_preferences` to keep
the shift after a restart. The colours are in
[app_colors.dart](lib/core/constants/app_colors.dart). More files are listed in
the [documents index](docs/README.md).

</details>

---

<div align="center">

Made by **Team Creonyx** for IEEE INSL 2026 and HackElite 3.0

⭐ Star this project if you would like better bus journeys.

</div>
