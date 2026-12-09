# HR Recruiter

HR Recruiter is a local-first recruitment CRM for independent recruiters and small hiring teams. The Android app brings job openings, candidate profiles, application stages, interviews, and recruiter commissions into one workspace.

## Features

| Area | What you can do |
| --- | --- |
| Jobs and candidates | Manage job openings, search candidate profiles, and attach PDF résumés or external links. |
| Hiring pipeline | Track each application from Applied through Screening, Interview, and Offer to Accepted or Rejected. A candidate can have a different stage for each job. |
| Interviews and follow-ups | Schedule local reminders, record notes and structured evaluations, and see stalled applications and interviews awaiting evaluation. |
| Commissions | Record a fixed fee or a percentage of an offer, track expected, due, and paid amounts, and filter the ledger by application date. Totals are grouped by currency. |
| Archive and backups | Restore archived jobs and candidates, or export an encrypted backup that includes stored PDFs. Restoring a backup replaces recruitment records after confirmation and a safety copy. |

## Run locally

The supported platform is **Android 7.0 (API 24) or newer**. Building the project requires Flutter with Dart 3.13.7 or newer within the 3.x series, Android SDK Platform 37, and an Android development environment.

From the repository root, with an Android device or emulator available:

```sh
flutter pub get
flutter devices
flutter run -d <device-id>
```

Create a local recruiter account on first launch. The app stores recruitment records and attachments on the device. Android notification permissions and system settings affect reminder delivery.

## Project structure

- `lib/app/` contains navigation and the shared visual theme.
- `lib/core/database/` contains the Drift schema and migrations.
- `lib/features/` contains application screens, workflows, and data access.
- `android/` contains Android build and notification configuration.

The app uses Flutter, Riverpod, GoRouter, and Drift with SQLite. When changing the database schema, regenerate Drift code with `dart run build_runner build` and commit the generated file with the migration.

## Contributing

Issues and pull requests are welcome. For bug reports, include your Android version and the steps to reproduce the issue. Use sample data and omit candidate records, résumés, and backup files.

## License

Released under the [MIT License](LICENSE).
