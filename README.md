# DateTime Personnel (Phase 1 UI)

UI-first Flutter personnel companion for the DateTime booking PWA. Uses mock local state only; Supabase and push notifications are intentionally not connected yet.

## Run
```bash
flutter pub get
flutter run -d chrome
flutter analyze
```

## UI prototype
- Personnel home: work hours, income, completed appointments, customer requests.
- Swipe right on a request to accept; swipe left to reject.
- Calendar mock month and day appointment preview with demo reschedule/cancel actions.
- Wallet with income, payments, settlements, and all transaction tabs.
- Leave-request form (date/time range, notes) with pending mock state.
- Customer list, working-hours detail, responsive bottom navigation.
- Cream/brown palette and translucent glass-style cards.

## Important
The original repository was inspected, but a full clone of its architecture, existing source files and binary assets could not be completed from this environment. This repository is a UI prototype with matching dependency versions, not yet a shared-code build. The next phase should port/connect the existing models, repositories, permissions, realtime, manager approval workflows and original font/image assets.
