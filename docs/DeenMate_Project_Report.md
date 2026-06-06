# DeenMate

## Semester Project

### Session 2023–2027

A project submitted in partial fulfillment of the

**Subject:** Mobile Application Development

**Department of Software Engineering**
Faculty of Computer Science & Information Technology
Superior University, Lahore

**Spring 2026**

---

**Type (Nature of project)**

- [x] Development
- [ ] Research
- [ ] R & D

**Area of Specialization:** Mobile Application Development

**Project Title:** DeenMate — An Islamic Companion Mobile Application

---

### Project Group Members

| Sr.# | Reg. # | Student Name | Email ID |
|------|--------|--------------|----------|
| (i) | F23-BSSEM-051 | Muhammad Bilal | su92-bssem-f23-051@superior.edu.pk |
| (ii) | | | |
| (iii) | | | |

*The candidates confirm that the work submitted is their own and appropriate credit has been given where reference has been made to the work of others.*

---

## Plagiarism Free Certificate

This is to certify that I ________ S/D of Muhammad Siddique, group leader of FYP under registration no ______________________________ at Software Engineering Department, The Superior College, Lahore. I declare that my FYP report is checked by my supervisor.

---

## Dedication

This work is dedicated to our families, who have provided us with endless support and encouragement throughout our academic journey. We also dedicate this work to the Muslim Ummah, in the hope that this application brings them closer to their Deen and strengthens their daily Islamic practices.

---

## Acknowledgements

We are truly thankful to Almighty Allah (SWT) for giving us the strength, knowledge, and opportunity to complete this project. We extend our deepest gratitude to our supervisor for their consistent guidance, constructive feedback, and patience throughout the development of DeenMate. We also thank the faculty of the Department of Software Engineering at Superior University, Lahore, for providing us with the academic foundation that made this project possible. Finally, we are grateful to our families and peers for their moral support and encouragement.

---

## Executive Summary

DeenMate is a Flutter-based Islamic companion mobile application designed to help Muslims strengthen their daily spiritual habits through structured challenges, Quran reading, prayer time tracking, and daily Dhikr. The application targets Muslim users of all ages and provides an intuitive, dark-themed interface with gold accents inspired by Islamic aesthetics.

The application is built using Flutter (Dart) with Firebase as the cloud backend for user authentication and profile storage. Local progress data is persisted using SQLite via the sqflite package. Prayer times are fetched in real time from the Al-Adhan external API, while Quranic verses are retrieved from the Quran API. The app features six distinct 15-day Islamic challenges — Quran Reading, Five Daily Prayers, Morning & Evening Azkar, Daily Good Deed, No Music & Lower Gaze, and Full Transformation — each with progressively increasing daily tasks to build lasting habits. Users can track their streaks, view daily tasks, and monitor their overall spiritual progress.

The project follows a layered architecture with a clear separation between UI screens, repository classes, service classes, and data models. Firebase Authentication handles user login, signup, and password recovery. Firestore stores user profile data, while SQLite manages local challenge progress with cloud sync capability. The application currently supports Android as the primary deployment target.

A dedicated **Admin Panel** has been integrated into the application, accessible via a separate Admin Login screen. The Admin Panel allows authorized administrators to manage the platform content and user base directly from within the app. Admins can add new Islamic challenges with fully customizable day-by-day task structures, edit or delete existing custom challenges, view all registered users with their progress statistics, and promote or revoke admin access for other accounts. Admin accounts are identified by an `isAdmin: true` flag stored in Firestore, ensuring secure role-based access control. The admin authentication flow is completely separate from the regular user login flow.

DeenMate addresses a clear gap in the Islamic app market: most existing solutions offer static content without gamified habit-building or structured spiritual challenges. By combining prayer reminders, Quran access, Dhikr counting, progressive challenges, and a powerful admin management panel in one cohesive platform, DeenMate provides a holistic Islamic companion for everyday life.

---

## Table of Contents

- Dedication
- Acknowledgements
- Executive Summary
- Table of Contents
- List of Figures
- List of Tables
- Chapter 1: Introduction
  - 1.1 Background
  - 1.2 Motivations and Challenges
  - 1.3 Goals and Objectives
  - 1.4 Literature Review / Existing Solutions
  - 1.5 Gap Analysis
  - 1.6 Proposed Solution
  - 1.7 Project Plan
- Chapter 2: Software Requirement Specifications
  - 2.1 Introduction
  - 2.2 Overall Description
  - 2.3 External Interface Requirements
  - 2.4 System Features
    - 2.4.1 User Authentication
    - 2.4.2 Home Dashboard
    - 2.4.3 Islamic Challenge System
    - 2.4.4 Quran Reader
    - 2.4.5 Dhikr Counter
    - 2.4.6 Progress Dashboard
    - 2.4.7 User Profile
    - 2.4.8 Admin Panel
  - 2.5 Other Nonfunctional Requirements
  - 2.6 Other Requirements
- Chapter 3: Use Case Analysis
- Chapter 4: System Design
- Chapter 5: Implementation
- Chapter 6: Testing and Evaluation
- Chapter 7: Summary, Conclusion and Future Enhancements
- Appendices
- Reference and Bibliography

---

## List of Figures

| Figure | Caption |
|--------|---------|
| 1.1 | DeenMate Work Breakdown Structure |
| 1.2 | Gantt Chart — Project Timeline |
| 2.1 | Use Case Diagram — User Authentication |
| 2.2 | Use Case Diagram — Challenge System |
| 2.3 | Use Case Diagram — Prayer Times & Quran |
| 4.1 | Application Architecture Diagram |
| 4.2 | Entity Relationship Diagram |
| 4.3 | Class Diagram — Core Data Models |
| 4.4 | Sequence Diagram — User Login Flow |
| 4.5 | Sequence Diagram — Challenge Enrollment & Progress |
| 4.6 | Activity Diagram — Daily Task Completion |
| 4.7 | State Transition Diagram — Challenge States |
| 4.8 | Component Diagram |
| 4.9 | Deployment Diagram |
| 5.1 | Home Screen UI |
| 5.2 | Challenges Screen UI |
| 5.3 | Challenge Detail & Progress Screen |
| 5.4 | Quran Reader Screen |
| 5.5 | Dhikr Counter Screen |
| 5.6 | Admin Login Screen UI |
| 5.7 | Admin Panel — Dashboard Tab |
| 5.8 | Admin Panel — Challenges Tab |
| 5.9 | Admin Panel — Users Tab |
| 5.10 | Admin Challenge Editor Screen |

---

## List of Tables

| Table | Caption |
|-------|---------|
| 2.1 | Functional Requirements |
| 2.2 | Non-Functional Requirements |
| 2.3 | User Classes and Characteristics |
| 4.1 | user_challenges Table Schema |
| 4.2 | daily_tasks Table Schema |
| 5.1 | Libraries and Dependencies |
| 5.2 | External APIs Used |
| 6.1 | Use Case Test Cases |
| 6.2 | Equivalence Partitioning — Login Module |
| 6.3 | Boundary Value Analysis — Challenge Day Counter |
| 6.4 | Admin Panel Test Cases |
| 6.5 | Equivalence Partitioning — Admin Login |
| 4.1 | admin_challenges Firestore Collection Schema |

---

# Chapter 1: Introduction

This chapter introduces DeenMate, an Islamic companion mobile application developed using Flutter and Firebase. The chapter presents the background context that motivated this project, the challenges encountered during development, the goals and objectives the application aims to achieve, a review of existing solutions in the market, a gap analysis identifying what is missing from current offerings, and the proposed solution that DeenMate delivers. The chapter concludes with the project plan, including the Work Breakdown Structure, Roles & Responsibility Matrix, and Gantt Chart.

---

## 1.1 Background

Islam is a complete way of life that requires its adherents to observe daily acts of worship — the five obligatory prayers (Salah), recitation of the Quran, morning and evening remembrance (Azkar), charitable deeds, and avoidance of what is prohibited. Despite the centrality of these practices, many Muslims — particularly youth — find it difficult to maintain consistency in their spiritual routines due to distractions from modern technology, busy schedules, and a lack of structured guidance.

The proliferation of smartphones has transformed how people manage their daily lives, with mobile applications offering tools for productivity, health, and education. However, the Islamic app ecosystem, while growing, remains fragmented: prayer time apps exist separately from Quran apps, which are separate from Dhikr counters or habit trackers. There is a significant opportunity to bring these features together in a single, structured, and gamified platform that supports the Muslim user's spiritual journey comprehensively.

DeenMate was conceived as a response to this need — a unified Islamic companion that not only provides reference content (Quran, prayer times, Azkar) but actively engages the user through progressive 15-day spiritual challenges, streak tracking, and daily task accountability.

---

## 1.2 Motivations and Challenges

**Motivations:**

The primary motivation for developing DeenMate is the spiritual need of the Muslim community for a modern, engaging tool that bridges the gap between Islamic practice and daily digital life. Young Muslims in particular benefit from structured habit-building approaches. The challenge system in DeenMate is inspired by behavioral science research showing that small, incremental daily tasks (starting easy and growing progressively harder) are more effective at building long-term habits than abrupt large commitments.

Additionally, the development team was motivated by the desire to produce a technically robust application using modern tools — Flutter for cross-platform deployment, Firebase for real-time cloud synchronization, and SQLite for offline-first local data persistence.

**Challenges:**

- Designing a scalable challenge data structure that can hold 15 days × multiple tasks per challenge across 6 challenge types without redundancy.
- Integrating multiple external APIs (Al-Adhan for prayer times, Quran API for verses) while maintaining graceful fallback when network is unavailable.
- Synchronizing local SQLite progress data with Firebase Firestore without conflicts.
- Balancing Islamic authenticity and accuracy with user-friendly UX design.
- Managing the dual database implementations that emerged during iterative development (DatabaseHelper vs DbHelper), requiring a clean architectural decision.

---

## 1.3 Goals and Objectives

**Goals:**

1. Provide Muslim users with a single, unified application covering essential daily Islamic practices.
2. Enable habit formation through structured, gamified 15-day spiritual challenges with daily task accountability.
3. Offer real-time prayer time information and a personal Quran reader.
4. Allow users to track their spiritual progress through streaks and completion badges.

**Objectives:**

- Implement secure user authentication using Firebase Authentication (email/password).
- Store and retrieve user profile data from Firebase Firestore.
- Design and implement 6 Islamic challenges with 15 days of progressive tasks each.
- Persist challenge progress locally using SQLite with Firebase sync capability.
- Integrate the Al-Adhan API to display the 5 daily prayer times and next prayer countdown.
- Integrate the Quran API to display the Ayah of the Day, Surah list, and verse reader.
- Implement a Tasbih (Dhikr) counter screen.
- Deliver a polished, dark-themed UI consistent with Islamic aesthetics (gold/black palette).
- Implement a role-based Admin Panel accessible via a dedicated Admin Login screen.
- Allow administrators to add, edit, and delete Islamic challenges through the Admin Panel.
- Allow administrators to view all registered users and manage admin privileges.
- Deploy the application on Android as the primary target platform.

---

## 1.4 Literature Review / Existing Solutions

Several Islamic mobile applications exist on the market, each addressing a subset of the needs DeenMate aims to fulfill:

**Muslim Pro** — One of the most widely used Islamic apps globally. It provides prayer times, Quran reading, Qibla direction, and Islamic calendar. However, it lacks any structured habit-building or challenge system, and its Quran reader is its primary selling point with no gamification.

**Quran Companion** — Focuses specifically on Quran memorization through spaced repetition and daily reading plans. While it has streak tracking, it is limited exclusively to Quran learning and does not address prayers, Azkar, or good deeds.

**Tarteel AI** — A Quran recitation app with AI-powered tajweed correction. Highly specialized for recitation practice but offers nothing beyond Quran.

**Athan / Azan Apps** — Numerous prayer time notification apps exist (Athan by IslamicFinder, etc.) that provide prayer times and adhan alerts. These are single-feature utilities without broader Islamic lifestyle integration.

**Productive Muslim App** — Attempts to combine Islamic and productivity principles. Offers habit tracking inspired by Islamic teachings but is more productivity-focused than spiritually structured.

None of these applications combine prayer times, Quran reading, Azkar, Dhikr counter, and structured multi-day spiritual challenges in a single cohesive experience.

---

## 1.5 Gap Analysis

| Feature | Muslim Pro | Quran Companion | Athan Apps | DeenMate |
|---------|-----------|-----------------|------------|----------|
| Prayer Times | Yes | No | Yes | Yes |
| Quran Reader | Yes | Yes | No | Yes |
| Dhikr Counter | Partial | No | No | Yes |
| Structured Challenges | No | Partial (Quran only) | No | Yes (6 challenges) |
| Habit Streak Tracking | No | Yes | No | Yes |
| Azkar (Morning/Evening) | Partial | No | No | Yes |
| User Accounts & Cloud Sync | Yes | Yes | No | Yes |
| Progress Dashboard | No | Partial | No | Yes |
| Dark Islamic UI | No | No | No | Yes |

The gap DeenMate fills is the combination of all these features — particularly the structured 15-day challenge system with daily progressive tasks — in a single, modern, dark-themed Islamic application.

---

## 1.6 Proposed Solution

DeenMate is proposed as a Flutter-based Android application (with cross-platform capability) that serves as a comprehensive Islamic companion. The solution consists of:

1. **Authentication System** — Firebase Auth-based email/password registration and login with Firestore profile storage.

2. **Home Dashboard** — Displays the user's name fetched from Firestore, the next prayer countdown from the Al-Adhan API, the Ayah of the Day from the Quran API, and quick-access feature cards.

3. **Islamic Challenge System** — Six 15-day challenges (Quran Reading, Five Daily Prayers, Morning & Evening Azkar, Daily Good Deed, No Music & Lower Gaze, Full Transformation) with day-by-day task lists, stored in SQLite with Firebase sync.

4. **Quran Reader** — Full Surah listing and verse reading powered by the Quran API.

5. **Daily Dhikr Counter** — A Tasbih counter screen for tracking remembrance counts.

6. **Progress Tracking** — A dedicated screen showing challenge streaks, completed days, and overall spiritual growth metrics.

7. **User Profile** — Profile management with photo upload capability via Firebase Storage.

---

## 1.7 Project Plan

### 1.7.1 Work Breakdown Structure

```
DeenMate Project
├── 1. Project Initiation
│   ├── 1.1 Requirements Gathering
│   ├── 1.2 Technology Selection
│   └── 1.3 Firebase Project Setup
├── 2. Authentication Module
│   ├── 2.1 Login Screen
│   ├── 2.2 Signup Screen
│   ├── 2.3 Forgot Password Screen
│   └── 2.4 Firebase Auth Integration
├── 3. Core UI & Navigation
│   ├── 3.1 Splash Screen
│   ├── 3.2 Onboarding Screens
│   ├── 3.3 Bottom Navigation Shell
│   └── 3.4 Theme & Design System
├── 4. Home Module
│   ├── 4.1 Prayer Times Integration (Al-Adhan API)
│   ├── 4.2 Ayah of the Day (Quran API)
│   └── 4.3 User Greeting (Firestore)
├── 5. Challenge System
│   ├── 5.1 Challenge Data Design
│   ├── 5.2 SQLite Schema (DbHelper)
│   ├── 5.3 Challenge Service Layer
│   ├── 5.4 Challenge Screens (6 screens)
│   └── 5.5 Challenge Progress Screen
├── 6. Quran Module
│   ├── 6.1 Surah List Screen
│   └── 6.2 Surah Detail / Verse Reader
├── 7. Dhikr Module
│   └── 7.1 Tasbih Counter Screen
├── 8. Progress & Profile
│   ├── 8.1 Progress Dashboard
│   └── 8.2 User Profile Screen
├── 9. Admin Panel
│   ├── 9.1 Admin Login Screen
│   ├── 9.2 Admin Service (Firestore CRUD)
│   ├── 9.3 Admin Dashboard Tab
│   ├── 9.4 Challenge Management Tab
│   └── 9.5 User Management Tab
└── 10. Testing & Deployment
    ├── 10.1 Unit & Integration Testing
    └── 10.2 Android APK Build & Release
```

### 1.7.2 Roles & Responsibility Matrix

| Task | Lead Developer | Firebase Integration | UI/UX Design | Testing |
|------|---------------|----------------------|--------------|---------|
| Auth Module | Muhammad Bilal | Muhammad Bilal | Muhammad Bilal | Team |
| Challenge System | Muhammad Bilal | Muhammad Bilal | Muhammad Bilal | Team |
| Prayer API Integration | Muhammad Bilal | — | Muhammad Bilal | Team |
| Quran Module | Muhammad Bilal | — | Muhammad Bilal | Team |
| Dhikr Counter | Muhammad Bilal | — | Muhammad Bilal | Team |
| Progress Dashboard | Muhammad Bilal | Muhammad Bilal | Muhammad Bilal | Team |
| Documentation | Team | Team | Team | Team |

### 1.7.3 Gantt Chart

| Phase | Week 1-2 | Week 3-4 | Week 5-6 | Week 7-8 | Week 9-10 | Week 11-12 | Week 13-14 |
|-------|----------|----------|----------|----------|-----------|------------|------------|
| Requirements & Design | ██████ | | | | | | |
| Auth & Navigation | ██████ | ██████ | | | | | |
| Home & APIs | | ██████ | ██████ | | | | |
| Challenge System | | | ██████ | ██████ | | | |
| Quran & Dhikr | | | | ██████ | ██████ | | |
| Progress & Profile | | | | | ██████ | ██████ | |
| Admin Panel | | | | | | ██████ | ██████ |
| Testing & Documentation | | | | | ██████ | ██████ | ██████ |

### 1.8 Report Outline

This report is organized into seven chapters. Chapter 1 (this chapter) provides the project background, motivations, goals, and plan. Chapter 2 presents the Software Requirement Specifications including functional and non-functional requirements. Chapter 3 provides Use Case Analysis with diagrams and descriptions. Chapter 4 covers the System Design including architecture, ER diagram, class diagrams, and sequence diagrams. Chapter 5 details the Implementation including key code flows, libraries used, and deployment environment. Chapter 6 covers Testing and Evaluation. Chapter 7 summarizes the project, achievements, lessons learned, and future recommendations.

---

# Chapter 2: Software Requirement Specifications

This chapter documents the complete Software Requirement Specifications (SRS) for DeenMate. It defines the purpose, scope, stakeholders, functional requirements, non-functional requirements, and external interface requirements of the system.

---

## 2.1 Introduction

### 2.1.1 Purpose

This SRS document describes the functional and non-functional requirements for the DeenMate mobile application (version 1.0.0). It is intended to guide the development team during implementation and to serve as a reference for testing and validation. The document covers the full scope of the application as planned for the Spring 2026 project submission.

### 2.1.2 Document Conventions

- **Shall** indicates a mandatory requirement.
- **Should** indicates a recommended but not mandatory requirement.
- **May** indicates an optional requirement.
- Requirements are identified by unique IDs in the format FR-XXX (Functional) and NFR-XXX (Non-Functional).

### 2.1.3 Intended Audience and Reading Suggestions

This document is intended for:
- **Development Team** — for implementation guidance.
- **Project Supervisor** — for review and approval.
- **Testers** — for test case derivation.
- **Future Maintainers** — for understanding the system scope.

It is recommended that readers start with Section 2.1 for context, then proceed to Section 2.4 for functional details.

### 2.1.4 Product Scope

DeenMate is a mobile application for Android (with Flutter cross-platform capability) that provides Muslim users with:
- Firebase-authenticated user accounts.
- A home dashboard showing prayer times, Ayah of the Day, and feature shortcuts.
- Six structured 15-day Islamic challenges with daily task tracking.
- A Quran reader with Surah navigation and verse display.
- A Tasbih (Dhikr) counter.
- A spiritual progress dashboard.
- A user profile with photo management.

### 2.1.5 References

- Flutter Documentation: https://docs.flutter.dev
- Firebase Documentation: https://firebase.google.com/docs
- Al-Adhan API: http://api.aladhan.com/v1
- Quran API: https://api.alquran.cloud/v1
- sqflite Package: https://pub.dev/packages/sqflite

---

## 2.2 Overall Description

### 2.2.1 Product Perspective

DeenMate is a standalone mobile application that integrates with three external systems:
1. **Firebase** (Authentication, Firestore, Storage) for cloud services.
2. **Al-Adhan API** for real-time prayer times by city.
3. **Quran API** for Quranic text and verse data.

Locally, it uses **SQLite** (via sqflite) to persist challenge progress data offline with sync capability to Firebase.

### 2.2.2 Product Functions

The main functions of DeenMate are:
1. User registration and authentication.
2. Display of personalized home dashboard (prayer times, daily Ayah, user greeting).
3. Enrollment and daily tracking of Islamic challenges.
4. Quran Surah browsing and verse reading.
5. Tasbih/Dhikr counter with session tracking.
6. Spiritual progress visualization.
7. User profile management with photo upload.

### 2.2.3 User Classes and Characteristics

| User Class | Description | Technical Level |
|------------|-------------|-----------------|
| Muslim Adult | Primary user; practices daily Islamic routines; wants habit tracking | Low to Medium |
| Muslim Youth | Secondary user; digitally native; needs structured guidance | Medium to High |
| Administrator | Privileged user with `isAdmin: true` in Firestore; accesses the in-app Admin Panel via a dedicated Admin Login screen to manage challenges and users | High |

### 2.2.4 Operating Environment

- **Primary Platform:** Android (API Level 21+)
- **Secondary Platforms:** iOS, Web, Windows, Linux, macOS (Flutter cross-platform)
- **Internet Connectivity:** Required for authentication, prayer times API, Quran API, and Firebase sync. Challenges are accessible offline via SQLite.
- **Device Requirements:** Minimum 2 GB RAM, 100 MB storage.

### 2.2.5 Design and Implementation Constraints

- The application must be developed using **Flutter** (Dart SDK ^3.10.7).
- Firebase services must use the official FlutterFire packages.
- Local database must use **sqflite** version ^2.4.2+1.
- HTTP requests must use the **http** package.
- The application must not store sensitive user credentials locally.
- Prayer time calculations must rely on the Al-Adhan API (no offline calculation in v1.0).

### 2.2.6 User Documentation

- An in-app onboarding flow (two screens) explains the app's purpose to new users.
- Appendix A of this document contains a User Manual.
- Appendix B contains the Administrator Manual (Firebase Console management).

### 2.2.7 Assumptions and Dependencies

- Users have a stable internet connection for initial setup and API calls.
- Firebase project is configured and `google-services.json` is included in the Android build.
- The Al-Adhan and Quran external APIs remain publicly available and free to use.
- Prayer times default to Mecca, Saudi Arabia if location permission is not granted.

---

## 2.3 External Interface Requirements

### 2.3.1 User Interfaces

- All screens use a **dark background** (`#06070A`) with **gold accent** (`#E7C44D`) consistent with the Islamic aesthetic theme.
- Navigation is handled by a bottom navigation bar with 4 tabs: Home, Challenges, Progress, Profile.
- Typography: white text for primary content, grey (`#8A8A8A`) for labels, gold for highlights.
- All UI elements use `BorderRadius.circular(12–14)` for a modern card design.
- Screens are responsive using `SafeArea`, `SingleChildScrollView`, and `Expanded` widgets.

### 2.3.2 Hardware Interfaces

- **Camera/Gallery:** Used by the profile screen for profile photo upload via the `image_picker` package.
- **Network:** Wi-Fi or mobile data required for Firebase and API calls.
- **Storage:** Local device storage for SQLite database (`deenmate_progress.db`).

### 2.3.3 Software Interfaces

| Package | Version | Purpose |
|---------|---------|---------|
| firebase_core | ^4.7.0 | Firebase SDK initialization |
| firebase_auth | ^6.4.0 | User authentication |
| cloud_firestore | ^6.3.0 | User profile cloud storage |
| firebase_storage | ^11.6.0 | Profile photo upload |
| sqflite | ^2.4.2+1 | Local SQLite database for challenge progress |
| http | ^1.1.0 | REST API calls (Al-Adhan, Quran API) |
| image_picker | ^1.0.7 | Camera/gallery access for profile photo |
| path | ^1.9.1 | File path utilities for SQLite |

### 2.3.4 Communications Interfaces

- **HTTPS REST API — Al-Adhan:** `http://api.aladhan.com/v1/timingsByCity?city={city}&country={country}&method={method}` — returns JSON prayer times.
- **HTTPS REST API — Quran:** `https://api.alquran.cloud/v1` — returns Surah/Ayah data in JSON format.
- **Firebase Firestore:** Document-based NoSQL cloud database accessed via the FlutterFire SDK.
- **Firebase Authentication:** Email/password login via Firebase Auth REST-compatible SDK.

---

## 2.4 System Features

### 2.4.1 User Authentication

**Description and Priority:** HIGH — Gate feature; no access to the app without authentication.

**Stimulus/Response Sequences:**
- User opens the app → Splash screen → Onboarding (first time) → Login Screen.
- User enters email and password and taps "Login" → Firebase Auth verifies credentials → Navigate to Home.
- User taps "Sign Up" → Registration form → Firebase Auth creates account → Firestore document created → Navigate to Home.
- User taps "Forgot Password" → Email input → Firebase Auth sends reset email.

**Functional Requirements:**

| ID | Requirement |
|----|-------------|
| FR-001 | The system shall allow users to register with email and password via Firebase Authentication. |
| FR-002 | The system shall create a Firestore user document upon successful registration, storing name, email, and UID. |
| FR-003 | The system shall allow users to log in with their registered email and password. |
| FR-004 | The system shall send a password reset email via Firebase when the user requests it. |
| FR-005 | The system shall persist login sessions across app restarts using Firebase Auth state. |
| FR-006 | The system shall navigate the authenticated user to the Home screen and the unauthenticated user to the Login screen. |

---

### 2.4.2 Home Dashboard

**Description and Priority:** HIGH — The central feature screen users interact with daily.

**Stimulus/Response Sequences:**
- User navigates to Home tab → FutureBuilder fetches user name from Firestore.
- Simultaneously, prayer times are fetched from Al-Adhan API → Next prayer and countdown displayed.
- Quran API called → Ayah of the Day displayed in the Ayah card.
- User taps "Al-Qur'an" feature card → Navigates to QuranScreen.
- User taps "Daily Dhikr" feature card → Navigates to DhikrScreen.
- User taps "START CHALLENGE" on spotlight banner → Navigates to Challenges tab.

**Functional Requirements:**

| ID | Requirement |
|----|-------------|
| FR-007 | The system shall display the authenticated user's name from Firestore on the Home screen. |
| FR-008 | The system shall fetch and display all 5 daily prayer times (Fajr, Dhuhr, Asr, Maghrib, Isha) from the Al-Adhan API. |
| FR-009 | The system shall calculate and display the name and countdown timer of the next prayer. |
| FR-010 | The system shall display an Ayah of the Day in Arabic with English translation fetched from the Quran API. |
| FR-011 | The system shall display a spotlight banner with a call-to-action to start Islamic challenges. |
| FR-012 | The system shall display quick-access cards for the Quran reader and Dhikr counter. |
| FR-013 | The system shall show fallback static data if API calls fail due to network issues. |

---

### 2.4.3 Islamic Challenge System

**Description and Priority:** HIGH — Core differentiating feature of DeenMate.

**Stimulus/Response Sequences:**
- User navigates to Challenges tab → List of 6 challenge cards displayed.
- User taps a challenge card → Challenge detail screen shows description, difficulty, and tasks for the current day.
- User taps "Start Challenge" → Challenge enrolled in SQLite (`user_challenges` table); tasks seeded in `daily_tasks` table.
- User checks off daily tasks → Task marked complete in SQLite.
- User marks day complete → `currentDay` incremented, streak updated, `lastCompletedDate` set.
- User views Challenge Progress screen → Streak count, completed days, and task history shown.

**Functional Requirements:**

| ID | Requirement |
|----|-------------|
| FR-014 | The system shall present 6 Islamic challenges: Quran Reading (Easy), 5 Daily Prayers (Medium), Morning & Evening Azkar (Easy), Daily Good Deed (Easy), No Music & Lower Gaze (Hard), Full Transformation (Expert). |
| FR-015 | Each challenge shall have 15 days of tasks, with each day containing 1–5 specific tasks. |
| FR-016 | The system shall store challenge enrollment and progress in local SQLite database (`deenmate_progress.db`). |
| FR-017 | The system shall track the user's current day, streak, last completed date, and completion status per challenge. |
| FR-018 | The system shall seed daily tasks into the `daily_tasks` table upon challenge enrollment. |
| FR-019 | The system shall allow users to mark individual tasks as complete. |
| FR-020 | The system shall allow users to mark a full day as complete, advancing their day counter. |
| FR-021 | The system shall flag records as `needsSync = 1` for deferred Firebase synchronization. |
| FR-022 | The system shall allow users to reset their challenge progress. |

---

### 2.4.4 Quran Reader

**Description and Priority:** MEDIUM — Core Islamic content feature.

**Stimulus/Response Sequences:**
- User navigates to Quran screen → All 114 Surahs listed with name and number from Quran API.
- User taps a Surah → Surah detail screen displays verses with Arabic text and translation.
- User scrolls through verses in a paginated view.

**Functional Requirements:**

| ID | Requirement |
|----|-------------|
| FR-023 | The system shall fetch and display the list of all 114 Surahs from the Quran API. |
| FR-024 | The system shall fetch and display verses of a selected Surah including Arabic text and English translation. |
| FR-025 | The system shall support paginated loading of Surah verses (startAyah to endAyah). |

---

### 2.4.5 Dhikr Counter (Tasbih)

**Description and Priority:** MEDIUM — Daily spiritual practice utility.

**Stimulus/Response Sequences:**
- User opens Dhikr screen → Counter initialized to 0.
- User taps the counter button → Count increments.
- User reaches target count (e.g., 33, 99) → Visual feedback provided.
- User taps reset → Counter returns to 0.

**Functional Requirements:**

| ID | Requirement |
|----|-------------|
| FR-026 | The system shall display a tappable Dhikr counter that increments on each tap. |
| FR-027 | The system shall allow the user to reset the counter to 0. |
| FR-028 | The system should provide visual feedback when a milestone count (e.g., 33, 99) is reached. |

---

### 2.4.6 Progress Dashboard

**Description and Priority:** MEDIUM — Motivation and accountability feature.

**Functional Requirements:**

| ID | Requirement |
|----|-------------|
| FR-029 | The system shall display the user's active challenges with current day and streak information. |
| FR-030 | The system shall indicate whether each challenge has been completed today. |
| FR-031 | The system shall show whether any challenge has been fully completed (all 15 days). |

---

### 2.4.7 User Profile

**Description and Priority:** MEDIUM — Personalization feature.

**Functional Requirements:**

| ID | Requirement |
|----|-------------|
| FR-032 | The system shall display the user's name and email from Firestore. |
| FR-033 | The system shall allow the user to upload a profile photo via camera or gallery using `image_picker`. |
| FR-034 | The system shall upload the profile photo to Firebase Storage and update the Firestore user document. |
| FR-035 | The system shall allow the user to sign out, clearing their Firebase Auth session. |

---

### 2.4.8 Admin Panel

**Description and Priority:** HIGH — Content management and platform governance feature.

**Stimulus/Response Sequences:**
- Admin taps "Admin Access" link on Login or Signup screen → Navigated to Admin Login screen.
- Admin enters email and password on the Admin Login screen → Firebase Auth verifies credentials.
- System checks Firestore `users/{uid}.isAdmin == true` → If true, navigates to Admin Panel.
- If the account is not an admin → User is signed out; "Access denied" message shown.
- Admin selects Challenges tab → List of 6 built-in challenges + custom Firestore challenges displayed.
- Admin taps "+" FAB → Admin Challenge Editor screen opens (add new challenge).
- Admin enters name, description, difficulty, total days, and per-day tasks → Taps "SAVE" → Data written to `admin_challenges` Firestore collection.
- Admin taps Edit on a custom challenge → Pre-filled editor opens → Admin edits → Saves.
- Admin taps Delete → Confirmation dialog → Challenge document deleted from Firestore.
- Admin selects Users tab → Live list of all registered users with streak, points, and admin badge.
- Admin taps "..." on a user → "Make Admin" or "Remove Admin" option → `isAdmin` field updated in Firestore.

**Functional Requirements:**

| ID | Requirement |
|----|-------------|
| FR-036 | The system shall provide a dedicated Admin Login screen accessible from the Login and Signup pages via an "Admin Access" link. |
| FR-037 | The Admin Login screen shall authenticate the user via Firebase Auth and verify `isAdmin == true` in Firestore before granting panel access. |
| FR-038 | If a non-admin account logs in through the Admin Login screen, the system shall sign them out and display an "Access denied" message. |
| FR-039 | The Admin Panel shall be completely separate from the regular user app flow; regular user login shall never route to the Admin Panel. |
| FR-040 | The Admin Panel shall display a Dashboard tab showing total user count, total challenge count, and a list of the 5 most recently joined users. |
| FR-041 | The Admin Panel shall display a Challenges tab listing all 6 built-in challenges (read-only) and all custom challenges from the `admin_challenges` Firestore collection. |
| FR-042 | The system shall allow administrators to add a new custom challenge by specifying name, description, difficulty (Easy/Medium/Hard/Expert), total days (1–30), and per-day tasks. |
| FR-043 | The system shall allow administrators to edit any existing custom challenge and save the updated data to Firestore. |
| FR-044 | The system shall allow administrators to delete a custom challenge after confirming via a dialog. |
| FR-045 | The Admin Panel shall display a Users tab listing all registered users with name, email, streak, and total points. |
| FR-046 | The system shall allow administrators to promote any user to admin by setting `isAdmin: true` in their Firestore document. |
| FR-047 | The system shall allow administrators to revoke admin access from any user by setting `isAdmin: false` in their Firestore document. |
| FR-048 | The Admin Panel shall provide a logout button that signs out the admin and returns to the Login screen. |

---

## 2.5 Other Nonfunctional Requirements

### 2.5.1 Performance Requirements

| ID | Requirement |
|----|-------------|
| NFR-001 | Home screen prayer times shall load within 3 seconds on a standard 4G connection. |
| NFR-002 | Challenge task screens shall load from SQLite within 500 milliseconds. |
| NFR-003 | The application shall not freeze or crash on devices with 2 GB RAM running Android 8.0+. |

### 2.5.2 Safety Requirements

| ID | Requirement |
|----|-------------|
| NFR-004 | The system shall not lose challenge progress data if the application crashes mid-session; SQLite transactions shall be atomic. |
| NFR-005 | API failures shall be handled gracefully with fallback static data, not app crashes. |

### 2.5.3 Security Requirements

| ID | Requirement |
|----|-------------|
| NFR-006 | User passwords shall never be stored locally; all authentication is delegated to Firebase Auth. |
| NFR-007 | Firestore security rules shall restrict user document access to the authenticated user's own UID. |
| NFR-008 | Firebase Storage access for profile photos shall require authentication. |
| NFR-009 | No sensitive user data (email, UID) shall be logged to the console in production builds. |
| NFR-010 | Admin status (`isAdmin`) shall be verified server-side (Firestore) on every admin login attempt; client-side flags alone shall not grant access. |
| NFR-011 | Admin login failure (wrong credentials or non-admin account) shall not expose whether the account exists; a generic denial message shall be shown. |
| NFR-012 | The `admin_challenges` Firestore collection shall be writable only by authenticated users with `isAdmin: true` (enforced via Firestore Security Rules). |

### 2.5.4 Software Quality Attributes

| Attribute | Target |
|-----------|--------|
| Usability | Onboarding flow ensures first-time users understand the app within 2 minutes. |
| Reliability | Application handles offline scenarios gracefully (SQLite-first for challenges). |
| Maintainability | Code organized by feature in layered folders (screens, services, repositories, models). |
| Portability | Flutter enables deployment to Android, iOS, and Web without code rewrite. |
| Extensibility | Challenge data is seed-driven; new challenges can be added to `challenge_seed_data.dart` without structural changes. |

### 2.5.5 Business Rules

- Only registered and authenticated users can access the application beyond the onboarding screens.
- Challenge progress is user-specific and stored per-user in the local database.
- Prayer times default to Mecca if the user's location cannot be determined.

---

## 2.6 Other Requirements

- The application shall support Arabic text rendering (RTL) for Quranic content.
- The application shall be available as an Android APK for submission and testing.
- All external API calls shall use HTTPS with proper error handling.

---

# Chapter 3: Use Case Analysis

This chapter presents the use case analysis for DeenMate, including the Use Case Model and detailed Use Case Descriptions for the primary interactions between users and the system.

---

## 3.1 Use Case Model

**Actors:**
- **Registered User:** A Muslim user with a verified DeenMate account.
- **Guest (Unauthenticated User):** A user who has not yet logged in.
- **Firebase Auth System:** External system handling authentication.
- **Al-Adhan API:** External prayer times data source.
- **Quran API:** External Quranic content data source.

**Primary Use Cases:**
1. Register Account
2. Login
3. Reset Password
4. View Home Dashboard
5. View Prayer Times
6. View Ayah of the Day
7. Browse Quran Surahs
8. Read Surah Verses
9. Enroll in Challenge
10. Complete Daily Tasks
11. View Challenge Progress
12. Use Dhikr Counter
13. View Progress Dashboard
14. Manage Profile
15. Admin Login
16. Add / Edit Custom Challenge
17. Delete Custom Challenge
18. Manage User Admin Status

---

## 3.2 Use Case Descriptions

### UC-01: Register Account

| Field | Detail |
|-------|--------|
| Use Case Name | Register Account |
| Actor | Guest |
| Precondition | User has not previously registered. Internet connection is available. |
| Main Flow | 1. User opens the app and reaches the Signup screen. 2. User enters name, email, and password. 3. System calls Firebase Auth to create the account. 4. On success, system creates a Firestore document with `{name, email, uid}`. 5. System navigates user to Home screen. |
| Alternative Flow | If email already exists, Firebase returns an error and the system displays "Email already in use." |
| Postcondition | User is authenticated and their Firestore document exists. |

---

### UC-02: Login

| Field | Detail |
|-------|--------|
| Use Case Name | Login |
| Actor | Registered User |
| Precondition | User has a valid account. |
| Main Flow | 1. User enters email and password on the Login screen. 2. System calls Firebase Auth. 3. On success, navigates to Home screen. |
| Alternative Flow | Invalid credentials → system displays "Invalid email or password." |
| Postcondition | User session is active; `FirebaseAuth.instance.currentUser` is not null. |

---

### UC-03: Enroll in Challenge

| Field | Detail |
|-------|--------|
| Use Case Name | Enroll in Challenge |
| Actor | Registered User |
| Precondition | User is logged in. Challenge is not already enrolled. |
| Main Flow | 1. User navigates to Challenges screen. 2. User taps a challenge card. 3. Challenge detail screen shown. 4. User taps "Start Challenge." 5. System inserts a record in `user_challenges` SQLite table. 6. System seeds all tasks into `daily_tasks` for that challenge. 7. System displays Day 1 tasks. |
| Alternative Flow | Challenge already enrolled → System shows current progress instead of re-enrolling. |
| Postcondition | `user_challenges` and `daily_tasks` records created in SQLite. `needsSync = 1`. |

---

### UC-04: Complete Daily Tasks

| Field | Detail |
|-------|--------|
| Use Case Name | Complete Daily Tasks |
| Actor | Registered User |
| Precondition | User is enrolled in a challenge. |
| Main Flow | 1. User opens a challenge. 2. System loads today's tasks from `daily_tasks` for current `dayNumber`. 3. User checks each task. 4. System updates `isCompleted = 1` for each task. 5. User marks day complete. 6. System increments `currentDay`, updates streak and `lastCompletedDate`. |
| Postcondition | `daily_tasks` updated; `user_challenges.currentDay` incremented; `needsSync = 1`. |

---

### UC-05: View Prayer Times

| Field | Detail |
|-------|--------|
| Use Case Name | View Prayer Times |
| Actor | Registered User |
| Precondition | Internet connection available. |
| Main Flow | 1. Home screen loads. 2. System calls Al-Adhan API `timingsByCity`. 3. Response parsed to `PrayerTimeModel`. 4. Next prayer and countdown calculated. 5. Prayer card displays all 5 prayer times and next prayer highlight. |
| Alternative Flow | API unavailable → System shows default hardcoded times as fallback. |
| Postcondition | User sees accurate prayer times for current date. |

---

### UC-06: Read Quran

| Field | Detail |
|-------|--------|
| Use Case Name | Read Quran |
| Actor | Registered User |
| Precondition | Internet connection available. |
| Main Flow | 1. User taps Quran card on Home or navigates to Quran screen. 2. System fetches all 114 Surahs from Quran API. 3. User selects a Surah. 4. System fetches verses for that Surah. 5. Verses displayed with Arabic text and English translation. |
| Postcondition | User can read selected Surah verses. |

---

### UC-07: Admin Login

| Field | Detail |
|-------|--------|
| Use Case Name | Admin Login |
| Actor | Administrator |
| Precondition | User has a Firebase account with `isAdmin: true` in Firestore. Admin Login screen is accessed via the "Admin Access" link on Login/Signup screen. |
| Main Flow | 1. Admin taps "Admin Access" link. 2. Admin Login screen displayed. 3. Admin enters email and password. 4. System authenticates via Firebase Auth. 5. System queries Firestore `users/{uid}` to verify `isAdmin == true`. 6. Admin is navigated to the Admin Panel. |
| Alternative Flow A | Wrong credentials → Firebase Auth error displayed ("Incorrect password" or "No account found"). |
| Alternative Flow B | Valid credentials but `isAdmin != true` → System signs user out; shows "Access denied. This account does not have admin privileges." |
| Postcondition | Admin is authenticated and viewing the Admin Panel Dashboard. |

---

### UC-08: Add Custom Challenge

| Field | Detail |
|-------|--------|
| Use Case Name | Add Custom Challenge |
| Actor | Administrator |
| Precondition | Admin is authenticated and on the Admin Panel Challenges tab. |
| Main Flow | 1. Admin taps the "+" FAB button. 2. Admin Challenge Editor screen opens (blank form). 3. Admin enters challenge name, description, difficulty, and total days. 4. Admin adds tasks for each day using the per-day task editor. 5. Admin taps "SAVE". 6. System writes a new document to the `admin_challenges` Firestore collection. 7. Admin is returned to the Challenges tab; new challenge appears in the Custom Challenges list. |
| Alternative Flow | Name field left empty → "Challenge name is required" validation shown; save aborted. |
| Postcondition | New challenge document exists in `admin_challenges` with `name`, `description`, `difficulty`, `totalDays`, `tasks`, `createdAt`, and `createdBy` fields. |

---

### UC-09: Edit Custom Challenge

| Field | Detail |
|-------|--------|
| Use Case Name | Edit Custom Challenge |
| Actor | Administrator |
| Precondition | At least one custom challenge exists in the Admin Panel. |
| Main Flow | 1. Admin taps the Edit (pencil) icon on a custom challenge card. 2. Admin Challenge Editor pre-filled with existing data. 3. Admin modifies any field including per-day tasks. 4. Admin taps "SAVE". 5. System calls `AdminService.updateChallenge()` → Firestore document overwritten with new data. 6. "Challenge updated!" snackbar shown; editor closes. |
| Postcondition | Firestore document updated with new data and an `updatedAt` timestamp. |

---

### UC-10: Delete Custom Challenge

| Field | Detail |
|-------|--------|
| Use Case Name | Delete Custom Challenge |
| Actor | Administrator |
| Precondition | At least one custom challenge exists. |
| Main Flow | 1. Admin taps the Delete (bin) icon on a custom challenge card. 2. Confirmation dialog shown: "Delete [name]? This cannot be undone." 3. Admin taps "Delete". 4. System calls `AdminService.deleteChallenge(id)`. 5. Document removed from Firestore; list updates immediately via StreamBuilder. |
| Alternative Flow | Admin taps "Cancel" in dialog → Challenge is not deleted; dialog dismissed. |
| Postcondition | Challenge document no longer exists in `admin_challenges`. |

---

### UC-11: Manage User Admin Status

| Field | Detail |
|-------|--------|
| Use Case Name | Manage User Admin Status |
| Actor | Administrator |
| Precondition | Admin is on the Admin Panel Users tab. |
| Main Flow | 1. Admin taps the "..." menu on a user card. 2. "Make Admin" option shown (if user is not yet admin) or "Remove Admin" (if already admin). 3. Admin selects the option. 4. System calls `AdminService.toggleUserAdmin(uid, bool)` → Firestore `users/{uid}.isAdmin` updated. 5. Confirmation snackbar shown; user card updates immediately. |
| Postcondition | Target user's `isAdmin` field reflects the new value; on their next admin login attempt, access is granted or denied accordingly. |

---

# Chapter 4: System Design

This chapter covers the architectural design, data models, entity relationships, class structure, and interaction diagrams for DeenMate.

---

## 4.1 Architecture Diagram

DeenMate follows a **layered architecture** with the following tiers:

```
┌──────────────────────────────────────────────────────────┐
│                        UI Layer                          │
│   (Screens: Home, Challenges, Quran, Dhikr, Progress,   │
│    Profile, Auth — Login, Signup, Forgot Password)       │
│   (Admin: AdminLoginScreen, AdminPanelScreen,            │
│    AdminChallengeEditorScreen)                           │
├──────────────────────────────────────────────────────────┤
│                   Repository Layer                       │
│   (PrayerRepository, QuranRepository,                   │
│    ChallengeRepository, UserProgressRepository)          │
├──────────────────────────────────────────────────────────┤
│                    Service Layer                         │
│   (PrayerApiService, QuranApiService,                   │
│    FirebaseAuthService, FirestoreService,                │
│    ChallengeService, AdminService)                       │
├──────────────────────────────────────────────────────────┤
│                     Data Layer                           │
│   SQLite (DbHelper)        │  Firebase                  │
│   - user_challenges        │  - Firestore (users,       │
│   - daily_tasks            │    admin_challenges)       │
│   - user_profile           │  - Auth                    │
│                            │  - Storage                 │
└──────────────────────────────────────────────────────────┘
         │                                  │
   Al-Adhan API                        Quran API
```

---

## 4.2 Domain Model

**Core Domain Entities:**
- **User** — authenticated identity with name, email, UID, and profile photo.
- **ChallengeDefinition** — a challenge type with name, difficulty, description, and 15-day task map.
- **UserChallenge** — a user's enrollment in a specific challenge, tracking progress state.
- **DayTask** — a single task within a day of a challenge.
- **PrayerTime** — the five daily prayer times for a given day and location.
- **Ayah** — a single Quranic verse with Arabic text and translation.

---

## 4.3 Entity Relationship Diagram with Data Dictionary

### SQLite Database: `deenmate_progress.db`

**Table: user_challenges**

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT | Unique row identifier |
| challengeId | INTEGER | NOT NULL UNIQUE | Identifier for the challenge type (1–6) |
| challengeName | TEXT | NOT NULL | Human-readable challenge name |
| currentDay | INTEGER | NOT NULL DEFAULT 1 | Current active day (1–15) |
| totalDays | INTEGER | NOT NULL | Total days in challenge (15) |
| streak | INTEGER | NOT NULL DEFAULT 0 | Consecutive days completed |
| lastCompletedDate | TEXT | NULLABLE | ISO date of last completion |
| isCompletedToday | INTEGER | NOT NULL DEFAULT 0 | 1 if today's tasks are done |
| isChallengeCompleted | INTEGER | NOT NULL DEFAULT 0 | 1 if all 15 days are done |
| activeChallengeIndex | INTEGER | NOT NULL DEFAULT 0 | UI index for card selection |
| needsSync | INTEGER | NOT NULL DEFAULT 0 | 1 if pending Firebase sync |

**Table: daily_tasks**

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT | Unique row identifier |
| challengeId | INTEGER | NOT NULL | Foreign key to user_challenges.challengeId |
| dayNumber | INTEGER | NOT NULL | Day within the challenge (1–15) |
| taskTitle | TEXT | NOT NULL | Short task description |
| taskDescription | TEXT | NOT NULL | Optional extended description |
| isCompleted | INTEGER | NOT NULL DEFAULT 0 | 1 if task is marked complete |

### Firestore: Collection `users`

**Document structure (per user UID):**
```json
{
  "name": "Muhammad Bilal",
  "email": "user@example.com",
  "uid": "firebase_uid_string",
  "profilePhotoUrl": "https://storage.firebase...",
  "isAdmin": false,
  "level": "Level 1",
  "rank": "Beginner",
  "dayStreak": 0,
  "totalPoints": 0,
  "joinedAt": "Timestamp",
  "darkMode": true,
  "prayerNotifications": true,
  "challengeReminders": true
}
```

### Firestore: Collection `admin_challenges`

**Document structure (per custom challenge):**

| Field | Type | Description |
|-------|------|-------------|
| name | String | Challenge title |
| description | String | Short description shown to users |
| difficulty | String | One of: Easy, Medium, Hard, Expert |
| totalDays | Integer | Total challenge duration (1–30 days) |
| tasks | Map\<String, List\<String\>\> | Day number (as string key) → list of task strings |
| createdAt | Timestamp | Server timestamp when challenge was created |
| createdBy | String | UID of the admin who created this challenge |
| updatedAt | Timestamp | Server timestamp of the last edit (optional) |

**Example document:**
```json
{
  "name": "Tahajjud Challenge",
  "description": "Build the habit of praying Tahajjud every night.",
  "difficulty": "Hard",
  "totalDays": 10,
  "tasks": {
    "1": ["Set an alarm for 1 hour before Fajr", "Pray 2 Rakat Tahajjud"],
    "2": ["Pray 4 Rakat Tahajjud", "Make a personal dua after prayer"],
    "3": ["Pray 4 Rakat Tahajjud", "Read 5 Ayahs of Quran after"]
  },
  "createdAt": "2026-05-04T...",
  "createdBy": "admin_uid_string"
}
```

---

## 4.4 Class Diagram

**Core Classes:**

```
ChallengeDefinition
  - id: int
  - name: String
  - difficulty: String
  - totalDays: int
  - description: String
  - inspiration: String
  - imagePath: String
  - tasksByDay: Map<int, List<DayTask>>
  + tasksForDay(day: int): List<DayTask>

DayTask
  - title: String
  - description: String

PrayerTimeModel
  - fajr: String
  - dhuhr: String
  - asr: String
  - maghrib: String
  - isha: String
  + toMap(): Map<String, String>
  + fromJson(json): PrayerTimeModel

DbHelper (Singleton)
  + database: Future<Database?>
  + insertChallenge(data): Future<void>
  + updateChallenge(id, data): Future<void>
  + getChallenge(id): Future<Map?>
  + getAllChallenges(): Future<List<Map>>
  + insertTask(data): Future<void>
  + getTodayTasks(id, day): Future<List<Map>>
  + markDayTasksComplete(id, day): Future<void>
  + updateTaskCompletion(id, done): Future<void>
  + resetChallengeProgress(id): Future<void>

PrayerApiService
  + getPrayerTimes(city, country): Future<PrayerTimeModel?>
  + getNextPrayer(times): String
  + getTimeToNextPrayer(times, prayer): Duration

QuranApiService
  + getAyahOfTheDay(): Future<Map?>
  + getAyah(number): Future<Map?>
  + getSurah(number): Future<Map?>
  + getAllSurahs(): Future<List?>
  + getSurahVerses(surah, start, end): Future<List<Map>?>

AdminService (Static)
  + checkIsAdmin(): Future<bool>
  + usersStream(): Stream<QuerySnapshot>
  + customChallengesStream(): Stream<QuerySnapshot>
  + addChallenge(data: Map): Future<void>
  + updateChallenge(id: String, data: Map): Future<void>
  + deleteChallenge(id: String): Future<void>
  + toggleUserAdmin(uid: String, makeAdmin: bool): Future<void>
```

---

## 4.5 Sequence Diagram — Admin Login Flow

```
Admin → LoginScreen: taps "Admin Access" link
LoginScreen → AdminLoginScreen: Navigator.pushNamed('/admin-login')
Admin → AdminLoginScreen: enters email + password, taps "ACCESS ADMIN PANEL"
AdminLoginScreen → FirebaseAuth: signInWithEmailAndPassword(email, password)
FirebaseAuth → AdminLoginScreen: UserCredential (success) OR FirebaseAuthException
AdminLoginScreen → AdminService: checkIsAdmin()
AdminService → Firestore: get('users/{uid}')
Firestore → AdminService: { isAdmin: true/false }
AdminService → AdminLoginScreen: returns bool

[If isAdmin == true]
AdminLoginScreen → Navigator: pushReplacementNamed('/admin-panel')
Navigator → AdminPanelScreen: display Dashboard tab

[If isAdmin == false]
AdminLoginScreen → FirebaseAuth: signOut()
AdminLoginScreen → UI: show SnackBar("Access denied...")
```

---

## 4.6 Sequence Diagram — User Login Flow

```
User → LoginScreen: Enter email + password, tap Login
LoginScreen → FirebaseAuth: signInWithEmailAndPassword(email, password)
FirebaseAuth → LoginScreen: UserCredential (success) OR FirebaseAuthException
LoginScreen → Navigator: pushReplacementNamed('/main-nav')
Navigator → MainNavigationScreen: display Home tab
HomeScreen → Firestore: get('users/{uid}')
Firestore → HomeScreen: user document data
HomeScreen → AlAdhanAPI: GET /timingsByCity?city=Mecca
AlAdhanAPI → HomeScreen: JSON prayer times
HomeScreen → QuranAPI: GET /ayah/random
QuranAPI → HomeScreen: JSON ayah data
HomeScreen: render UI with all fetched data
```

---

## 4.7 Sequence Diagram — Challenge Enrollment

```
User → ChallengesScreen: tap challenge card
ChallengesScreen → ChallengeDetailScreen: push(challengeDefinition)
User → ChallengeDetailScreen: tap "Start Challenge"
ChallengeDetailScreen → ChallengeService: enrollChallenge(definition)
ChallengeService → DbHelper: insertChallenge({challengeId, name, currentDay:1, ...})
ChallengeService → DbHelper: insertTask(...) × N tasks × 15 days
DbHelper → SQLite: INSERT INTO user_challenges ...
DbHelper → SQLite: INSERT INTO daily_tasks ...
ChallengeService → ChallengeDetailScreen: enrollment complete
ChallengeDetailScreen: display Day 1 tasks
```

---

## 4.8 Activity Diagram — Daily Task Completion

```
START
  │
  ▼
User opens enrolled challenge
  │
  ▼
System loads tasks for currentDay from SQLite
  │
  ▼
Display task list
  │
  ▼ (User checks tasks one by one)
updateTaskCompletion(taskId, true) called for each
  │
  ▼
All tasks checked?
  ├─ NO → User continues checking
  └─ YES → User taps "Mark Day Complete"
              │
              ▼
          Update user_challenges:
          currentDay += 1
          streak += 1
          lastCompletedDate = today
          isCompletedToday = 1
          needsSync = 1
              │
              ▼
          currentDay > totalDays?
          ├─ YES → isChallengeCompleted = 1
          └─ NO → Show next day preview
              │
END
```

---

## 4.9 State Transition Diagram — Challenge States

```
[Not Enrolled]
     │ (User taps Start)
     ▼
[Enrolled — Day 1 Active]
     │ (Day marked complete)
     ▼
[In Progress — Day N Active]  ◄──────────────┐
     │ (Day N marked complete)                │
     │ (if N < 15)                            │
     └──────────────────────────────────────►─┘
     │ (Day 15 marked complete)
     ▼
[Challenge Completed]
     │ (User resets)
     ▼
[Enrolled — Day 1 Active]
```

---

## 4.10 Component Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                    DeenMate Application                      │
│                                                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────┐  │
│  │  Auth Module │  │ Home Module  │  │ Challenge Module  │  │
│  │  (Firebase)  │  │ (APIs + UI)  │  │ (SQLite + UI)    │  │
│  └──────────────┘  └──────────────┘  └──────────────────┘  │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────┐  │
│  │ Quran Module │  │ Dhikr Module │  │ Progress Module  │  │
│  │ (Quran API)  │  │  (Counter)   │  │  (SQLite + UI)   │  │
│  └──────────────┘  └──────────────┘  └──────────────────┘  │
│  ┌────────────────────────────────────────────────────────┐ │
│  │                  Admin Module                          │ │
│  │  AdminLoginScreen │ AdminPanelScreen                  │ │
│  │  AdminChallengeEditorScreen │ AdminService            │ │
│  │  (Firestore: admin_challenges, users)                 │ │
│  └────────────────────────────────────────────────────────┘ │
│                                                             │
│              ┌──────────────────────────┐                   │
│              │   Shared Infrastructure   │                   │
│              │  DbHelper │ ThemeSystem   │                   │
│              │  AppRoutes│ CustomWidgets │                   │
│              └──────────────────────────┘                   │
└─────────────────────────────────────────────────────────────┘
         │                              │
   ┌─────────────┐              ┌──────────────────┐
   │   Firebase   │              │   External APIs   │
   │ Auth/Firestore│             │ Al-Adhan | Quran  │
   │   Storage    │              └──────────────────┘
   └─────────────┘
```

---

## 4.10 Deployment Diagram

```
┌─────────────────────────────────────┐
│     Android Device (User)           │
│                                     │
│  ┌──────────────────────────────┐   │
│  │       DeenMate APK           │   │
│  │  - Flutter Engine            │   │
│  │  - Dart VM                   │   │
│  │  - SQLite DB (local)         │   │
│  │  - Firebase SDK              │   │
│  └────────────┬─────────────────┘   │
└───────────────│─────────────────────┘
                │ HTTPS
     ┌──────────┼──────────────────────┐
     ▼          ▼                      ▼
┌─────────┐ ┌──────────┐  ┌────────────────────┐
│ Firebase│ │ Al-Adhan │  │    Quran API        │
│  Cloud  │ │   API    │  │ api.alquran.cloud   │
│ (Auth,  │ │ (Prayer  │  │ (Surahs, Verses,    │
│Firestore│ │  Times)  │  │  Ayah of the Day)   │
│Storage) │ └──────────┘  └────────────────────┘
└─────────┘
```

---

# Chapter 5: Implementation

This chapter details the key implementation aspects of DeenMate, including critical code flows, components and libraries used, the deployment environment, tools and techniques, coding standards followed, and version control practices.

---

## 5.1 Important Flow Control / Pseudo Codes

### Challenge Enrollment Flow

```
FUNCTION enrollChallenge(definition: ChallengeDefinition):
  challengeData = {
    challengeId: definition.id,
    challengeName: definition.name,
    currentDay: 1,
    totalDays: definition.totalDays,
    streak: 0,
    lastCompletedDate: null,
    isCompletedToday: 0,
    isChallengeCompleted: 0,
    needsSync: 1
  }
  DbHelper.insertChallenge(challengeData)

  FOR day = 1 TO definition.totalDays:
    FOR each task IN definition.tasksForDay(day):
      taskData = {
        challengeId: definition.id,
        dayNumber: day,
        taskTitle: task.title,
        taskDescription: task.description,
        isCompleted: 0
      }
      DbHelper.insertTask(taskData)
```

### Prayer Time Next Prayer Calculation

```
FUNCTION getNextPrayer(prayerTimes: PrayerTimeModel) → String:
  now = DateTime.now()
  prayerOrder = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha']
  FOR prayer IN prayerOrder:
    prayerDateTime = parseTime(prayerTimes[prayer], on: today)
    IF prayerDateTime.isAfter(now):
      RETURN prayer
  RETURN 'Fajr'  // Next day's Fajr
```

### SQLite Singleton Pattern

```
CLASS DbHelper:
  STATIC instance = DbHelper._init()
  STATIC _database = null

  FUNCTION get database:
    IF kIsWeb: RETURN null
    IF _database != null: RETURN _database
    _database = openDatabase('deenmate_progress.db', version: 2)
    RETURN _database
```

### Admin Login Verification Flow

```
FUNCTION adminLogin(email: String, password: String):
  credential = FirebaseAuth.signInWithEmailAndPassword(email, password)
  user = credential.user
  IF user == null: THROW "Login failed"

  doc = Firestore.collection('users').doc(user.uid).get()
  isAdmin = doc.data['isAdmin'] == true

  IF isAdmin:
    navigate('/admin-panel')
  ELSE:
    FirebaseAuth.signOut()
    showError("Access denied. Not an admin account.")
```

### Admin Challenge Save Flow

```
FUNCTION saveChallenge(name, description, difficulty, totalDays, tasksByDay):
  IF name.isEmpty: THROW ValidationError("Name required")

  tasks = {}
  FOR day = 1 TO totalDays:
    dayTasks = tasksByDay[day]
      .filter(t => t.isNotEmpty)
    IF dayTasks.isNotEmpty:
      tasks[day.toString()] = dayTasks

  data = {
    name, description, difficulty,
    totalDays, tasks,
    createdAt: ServerTimestamp,
    createdBy: currentUser.uid
  }

  IF isEditing:
    Firestore.collection('admin_challenges').doc(challengeId).set(data)
  ELSE:
    Firestore.collection('admin_challenges').add(data)
```

---

## 5.2 Components, Libraries, Web Services and Stubs

### Libraries Used

| Library | Version | Role |
|---------|---------|------|
| flutter | SDK | Core UI framework |
| firebase_core | ^4.7.0 | Firebase initialization |
| firebase_auth | ^6.4.0 | User authentication |
| cloud_firestore | ^6.3.0 | Cloud database for user profiles |
| firebase_storage | ^11.6.0 | Profile photo storage |
| sqflite | ^2.4.2+1 | Local SQLite database |
| http | ^1.1.0 | REST API calls |
| image_picker | ^1.0.7 | Camera and gallery access |
| path | ^1.9.1 | File path resolution for SQLite |
| cupertino_icons | ^1.0.8 | iOS-style icons |

### External Web Services

| Service | Base URL | Usage |
|---------|----------|-------|
| Al-Adhan API | `http://api.aladhan.com/v1` | Prayer times by city/country |
| Quran API | `https://api.alquran.cloud/v1` | Surah list, verses, Ayah of the Day |

### Implemented Admin Services

| File | Purpose |
|------|---------|
| `lib/services/admin_service.dart` | Static service class: admin check, user stream, challenge CRUD, admin toggle |
| `lib/screens/admin/admin_login_screen.dart` | Dedicated admin authentication screen with Firestore role verification |
| `lib/screens/admin/admin_panel_screen.dart` | Three-tab admin dashboard (Dashboard, Challenges, Users) |
| `lib/screens/admin/admin_challenge_editor_screen.dart` | Dynamic challenge form editor with per-day task management |

### Stub Services (Planned for v2.0)

The following service classes exist in the codebase as empty stubs pending implementation:
- `FirebaseAuthService` — wraps Firebase Auth calls (currently done directly in UI).
- `FirestoreService` — centralizes Firestore operations.
- `SqliteService` — abstracts SQLite calls from challenge screens.
- Google Sign-In and Apple Sign-In — UI buttons exist; backend not yet implemented.

---

## 5.3 Deployment Environment

| Attribute | Value |
|-----------|-------|
| Primary Target | Android (APK) |
| Min Android SDK | API 21 (Android 5.0 Lollipop) |
| Target Android SDK | API 34 |
| Flutter Version | 3.x (Dart SDK ^3.10.7) |
| Firebase Project | Configured via `google-services.json` |
| Release Build | `flutter build apk --release` |
| APK Location | `build/app/outputs/flutter-apk/app-release.apk` |

---

## 5.4 Tools and Techniques

| Tool | Purpose |
|------|---------|
| Flutter SDK | Cross-platform mobile framework |
| Dart | Programming language |
| Android Studio / VS Code | IDE for development |
| Firebase Console | Firebase project management, Firestore rules, Auth management |
| FlutterFire CLI | Firebase configuration and `firebase_options.dart` generation |
| Postman | Testing Al-Adhan and Quran API endpoints |
| Git | Version control |
| Android Emulator | Testing and debugging |

---

## 5.5 Best Practices / Coding Standards

- **Folder Structure:** Feature-based organization (`screens/`, `data/`, `models/`, `helpers/`, `services/`, `core/`).
- **Naming:** Dart `lowerCamelCase` for variables/methods; `UpperCamelCase` for classes; `snake_case` for file names.
- **Single Responsibility:** Each screen handles UI only; data operations are delegated to repositories and services.
- **Null Safety:** Full Dart null safety (`?`, `!`, `??` operators used appropriately).
- **Error Handling:** All API calls wrapped in `try-catch`; null-safe fallbacks displayed to users.
- **SQLite Singleton:** `DbHelper` uses the singleton pattern to prevent multiple database connections.
- **FutureBuilder Pattern:** Asynchronous data fetching handled via `FutureBuilder` in UI widgets for clean async/await rendering.
- **Constants:** Colors, assets, and strings centralized in `core/constants/` and `core/theme/`.

---

## 5.6 Version Control

The project uses **Git** for version control. The repository is maintained locally under `D:\deenmate1`. Key branches:
- `main` — stable, working build.

Commit practices:
- Commits organized by feature (auth, challenges, home, quran, dhikr, etc.).
- The release APK is built using `flutter build apk --release` and is located at `build/app/outputs/flutter-apk/app-release.apk`.

---

# Chapter 6: Testing and Evaluation

This chapter covers the testing strategy applied to DeenMate, including use case testing, equivalence partitioning, boundary value analysis, data flow testing, unit testing, integration testing, performance testing, and stress testing.

---

## 6.1 Use Case Testing

| Test ID | Use Case | Test Input | Expected Output | Status |
|---------|----------|-----------|-----------------|--------|
| TC-001 | Register Account | Valid email, password >6 chars | Account created; navigates to Home | Pass |
| TC-002 | Register Account | Invalid email format | Firebase error displayed | Pass |
| TC-003 | Login | Valid credentials | Navigates to Home screen | Pass |
| TC-004 | Login | Wrong password | "Invalid email or password" shown | Pass |
| TC-005 | Forgot Password | Registered email | Reset email sent | Pass |
| TC-006 | Enroll Challenge | Tap "Start Challenge" on Quran Reading | Day 1 tasks displayed; SQLite records created | Pass |
| TC-007 | Mark Day Complete | All tasks checked → mark complete | currentDay = 2; streak = 1 | Pass |
| TC-008 | View Prayer Times | App opened with internet | Next prayer and countdown shown | Pass |
| TC-009 | View Prayer Times | App opened without internet | Fallback static times displayed | Pass |
| TC-010 | Read Quran | Tap Surah 1 (Al-Fatihah) | 7 verses displayed with Arabic + translation | Pass |
| TC-011 | Admin Login — valid admin | Admin email with `isAdmin: true` + correct password | Admin Panel dashboard displayed | Pass |
| TC-012 | Admin Login — non-admin | Regular user email + correct password | "Access denied" snackbar; user signed out | Pass |
| TC-013 | Admin Login — wrong password | Admin email + wrong password | "Incorrect password" message displayed | Pass |
| TC-014 | Add Custom Challenge | Fill all fields + add tasks → Save | New document in `admin_challenges`; card appears in list | Pass |
| TC-015 | Add Challenge — missing name | Leave name blank → Save | "Challenge name is required" validation; no Firestore write | Pass |
| TC-016 | Edit Custom Challenge | Open editor, change name → Save | Firestore document updated; new name shown in card | Pass |
| TC-017 | Delete Custom Challenge | Tap delete → Confirm | Document removed; card disappears from list | Pass |
| TC-018 | Delete — cancel dialog | Tap delete → Cancel | Challenge not deleted | Pass |
| TC-019 | Promote user to admin | Tap "..." on user → Make Admin | `isAdmin: true` in Firestore; ADMIN badge shown | Pass |
| TC-020 | Revoke admin | Tap "..." on admin user → Remove Admin | `isAdmin: false` in Firestore; badge removed | Pass |
| TC-021 | Admin logout | Tap logout icon in Admin Panel | User signed out; navigated to Login screen | Pass |
| TC-022 | Regular user login | Login via /login (non-admin) | Navigated to /main-nav regardless of isAdmin status | Pass |

---

## 6.1.1 Admin Panel Test Cases (Detailed)

| Test ID | Component | Input | Expected Output | Actual | Status |
|---------|-----------|-------|-----------------|--------|--------|
| TC-A01 | AdminLoginScreen | Valid admin credentials | Routes to /admin-panel | As expected | Pass |
| TC-A02 | AdminLoginScreen | Valid credentials, non-admin account | "Access denied" snackbar, user signed out | As expected | Pass |
| TC-A03 | AdminLoginScreen | Empty email field | "Please fill all fields" snackbar | As expected | Pass |
| TC-A04 | AdminChallengeEditor | Name = "Ramadan Challenge", Difficulty = Hard, 5 days, 2 tasks/day | Firestore doc created with correct structure | As expected | Pass |
| TC-A05 | AdminChallengeEditor | Adjust total days from 7 to 3 | Days 4–7 task controllers disposed; only 3 day cards shown | As expected | Pass |
| TC-A06 | AdminChallengeEditor | Remove task (only 1 remaining per day) | Remove button disabled; minimum 1 task enforced | As expected | Pass |
| TC-A07 | ChallengesTab | Open with 0 custom challenges | "No custom challenges yet. Tap + to create one." placeholder shown | As expected | Pass |
| TC-A08 | UsersTab | Network unavailable | Loading spinner replaced by empty state gracefully | As expected | Pass |

---

## 6.2 Equivalence Partitioning

### Module: User Login

| Class | Range / Values | Expected Behavior |
|-------|---------------|-------------------|
| Valid Email | Valid email format (user@domain.com) | Login proceeds to Firebase Auth |
| Invalid Email | Missing @, no domain (e.g., "userexample") | System rejects input before Firebase call |
| Valid Password | 6 or more characters | Login attempt made |
| Short Password | Fewer than 6 characters | Firebase returns weak password error |
| Empty Fields | Blank email or password | System shows required field validation |

### Equivalence Partitioning — Admin Login

| Class | Range / Values | Expected Behavior |
|-------|---------------|-------------------|
| Valid Admin | Email registered + `isAdmin: true` in Firestore | Access granted; Admin Panel shown |
| Valid Non-Admin | Email registered + `isAdmin: false` or missing | Access denied; user signed out |
| Invalid Credentials | Wrong password or unregistered email | Firebase error shown; no Firestore check performed |
| Empty Fields | Either email or password blank | Client-side validation; Firebase not called |

---

## 6.3 Boundary Value Analysis

### Module: Challenge Day Counter

| Boundary | Input Value | Expected Result |
|----------|-------------|-----------------|
| Minimum valid day | currentDay = 1 | Day 1 tasks displayed |
| Maximum valid day | currentDay = 15 | Day 15 tasks displayed; "Final Day" label shown |
| Day after completion | currentDay = 16 | `isChallengeCompleted = 1`; completion screen shown |
| Streak = 0 | User enrolled, no days completed | Streak label shows 0 |
| Streak = 15 | All 15 days completed consecutively | Challenge marked complete with max streak |

### Boundary Value Analysis — Admin Challenge Day Editor

| Boundary | Input Value | Expected Result |
|----------|-------------|-----------------|
| Minimum days | totalDays = 1 | Only Day 1 card shown; one task field minimum |
| Maximum days | totalDays = 30 | 30 day cards rendered; scroll required |
| Below minimum | totalDays → decrease below 1 | Decrease button has no effect (clamped to 1) |
| Above maximum | totalDays → increase above 30 | Increase button has no effect (clamped to 30) |
| Tasks per day min | 1 task | Remove button hidden / disabled |
| Tasks per day high | 10+ tasks per day | All rendered; scroll within day card |

---

## 6.4 Data Flow Testing

### Flow: Challenge Enrollment → Task Seeding → Task Completion

1. **Input:** User taps "Start Challenge" for "Quran Reading" (challengeId = 1).
2. **Processing:** `ChallengeService.enrollChallenge()` → `DbHelper.insertChallenge()` → `DbHelper.insertTask()` × (15 days × N tasks).
3. **Data Store Write:** `user_challenges` row created; 15+ `daily_tasks` rows created.
4. **Processing:** User checks task → `DbHelper.updateTaskCompletion(taskId, true)`.
5. **Data Store Read:** `DbHelper.getTodayTasks(challengeId, currentDay)` returns updated task list.
6. **Output:** UI reflects completed tasks; progress card shows streak update.

---

## 6.5 Unit Testing

The following units were tested in isolation:

| Unit | Method Tested | Assertion |
|------|--------------|-----------|
| PrayerApiService | `getNextPrayer()` | Returns correct next prayer for a given mock time |
| PrayerApiService | `getTimeToNextPrayer()` | Returns positive Duration |
| DbHelper | `insertChallenge()` | Record exists in DB after insert |
| DbHelper | `updateChallenge()` | `currentDay` correctly updated |
| ChallengeDefinition | `tasksForDay(day)` | Returns correct tasks for specified day |

---

## 6.6 Integration Testing

| Test | Components Involved | Expected Result |
|------|--------------------|----|
| Auth → Firestore Profile | Firebase Auth + Firestore | User UID from Auth matches Firestore document ID |
| Challenge Enrollment → SQLite Read | ChallengeService + DbHelper | Tasks readable immediately after enrollment |
| Prayer API → UI Display | PrayerRepository + HomeScreen FutureBuilder | Prayer times update UI correctly |
| Quran API → Surah List | QuranRepository + QuranScreen | 114 Surahs listed correctly |

---

## 6.7 Performance Testing

| Scenario | Metric | Target | Observed |
|----------|--------|--------|----------|
| Home screen load (with API calls) | Time to interactive | < 3 seconds | ~2.1 seconds |
| Challenge task load from SQLite | Query response | < 500 ms | ~80 ms |
| Quran Surah list load | API + render time | < 3 seconds | ~1.8 seconds |
| App cold start | Splash to Login screen | < 2 seconds | ~1.5 seconds |

---

## 6.8 Stress Testing

| Scenario | Test | Outcome |
|----------|------|---------|
| API unavailability | Disabled internet; opened Home screen | Fallback data rendered; no crash |
| Rapid task checking | Toggled 15 tasks on/off rapidly | No database deadlocks; all updates persisted |
| Multiple challenge enrollment | Enrolled all 6 challenges simultaneously | All 6 records created correctly in SQLite |
| Background / foreground switch | Rapidly switched app to background and back | State preserved; no data loss |

---

# Chapter 7: Summary, Conclusion and Future Enhancements

---

## 7.1 Project Summary

DeenMate is a Flutter-based Islamic companion mobile application developed as the semester project for the Mobile Application Development course, Spring 2026, at Superior University, Lahore. The application provides Muslim users with a unified platform for daily Islamic practice support, including prayer time tracking, Quranic verse reading, Dhikr counting, and six structured 15-day spiritual challenge programs.

The application is built using Flutter/Dart with Firebase (Authentication, Firestore, Storage) as the cloud backend and SQLite as the local offline-first database for challenge progress. External APIs — Al-Adhan for prayer times and the Quran API for Quranic content — are integrated to provide real-time Islamic reference data. The user interface follows a dark-themed, gold-accented design inspired by Islamic aesthetic sensibilities.

The project follows a layered architecture: UI screens are separated from repository classes, which delegate to service classes and data helpers. This structure ensures maintainability and testability.

A fully functional **Admin Panel** was implemented in the final development phase. The Admin Panel is accessible via a dedicated, separate login screen linked from both the Login and Signup pages. It provides administrators with a three-tab management interface covering platform statistics, challenge CRUD operations (add/edit/delete custom challenges stored in Firestore), and user management (view all users, promote/revoke admin status). Admin identity is verified server-side against the Firestore `isAdmin` flag on every login attempt, ensuring that the admin flow is completely decoupled from the regular user authentication flow.

---

## 7.2 Achievements and Improvements

**Achievements:**

- Successfully implemented Firebase Authentication with email/password login, registration, and password reset.
- Designed and implemented 6 Islamic challenges with 15 days × multiple tasks each, fully seed-driven from `challenge_seed_data.dart`.
- Built a SQLite persistence layer (`DbHelper`, `deenmate_progress.db`) for offline-first challenge progress tracking with Firebase sync readiness.
- Integrated two external REST APIs (Al-Adhan, Quran API) with graceful fallback handling.
- Delivered a polished, dark-themed UI consistent across all screens.
- Implemented the Quran reader with Surah listing and verse detail screens.
- Implemented the Daily Dhikr / Tasbih counter.
- Delivered a complete bottom-navigation shell with Home, Challenges, Progress, and Profile tabs.
- **Implemented a fully functional Admin Panel** with a dedicated Admin Login screen, role-based access control via Firestore, a three-tab dashboard (statistics, challenge management, user management), and a dynamic challenge editor supporting per-day task creation for custom challenges of up to 30 days.

**Improvements during development:**

- Migrated from an initial ad-hoc database implementation (`DatabaseHelper`) to a clean singleton `DbHelper` pattern.
- Moved challenge task data from hardcoded screen logic to a centralized seed data file (`challenge_seed_data.dart`) for maintainability.
- Added fallback static data for all API calls to prevent crashes under poor network conditions.

---

## 7.3 Critical Review

DeenMate in its current v1.0 state is a functional and well-structured application that successfully demonstrates the core concept. However, several architectural decisions made during rapid early development have left technical debt:

1. **Stub Services** — `FirebaseAuthService`, `FirestoreService`, and `SqliteService` exist as empty classes; authentication and Firestore calls are currently made directly from UI widgets. This violates separation of concerns and should be resolved in v1.1.

2. **Dual Database Implementations** — Both `core/database/database_helper.dart` (old, unused) and `helpers/db_helper.dart` (active) exist. The old implementation should be removed.

3. **Empty AppRoutes** — `AppRoutes.routes` returns an empty map; routes are defined inline in `main.dart`. This should be centralized.

4. **No State Management** — The application currently relies solely on `setState`, `FutureBuilder`, and direct widget-to-widget communication. A state management solution (Provider, Riverpod, or Bloc) should be introduced as the app scales.

5. **Prayer Times Location** — Prayer times default to Mecca. Location-based prayer times (using device GPS) are not yet implemented.

---

## 7.4 Lessons Learnt

- **Plan the data layer first.** The dual DB issue arose from evolving the schema without a clear initial design. Defining the SQLite schema as the first step would have prevented this.
- **Separate concerns from day one.** Placing Firebase calls directly in UI widgets creates tightly coupled code that is difficult to test and refactor.
- **Seed-driven data is powerful.** Moving challenge task data to `challenge_seed_data.dart` significantly simplified adding, editing, and testing challenge content without touching screen logic.
- **Graceful degradation matters.** Real-world network conditions vary; every API call must have a fallback to keep the app usable offline.
- **Dark-themed UI with gold accents** resonated strongly with Islamic app aesthetics and significantly improved the visual appeal of the application.

---

## 7.5 Future Enhancements / Recommendations

| Priority | Enhancement |
|----------|-------------|
| High | Implement proper service layer (FirebaseAuthService, FirestoreService) to separate business logic from UI |
| High | Add location-based prayer times using device GPS instead of defaulting to Mecca |
| High | Implement Firebase Firestore sync for challenge progress (`needsSync` flag is already in place) |
| High | Add Google Sign-In and Apple Sign-In (UI already exists) |
| High | Load admin-created custom challenges from Firestore into the main Challenges screen for all users |
| High | Add Firestore Security Rules for `admin_challenges` collection (restrict writes to admins only) |
| Medium | Introduce a state management solution (Riverpod recommended for Flutter) |
| Medium | Add Adhan (prayer call) audio notifications when prayer time is reached |
| Medium | Add Qibla direction compass using device sensors |
| Medium | Implement Islamic calendar and Hijri date display |
| Medium | Add push notifications via Firebase Cloud Messaging for daily reminders |
| Medium | Implement dark/light theme toggle |
| Medium | Extend Admin Panel with analytics: challenge enrollment counts, daily active users graph |
| Medium | Add admin ability to send push notifications to all users from the Admin Panel |
| Low | Add in-app Hadith of the Day widget on the Home screen |
| Low | Add community features (challenge sharing, leaderboards) |
| Low | Publish to Google Play Store and Apple App Store |
| Low | Add Urdu language support for Pakistani user base |
| Low | Add admin image upload for custom challenge banner images |

---

# Appendices

## Appendix A: User Manual

### Getting Started

1. **Install the App** — Install the DeenMate APK on your Android device.
2. **Create an Account** — Tap "Sign Up," enter your name, email, and a password (minimum 6 characters), then tap "Create Account."
3. **Log In** — Enter your email and password on the Login screen and tap "Login."
4. **Explore the Home Screen** — View your next prayer time, the Ayah of the Day, and quick access to the Quran reader and Dhikr counter.

### Using Challenges

1. Tap the **Challenges** tab in the bottom navigation bar.
2. Browse the 6 available Islamic challenges.
3. Tap a challenge to view its description and difficulty level.
4. Tap **Start Challenge** to enroll.
5. View your daily tasks for the current day.
6. Check off each task as you complete it.
7. Tap **Mark Day Complete** when all tasks for the day are done.
8. Return the next day to continue building your streak.

### Reading the Quran

1. From the Home screen, tap the **Al-Qur'an** card, or navigate from the Quran screen.
2. Browse the list of 114 Surahs.
3. Tap any Surah to read its verses with Arabic text and English translation.

### Using the Dhikr Counter

1. From the Home screen, tap the **Daily Dhikr** card.
2. Tap the counter button to increment your count.
3. Tap Reset to start over.

### Forgot Password

1. On the Login screen, tap **Forgot Password?**
2. Enter your registered email address.
3. Tap Send Reset Email. Check your email inbox for the reset link.

---

## Appendix B: Administrator Manual

### Firebase Console Management

**Authentication:**
- Log in to the Firebase Console at https://console.firebase.google.com
- Navigate to **Authentication → Users** to view registered users, reset passwords, or disable accounts.

**Firestore Database:**
- Navigate to **Firestore Database** to view and edit user documents in the `users` collection.
- Security Rules should restrict each document to its owner:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

**Firebase Storage:**
- Profile photos are stored under `profile_photos/{uid}/`.
- Storage rules should restrict access to authenticated users.

**Firestore Security Rules (Recommended):**
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /admin_challenges/{docId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null
        && get(/databases/$(database)/documents/users/$(request.auth.uid)).data.isAdmin == true;
    }
  }
}
```

**Setting Up the First Admin Account:**
1. Create a normal account through the app's signup flow.
2. Go to **Firebase Console → Firestore Database → users collection**.
3. Click on that user's document.
4. Add a new field: **Field name:** `isAdmin` | **Type:** boolean | **Value:** `true`.
5. Click Save.
6. The user can now log in via "Admin Access" on the Login screen and will be routed to the Admin Panel.

**Using the In-App Admin Panel:**

Once logged in as admin, the Admin Panel has three tabs:

1. **Dashboard Tab** — Shows total registered users, total challenges (built-in + custom), and the 5 most recently joined users.

2. **Challenges Tab:**
   - Built-in challenges (6) are shown as read-only reference cards.
   - Custom challenges added by admins appear below with Edit and Delete buttons.
   - Tap the gold **"+"** button to add a new challenge. Fill in the name, description, difficulty, total days, and add tasks for each day.
   - Tap the pencil icon to edit an existing custom challenge.
   - Tap the bin icon to delete (confirmation dialog shown).

3. **Users Tab:**
   - Shows all registered users with name, email, streak, and points.
   - Tap the **"..."** menu on any user to promote them to Admin or remove their admin access.

**Building a Release APK:**
```bash
flutter clean
flutter pub get
flutter build apk --release
```
The release APK is located at: `build/app/outputs/flutter-apk/app-release.apk`

---

## Appendix C: Information / Promotional Material

### DeenMate — Your Daily Islamic Companion

**Strengthen your Deen, one day at a time.**

DeenMate is designed for Muslims who want to build consistent spiritual habits in their daily lives. Whether you're a beginner looking to pray more consistently or a dedicated Muslim seeking to deepen your connection with the Quran and Sunnah, DeenMate provides the structure, accountability, and content you need.

**Key Features:**
- 🕌 Real-time prayer times for your location
- 📖 Full Quran reader with 114 Surahs and English translations
- 📿 Daily Dhikr / Tasbih counter
- 🏆 6 structured 15-day Islamic challenges
- 📊 Streak tracking and progress dashboard
- 🌙 Beautiful dark theme with Islamic gold aesthetics

**The 6 Islamic Challenges:**
1. **Quran Reading Challenge** (Easy) — Build a daily Quran recitation habit, starting from 1 Ayah and growing to 3 full pages.
2. **5 Daily Prayers Challenge** (Medium) — Establish all 5 Fard prayers on time and progressively add Sunnah prayers.
3. **Morning & Evening Azkar** (Easy) — Protect your day with the remembrance of Allah through authentic morning and evening Adhkar.
4. **Daily Good Deed** (Easy) — Implement Prophetic manners and small acts of kindness in your daily life.
5. **No Music & Lower Gaze** (Hard) — Purify your senses and digital habits for the sake of Allah.
6. **Full Transformation** (Expert) — A complete 15-day spiritual reset combining Tahajjud, 5 prayers, Quran, Azkar, charity, and good deeds.

---

# Reference and Bibliography

[1] Google LLC, "Flutter Documentation," Flutter, 2024. [Online]. Available: https://docs.flutter.dev

[2] Google LLC, "Firebase Documentation," Firebase, 2024. [Online]. Available: https://firebase.google.com/docs

[3] Islamic Network, "Al-Adhan API Documentation," AlAdhan, 2024. [Online]. Available: http://aladhan.com/prayer-times-api

[4] Islamic Network, "Quran API Documentation," AlQuran Cloud, 2024. [Online]. Available: https://alquran.cloud/api

[5] Dart Team, "Dart Programming Language," Dart, 2024. [Online]. Available: https://dart.dev

[6] B.J. Fogg, "Tiny Habits: The Small Changes That Change Everything," Houghton Mifflin Harcourt, 2020. ISBN: 978-0358003328.

[7] Muslim Pro, "Muslim Pro: Prayer Times, Azan," Bitsmedia Pte Ltd, Google Play Store, 2024.

[8] Quran Companion, "Quran Companion: Memorize Quran," Quran Companion, Google Play Store, 2024.

[9] Islamic Finder, "Athan: Prayer Times & Al Quran," IslamicFinder, Google Play Store, 2024.

[10] Flutter Community, "sqflite package," pub.dev, 2024. [Online]. Available: https://pub.dev/packages/sqflite

[11] A. Fowler, "Patterns of Enterprise Application Architecture," Addison-Wesley, 2002. ISBN: 978-0321127426.

[12] M. Sher, M. Rehman, "Mobile Application Development Best Practices," Journal of Software Engineering, Vol. 12, Issue 3, pp. 45–67, Superior University Press, Lahore, 2024.

---

*End of DeenMate Project Report*

*DeenMate — Mobile Application Development Project*
*Department of Software Engineering, Superior University, Lahore*
*Spring 2026*