# Niwala - quick guide

Niwala ("a bite") is a multi-restaurant ordering platform: one codebase, one database, many restaurants.

## Who uses what

| Person | Uses | Signs in with |
|---|---|---|
| **You (platform owner)** | Web admin panel | Email + password (first time: "Set up the platform") |
| **Restaurant owner** | Web admin panel (or phone) | Email + password you gave them |
| **Customer** | Phone app | Email + password (sign up in the app) |
| **Rider** | Phone app -> "Rider? Sign in with phone" | Phone number the owner added + SMS code |

## Day-1 setup (about 10 minutes)
1. Run the panel: `flutter run -d chrome -t lib/main_admin.dart`
   (or deploy it: `flutter build web -t lib/main_admin.dart` then `firebase deploy --only hosting`).
2. First time only: tap **"First time? Set up the platform"** and create your owner account.
3. Tap the **sparkles icon** (top right) to add 3 demo restaurants with logos, banners and 150 products (real food photos),
   or tap **New restaurant** to add a real client: name, code, owner email + password.
4. Open the phone app: pick the restaurant from the list, scan its QR, or type its code.

Demo owner logins (password `Demo@1234`): `owner.burgerlab@demo.niwala.test`,
`owner.desidera@demo.niwala.test`, `owner.sweetspot@demo.niwala.test`.

## Restaurant owner: daily use (web panel)
- **Orders** - new orders appear live. Open one, set *Preparing*, assign a rider, then *Out for delivery*. The customer is notified at every step.
- **Menu** - add a category, open it, add products (photo, price, old price for a discount badge). Hide a product with the availability switch.
- **Riders** - add the rider's phone number (+923001234567). That's all; they sign in with it.
- **Settings** - logo, banner, colors, delivery fee, free-delivery limit, discount %, tax, minimum order, open/closed, QR code to print.

## Selling it two ways
- **Shared app**: create the restaurant, give the owner their login and the QR. Takes minutes.
- **Own app on the Play Store**: `.\tools\build_client.ps1 -Code KFC123 -Name "KFC Sahiwal" -AppId com.kfcsahiwal.app -Logo C:\logos\kfc.png`
  (details: `docs/SELLING_GUIDE.md`).

## Changing the product name/logo
Everything lives in `lib/core/brand/app_brand.dart`. To go back to "OneBite": `tools\set_brand.ps1 onebite`
(`tools\set_brand.ps1 niwala` switches back). Logo files are in `assets/brand/` (`python tools/make_logo.py` regenerates them).

## Testing locally without touching live data
```
firebase emulators:start --only auth,firestore --project returant-app-008   # needs JDK 21
python tools/demo/seed_emulator.py
adb reverse tcp:8085 tcp:8085 && adb reverse tcp:9199 tcp:9199
flutter run --dart-define=USE_EMULATOR=ip6-localhost   # on a real phone (127.0.0.1 gets remapped to 10.0.2.2, which only works in the Android emulator)
```
Test logins: `customer@niwala.test` and `platform@niwala.test`, password `Demo@1234`.

## Growing
Firestore scales automatically; upgrade the Firebase project to the Blaze plan when traffic grows. All database
code is in `lib/data/repos` and `lib/core/state`, so changing database later only touches those files.

## Known limits
- Push notifications when the app is fully closed need a Cloud Function (Blaze plan). In-app/local ones work.
- Real SMS for rider sign-in needs Firebase phone auth with SHA fingerprints; use Firebase "test phone numbers" while developing.
- Rotate the old Firebase service-account key (it is in git history).
