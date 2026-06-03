# Final Group Project Report
# MMealPlan
## Flutter Mobile App with Supabase
### *Meal Planning & Tracking — Digitized*

| PLATFORM | BACKEND | FORMAT | TYPE |
| :--- | :--- | :--- | :--- |
| Flutter (Dart) | Supabase | App + Report | Group Project |

---

## 1. App Idea & Description

### 1.1 App Concept
MMealPlan is a mobile application that enables users to organize, plan, and track their daily meals (Breakfast, Lunch, Dinner, Snack). It provides a structured digital platform where users can securely log their meals, categorize them, and manage a history of their dietary habits.

| App Name | MMealPlan |
| :--- | :--- |
| Platform | Flutter (Web/Desktop/Mobile) |
| Category | Health & Fitness / Productivity |
| Backend | Supabase (PostgreSQL + Auth) |

### 1.2 Problem Statement
Tracking daily meals is often done using fragmented tools like note-taking apps or physical journals, which leads to several issues:
- Difficulty in organizing meals by date and type.
- Lack of a centralized platform to quickly search and review past meals.
- No structured data for potential future analysis or dietary tracking.
MMealPlan solves this by providing a unified, secure dashboard to log and track meals by date and category.

### 1.3 Target Users
| User Role | Description |
| :--- | :--- |
| **Users** | Individuals looking to improve their dietary habits, fitness enthusiasts, or anyone wanting to organize their weekly cooking and meal prep. |

### 1.4 Core Features
- User authentication (Sign up, Login, Logout).
- Onboarding experience for new users.
- Dashboard with an overview of planned meals.
- Create, Read, Update, Delete (CRUD) functionality for daily meals.
- Organize meals by type (Breakfast, Lunch, Dinner, Snack) and date.
- Profile management and settings.

---

## 2. Database Analysis & Design

### 2.1 Entities Overview
MMealPlan uses Supabase for its backend, featuring native authentication and structured tables.
- **Users** — managed by Supabase Auth (`auth.users`), handles authentication.
- **Profiles** — extends `auth.users` with display name and email.
- **Meals** — user-created meal records tied to specific dates and meal types.

### 2.2 Table Definitions

**Table: profiles**
| Field | Type | Description / Constraints |
| :--- | :--- | :--- |
| **id** (PK / FK) | uuid | References `auth.users(id)` |
| name | text | User's display name |
| email | text | Contact email address |
| created_at | timestamptz | Auto-set on insert |

**Table: meals**
| Field | Type | Description / Constraints |
| :--- | :--- | :--- |
| **id** (PK) | uuid | Primary key, auto-generated |
| **user_id** (FK) | uuid | References `profiles(id)` |
| title | text | Name of the meal |
| description | text | Optional details or recipe notes |
| meal_type | text | 'Breakfast', 'Lunch', 'Dinner', 'Snack' |
| date | date | Scheduled date for the meal |
| created_at | timestamptz | Auto-set on insert |

---

## 3. UI/UX Design

### 3.1 Design Principles
- **Modern Theme**: Clean whites, subtle grays, and modern primary colors (`#344B47` primary, `#E8F3F1` secondary).
- **Smooth Gradients & Rounded Cards**: For a premium feel and enhanced user experience.
- **Minimal Input Forms**: Capturing only essential information for quick meal entry.
- **Bottom Navigation**: Easy switching between Home, Meal Planner, and Profile.

### 3.2 Screen Inventory
| Screen | Description |
| :--- | :--- |
| **Splash Screen** | Checks Supabase session and redirects appropriately. |
| **Onboarding** | Welcome screens introducing app features. |
| **Login / Signup** | Authentication forms handled by Supabase Auth. |
| **Dashboard (Home)** | Overview of today's meals and quick actions. |
| **Meal Planner** | Calendar or list view of meals. |
| **Add/Edit Meal** | Form to input title, description, date, and meal type. |
| **Profile Screen** | User details and logout button. |

---

## 4. Flutter Application Development

### 4.1 Architecture
The app follows a strict MVC-inspired layered architecture utilizing GetX:
- **Services Layer**: Handles Supabase queries and backend logic (`SupabaseService`).
- **Controllers Layer (GetX)**: Manages `.obs` reactive state, handles UI logic, and navigation (`AuthController`, `HomeController`, `MealPlannerController`).
- **Screens Layer**: UI components reacting to state changes via `Obx()` and `Get.find()`.

### 4.2 Key Flutter Packages
| Package | Purpose |
| :--- | :--- |
| **supabase_flutter** | Official Supabase SDK — Auth, DB. |
| **get** | State management, routing, and dependency injection. |
| **google_fonts** | Custom modern typography (Outfit font). |
| **intl** | Date/time formatting for meal dates. |
| **shared_preferences** | Local caching (e.g., onboarding status). |

### 4.3 GetX Dependency Injection Strategy
| Binding | Strategy | Controllers |
| :--- | :--- | :--- |
| **AuthBinding** | `Get.put permanent:true` | `AuthController` |
| **HomeBinding** | `Get.put permanent:true` | `HomeController`, `MealPlannerController`, `ProfileController` |

---

## 5. Submission Checklist

| Deliverable | Details |
| :--- | :--- |
| **Source Code** | Flutter project including `pubspec.yaml` |
| **Project Report** | This document detailing architecture and design |

---
*MMealPlan — Final Project Report*
*Mobile Application Development*
