# Niwala - End-to-end flow with commands
Flow: app owner -> restaurant -> rider -> customer orders -> restaurant accepts -> rider assigned -> rider delivers.

## 0. Choose your environment
| | Local test (recommended first) | Live |
|---|---|---|
| Data | Emulator, seeded demo data, safe | Real Firebase project returant-app-008 |
| App owner login | `platform@niwala.test` / `Demo@1234` | The email you used at "First time? Set up the platform" |
| Web panel | run locally (below) | https://returant-app-008.web.app |

### Local setup (PowerShell, 4 terminals, repo root `e:\Flutter\OneBite`)
```
# Terminal 1 - emulators (needs JDK 21)
firebase emulators:start --only auth,firestore --project returant-app-008

# Terminal 2 - demo data (run once emulators are up)
python tools/demo/seed_emulator.py

# Terminal 3 - web admin panel against the emulator
flutter run -d chrome -t lib/main_admin.dart --dart-define=USE_EMULATOR=localhost

# Terminal 4 - phone app (USB debugging on) against the emulator
adb reverse tcp:8085 tcp:8085
adb reverse tcp:9199 tcp:9199
flutter run --dart-define=USE_EMULATOR=ip6-localhost
```
(Use `ip6-localhost` on a real phone; `127.0.0.1` gets remapped and fails.)

## 1. App owner (platform owner) signs in - web panel
1. Open the web panel. Email `platform@niwala.test`, password `Demo@1234` (live: your own email).
2. Live only, first time ever: tap "First time? Set up the platform" and create your owner account.
3. You see the restaurant list (Burger Lab, Desi Dera, Sweet Spot).
   Live: tap the sparkles icon once to create these demos.

## 2. Add a new restaurant (or use an existing one)
Existing: skip to step 3 - use `BURGER` with owner `owner.burgerlab@demo.niwala.test` / `Demo@1234`.
New:
1. Tap **New restaurant**.
2. Name `Test Grill`, code `TEST1`, owner email `owner.test@demo.niwala.test`, password `Demo@1234`. Save.
3. It appears in the list and in the phone app's restaurant list.
4. Sign out of the panel (you will now act as the restaurant owner).

## 3. Restaurant owner signs in and prepares the restaurant
1. Web panel, sign in as the owner (`owner.burgerlab@demo.niwala.test` / `Demo@1234`, or your new one).
2. **Settings**: set logo, colors, delivery fee, free-delivery limit, discount, minimum order, make sure it is **Open**. Save.
3. **Menu** (needed only for a new restaurant): add a category, open it, add products with price (and old price for a discount badge).

## 4. Owner adds a rider
1. **Riders** tab -> add phone number `+923000000001`.
2. Live only: in Firebase Console > Authentication > Sign-in method > Phone > "Phone numbers for testing", add `+92 300 0000001` with code `123456`.
   Local emulator: any code is shown in the emulator terminal output / Auth emulator UI at http://localhost:4000.

## 5. Customer orders (phone)
1. Open the app, pick the restaurant from the list (or type code `BURGER`, or scan QR).
2. Sign in `customer@niwala.test` / `Demo@1234` (or sign up).
3. Add 2-3 products to cart -> Cart -> Checkout -> enter address (and a note) -> **Place order**.
4. You land on the tracking screen: status "Pending".

## 6. Restaurant accepts (web panel, owner logged in)
1. **Orders** tab: the new order appears live at the top.
2. Open it -> **Accept order** -> status **Preparing**.
3. Customer phone: tracking updates to Preparing.

## 7. Owner assigns the rider
1. In the same order, choose the rider (+923000000001) from the assign-rider list.
2. Set status **Out for delivery**.
3. Customer phone: tracking shows Out for delivery.

## 8. Rider delivers (phone; use a second phone/emulator or sign the customer out)
1. App start screen -> **Rider? Sign in with phone** -> `+923000000001` -> code `123456`.
2. Rider sees only the assigned order with address and customer phone.
3. Tap the delivered action -> status **Delivered**.
4. Customer phone: tracking shows Delivered; order is in Orders history. Owner sees it as Delivered with revenue on Home.

## 9. Quick checklist
- [ ] Owner login works, restaurant visible on phone
- [ ] Rider added, can sign in
- [ ] Order placed, appears live on web
- [ ] Accept -> Preparing -> assign rider -> Out for delivery -> Delivered, each mirrored on customer phone
- [ ] Chat message sent and answered (order screen)

## 10. Troubleshooting
- "You do not have access to this data": sign in first; menu requires login.
- Phone can't reach emulator: re-run both `adb reverse` lines; use `ip6-localhost`.
- Rider SMS not arriving on live: add the number as a Firebase test number (step 4) until SHA fingerprints are configured.
- Restaurant missing on phone: check it is Active and Open in the panel.
