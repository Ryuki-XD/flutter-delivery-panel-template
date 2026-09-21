# Delivery Panel Starter

A Flutter + Firebase starter for **delivery partner / driver panel** apps — the
screen a driver opens to see the orders assigned to them and move each one
through to delivered.

It is a starting point, not a finished product: sign-in, a live order list, an
order detail view, and a status workflow, wired up in a layout that stays
readable as the app grows.

## What's in it

- **Firebase Auth** email/password sign-in, with error messages that don't leak
  whether an account exists
- **Cloud Firestore** live order stream, scoped to the signed-in partner
- **Three-stage workflow** — confirmed → out for delivery → delivered, each step
  behind a confirmation dialog and stamped with a server timestamp
- **Pending / delivered tabs** with counts
- **Order detail** — customer, address, itemised lines, total, one-tap dial, and
  a cash-on-delivery prompt when there's cash to collect
- **Two-language UI** (English and Hindi included) with an in-app toggle
- **Material 3 theming** from a single seed colour, light and dark

## Project layout

```
lib/
├── constants/
│   ├── app_strings.dart      # two-language lookup + locale toggle
│   └── app_theme.dart        # seed colour, status colours, Material 3 themes
├── models/
│   └── delivery_order.dart   # order + line item, Firestore mapping
├── services/
│   └── order_service.dart    # all Firestore reads/writes live here
├── state/
│   └── app_state.dart        # auth + order subscription (ChangeNotifier)
├── screens/
│   ├── login_screen.dart
│   ├── dashboard_screen.dart
│   └── order_detail_screen.dart
├── widgets/
│   ├── order_card.dart
│   └── status_badge.dart
└── main.dart
```

Widgets never touch Firestore directly — they go through `AppState`, which
talks to `OrderService`. Swapping Firestore for another backend means rewriting
one file.

## Getting started

Install Flutter with Dart 3.3 or newer and run `flutter doctor` first.
Run the commands below from the repository root. Firebase configuration and
the Firebase CLI sign-in must use your own Firebase project.

After configuration, run `flutter analyze` for static checks.
When switching accounts, the app clears orders, errors, and loading state before
subscribing to the new partner's orders.

```bash
flutter pub get
dart pub global activate flutterfire_cli
flutterfire configure          # generates lib/firebase_options.dart
flutter run
```

`lib/firebase_options.dart` is gitignored. `lib/firebase_options.example.dart`
shows the shape if you'd rather fill it in by hand.

In the Firebase console, enable **Authentication → Email/Password** and create
a **Cloud Firestore** database.

## Firestore shape

Collection `orders`, one document per order:

```jsonc
{
  "customerName": "Asha Rai",
  "phone": "+9779800000000",
  "address": "12 Station Road",
  "items": [ { "name": "20L jar", "quantity": 2, "price": 60 } ],
  "total": 120,
  "codAmount": 120,          // 0 for prepaid
  "status": "confirmed",     // confirmed | out_for_delivery | delivered
  "assignedTo": "<partner uid>",
  "createdAt": "<timestamp>"
}
```

The app filters by `assignedTo`, which needs this composite index:
`assignedTo` ascending, `createdAt` descending. Firestore will offer to create
it the first time the query runs.

## Security rules

Client-side filtering is **not** security. Enforce ownership on the server:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /orders/{orderId} {
      allow read: if request.auth != null
                  && resource.data.assignedTo == request.auth.uid;

      // Partners may only move the status forward — nothing else.
      allow update: if request.auth != null
                    && resource.data.assignedTo == request.auth.uid
                    && request.resource.data.diff(resource.data)
                         .affectedKeys()
                         .hasOnly(['status', 'out_for_deliveryAt', 'deliveredAt']);

      allow create, delete: if false;   // orders come from your backend
    }
  }
}
```

Test them with the Firebase emulator before shipping.

## Extending it

Common next steps: push notifications for new assignments
(`firebase_messaging`), delivery proof via camera upload, live location with
`geolocator`, and an offline queue so status changes survive a dead signal.

## License

MIT — see [LICENSE](LICENSE). Use it for whatever you like.
