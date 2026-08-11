# Root Cause and Fix

## Root Cause
Signup was failing because the seeded employee and doctor lists were created from constant lists.
When the app tried to add a newly created account into those lists, Flutter threw an unmodifiable list error.
That is why the Create Account button appeared stuck on loading.

## Fix Applied
- Converted seed lists into mutable copies using spread syntax.
- Added try/catch around signup submit so runtime errors show as messages instead of freezing the button.
- Kept validation and success dialog behavior intact.

## Run
```bash
flutter clean
flutter pub get
flutter run -d chrome
```
