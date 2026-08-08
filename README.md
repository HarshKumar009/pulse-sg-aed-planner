# 🚑 PulseSG — Singapore AED Route & Planning Simulator
**SGTDP 2026 AI Hackathon | Lane 1: Discovery & Routing**

PulseSG is an offline-first mobile spatial simulation prototype built to evaluate and rank public Automated External Defibrillator (AED) access in Singapore. It transforms imperfect historical registry data into actionable, time-sensitive navigation and planning insights.

---

## 🎯 What We Built
A cross-platform Flutter application leveraging **Clean Architecture**, **BLoC State Management**, and an on-device heuristic spatial optimization engine. It provides a command-center interface to simulate pedestrian routes to AEDs while respecting building operating hours and floor retrieval penalties.

## ⚠️ Critical Boundary & Safety Notice
> **Prototype for planning and simulation only — not for emergency use.** In an emergency in Singapore, call 995 immediately and follow SCDF instructions. This prototype does not connect to SCDF, 995, or live emergency dispatch services.

---
## 📱 Pre-Built Executable (APK)
For quick evaluation without setting up the Flutter SDK, a pre-compiled Android release build (APK) is available directly in this repository under the [`apk/`](apk/) folder:
* **Path:** [`apk/app-release.apk`](apk/) 

---

## 🛠️ Tech Stack & Packages Used
Built using Flutter and Dart. The repository relies on the following key production dependencies (`pubspec.yaml`):
* **`flutter_bloc` (^8.1.3):** Enterprise-grade state management.
* **`get_it` (^7.6.0):** Dependency Injection service locator.
* **`flutter_map` (^6.0.0):** Interactive OpenStreetMap rendering.
* **`latlong2` (^0.9.0):** Haversine spatial distance calculations.
* **`intl` (^0.19.0):** Date, time, and simulation formatting.
* **`http` (^1.1.0):** Offline-first pedestrian routing interface.

---

## 🚀 Setup & Installation Instructions

To successfully build, run, and evaluate this repository locally:

### Prerequisites
* Flutter SDK (v3.0 or higher installed)
* Dart SDK
* Android Studio / VS Code with Android Emulator or iOS Simulator.

### Step-by-Step Run Guide
1. Clone the repository:
   ```bash
   git clone https://github.com/HarshKumar009/pulse-sg-aed-planner.git
   cd pulse-sg-aed-planner