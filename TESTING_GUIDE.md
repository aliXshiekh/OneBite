# Niwala - Complete Usage & Testing Guide

## 1. Who can use what

| Role | Where | What they can do | What they can NOT do |
|---|---|---|---|
| **Platform owner (super admin = you)** | Web panel https://returant-app-008.web.app | Create/disable restaurants, set owner email+password, load demo data, see all restaurants | Not tied to one restaurant's daily orders |
| **Restaurant owner (admin)** | Web panel (or phone app) | Orders, menu (categories/products), riders, settings (logo, colors, fees, discount, open/closed, QR), chat with customers | See or edit other restaurants |
| **Rider** | Phone app, "Rider? Sign in with phone" | See assigned orders, mark out for delivery / delivered | Menu, settings, other riders' orders |
| **Customer** | Phone app | Browse, search, favorites, cart, checkout, track orders, chat, edit profile | Anything admin-related |

## 2. Credentials

Two separate worlds - accounts do NOT cross between them:

### A) Local test (emulator, safe, seeded with 150 products) - password for all: `Demo@1234`
| Role | Login |
|---|---|
| Platform owner | `platform@niwala.test` |
| Customer | `customer@niwala.test` |
| Owner - Burger Lab | `owner.burgerlab@demo.niwala.test` |
| Owner - Desi Dera | `owner.desidera@demo.niwala.test` |
| Owner - Sweet Spot Cafe | `owner.sweetspot@demo.niwala.test` |

Restaurant codes: `BURGER`, `DESIDERA`, `SWEET`.
Start it: `firebase emulators:start --only auth,firestore --project returant-app-008`, then `python tools/demo/seed_emulator.py`, then
`adb reverse tcp:8085 tcp:8085 && adb reverse tcp:9199 tcp:9199`, then `flutter run --dart-define=USE_EMULATOR=ip6-localhost`.

### B) Live (real Firebase, the deployed web panel)
- Platform owner: the account you created with "First time? Set up the platform" (your own email/password; I don't know it).
- After signing in, tap the **sparkles icon** once: it creates the same 3 demo restaurants and the same demo owner logins (`owner.burgerlab@demo.niwala.test` etc., password `Demo@1234`) in live data.
- Customers: sign up in the app with any email.
- Riders: phone number added by an owner + SMS code. For testing add a Firebase test phone number (Firebase Console > Authentication > Sign-in method > Phone > Test numbers, e.g. +92 300 0000001 / code 123456).

## 3. Story A - Platform owner (you), ~10 min
1. Open the web panel, sign in (first time: "Set up the platform").
2. Tap sparkles: wait for "3 demo restaurants added". Check the list shows Burger Lab, Desi Dera, Sweet Spot with logos.
3. Tap **New restaurant**: name "Test Grill", code `TEST1`, owner email `owner.test@demo.niwala.test`, password `Demo@1234`. Expect it in the list.
4. Disable the restaurant (active switch). On the phone, it must disappear from the restaurant list. Re-enable it; it returns.
5. Sign out, sign in as the new owner to confirm the account works.
Expected: no error toasts; new restaurant is visible in the phone list within seconds.

## 4. Story B - Restaurant owner "Ahmed" of Burger Lab, ~20 min
1. Sign in at the web panel as `owner.burgerlab@demo.niwala.test`. You land on **Home** (today's orders/revenue).
2. **Settings**: change the primary color, upload a logo and banner, set delivery fee 150, free delivery above 1500, discount 10%, min order 500. Save. Open the phone app on Burger Lab: the colors and fees must update.
3. **Menu**: add category "Desserts" with a cover photo; open it, add product "Brownie" (price 400, old price 500 -> discount badge appears). Toggle availability off; the customer must no longer be able to add it. Edit and delete a product.
4. **Riders**: add a rider phone number (+923000000001).
5. Wait for Story C's order. In **Orders**: open it, press **Accept order**, set *Preparing*, assign the rider, then *Out for delivery*. Later view *Delivered*.
6. Reply to the customer's chat message.
7. **Settings**: switch the restaurant to Closed; the customer app must show it closed and block checkout. Reopen.
8. Download/print the restaurant **QR code**.
Expected: every change shows on the customer phone without reinstalling.

## 5. Story C - Customer "Sara", ~20 min (phone)
1. Open the app: restaurant list. Search "burg" - only Burger Lab shows. Also try typing code `BURGER` or scanning the QR.
2. Open Burger Lab: the app takes the restaurant's colors/logo. Pick a category, scroll, open a product, add 2 to cart with the + control on the card.
3. Favorites: heart a product, open the Favorites tab, remove it.
4. Cart: change quantities, check subtotal, delivery fee, discount, total match the owner's settings. Try a total below the minimum - it must block you.
5. Sign up with a new email (or sign in `customer@niwala.test`). Add profile name, phone, address.
6. Checkout: choose address, add a note, place the order. You see the tracking screen.
7. Watch status change live as Ahmed accepts, prepares, sends it out, delivers (Story B step 5).
8. Chat with the restaurant from the order; confirm the reply arrives.
9. Orders tab: the order appears under history. Re-order if offered.
10. Profile: toggle light/dark theme, edit details, sign out and back in.
Expected: no red error screens, no clipped text, images load.

## 6. Story D - Rider "Bilal", ~5 min
1. Ahmed adds +923000000001 under Riders (Story B step 4) and assigns Bilal to an order.
2. In the app choose "Rider? Sign in with phone", enter the number, then the test code.
3. Bilal sees only his order, with address and customer phone; marks *Delivered*.
4. Customer's tracking screen updates to Delivered.

## 7. Edge cases worth trying
- Wrong password / empty fields on login: friendly message, no crash.
- Airplane mode while browsing: cached images/menu still show; ordering shows an error, not a freeze.
- Owner of Burger Lab tries to open Desi Dera's data: not possible.
- Customer opens an owner-only page: not reachable.
- Phone font size set to Large and dark mode: nothing overflows.
- Two phones: owner and customer at once, confirm real-time updates.

## 8. Known limits (not bugs)
- Push notifications while the app is fully closed need a Cloud Function (Blaze plan); in-app updates work.
- Real SMS for riders needs SHA fingerprints in Firebase; use test numbers until then.
- Rider sign-in, chat, and in-app QR scanner were not yet verified on a real device by me - these are the most important to test.
