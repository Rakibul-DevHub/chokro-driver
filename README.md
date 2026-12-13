# Chokro Driver (`chokro_driver`)

The driver companion Flutter application for **Chokro**, built with **GetX** and **Supabase** for real-time ride dispatch, trip lifecycle management, earnings tracking, and driver profile/vehicle management.

---

## Tech Stack & Architecture (Why Each Tool Is Used & Benefits)

| Technology | Why It Is Used | Key Benefits |
| :--- | :--- | :--- |
| **Flutter (Dart `^3.13.4`)** | Single-codebase mobile UI framework for Android and iOS. | Fast UI iteration, native performance, and consistent driver experience across both platforms from one codebase. |
| **GetX (`get: ^4.7.3`)** | Lightweight reactive state management (`Obx`), dependency injection (`Get.put` / `Get.find`), and navigation. | Decouples UI screens from business logic, reduces boilerplate, and updates screens automatically when Realtime data changes. |
| **Supabase (`supabase_flutter: ^2.18.3`)** | Unified backend for Phone SMS OTP Auth, Postgres REST API, and Realtime (`postgres_changes`). | Eliminates maintaining a custom backend server while providing instant WebSocket updates and row-level security. |
| **`flutter_secure_storage: ^11.2.0`** | Encrypted key-value storage (`StorageService`) for auth tokens and cached user profiles. | Keeps `sb_access_token` and `sb_refresh_token` encrypted on-device and enables instant startup session restoration without re-login. |
| **`flutter_dotenv: ^6.0.2`** | Loads `.env` configuration at runtime instead of hardcoding API keys in Dart source files. | Keeps environment credentials separate from application code and out of version control (`.gitignore`). |

---

## Project Structure & Layer Responsibilities

Each folder separates responsibilities so changes in UI, state, or persistence stay isolated and easy to maintain:

```text
lib/
├── main.dart                                   # Entry point: loads .env, initializes Supabase, configures GetMaterialApp
├── theme.dart                                  # Centralized AppColors for consistent brand styling
├── core/
│   └── services/
│       └── storage_service.dart                # Encrypted token & user profile cache (offline-friendly startup)
├── widget/
│   ├── custom_button.dart                      # Reusable full-width primary action button
│   └── service_card.dart                       # Reusable card component
└── features/
    ├── navigation/
    │   └── bottom_nav.dart                     # Persistent 4-tab shell (Home, Trip, Income, Profile) via IndexedStack
    └── screens/
        ├── splash/
        │   └── splash_screen.dart              # Animated startup & automatic session restore routing
        ├── auth/
        │   ├── auth_controller.dart            # Phone OTP send/verify, token persistence, profile refresh, logout
        │   ├── signup_screen.dart              # Driver registration / BD phone validation
        │   └── otp_screen.dart                 # 6-digit SMS OTP verification & resend timer
        ├── home/
        │   ├── home_controller.dart            # Online/offline toggle, Realtime requests, Skip/Accept/Active ride
        │   └── home_screen.dart                # Live ride request feed & active trip controls
        ├── trip/
        │   ├── trip_controller.dart            # Driver-scoped active & historical trips (Realtime)
        │   └── trip_screen.dart                # Running ride summary & filterable trip history
        ├── income/
        │   ├── income_controller.dart            # Completed ride earnings & total sum (Realtime)
        │   └── income_screen.dart              # Total earnings card & itemized ride earnings
        └── profile/
            ├── profile_controller.dart         # Profile, 10/13/17-digit NID, vehicle CRUD & logout
            ├── profile_screen.dart             # Driver overview, vehicle card & settings navigation
            ├── edit_profile_screen.dart        # Dedicated Full Name & NID editor
            ├── vehicle_form_screen.dart        # Dedicated Add / Edit / Update vehicle form
            ├── security_screen.dart            # Verification status & trip safety/privacy toggles
            ├── payment_methods_screen.dart     # Driver payout accounts (bKash, Nagad, Bank)
            └── help_support_screen.dart        # Support ticket dialog, helpline contacts & FAQs
```

**Why this structure is used & its benefits:**
- **Feature-first folders (`features/screens/<feature>/`)**: Keeps each screen paired with its controller so developers can locate and modify a feature without hunting across unrelated folders.
- **Shared `core/services/` & `widget/`**: Prevents duplicating secure storage logic or UI components across screens.
- **`IndexedStack` in `BottomNav`**: Preserves tab state and Realtime subscriptions when switching between Home, Trip, Income, and Profile.

---

## Key Features (Why & Benefits)

### 1. Phone OTP Auth & Session Persistence
- **Why used:** Drivers authenticate using their mobile number via Supabase SMS OTP (`AuthController`) and persist session tokens in `StorageService`.
- **Benefit:** Eliminates password fatigue, prevents unauthorized access, and restores sessions automatically on launch (`SplashScreen`) for instant access.

### 2. Real-Time Ride Dispatch (`HomeScreen`)
- **Why used:** Subscribes to `public.ride_requests` via Supabase Realtime (`onPostgresChanges`) when the driver toggles **Go Online**, backed by a 3-second fallback sync if the socket is reconnecting.
- **Benefit:** New user requests appear immediately without manual refresh buttons, and atomic `status = 'searching'` → `'accepted'` updates prevent two drivers from claiming the same ride. **Skip** includes an **Undo** option and remembers skipped IDs across refreshes.

### 3. Driver-Scoped Trip History (`TripScreen`)
- **Why used:** Queries and streams `ride_requests` filtered by `driver_id = auth.uid()` with **All / Completed / Canceled** filters.
- **Benefit:** Guarantees privacy (drivers only see their own trips, never other drivers' history) and keeps running rides and historical stats accurate in real time.

### 4. Real-Time Earnings (`IncomeScreen`)
- **Why used:** Aggregates completed rides (`driver_id = auth.uid()`, `status = 'completed'`) that have a recorded positive fare (`fare` / `amount` / `price` > `0`).
- **Benefit:** Automatically calculates `Total Ride Earnings` without showing empty `৳0.00` placeholder rows when fares are not yet recorded.

### 5. Profile, NID & Vehicle Management (`ProfileScreen`)
- **Why used:** Provides dedicated screens for editing driver `name` and **10, 13, or 17-digit NID** (`EditProfileScreen`), managing vehicle type/model/plate (`VehicleFormScreen`), plus **Security & Privacy**, **Payment Methods**, **Help & Support**, and **Log Out**.
- **Benefit:** Dedicated forms avoid cramped dialogs on small mobile screens, enforce valid Bangladesh NID lengths before hitting the database, and fall back gracefully to local cache if server columns are not yet migrated.

---

## Development Methodology (SDLC)

This project follows an **Iterative and Incremental (Agile-style) SDLC**:

- **Why used:** Mobile ride-hailing workflows depend heavily on real-device testing, backend RLS rules, and live multi-user interaction between rider and driver apps. Building everything upfront without testing would delay feedback and hide integration issues.
- **How it works here:**
  1. **UI Prototyping:** Scaffold screens and navigation early for rapid UX validation.
  2. **Vertical Slice Integration:** Connect one working feature at a time (Auth → Realtime Dispatch → Trip Lifecycle → Driver-Scoped History → Profile/Vehicle → Earnings).
  3. **Continuous Verification:** Run `dart analyze` and test on device after each slice, refining RLS policies and UI flows immediately from real feedback.
- **Benefit:** Always maintains a working, testable app, reduces integration risk, and allows requirements to adapt quickly.

---

## Getting Started

### 1. Prerequisites
- Flutter SDK (Dart `^3.13.4`)
- Android Studio / Xcode for mobile builds
- Supabase project (`https://bforjrsbilzccgcfspjv.supabase.co`)

### 2. Environment Setup
Create a `.env` file in the project root (gitignored in `.gitignore` and bundled via `pubspec.yaml` assets):

```env
SUPABASE_ANON_KEY="your_supabase_anon_or_publishable_key"
```

### 3. Install & Run

```bash
flutter pub get
dart analyze
flutter run
```

---

## Supabase Database, RLS & Realtime Setup

**Why this setup is required & its benefits:**
- **Row Level Security (RLS)** enforces data isolation at the database level so drivers can view `searching` requests and update only their own accepted/ongoing trips, while riders remain isolated to their own records.
- **`supabase_realtime` publication & `REPLICA IDENTITY FULL`** allow Supabase to broadcast `INSERT`, `UPDATE`, and `DELETE` events directly to connected driver apps, enabling instant UI updates without polling overhead.

Run in **Supabase Dashboard → SQL Editor**:

```sql
-- 1. Driver profile & vehicle columns on public.users
alter table public.users
add column if not exists nid text,
add column if not exists vehicle_type text,
add column if not exists vehicle_model text,
add column if not exists vehicle_plate text;

drop policy if exists "Users can insert own profile" on public.users;
create policy "Users can insert own profile"
on public.users for insert to authenticated
with check (id = (select auth.uid()));

drop policy if exists "Users can update own profile" on public.users;
create policy "Users can update own profile"
on public.users for update to authenticated
using (id = (select auth.uid()))
with check (id = (select auth.uid()));

-- 2. Driver assignment & RLS on public.ride_requests
alter table public.ride_requests
add column if not exists driver_id uuid references auth.users(id);

drop policy if exists "Authenticated users can view active ride requests" on public.ride_requests;
create policy "Authenticated users can view active ride requests"
on public.ride_requests for select to authenticated
using (status = 'searching' or driver_id = (select auth.uid()));

drop policy if exists "Authenticated users can update active ride requests" on public.ride_requests;
create policy "Authenticated users can update active ride requests"
on public.ride_requests for update to authenticated
using (status = 'searching' or driver_id = (select auth.uid()))
with check (
  (status = 'accepted' and driver_id = (select auth.uid()))
  or (status = 'searching' and driver_id is null)
  or (driver_id = (select auth.uid()) and status in ('ongoing', 'completed', 'canceled'))
);

-- 3. Enable Realtime broadcasts & reload PostgREST schema cache
alter publication supabase_realtime add table public.ride_requests;
alter table public.ride_requests replica identity full;
alter publication supabase_realtime add table public.users;
alter table public.users replica identity full;

notify pgrst, 'reload schema';
```
