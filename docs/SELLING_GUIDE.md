# Selling OneBite: two ways, one codebase

| | Shared app | Dedicated app |
|---|---|---|
| What the client gets | Listed inside OneBite (directory, QR, code) | Own app: own name, icon, store listing |
| Time to onboard | ~5 minutes | ~1 hour + store review |
| Updates | Automatic for everyone | Rebuild + upload per client |
| Logo/colors | Admin panel -> Settings | Same (read live from the restaurant) |

## A. Shared app
1. Web admin panel (`flutter run -d chrome -t lib/main_admin.dart`, or the deployed site), sign in as platform owner.
2. **New restaurant**: name, code, owner email + password.
3. Give the owner their login. Customers find the restaurant in the app list, or by QR/code (QR dialog in the restaurant list).

## B. Dedicated app (Android)
1. Do step A first (the restaurant must exist).
2. From the project root:
   `.\tools\build_client.ps1 -Code KFC123 -Name "KFC Sahiwal" -AppId com.kfcsahiwal.app -Logo C:\logos\kfc.png`
   - registers the package in Firebase, swaps in its config, builds a signed-ready `.aab`
   - then the script restores the project to its normal state.
3. Before the first release: create a proper upload keystore (the template signs with debug keys) and add the app's SHA-1/SHA-256 in Firebase (needed for phone login of riders).
4. Upload the `.aab` to a Play Console account (yours or the client's).

iOS: needs a Mac + Apple Developer account. Same idea: set the bundle id and display name in Xcode, then
`flutter build ipa --dart-define=RESTAURANT_CODE=KFC123`. Not automated here.

A dedicated app hides "switch restaurant" and skips the picker; everything else is identical.

## Growing / changing the database
- All data access is in `lib/data/repos/*` and `lib/core/state/*`; UI never touches Firestore.
- More traffic: Firestore scales automatically; just move the project to the Blaze plan and set a budget alert. No code change.
- Moving to another database later means re-implementing those repo classes only.
- For 500+ restaurants, replace the client-side directory search with a server-side search (e.g. Algolia/Typesense).
