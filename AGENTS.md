# app/AGENTS.md — Admin Mobile App (Flutter) Engineering & UI/UX Standards

Follow all root `../AGENTS.md` rules plus these strict Flutter app rules:

---

## 1. Architecture & Code Rules

1. **Feature-First Structure (`lib/features/<name>/`):**
   - Organize by feature (`auth`, `dashboard`, `serials`, `barbers`, `seats`, `services`, `salon_settings`), with shared infrastructure in `lib/core/`.
2. **Strict 120-Line Max Per File:**
   - Every `.dart` file MUST be **120 lines or fewer** (including imports and whitespace).
   - Extract sub-widgets into `features/<name>/presentation/widgets/` whenever a screen or widget approaches 120 lines.
3. **Industry-Standard BLoC (`flutter_bloc` + `equatable`):**
   - Use full `Bloc` (`Event` + `State` + `Bloc`) for interactive/async workflows, modeling `initial`, `loading`, `success`, and `failure` states cleanly.
   - Keep UI declarative via `BlocBuilder`, `BlocListener`, and `BlocConsumer`—zero business or HTTP logic inside `build()`.
4. **Dio + Custom `NetworkCaller` (`lib/core/network/`):**
   - All HTTP requests MUST go through `NetworkCaller` (wrapping `Dio` with auth token interceptor, timeout handling, and normalized `NetworkResponse<T>`) and feature repositories—never call `Dio` directly from BLoCs or widgets.
   - Register FCM device token (`POST /api/v1/auth/fcm-token`) on login, listen to Socket.IO events for live sync, and upload images via `/api/v1/upload/image` (Cloudinary).
5. **Custom Core Widgets Only (`lib/core/widgets/`):**
   - Always use `AppButton`, `AppTextField`, `AppCard`, `AppLoader`, and `AppSnackbar` everywhere—never scatter raw `ElevatedButton`, `TextField`, or `SnackBar` styling across screens.

---

## 2. Human-Crafted UI/UX Design Rules (Zero "AI-Generated" Look)

1. **No AI-Template Clichés:**
   - **Never** use neon purple/cyan dark gradients, glowing borders, glassmorphism blur cards, emoji-stuffed headers, or overcrowded stat grids.
   - Design like a real **crafted mobile POS / salon management tool**—clean, crisp, calm, and fast during busy shop hours.
2. **Global Color System (Matte Charcoal & Warm Gold — 60-30-10):**
   - Always reference centralized tokens in `lib/core/theme/app_colors.dart`—never hardcode raw hex colors inside feature screens or widgets.
   - **60% Canvas & Surface:** Matte Obsidian (`#141413`) scaffold, Elevated Charcoal (`#1E1D1A`), and Card Surface (`#252420`) with `1px` `#34322C` borders.
   - **30% Ink:** Warm Ivory (`#F5F0E6`) and Warm Stone (`#A6A095`).
   - **10% Accent:** Warm Barbershop Gold (`#C89B5C`) for primary CTAs, active tabs, and key highlights, paired with subtle semantic status pills (`Open`, `Break`, `Closed`, `Available`, `Occupied`).
3. **Typography, Bangla UI & One-Handed Shop Speed:**
   - **Full Bangla UI:** Every visible screen title, button, status pill, validation message, confirmation dialog, and empty state MUST be in natural, everyday **Bangla (বাংলা)**.
   - Use clean Bangla + Latin typography (`Hind Siliguri` / `Plus Jakarta Sans`) with `fontFeatures: [FontFeature.tabularFigures()]` for `৳` revenue, seat counts, and `#` serial numbers.
   - Ensure large, comfortable tap targets (`>= 48dp`), generous padding (`16–20px`), clean bottom navigation, instant status toggles, crisp empty states, and confirmation dialogs before destructive actions (`Cancel`, `Delete`, `Reset Day`).
