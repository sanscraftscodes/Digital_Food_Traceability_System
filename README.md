TraceChain 🌱

Digital Food Traceability System

From Origin to Consumer. Every Batch. Every Step. Traceable.

TraceChain is a digital food traceability system that maintains the journey of food batches across the supply chain — from farmers and producers to processors, distributors, retailers, regulators, and consumers.

The MVP is intentionally local-first and offline-capable, focusing on proving the core traceability workflow without requiring cloud infrastructure.

🎯 Problem

When a food-safety issue occurs, identifying the contaminated product is only the beginning.

A supply chain needs to answer:

Where did this batch originate?

What checkpoints did it pass through?

Was it split or merged?

Which batches were created from it?

Where did the affected product go?

Which locations need to be recalled?

Can a consumer verify the product?

TraceChain creates a connected digital trail for every batch.

💡 Solution

Every food batch receives a unique digital identity and QR code.

The system tracks:

Production
    ↓
Checkpoint
    ↓
Split
    ↓
Processing / Transformation
    ↓
Merge
    ↓
Shipment
    ↓
Receiving
    ↓
Retail
    ↓
Consumer Verification

Because batch relationships are preserved, TraceChain supports both forward and backward traceability.

Forward Traceability

Source Batch
     ↓
Child Batches
     ↓
Processed Batches
     ↓
Distribution
     ↓
Retail Locations

Backward Traceability

Finished Product
       ↓
Processed Batch
       ↓
Input Batches
       ↓
Original Batch
       ↓
Producer / Origin

✨ Key Features

1. Role-Based Access Control

Each participant has a separate identity, organization, and role.

Supported roles:

👨‍🌾 Farmer / Producer

🏭 Processor / Factory

🚚 Distributor

🏪 Retailer

🛡️ Regulator

Different roles have different permissions.

Login
  ↓
Scan Batch QR
  ↓
Identify Batch
  ↓
Check Permissions
  ↓
Perform Authorized Operation
  ↓
Record Event

Every operational event is associated with the authenticated user and organization.

2. Batch Creation

Producers can create origin batches using:

Product name

Quantity

Unit

Origin

Production date

Expiry date

Example:

Product: Tomatoes
Quantity: 1000 kg
Origin: Kopargaon Farm

Each batch receives a unique ID such as:

TC-2026-0001

3. QR Code Generation & Scanning

Every batch receives a QR code representing its digital identity.

The mobile scanner:

Requests camera permission

Opens the camera

Detects the QR

Decodes the batch ID

Retrieves the corresponding batch

Displays its information and journey

The QR connects the physical food batch with its digital traceability record.

4. Supply-Chain Checkpoints

Authorized users can record:

Batch

Product

Quantity

Unit

Location

Checkpoint type

Temperature

Humidity

Notes

Timestamp

User

Organization

Product, current quantity, and unit are automatically fetched from the batch.

5. Batch Splitting

A batch can be divided into multiple downstream batches.

TC-0001
1000 kg
   │
   ├── TC-0002
   │   600 kg
   │
   └── TC-0003
       350 kg

Remaining: 50 kg

The system:

Inherits product and unit

Creates child batches

Preserves parent-child relationships

Records the split event

Reconciles quantities

Prevents quantities exceeding the available amount

6. Batch Merging

Multiple batches can be combined during processing.

TC-0002 → 600 kg
TC-0003 → 350 kg

Total Input → 950 kg
Processing Loss → 50 kg

Output → TC-0004
         900 kg

Current quantities are used and both input relationships are preserved.

7. Quantity Reconciliation

TraceChain prevents inconsistent quantities.

For a split:

Parent Quantity
=
Allocated Children
+
Remaining Quantity

For a transformation:

Input Quantity
=
Output Quantity
+
Processing Loss

Units remain consistent unless an explicit processing/transformation operation changes them.

8. Batch Genealogy

Batch genealogy is the core of TraceChain.

The system preserves:

Split relationships

Merge relationships

Transformation relationships

Parent-child relationships

Example:

                 TC-0001
                1000 kg
                    │
             ┌──────┴──────┐
             ▼             ▼
          TC-0002       TC-0003
          600 kg        350 kg
             │             │
             └──────┬──────┘
                    ▼
                 TC-0004
                  900 kg
                    │
                    ▼
               Distribution
                    │
                    ▼
                  Retail

9. Detailed Journey Timeline

Every batch has a detailed journey containing:

Creation

Checkpoints

Split

Merge

Processing

Transformation

Shipment

Receiving

Safety alerts

Recall

Split and merge events can be expanded to show their individual input/output batches, quantities, timestamps, locations, operators, and organizations.

10. Food-Safety Rules

Checkpoint data can be evaluated against configured safety rules.

Example:

Allowed: 2°C – 8°C
Recorded: 12.4°C

Result:

⚠ TEMPERATURE EXCURSION

Batch flagged for review.

Other rules can include:

Expired batch

Quantity mismatch

Invalid operation

Recalled batch

Missing information

11. Targeted Recalls

An authorized regulator can initiate a recall from an affected batch.

TraceChain follows the genealogy:

Affected Source
      ↓
TC-0002
      ↓
TC-0004
      ↓
Distributor
      ↓
Retail Locations

Only connected downstream batches and locations are identified, enabling targeted recalls instead of unnecessarily affecting unrelated products.

12. Consumer Verification

Consumers can scan the product QR to see:

Product

Batch ID

Origin

Short product journey

Verification status

Recall status

Example:

TRACECHAIN VERIFIED

Product: Tomato Product
Batch: TC-2026-0004

Journey:
Farm
 ↓
Processing
 ↓
Split
 ↓
Merge
 ↓
Distribution
 ↓
Retail

Status:
✓ VERIFIED

If recalled:

🔴 RECALLED — DO NOT CONSUME

Sensitive internal information is not exposed.

🏗️ MVP Architecture

                    TRACECHAIN MVP
                         │
             ┌───────────▼───────────┐
             │      Flutter App      │
             │                       │
             │ Dashboard             │
             │ Batch Management      │
             │ Checkpoints           │
             │ QR Generator          │
             │ QR Scanner            │
             │ Traceability          │
             │ Recall                │
             │ Regulator Dashboard   │
             └───────────┬───────────┘
                         │
                   Local State
                         │
             ┌───────────▼───────────┐
             │  Traceability Engine  │
             │                       │
             │ Batch Genealogy       │
             │ Split / Merge         │
             │ Quantity Rules        │
             │ Forward / Backward    │
             │ Recall Traversal      │
             │ Safety Rules          │
             │ QR Verification       │
             └───────────┬───────────┘
                         │
                   Local Storage
                         │
             ┌───────────▼───────────┐
             │ JSON / Hive / Isar    │
             │ Offline Data          │
             └────────────────────────┘

🧰 Technology Stack

Layer

Technology

Frontend

Flutter

Language

Dart

Local Storage

Local-first storage

QR Generation

Flutter QR package

QR Scanning

Mobile camera / QR scanner

Authentication

Local MVP authentication

Authorization

Role-Based Access Control

Traceability

Local Traceability Engine

Platforms

Android / Web

Version Control

Git / GitHub

📱 Application Flow

Login
  ↓
Dashboard
  ↓
Create / Scan Batch
  ↓
Batch Information
  ↓
Checkpoint
  ↓
Split / Merge / Process
  ↓
Detailed Journey
  ↓
Forward / Backward Trace
  ↓
Safety Monitoring
  ↓
Recall
  ↓
Consumer QR Verification

🚀 Installation

Prerequisites

Install:

Flutter SDK

Dart SDK

Android Studio

Android SDK

Git

VS Code or another Flutter-compatible IDE

Verify Flutter:

flutter doctor

Clone & Install

git clone <repository-url>
cd tracechain
flutter pub get

Run on Android

Connect an Android phone with USB debugging enabled:

flutter devices
flutter run

Run on Web

flutter run -d chrome

QR camera functionality is primarily intended for the physical Android application.

🧪 Demonstration Scenario

Kopargaon Farm
      ↓
TC-2026-0001
Tomatoes — 1000 kg
      ↓
    SPLIT
   ┌────┴────┐
   ▼         ▼
TC-0002   TC-0003
600 kg    350 kg
   └────┬────┘
        ▼
      MERGE
        ▼
TC-0004
900 kg
        ↓
Distributor
        ↓
Retail
        ↓
Consumer QR

Then introduce:

Temperature = 12.4°C
Allowed = 2–8°C

This creates a safety alert, followed by a targeted recall.

🔒 Security & Access Principles

The MVP demonstrates:

Individual user identities

Organization ownership

Role-based permissions

Organization-level access control

User-attributed events

QR-based batch identification

Consumer/private information separation

For production, the local authentication layer can be replaced by centralized authentication and authorization.

🔮 Future Scope

The MVP can later be extended with:

PostgreSQL

FastAPI backend

Multi-organization cloud synchronization

Offline event synchronization

Production-grade authentication

Immutable audit logs

IoT temperature sensors

Automated safety monitoring

Regulatory integrations

Advanced analytics

Public verification portal

Scalable API infrastructure

The existing traceability engine can remain the foundation for these extensions.

🏆 Why TraceChain?

TraceChain is not simply a QR-code application.

Its core value comes from connecting:

Role-Based Access
       +
QR Batch Identity
       +
Checkpoint Events
       +
Quantity Reconciliation
       +
Split / Merge / Transformation
       +
Batch Genealogy
       +
Forward / Backward Traceability
       +
Food-Safety Rules
       +
Targeted Recalls
       +
Consumer Verification

Together, these features create a continuous digital trail from the origin of a food product to its final consumer.

Don't just track where a product is. Track how it got there.

👥 Project

TraceChain — Digital Food Traceability System

Developed as a Smart Kopargaon Hackathon project.
