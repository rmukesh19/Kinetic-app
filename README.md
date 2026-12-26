# Kinetic — Physiotherapy App (Flutter + Node.js + Firebase)

Complete implementation of all **20 screens** from `design-ui/` using **Flutter**, **Node.js (Express)**, and **Firebase Firestore / Auth**.

## Structure

- `app/` — Flutter 3.44+ application containing all 20 screens, `Plus Jakarta Sans` typography matching the UI design, custom animations, `RepaintBoundary`-optimized charts, and optimistic state management.
- `backend/` — Node.js Express REST API connected to **Firebase Admin SDK (Cloud Firestore + Auth)** with automatic local JSON fallback when Firebase credentials aren't configured yet.
- `design-ui/` — Original 20 UI design screens.

## 20 Implemented Screens

1. **01 · Welcome** (`lib/features/onboarding/welcome_screen.dart`)
2. **02 · Sign in** (`lib/features/auth/sign_in_screen.dart`)
3. **03 · Recovery goals** (`lib/features/onboarding/recovery_goals_screen.dart`)
4. **04 · Starting point** (`lib/features/onboarding/starting_point_screen.dart`)
5. **05 · Today** (`lib/features/today/today_screen.dart`)
6. **06 · My plan** (`lib/features/plan/my_plan_screen.dart`)
7. **07 · Exercise guide** (`lib/features/plan/exercise_guide_screen.dart`)
8. **08 · Session complete** (`lib/features/plan/session_complete_screen.dart`)
9. **09 · Progress** (`lib/features/progress/progress_screen.dart`)
10. **10 · Daily check-in** (`lib/features/progress/daily_check_in_screen.dart`)
11. **11 · Care team** (`lib/features/care/care_team_screen.dart`)
12. **12 · Book a visit** (`lib/features/care/book_visit_screen.dart`)
13. **13 · Visit confirmed** (`lib/features/care/visit_confirmed_screen.dart`)
14. **14 · Messages** (`lib/features/care/messages_screen.dart`)
15. **15 · Profile** (`lib/features/profile/profile_screen.dart`)
16. **16 · Reminders** (`lib/features/profile/reminders_screen.dart`)
17. **17 · Create account** (`lib/features/auth/create_account_screen.dart`)
18. **18 · Reset password** (`lib/features/auth/reset_password_screen.dart`)
19. **19 · Visit details** (`lib/features/care/visit_details_screen.dart`)
20. **20 · Check-in history** (`lib/features/progress/check_in_history_screen.dart`)

## Run the Node.js + Firebase Backend

```bash
cd backend
cp .env.example .env
# Optional: Add Firebase Admin service account credentials to .env to use live Firestore
# (Without credentials, it runs seamlessly using the local JSON database fallback)
npm run seed
npm run dev
```

Deploy Firestore rules & indexes when using live Firebase:
- `backend/firestore.rules`
- `backend/firestore.indexes.json`

## Run the Flutter App

```bash
cd app
flutter pub get
flutter run --dart-define=API_BASE_URL=http://localhost:4000
```

> On Android emulator, use `--dart-define=API_BASE_URL=http://10.0.2.2:4000`.

# Kinetic-app
