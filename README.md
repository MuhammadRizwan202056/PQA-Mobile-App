# Port Qasim Authority Medical App

This Flutter app demonstrates a complete local/mock workflow for retired employee medical reference management.

## Covered Flows
- Employee sign up, login, forgot password, profile update
- Doctor sign up, login, forgot password, profile update
- Hospital and specialist selection via dropdowns
- Self-service reference letter generation
- QR code preview for reference letters
- Doctor notification on new reference letter
- Doctor approve/reject flow
- Appointment booking with doctor time validation (8:00 AM to 5:00 PM)
- Slot conflict validation
- Doctor appointment accept/decline flow
- Doctor medical report creation
- Medicines, doctor notes, referral form details
- Employee notification center
- Employee reports list
- White and light-blue responsive UI

## Important Scope Note
This version uses local in-memory state only. It does not use Firebase or a backend database. The complete app flow works in demo mode during runtime, but production use still requires backend APIs, authentication tokens, persistent storage, and real QR verification.

## Demo Credentials
- Employee: tariq@pqa.app / 123456
- Doctor: saad@pqa.app / 123456

## Run
```bash
flutter pub get
flutter run
```
