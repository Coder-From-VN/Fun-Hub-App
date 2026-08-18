# funhub_mobile

An app where every fun project goes — a Flutter shell with a Home screen and a
Modules launcher grid. Each "module" is a small self-contained app living behind
one tile; new modules are added without touching existing ones.

Part of the FunHub ecosystem, alongside `funhub-web` (Blazor). Both clients talk
to the same `FunHub.Api` backend (ASP.NET Core, modular monolith, DDD/CQRS).

## Stack

- **State:** Riverpod (`flutter_riverpod` + `riverpod_generator`)
- **Routing:** go_router
- **HTTP:** dio
- **Secure storage:** flutter_secure_storage
- **Local persistence:** shared_preferences

## Structure

Type-first layout for most of the app:

```
lib/
├── screens/       # top-level screens (home, modules launcher, login, ...)
├── widgets/        # shared widgets
├── services/        # api client, auth service, storage wrappers
├── models/         # data models
├── state/          # Riverpod providers
└── router/         # go_router setup
```

The Motion Radar module (see below) is the one exception: it's deep enough
(audio capture, FFT, motion detection, custom radar UI) to warrant its own
`lib/core/` (audio + signal processing) and `lib/presentation/` (screens +
widgets) subtree, kept isolated from the rest of the app.

## Modules

- **Countdown** (`lib/screens/subscriptions_screen.dart`) — tracks
  subscriptions/trials with a name, start date, end date, and a ring showing
  % elapsed. Progress recomputes from the system clock each time it's opened.
- **Motion Radar** (`lib/presentation/screens/radar_screen.dart`) — detects
  nearby movement using ultrasonic sonar via the phone's speaker and mic
  (Doppler/amplitude shift around an emitted ~19kHz tone). Built in phases:
  1. Audio pipeline smoke test (emit tone, capture mic, raw waveform)
  2. FFT spectrum analysis around the emitted frequency (live spectrogram)
  3. Motion detection (rolling moving average/variance threshold + debounce)
  4. Radar sweep UI (status badge, sweeping animation, motion event log)

  Phase 5 (optional, not built): calibration baseline, multi-frequency noise
  rejection, rough distance estimation. A real hardware option was also
  scoped for actual multi-person counting — a single phone mic/speaker can
  only ever detect "motion present," not count discrete people — using an
  HLK-LD2450 mmWave radar module + ESP32, reporting real tracked targets to
  the app over BLE/WiFi instead of the sonar hack.

  Diagnostics (raw waveform, spectrogram, target amplitude) stay available
  under an in-screen "Diagnostics" expander for debugging the signal itself.

## Auth

Auth is deferred — the Home/Shell screen is directly reachable without a real
login check. `authProvider` defaults to an authenticated placeholder user
until `FunHub.Api`'s `/login`/`/refresh` endpoints are wired up (see
`// TODO: wire real auth flow` markers).

## Getting started

```
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

---
*This README is kept up to date as modules/features are added — update it
alongside any new module or significant change, not just when asked.*
