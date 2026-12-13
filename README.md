# TraceChain · Digital food traceability

A Flutter prototype for following ingredients through processing and narrowing a recall to affected batches. A QR code identifies a batch. The [traceability engine](lib/services/traceability_engine.dart) records what happened to it when it was split, transported or combined with another batch.

## Try a recall

1. Create a sample batch **A** and record a checkpoint.
2. Split it into **A1** and **A2**. Combine **A1** with a separate batch **B** to make **C**.
3. Trace **C** backward. Its history should include both input branches.
4. Trace a suspected issue in **B** forward. Check that **C** is in scope and that **A2** remains outside that path.

```mermaid
flowchart TD
    A[Source A] --> A1[Lot A1]
    A --> A2[Lot A2]
    A1 --> C[Product C]
    B[Source B] --> C
```

## Run the app

Install Flutter and the Android SDK. Connect a device with camera access to test QR scanning.

```bash
git clone https://github.com/sanscraftscodes/Digital_Food_Traceability_System.git
cd Digital_Food_Traceability_System
flutter doctor
flutter pub get
flutter run
```

For a browser walkthrough, use `flutter run -d chrome`. Check camera behavior separately on Android.

## Code tour

- [App startup](lib/main.dart) initializes the local engine and wires up Flutter providers.
- [Batch operations](lib/services/traceability_engine.dart) cover checkpoints, splits, merges and recall events.
- Use demo records to explore genealogy before creating new sample batches.

Built for the Smart Kopargaon Hackathon.

<details>
<summary>Original hackathon brief and feature notes</summary>

TraceChain 🌱

Digital Food Traceability System

From Origin to Consumer. Every Batch. Every Step. Traceable.

TraceChain is a local-first digital food traceability MVP that tracks food batches across the supply chain using QR-based identification, batch genealogy, role-based access, checkpoints, quantity reconciliation, safety alerts, and targeted recalls.

🚀 Key Features

RBAC — Separate Farmer, Processor, Distributor, Retailer, and Regulator accounts with role-based permissions.

Batch Management — Create and track batches with product, quantity, unit, origin, and expiry information.

QR Codes — Generate and scan batch QR codes to identify and verify physical batches.

Checkpoints — Record location, quantity, temperature, humidity, and operational events.

Split & Merge — Divide batches or combine them while preserving parent-child relationships.

Quantity Reconciliation — Prevent invalid quantities and track processing loss.

Batch Genealogy — Detailed expandable journey showing how batches are created, split, merged, processed, and distributed.

Forward & Backward Traceability — Trace products to their source or identify downstream affected batches.

Food Safety — Detect rule violations such as temperature excursions.

Targeted Recalls — Identify affected downstream batches and locations through genealogy.

Consumer Verification — Scan a QR to view a product's journey and current safety/recall status.

Offline-First MVP — Core functionality works using local data without requiring a cloud backend.

🏗️ Architecture

Flutter App
    ↓
Traceability Engine
    ↓
Local Storage
    ↓
Batches • Events • Genealogy • Alerts • Recalls

🛠️ Tech Stack

Frontend: Flutter / Dart

Platform: Android + Web

QR: QR generation + mobile camera scanning

Storage: Local-first storage

Authorization: Role-Based Access Control

Core Logic: Local Traceability Engine

Version Control: Git / GitHub

▶️ Run

Prerequisites

Flutter SDK, Android Studio/SDK, and Git.

git clone https://github.com/sanscraftscodes/Digital_Food_Traceability_System.git
cd Digital_Food_Traceability_System
flutter pub get
flutter run

For web:

flutter run -d chrome

QR scanning is primarily intended for the physical Android application.

🔄 Demo Flow

Login
 ↓
Create Batch + QR
 ↓
Scan QR
 ↓
Checkpoint
 ↓
Split
 ↓
Merge / Process
 ↓
Batch Genealogy
 ↓
Forward / Backward Trace
 ↓
Safety Alert
 ↓
Targeted Recall
 ↓
Consumer QR Verification

🎯 Core Value

TraceChain is more than a QR-code application. It preserves how a food batch moves and transforms through the supply chain, enabling accountable operations and targeted food-safety recalls.

Don't just track where a product is. Track how it got there.

Smart Kopargaon Hackathon

TraceChain — Digital Food Traceability System

</details>
