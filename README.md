# Study Planner – PC16 Milestone 3 (Finals)

**Course:** PC16 – Mobile Development with Lab, National Teachers College
**Activity:** Week 18 – Milestone 3: Final App Video Presentation
**Student:** Sesma, Jeslyn Kyl (individual work)

Study Planner is a Flutter app where a student signs up, plans study tasks by subject, ticks them off, and watches their progress on a calendar and a weekly Progress screen. It started as my Week 2 Figma design and was built up from the Week 14 static UI.

**Original design (Figma):** [Initial Figma Design for Study Planner App] (https://www.figma.com/design/11ieEFUinWBRwzd6DJOigf/Week-2-Activity?node-id=0-1&p=f&t=UFV1u4VOQb7zKuSw-0)
**Earlier weeks:** [Week 14](https://github.com/jeslynkyl/week14_flutter_static_ui) · Week 15 `week15_flutter_navigations_forms`

## What the app does

1. **Splash → Welcome → Login / Sign Up** with animated transitions.
2. **Home:** today's tasks, a live progress bar, day arrows, tick / edit / delete (with UNDO).
3. **Calendar:** month view with a dot on days that have tasks, plus the tasks of the selected day.
4. **Progress:** weekly completion rate, a bar per day, per-subject analytics and streaks.
5. **Profile:** photo, name, school and course, activity heatmap, milestone badges, change password, Log Out.
6. **Add Task:** a bottom sheet with title, subject (with custom subjects and colors), date and time.

## Feature map (feature → week)

| Feature | Where to find it | Week |
|---|---|---|
| Static UI from my Figma: header, progress card, task cards, floating nav | `lib/widgets/`, `lib/screens/home_screen.dart` | Week 14 |
| Reusable custom widgets and one shared theme | `lib/widgets/`, `lib/theme/app_theme.dart` | Week 14 |
| Multi-screen navigation: tabs, route transitions (fade, sheet, shared-axis, iris) | `lib/screens/main_shell.dart`, `lib/utils/routes.dart` | Week 15 |
| Forms with validation, controllers disposed: Login, Sign Up, Add Task, Edit Profile | `lib/screens/login_screen.dart`, `signup_screen.dart`, `lib/widgets/add_task_sheet.dart`, `edit_profile_sheet.dart`, `lib/utils/validators.dart` | Week 15 |
| State management with Provider (TaskProvider, AuthProvider) | `lib/providers/` | Week 16 |
| Interactivity: tick tasks, live progress, pick days, swipe to delete, week switcher | `task_card.dart`, `calendar_card.dart`, `progress_screen.dart` | Week 16–17 |
| Polish and error handling: empty states, form errors, delete confirmation, UNDO, "wrong password" message, damaged-data fallback | `task_list.dart`, `auth_widgets.dart`, `task_provider.dart` | Week 17 |
| Animations that respect "reduce motion" | `entrance_stagger.dart`, `splash_screen.dart`, `routes.dart` | Week 17 |
| Local accounts (salted password hashes) and saved tasks per account | `lib/providers/auth_provider.dart`, `task_provider.dart` | Week 17–18 (my extension) |
| Unit and widget tests | `test/` | Week 17–18 |

> Weeks 16–17 had no posted activity, so I applied those topics (state management, interactivity, polish and error handling) to my capstone myself.

## How to run

```bash
flutter pub get
flutter run -d chrome --web-port 5000   # a fixed port keeps saved data between runs
flutter analyze
flutter test
```

On Windows, turn on Developer Mode (`start ms-settings:developers`) so plugins can install.

## Project structure

```
lib/
├── main.dart                     # entry point, Provider setup
├── models/                       # Task, Subject, Account
├── providers/                    # TaskProvider, AuthProvider (ChangeNotifier)
├── screens/                      # splash, welcome, login, sign up, main shell,
│                                 #   home, calendar, progress, profile
├── widgets/                      # reusable UI pieces
├── theme/app_theme.dart          # colors and ThemeData
└── utils/                        # routes, validators, stats, milestones, helpers
test/                             # unit and widget tests
```

## Honest limits

- **Not real security.** Accounts, passwords (stored only as salted SHA-256 hashes) and tasks live on this device only, in the browser's local storage. A real product needs a server and a slow password hash such as bcrypt or Argon2.
- Clearing browser data, using Incognito, or a different port starts with no accounts.
- "Forgot password" works offline by letting the user choose a new password on this device; there is no email.
- Profile photos are resized and stored inside the account data (size-capped).

## Reflection

Study Planner is a mobile app for students who juggle many subjects and need one calm place to plan their work, finish it and see how far they have come. I designed it from my own Figma layout, using a soft green palette and large rounded cards. Passwords are stored only as salted hashes and I state honestly that this is a school demo without a server, not real security. I used Provider and wrote tests, so every screen shows the same, correct data. The app also shows in custom subjects with their own colors, the animated splash and transitions, and the streaks and milestones that make finishing a task feel rewarding. What makes this app mine is that it grew from my own design and I built and extended it on my own, one feature at a time. It taught me that good design is not only how an app looks but how it responds to the person using it, and my next step is a server so a student's plan can follow them to any device.
