# Crest

**Own your city. Lock in your daily pace.**

Crest is a competitive fitness platform for iOS — earn **Crest Points (CP)** from real-world movement and daily habits, climb city leaderboards, chase rivals, complete quests, and battle friends. Fitness meets competitive gaming.

Built end-to-end with **SwiftUI (MVVM + Protocol DI)** and a live **Supabase Backend (Postgres, Auth, RLS, Edge Functions)**.

---

## Visual Showcase (iPhone 17 Pro · Live App Captures)

Designed around a **Deep Obsidian & Burnt Ember** visual language built for 6 AM and post-workout eye comfort: near-black obsidian neutrals (`#09090B` canvas, `#111115` surfaces) paired with kinetic **Burnt Ember** (`#FF6B2B`) for active effort and **Calm Mint** (`#45C486`) when daily goals hit 100%.

### Core Loop & Auth
| Auth & Identity | Arena Onboarding (30-Day Lock) | Home CP Cockpit | Quick Activity Log |
| :---: | :---: | :---: | :---: |
| <img src="./docs/screenshots/01-welcome-auth.png" width="210" alt="Welcome and Auth" /> | <img src="./docs/screenshots/02-onboarding-arena.png" width="210" alt="City Arena Onboarding" /> | <img src="./docs/screenshots/03-home-dashboard.png" width="210" alt="Home Dashboard" /> | <img src="./docs/screenshots/04-quick-log.png" width="210" alt="Quick Activity Log" /> |

### Competition, Social & Identity
| City & Global Leaderboard | Daily & Weekly Quests | Friends & Cheering | Athlete Pass & Badges |
| :---: | :---: | :---: | :---: |
| <img src="./docs/screenshots/05-compete-leaderboard.png" width="210" alt="Compete Leaderboard" /> | <img src="./docs/screenshots/06-challenges.png" width="210" alt="Challenges and Quests" /> | <img src="./docs/screenshots/07-friends-social.png" width="210" alt="Friends and Social" /> | <img src="./docs/screenshots/08-profile-achievements.png" width="210" alt="Athlete Profile and Badges" /> |

### Settings & Notifications
| Profile, Habits & GDPR Privacy | Push Notification Controls |
| :---: | :---: |
| <img src="./docs/screenshots/09-settings-privacy.png" width="210" alt="Settings and Privacy" /> | <img src="./docs/screenshots/10-notifications.png" width="210" alt="Notification Preferences" /> |

---

## Implemented Features

### iOS App (`Crest/`)
- **Design System (`Crest/DesignSystem/`):** Deep Obsidian & Burnt Ember tokens (`#09090B` base, `#FF6B2B` ember accent), adaptive Dark/Light support, condensed athletic display numerals (`SF Pro Condensed`), tabular monospace telemetry (`SF Mono`), ember-glow progress rings, topographic backdrop, sliding segmented controls, vector progress bars, and floating frosted glass docks.
- **Auth & Onboarding:** Email/Password Sign-Up & Sign-In + Sign in with Apple (`SupabaseClient` + Keychain session persistence), structured error mapping, and 6-step onboarding (Username, Emblem, City Arena with 30-day lock, Habits, HealthKit/Push permissions, Summary).
- **HealthKit & Offline Sync:** Anchored HealthKit readers + persistent local sync queue submitting via server `submit_activities` RPC (`Services/HealthKit`, `Services/Sync`).
- **Home & Quick Log:** Open 250° sports-instrument CP gauge with animated counter, split goal/rank/sync strip, rival chase proximity bar, grouped Daily Disciplines, and Quick Log console (Hydration, Workout sub-categories, Mindfulness) with server-authoritative disclaimer previews.
- **Compete, Challenges & Social:** City/Global/Friends leaderboards across Daily/Weekly/All-Time windows with Top-3 metallic stage & sticky standing dock; join/leave quests + live challenge standings; friend requests, athlete search, and one-tap cheering.
- **Profile, Settings & Privacy:** Rank tier progression, unlocked/locked badge showcase, avatar & display name editor, 30-day city change cooldown guard, push preferences, GDPR JSON export share sheet, and 30-day grace account deletion flow.
- **Accessibility & Resilience:** Dynamic Type support, grouped VoiceOver labels, `accessibilityReduceMotion` guards, offline status banner, and force-update gate.

### Supabase Backend (`supabase/`)
- **18 Postgres Migrations (`supabase/migrations/`):** Ledger-only `kp_ledger` accounting, server-side `score_activity` engine with daily caps and manual multipliers, anti-cheat `activity_flags` + trust scoring, streak milestones + freezes, materialized/cached leaderboards, friend system, challenges, achievements, notification outbox + APNs Edge Function, GDPR export/deletion, Crest rebrand reservation/notifications, and Row-Level Security across every table.
- **Automated Verification (`supabase/tests/` & `Crest/Tests/`):** pgTAP RLS & scoring test suites plus iOS architectural compliance (`RuleComplianceTests`) and ViewModel unit suites (`ViewModelTests`).

---

## Architecture & Design Documentation

| Document | Contents |
|---|---|
| [Product Requirements](./docs/PRD.md) | MVP scope, user flows, feature specs |
| [System Architecture](./docs/ARCHITECTURE.md) | Data model, RPC contracts, iOS MVVM + DI structure |
| [Design System](./docs/DESIGN_SYSTEM.md) | Typography scale, motion principles, haptics, accessibility standards |
| [CP Scoring Rules](./docs/KP_RULES.md) | Point formulas, manual multipliers, daily caps |
| [Anti-Cheat Model](./docs/ANTI_CHEAT.md) | Anomaly thresholds, trust scores, rate limits |
| [Build Progress](./PROGRESS.md) | Complete phase-by-phase delivery status |
| [Engineering Rules](./AGENTS.md) | Strict ledger, security, and iOS rules |

---

## What Makes Crest Extraordinary

> No other fitness app has a **city-scoped competitive economy** backed by an append-only, cheat-resistant ledger. Here's why Crest is different:

| Feature | Strava | Apple Fitness+ | Whoop | **Crest** |
|---|:---:|:---:|:---:|:---:|
| City-scoped rank battle | ❌ | ❌ | ❌ | ✅ |
| Cheat-resistant CP ledger | ❌ | ❌ | ❌ | ✅ |
| Adaptive AI rival engine | ❌ | ❌ | ❌ | ✅ |
| 7-habit holistic scoring | ❌ | ❌ | ⚠️ | ✅ |
| Season arc (Season 01) | ❌ | ❌ | ❌ | ✅ |
| Anti-cheat trust scoring | ❌ | ❌ | ❌ | ✅ |
| GDPR export + deletion | ❌ | ⚠️ | ⚠️ | ✅ |

### CP Economy — The Core Differentiator

All CP changes are **append-only rows** in `kp_ledger` with idempotency keys — balances are always derived via `SUM`, never stored. The server is the sole authority; the client only previews estimates. This architecture makes double-crediting and client-side manipulation structurally impossible.

```
Real movement → HealthKit → submit_activities RPC → score_activity (Postgres)
                                                        ↓
                                               kp_ledger (append-only)
                                                        ↓
                                          City leaderboard (derived SUM)
```

---

## Roadmap — Extraordinary Features Coming

| Feature | What it does | Status |
|---|---|:---:|
| 🏝️ **Dynamic Island CP Cockpit** | Live CP gauge + city rank on lock screen during workouts | Planned |
| 🤖 **Adaptive AI Rival** | Auto-picks the closest real user (50–200 CP above you) as your chase target | Planned |
| ⚔️ **City-vs-City Turf Wars** | Weekly aggregate city score — civic pride as a viral engine | Planned |
| 🔥 **Streak Share Card** | Auto-generated cinematic share card on 7/30/100-day streaks | Planned |
| ⏱️ **Live Leaderboard Replay** | Animated 30-second time-lapse of today's city rank war | Planned |
| ⌚ **Apple Watch Companion** | CP dial complication + quick-log from wrist | Planned |
| 👥 **Squad Challenges** | 3–5 friends pool CP against rival squads in the city | Planned |
| 🏆 **Season Battle Pass** | Season 01 progression track with free & pro milestone tiers | Planned |

---

## Quick Start

### 1. Prerequisites
- **Xcode 16+** (SwiftUI)
- **Supabase CLI** (`brew install supabase/tap/supabase`) & **Docker Desktop** (for local Postgres/pgTAP)

### 2. Run Backend Locally (Optional)
```bash
supabase start
supabase db reset       # Applies all migrations & seeds cities/habits/challenges
supabase test db        # Runs pgTAP RLS & scoring test suite
```

### 3. Configure & Run iOS App
1. Create `Config/Staging.xcconfig` (gitignored):
   ```xcconfig
   // Note: "/$()/" prevents Xcode xcconfig from treating "//" as a comment
   SUPABASE_URL = https:/$()/<your-project-ref>.supabase.co
   SUPABASE_ANON_KEY = <your-supabase-anon-key>
   ```
2. Open `Crest.xcodeproj` in Xcode, pick an iOS Simulator or connected device, and run (**Cmd + R**).
