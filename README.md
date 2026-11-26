# BarberApp (The Mankind Barber)

A barbershop booking app built with Flutter and Firebase. It has three roles:

- **Clients** book services with the barber and time they want, pay cash at the shop, and earn loyalty vouchers.
- **Barbers** run their daily agenda and set their own hours.
- **The admin** (the shop owner) manages barbers, services, clients, rewards and stats.

The app is in English and Bahasa Melayu, prices are in RM, and the time zone is Asia/Kuala_Lumpur.

## Contents

- [Quick start: demo mode](#quick-start-demo-mode)
- [Showing the demo to the barber](#showing-the-demo-to-the-barber)
- [Local development with the Firebase emulators](#local-development-with-the-firebase-emulators)
- [Going live with a real Firebase project](#going-live-with-a-real-firebase-project)
- [How it works](#how-it-works)
- [Project structure](#project-structure)
- [Tests](#tests)
- [Known limits and next steps](#known-limits-and-next-steps)

---

## Quick start: demo mode

Demo mode runs the whole app against an in-memory fake Firebase loaded with sample data. It needs no Java, no emulators and no Firebase project.

```bash
flutter pub get
flutter run -d chrome --dart-define=DEMO=true
```

The login screen shows a **DEMO MODE** box. Tap a chip to fill in an account:

| Role | Email | Password |
|---|---|---|
| Admin (Farhan, the owner) | `admin@barberapp.test` | `admin123` |
| Barber (Asyraf) | `asyraf@barberapp.test` | `barber123` |
| Client (Nurul) | `client@barberapp.test` | `client123` |

Things to know about demo mode:

- **Data lives in the browser tab.** Reloading the page resets everything to the sample data, while signing out and in again keeps your changes. To show the client and the barber side of the same booking, sign out and sign back in as the other role.
- **"Continue with Google"** signs in as a fake Google client.
- **Barber invite:** create an account with `amir@barberapp.test` (any password of 6 or more characters). Amir becomes a barber because the admin already invited that email.
- **Security rules aren't enforced** in demo mode. Use the emulators to test them.

All sample data lives in [`assets/demo/demo_data.json`](assets/demo/demo_data.json): 8 barbers, 10 services, 12 clients, sample bookings relative to today, and vouchers. Edit it to change the demo. The emulator seed script reads the same file.

## Showing the demo to the barber

### Option A: same Wi-Fi, from your laptop

```bash
flutter build web --release --dart-define=DEMO=true --no-web-resources-cdn
cd build/web
python -m http.server 8000
```

On the barber's phone, connected to the same Wi-Fi, open `http://<your-laptop-ip>:8000`. Run `ipconfig` to find the IP. Windows may ask you to allow Python through the firewall.

### Option B: a public link (free)

1. Build as in Option A.
2. Drag the `build/web` folder onto <https://app.netlify.com/drop>.
3. Send the barber the link. It works on any phone, and the barber can use "Add to Home Screen" to open it like an app.

### A 10-minute demo script

1. **Client (Nurul):**
   - Home shows the barbers along the top and the services grid below. Open a barber's profile: bio, services, weekly hours and days off. You can't book from a profile.
   - Tap **Haircut**, choose **Asyraf**, then a day, then a time, then **Add to cart**.
   - Choose **Add another service**, then **Beard Trim**. Asyraf is already selected, and the time right after the haircut is marked **Back-to-back**.
   - Open the cart. Apply the **GIFT-WELC** voucher (10%), check **Pay at the shop**, and tap **Confirm**. The receipt shows the booking code, a QR code and the cash amount.
   - Open the **Profile** tab: it shows **4 of 5 cuts**, plus active and past vouchers.
2. **Admin (Farhan):** sign out, then sign in as admin.
   - **Agenda → All barbers** shows Nurul's bookings. Tap **Completed** on one: Nurul reaches 5 cuts, and a **Reward earned!** dialog shows her new 20% voucher.
   - Under **Admin**, look at Statistics, Clients (give a voucher by hand), Services (change a price), Barbers (the invite for Amir is pending) and Settings (cuts per reward, discount, promo banner).
3. **Client again:** Nurul's Profile now shows 0 of 5 cuts, plus the new loyalty voucher.
4. **Barber (Asyraf):** sees only his own agenda, and can change his hours, breaks and days off. He has no Admin tab.
5. Switch **EN / BM** on the login screen or in Profile. Everything translates, including service names.

### Branding and photos

- **Logo:** `assets/logo.jpg` is the original. `assets/logo.png` is a white, transparent copy used across the app (intro, login, home, app bars, receipt), and the web icons in `web/` are made from it. For sharper results, drop in a larger transparent PNG with the same name.
- **Intro animation:** on launch, the logo appears on a dark curtain, a hair clipper cuts a gold seam up the middle, and the curtain opens onto the app. Tap to skip. It's off when the phone asks for reduced motion. Code: `lib/core/widgets/intro_curtain.dart`.
- **Photos:** backgrounds are in `assets/images/bg/` and service photos in `assets/images/services/` (named by service ID). They are free Unsplash photos, placeholders for the shop's own: replace the files and keep the names. A service or barber's photo can be an `assets/...` path or an `https://` link.

---

## Local development with the Firebase emulators

This path uses the real security rules and real Firestore behaviour. It needs Java 11 or later; JDK 21 is recommended.

```bash
npm install -g firebase-tools        # once
firebase emulators:start             # terminal 1 (Emulator UI: http://127.0.0.1:4000)
cd tool/seed && npm install && npm run seed   # terminal 2, loads demo_data.json
flutter run -d chrome                # terminal 3 (emulators are the default)
```

- **Android emulator:** the app reaches the host automatically at `10.0.2.2`.
- **Physical phone:** `flutter run --dart-define=EMULATOR_HOST=<laptop-ip>`.
- **Reset the data:** restart the emulators and run the seed script again.

The project ID is `demo-barberapp`. Firebase treats IDs starting with `demo-` as emulator-only, so nothing reaches the cloud.

## Going live with a real Firebase project

1. Create a project at <https://console.firebase.google.com>. The free **Spark** plan is enough for everything except photo uploads (see the next section).
2. Turn on **Authentication** with the **Email/Password** and **Google** providers, and create a **Firestore** database. The `asia-southeast1` (Singapore) region is closest to Malaysia.
3. Connect the app:

   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure            # overwrites lib/firebase_options.dart
   firebase use --add               # choose the new project
   firebase deploy --only firestore:rules,firestore:indexes
   ```

4. Run without emulators: `flutter run --dart-define=USE_EMULATORS=false`.
5. **Google sign-in on Android and iOS** also needs the Web OAuth client ID (`--dart-define=GOOGLE_SERVER_CLIENT_ID=...`) and the app's SHA-1 key registered in Firebase.
6. **Create the first admin by hand:** sign up in the app, then in the Firestore console set `users/{uid}.role` to `"admin"` and `barberId` to the admin's barber profile ID. Everything else, including inviting barbers, is done in the app.

### Photos

Barber and service photos are currently **links** (paste an image URL in the admin screens), and missing photos show initials or an icon. Uploading files needs Firebase Storage, which now requires the pay-as-you-go **Blaze** plan for new projects. `storage.rules` is ready for when you switch.

---

## How it works

### Booking

- Clients start from a **service**, then choose a barber who offers it, then a day, then a free time. They can add several services to a **cart**, each with its own barber and time.
- **Free times** = the barber's working hours, minus breaks, minus days off, minus times already booked, minus the client's own other appointments. A service must fit inside one free block. Times step in 15-minute blocks, and the app snaps any duration up to whole blocks.
- **No double-booking:** every booked 15-minute block is a lock document at `barbers/{id}/slotLocks/{yyyyMMdd_HHmm}`. Checkout is one Firestore transaction that fails if any lock already exists, and the rules forbid overwriting a lock. Lock documents contain no personal data, so clients can see availability without being able to read other people's bookings.
- **Checkout** writes one `bookings` document per service plus an `orders` document (the receipt: booking code, items and totals).
- **Payment:** cash at the shop for now. Online payment appears as "coming soon". To add a provider such as Stripe, Billplz or iPay88, implement `PaymentGateway` in `lib/features/booking/domain/payment.dart`.
- **Cancelling:** clients can cancel until `minCancelNoticeHours` before the appointment (default 2). Cancelling frees the slots and gives back any voucher that was applied.

### Loyalty

- A cut only counts when **staff mark the booking Completed** in the Agenda.
- Every `cutsPerReward` completed cuts (default 5), the client automatically gets a `rewardPercent` voucher (default 20%) valid for `voucherValidityDays` (default 30). The admin sets all three in Settings.
- **Voucher lifecycle:**
  1. **Active**
  2. **Reserved**: applied at checkout
  3. **Used**: the booking was completed
  4. **Expired**: shown after its end date

  A no-show or cancellation puts a reserved voucher back to Active.
- The admin can also give a **manual voucher** to any client.
- These steps run in client-side Firestore transactions, and the security rules block tampering. For example, staff can only add exactly one cut, and only staff can create vouchers. These are marked `TODO(cloud-functions)` so they can move to server-side code on the Blaze plan.

### Roles and security

- The role is stored in `users/{uid}.role` (`client`, `barber` or `admin`) and enforced in [`firestore.rules`](firestore.rules), not only in the UI.
- **Sign-up** always creates a client, unless the email has a pending `barberInvites/{email}`. In that case the account becomes a barber linked to the invited profile.
- **Bookings:** the rules check price and duration against the service, check that the barber offers the service, check the slot locks, and check ownership.
- **Barbers** can only settle bookings in their own agenda and edit their own hours. The admin can do everything.

### Firestore collections

| Collection | Holds |
|---|---|
| `users` | profile, role, linked `barberId`, `completedCuts`, favourite barbers |
| `barbers` (+ `slotLocks` subcollection) | name, bio (en/ms), services offered, weekly hours, breaks, days off, rating, starting price |
| `services` | name and description (en/ms), price in sen, duration, icon or photo, active flag |
| `bookings` | one service, one barber, start and end time, status, client, order, voucher |
| `orders` | receipt: code, items, subtotal, discount, total, payment method |
| `vouchers` | client, code, percent, source (loyalty or manual), status, expiry |
| `settings/app` | loyalty settings, booking rules, promo banner |
| `barberInvites/{email}` | barber ID, status |

The composite indexes are in [`firestore.indexes.json`](firestore.indexes.json).

## Project structure

```text
lib/
  core/        config, firebase, l10n (locale switch), router (role guards), theme, widgets
  features/
    auth/      login, sign-up, session, user profile and invites
    catalog/   home, barber profile, search, favourites
    booking/   slot engine, cart, checkout, receipt, my bookings, payments
    loyalty/   loyalty rules, vouchers, client profile
    staff/     agenda, hours editor, staff repository and stats
    admin/     dashboard, barbers, services, clients, settings, stats
  demo/        in-memory backend for demo mode
  l10n/        app_en.arb, app_ms.arb (add app_xx.arb for another language)
assets/demo/demo_data.json    sample data (demo mode + seed script)
tool/seed/                    emulator seed script
```

The app uses Riverpod for state, go_router for navigation, and one central theme in `lib/core/theme`. Screens never hardcode colours.

## Tests

```bash
flutter test
```

There are 76 tests:

- Slot engine
- Loyalty maths and voucher lifecycle
- Double-booking protection
- Barber invites
- Role routing
- The intro animation (plays, can be skipped, respects reduced motion)
- End-to-end screen flows in demo mode: booking, checkout, receipt, cancelling, the admin pages, and the English/Malay switch

## Known limits and next steps

- **Security rules aren't covered by automated tests yet.** Spot-check them against the emulator, or add `@firebase/rules-unit-testing`.
- **Loyalty and vouchers are processed in the app.** Move them to Cloud Functions on the Blaze plan.
- **Email verification isn't required yet** before an invited email becomes a barber. That's acceptable for a small shop, but should be added before a public launch.
- **Time zone:** the app assumes the phone's time zone is the shop's (Malaysia).
- **Not built yet:** push notifications and reminders, ratings after a visit, online payment, photo uploads (needs Blaze), and iOS/Android release builds (needs Android Studio, and a Mac for iOS).
