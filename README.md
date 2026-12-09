# TeamHub app

The TeamHub client for the web and Android, written in Flutter. TeamHub is a team
coordination tool. This repository holds the client only; it needs a TeamHub
backend: [behmon1984/teamhub](https://github.com/behmon1984/teamhub).

## About this release

TeamHub was built as an internal tool and kept private. We decided to publish its source. It is licensed under the Elastic License 2.0: you may use, change and self-host it, but you may not offer it to others as a hosted or managed service.

## What it does

- Spaces and projects, with invitation-only sign-in using a one-time code by
  email or SMS (the server decides which methods are enabled).
- Channels with messages, threads, mentions and attachments. A message can be
  turned into a task or bug.
- Tasks and bugs (work items) with status, priority, assignee, comments and
  blocking relations, synced with [Plane](https://plane.so) by the backend.
- Voice notes with speech-to-text, transcribed on the server side.
- Private notes and to-dos.
- Progress dashboard, team planning, weekly report and sync events.
- In-app notifications, and browser notifications in the web build.
- Access tokens for connecting Claude to your TeamHub server over MCP.
- Project administration.
- English interface by default, with a Persian (right-to-left) option.

## Quick start for self-hosting

1. Set up the backend from
   [behmon1984/teamhub](https://github.com/behmon1984/teamhub).
2. Install Flutter 3.44.6 (stable), the version CI uses. Android builds also need
   JDK 17 and the Android SDK.
3. Build the client, replacing `https://your-server` with your backend's URL.

Web:

```bash
flutter pub get
flutter build web --release --dart-define=TEAMHUB_API_URL=https://your-server
```

Serve the contents of `build/web` with any static web server.

Android:

```bash
flutter pub get
flutter build apk --release --dart-define=TEAMHUB_API_URL=https://your-server
```

Without `android/key.properties` the APK is signed with the debug key, which is
only suitable for testing. Do not commit that file or your keystore.

## Configuration

Settings are passed at build time with `--dart-define`:

| Name | Required | Meaning |
| --- | --- | --- |
| `TEAMHUB_API_URL` | Release builds | URL of your TeamHub backend. Non-release builds default to `http://localhost:8000`. |
| `TEAMHUB_DEFAULT_LOCALE` | No | `en` (default) or `fa`. |

See [`lib/config.dart`](lib/config.dart) and
[`lib/ui/l10n.dart`](lib/ui/l10n.dart). The release workflow
([`.github/workflows/release.yml`](.github/workflows/release.yml)) reads the same
names from repository variables and signs APKs with repository secrets;
[`tool/make_release_key.sh`](tool/make_release_key.sh) creates those secrets.

The API contract the client is built against is in
[`contract/openapi.yaml`](contract/openapi.yaml).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Contributions require agreement to the
[contributor licence agreement](CLA.md).

## Security

Report vulnerabilities privately; see [SECURITY.md](SECURITY.md).

## Licence

Source-available under the [Elastic License 2.0](LICENSE). Copyright 2026
Behrang MontazerZohour, trading as Tarava Online. See [NOTICE](NOTICE).

The TeamHub and Tarava names and logos are not covered by that licence. Forks
must use a different name and logo. Dependencies and the bundled font keep their
own licences.
