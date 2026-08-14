# TRACECHAIN — DIGITAL FOOD TRACEABILITY SYSTEM
## Antigravity MVP Build Specification
### Submission MVP — Offline/Local-First Concept Proof

---

# 0. IMPORTANT INSTRUCTION TO THE CODING AGENT

Build a working MVP of **TraceChain**, a Digital Food Traceability System.

The purpose of this MVP is NOT to build production infrastructure. The purpose is to prove the core concept through a polished, interactive, locally functioning application.

The application must demonstrate this complete story:

QR Generation → Batch Creation → Checkpoint Recording → Batch Split → Batch Merge → Batch Genealogy → Safety Alert → Recall → Consumer QR Verification.

For this submission, prioritize:
1. Working core behavior
2. Clear UI/UX
3. Demonstrable traceability logic
4. Local/offline persistence
5. Fast implementation
6. A polished hackathon-demo experience

Do NOT spend time building:
- PostgreSQL
- FastAPI backend
- Cloud infrastructure
- Blockchain
- Production authentication
- Real multi-organization synchronization
- Complex deployment infrastructure

The MVP should work without an internet connection after dependencies are installed.

---

# 1. MVP STRATEGY — LOCAL-FIRST DEMO

Use a local-first architecture.

Preferred stack:
- Flutter / Dart
- Local application state
- Hive/Isar OR shared_preferences/JSON for persistence
- QR generation package
- QR scanning package

The application should preserve data locally so that closing and reopening the app does not destroy the demo state.

The app should be able to run completely offline during the demonstration.

The local data model should support:
- Batches
- Products
- Organizations/locations
- Checkpoints/events
- Parent-child batch relationships
- Safety alerts
- Recalls

---

# 2. THE DEMO STORY

The application must tell ONE continuous supply-chain story rather than looking like unrelated CRUD screens.

Primary demo scenario:

FARM
  ↓
Create Batch A
1000 kg Tomatoes
  ↓
Generate QR
  ↓
Processing Checkpoint
  ↓
Split
  ├── Batch B = 600 kg
  └── Batch C = 350 kg
  ↓
Merge / Process
  ↓
Batch D = 900 kg
  ↓
Distribution
  ├── Retail A
  └── Retail B
  ↓
Consumer QR Verification

Then introduce a food-safety issue:

Batch A / its descendants become affected
  ↓
Initiate Recall
  ↓
Traverse genealogy
  ↓
Identify affected downstream batches and locations
  ↓
Scan affected QR
  ↓
Show RECALL / DO NOT CONSUME

This sequence should be easy to demonstrate in approximately 2–3 minutes.

---

# 3. MAIN SCREENS

Keep the MVP focused. Build these primary screens:

1. Dashboard
2. Create Batch
3. Batch Detail
4. Checkpoint
5. Split Batch
6. Merge Batch
7. QR Scanner / Consumer Verification
8. Regulator Dashboard / Recall
9. Optional Trace/Genealogy visualization if it improves usability

Avoid unnecessary screens.

---

# 4. DASHBOARD

The landing screen should communicate the project immediately.

Title:

TRACECHAIN
Digital Food Traceability

Show KPI cards:

- Active Batches
- Checkpoints
- Safety Alerts
- Active Recalls

Quick actions:

- + Create Batch
- Scan QR
- Checkpoint
- Trace Batch
- Recall

Recent activity should show locally generated events, for example:

✓ Batch B-102 received
✓ Batch B-102 split
⚠ Temperature alert
✓ Shipment recorded

The dashboard should look like an operational traceability platform, not a generic inventory application.

---

# 5. CREATE BATCH

Create a form containing:

- Product
- Quantity
- Unit
- Origin
- Production Date
- Expiry Date

Example:

Product:
Tomatoes

Quantity:
1000

Unit:
kg

Origin:
Kopargaon Farm

Production Date:
14 Aug 2026

Expiry Date:
21 Aug 2026

On creation:
- Generate a unique batch ID such as TC-2026-0001
- Store the batch locally
- Create the initial batch event
- Generate a QR code representing the batch ID

IMPORTANT:
Do NOT put the entire batch record into the QR code.

The QR should represent an identifier, e.g.:

TC-2026-0001

or:

tracechain://batch/TC-2026-0001

---

# 6. BATCH DETAIL SCREEN

For each batch, show:

- Batch ID
- Product
- Quantity
- Unit
- Status
- Origin
- Production date
- Expiry date
- QR
- Traceability history

Actions:

- Show QR
- Scan / Verify
- Forward Trace
- Backward Trace
- Split
- Merge where applicable
- Initiate Recall

The most important visual component should be the batch journey/timeline.

Example:

BATCH TC-2026-0001
Tomatoes
1000 kg
Status: ACTIVE

QR CODE

BATCH JOURNEY

Created
  ↓
Farm
  ↓
Processing
  ↓
Split
 ├── B-002
 └── B-003
  ↓
Merge / Transformation
  ↓
B-004
  ↓
Distribution
  ↓
Retail

---

# 7. CHECKPOINT SYSTEM

Create a checkpoint recording screen.

Fields:

- Select Batch
- Checkpoint Type
- Location
- Quantity
- Temperature
- Optional humidity
- Notes

Checkpoint types:

- Production
- Processing
- Quality Check
- Shipment
- Receiving
- Retail

Example:

Batch:
TC-2026-0001

Checkpoint:
Processing

Location:
Processing Unit A

Quantity:
1000 kg

Temperature:
4.2°C

Notes:
Normal condition

On submit:
- Create a real local event
- Add it to the batch timeline
- Run safety rules
- Update dashboard statistics

Show confirmation:

CHECKPOINT RECORDED

Batch: TC-2026-0001
Location: Processing Unit A
Quantity: 1000 kg
Temperature: 4.2°C
Time: current local time

---

# 8. CHECKPOINT TIMELINE

Every batch should have a visually clear timeline.

Example:

BATCH JOURNEY

● 09:10
  Farm
  Batch created
  1000 kg

● 11:20
  Processing Center
  Quality Check
  998 kg

● 12:05
  Processing Center
  Split operation

  ├── TC-0002
  │   600 kg
  │
  └── TC-0003
      350 kg

● 14:00
  Distributor
  Shipment

● 16:30
  Retail Store
  Received

The timeline is important because it visually proves traceability.

---

# 9. SPLIT BATCH

Split must be REAL application logic, not a fake animation.

Example:

Parent:
TC-2026-0001

Available:
1000 kg

Create Child Batches:

Batch 1:
600 kg

Batch 2:
350 kg

Remaining:
50 kg

On split:
- Create child batch records
- Create parent-child relationships
- Record a SPLIT event
- Reduce/allocate available parent quantity correctly
- Update genealogy
- Update timeline

Result:

TC-2026-0001
1000 kg
  ├── TC-2026-0002
  │   600 kg
  │
  └── TC-2026-0003
      350 kg

Remaining:
50 kg

---

# 10. MERGE BATCH

Merge must also be REAL application logic.

Example:

Select:

TC-2026-0002 = 600 kg
TC-2026-0003 = 350 kg

Total Input:
950 kg

Processing Loss:
50 kg

Output:
900 kg

New batch:
TC-2026-0004

Create:

TC-0002 ──┐
          ├── MERGE/TRANSFORMATION ──> TC-0004
TC-0003 ──┘

TC-0004 = 900 kg

Record the relationship and event.

The resulting genealogy should be:

TC-0001
  ├── TC-0002 = 600 kg
  └── TC-0003 = 350 kg
          ↓
        TC-0004 = 900 kg

The exact graph should reflect both parent relationships.

---

# 11. QUANTITY RECONCILIATION

Quantity reconciliation is a core business rule.

For split:

Parent:
1000 kg

Children:
600 + 350 = 950 kg

Unallocated:
50 kg

Show:

✓ QUANTITY RECONCILED

Input: 1000 kg
Allocated Output: 950 kg
Remaining: 50 kg

For merge:

Input:
600 + 350 = 950 kg

Processing loss:
50 kg

Output:
900 kg

If an invalid operation is attempted:

600 + 500 = 1100 kg

Show:

⚠ RECONCILIATION FAILED

Child quantity exceeds available parent quantity.

Operation BLOCKED.

Do not merely display hardcoded results. Calculate them from the local data.

---

# 12. QR GENERATION

Every batch should have a QR code.

QR generation should:
- Use the unique batch ID
- Be displayed on the Batch Detail page
- Be available to show during the demo
- Work without internet

Example QR payload:

TC-2026-0001

The QR is an identity/lookup mechanism, not a database dump.

---

# 13. QR SCANNER / CONSUMER VERIFICATION

Create a prominent SCAN QR action.

When a QR is scanned:
1. Decode batch ID
2. Look up the batch in local storage/state
3. Determine current status
4. Show consumer-safe information

Valid example:

✓ VERIFIED

Batch:
TC-2026-0004

Product:
Tomato Puree

Current Status:
✓ ACTIVE

Origin:
Kopargaon Farm

Produced:
14 Aug 2026

Traceability:
4 checkpoints
2 transformations

Button:
VIEW FULL JOURNEY

If recalled:

🔴 RECALLED — DO NOT CONSUME

The QR scanner must actually decode the local batch ID. Do not use a fake predetermined result.

---

# 14. BATCH GENEALOGY

The central technical concept is a batch genealogy graph.

Represent relationships explicitly.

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

The system must support:

- Parent lookup
- Child lookup
- Forward trace
- Backward trace
- Split relationships
- Merge relationships
- Transformation relationships

Forward trace answers:

"Which products/locations were affected by this source batch?"

Backward trace answers:

"Where did this finished product originate?"

---

# 15. FORWARD AND BACKWARD TRACE

Implement two real traversal functions.

Conceptual functions:

forwardTrace(batchId)
backwardTrace(batchId)

Forward trace:
- Start at selected batch
- Follow child relationships
- Follow downstream events
- Return affected descendant batches and relevant locations

Backward trace:
- Start at selected batch
- Follow parent relationships
- Return source/ancestor batches and origins

Display the result visually.

---

# 16. FOOD-SAFETY RULES

Keep this simple for the MVP.

At minimum implement a temperature rule.

Example:

Tomato storage allowed range:
2°C–8°C

If checkpoint temperature:
4.2°C

Show:
✓ Within safe range

If:
12.4°C

Show:

⚠ FOOD SAFETY ALERT

Temperature excursion detected.

Recorded:
12.4°C

Allowed:
2°C–8°C

Batch:
TC-0004

The rule should be evaluated from actual checkpoint data.

Additional simple rules can include:
- Expired batch
- Invalid quantity
- Missing required checkpoint
- Recalled batch

---

# 17. RECALL ENGINE

Recall is one of the strongest demo features.

Allow the user to select a batch and:

INITIATE RECALL

Fields:
- Batch
- Reason
- Severity

Example:

Batch:
TC-2026-0001

Reason:
Possible contamination

Severity:
HIGH

On activation:
1. Mark the selected batch as recalled
2. Traverse descendants using genealogy
3. Identify affected child batches
4. Identify relevant downstream locations/checkpoints
5. Mark affected batches appropriately
6. Create a recall event
7. Update dashboard
8. Make QR verification show RECALL status

Example result:

⚠ RECALL INITIATED

Affected Supply Chain:

TC-0001
  ↓
TC-0002
  ↓
TC-0004
  ↓
Retail A / Retail B

Affected batches:
TC-0002
TC-0003
TC-0004

Affected locations:
Processing Center
Distributor A
Retail Store A
Retail Store B

Do not simply show a static list. Calculate the affected descendants from the genealogy.

---

# 18. REGULATOR DASHBOARD

Create a regulator/operations dashboard using the same local data.

Show:

KPI cards:
- Total Batches
- Total Checkpoints
- Safety Alerts
- Active Recalls

Safety alerts:

⚠ TC-0004
Temperature excursion

⚠ TC-0007
Quantity mismatch

Active recalls:

🔴 TC-0001
Possible contamination

Traceability network:

Producer
  ↓
Processor
  ↓
Distributor
  ↓
Retail

Clicking an alert or recall should open relevant batch information.

This dashboard should demonstrate how regulators can monitor the food supply chain.

---

# 19. LOCAL DATA MODEL

Keep the local data model simple.

Application state:

AppState
├── batches[]
├── products[]
├── organizations/locations[]
├── checkpoints[]
├── relationships[]
├── safetyAlerts[]
└── recalls[]

Batch example:

{
  "id": "TC-2026-0001",
  "product": "Tomatoes",
  "quantity": 1000,
  "unit": "kg",
  "status": "ACTIVE",
  "origin": "Kopargaon Farm",
  "createdAt": "...",
  "productionDate": "...",
  "expiryDate": "...",
  "qrId": "TC-2026-0001"
}

Relationship example:

{
  "id": "REL-001",
  "parent": "TC-2026-0001",
  "child": "TC-2026-0002",
  "type": "SPLIT",
  "quantity": 600
}

Checkpoint example:

{
  "id": "EVT-001",
  "batchId": "TC-2026-0001",
  "type": "PROCESSING",
  "location": "Processing Unit A",
  "quantity": 1000,
  "temperature": 4.2,
  "timestamp": "..."
}

Safety alert example:

{
  "id": "ALERT-001",
  "batchId": "TC-2026-0004",
  "type": "TEMPERATURE_EXCURSION",
  "severity": "HIGH",
  "status": "OPEN"
}

Recall example:

{
  "id": "RECALL-001",
  "sourceBatchId": "TC-2026-0001",
  "reason": "Possible contamination",
  "severity": "HIGH",
  "status": "ACTIVE"
}

---

# 20. TRACEABILITY ENGINE

The traceability engine is the heart of the MVP.

Create a clean service/module responsible for business logic.

Required functions:

createBatch()
recordCheckpoint()
splitBatch()
mergeBatches()
getParents(batchId)
getChildren(batchId)
forwardTrace(batchId)
backwardTrace(batchId)
reconcileQuantity()
createRecall()
getAffectedBatches()
verifyQR()

IMPORTANT:
Do not put core genealogy/reconciliation logic directly into UI widgets.

UI should call the traceability service/engine.

This separation is important because the same engine can later be moved behind a FastAPI + PostgreSQL backend.

---

# 21. ARCHITECTURE FOR TONIGHT

Use this simplified architecture:

                     TRACECHAIN MVP
                           │
             ┌─────────────▼─────────────┐
             │       Flutter App         │
             │                           │
             │ Dashboard                 │
             │ Batch Management          │
             │ Checkpoints               │
             │ QR Generator              │
             │ QR Scanner                │
             │ Traceability              │
             │ Recall                    │
             │ Regulator Dashboard       │
             └─────────────┬─────────────┘
                           │
                     Local State
                           │
             ┌─────────────▼─────────────┐
             │    Traceability Engine    │
             │                           │
             │ Batch Genealogy           │
             │ Split / Merge             │
             │ Quantity Rules            │
             │ Forward / Backward Trace  │
             │ Recall Traversal          │
             │ Safety Rules              │
             │ QR Verification           │
             └─────────────┬─────────────┘
                           │
                     Local Storage
                           │
             ┌─────────────▼─────────────┐
             │ JSON / Hive / Isar        │
             │ Offline Data              │
             └───────────────────────────┘

No backend is required for the submission MVP.

---

# 22. DEMO DATA + DEMONSTRATION SEQUENCE

VERY IMPORTANT:

The application should include a "Load Demo Scenario" action.

This should instantly create a complete realistic dataset.

Demo dataset:

Farm:
Kopargaon Farm

Source batch:
TC-2026-0001
Tomatoes
1000 kg

Split:
TC-2026-0002
600 kg

TC-2026-0003
350 kg

Merge/Transformation:
TC-2026-0004
900 kg

Downstream:
Distributor A
Retail Store A
Retail Store B

Include checkpoints and at least one safety event.

The judge should NOT need to manually create the entire supply chain.

---

# EXACT DEMO SEQUENCE

1. Open TraceChain.
2. Show Dashboard.
3. Load Demo Scenario if necessary.
4. Open TC-2026-0001.
5. Show generated QR.
6. Scan QR and show VERIFIED.
7. Record/open a processing checkpoint.
8. Show checkpoint in timeline.
9. Split TC-0001 into TC-0002 and TC-0003.
10. Show quantity reconciliation.
11. Merge/process TC-0002 and TC-0003 into TC-0004.
12. Show genealogy graph.
13. Show forward/backward trace.
14. Trigger a temperature excursion or open seeded safety alert.
15. Show food-safety alert.
16. Initiate recall on the source batch.
17. Show automatically affected descendants and locations.
18. Scan TC-0004 QR again.
19. Show:

   🔴 RECALLED — DO NOT CONSUME

20. Open regulator dashboard and show:
   - safety alert
   - active recall
   - affected batches
   - affected locations

The complete demo should take approximately 2–3 minutes.

---

# 23. WHAT MUST NOT BE FAKE

The UI can be polished and demo-oriented, but the core behavior must be real.

DO NOT implement:

"Split" → only animation

"Recall" → static recall page

"QR Scan" → hardcoded result

"Quantity reconciliation" → hardcoded numbers

"Forward trace" → manually typed result

"Backward trace" → manually typed result

Instead:

Split must modify local data and create relationships.

Merge must calculate input/output quantities and create relationships.

QR scanning must decode a real batch ID and retrieve local data.

Quantity reconciliation must calculate actual quantities.

Forward trace must traverse the local genealogy graph.

Backward trace must traverse parent relationships.

Recall must traverse descendants and mark affected batches.

Safety alerts must be generated from checkpoint rules.

---

# 24. FINAL FEATURE CHECKLIST

Required for MVP:

[ ] Dashboard
[ ] Batch creation
[ ] Local batch storage
[ ] QR generation
[ ] QR scanning
[ ] Checkpoints
[ ] Batch timeline
[ ] Split
[ ] Merge
[ ] Quantity reconciliation
[ ] Batch genealogy
[ ] Forward trace
[ ] Backward trace
[ ] Food-safety rules
[ ] Safety alerts
[ ] Recall
[ ] Consumer verification
[ ] Regulator dashboard
[ ] Offline operation
[ ] Demo dataset
[ ] End-to-end demo flow

Not required tonight:

[ ] PostgreSQL
[ ] FastAPI
[ ] Cloud deployment
[ ] Blockchain
[ ] Production authentication
[ ] Real IoT sensors
[ ] Real multi-organization synchronization
[ ] Production-grade distributed architecture

---

# 25. UI/UX DIRECTION

The application should look like a modern professional food-supply-chain platform.

Recommended:
- Clean dashboard
- Strong hierarchy
- Clear status badges
- Timeline visualization
- Graph/genealogy visualization
- Prominent QR cards
- Large action buttons
- Clear warning/recall states
- Minimal unnecessary text
- Consistent typography
- Responsive layout
- Good mobile usability

Use visual status conventions:
- Active / verified = positive state
- Warning / safety alert = warning state
- Recalled / dangerous = strong error state
- Completed checkpoint = completed state

Do not make the UI look like a generic admin template.

---

# 26. CODE ORGANIZATION

Suggested Flutter structure:

lib/
├── main.dart
│
├── models/
│   ├── batch.dart
│   ├── checkpoint.dart
│   ├── relationship.dart
│   ├── safety_alert.dart
│   └── recall.dart
│
├── services/
│   ├── traceability_engine.dart
│   ├── local_storage.dart
│   ├── qr_service.dart
│   └── demo_data_service.dart
│
├── screens/
│   ├── dashboard/
│   ├── batches/
│   ├── checkpoints/
│   ├── qr/
│   ├── traceability/
│   ├── recall/
│   └── regulator/
│
├── widgets/
│   ├── batch_card.dart
│   ├── timeline.dart
│   ├── genealogy_graph.dart
│   ├── status_badge.dart
│   └── metric_card.dart
│
└── utils/

Keep business logic out of UI widgets.

---

# 27. IMPLEMENTATION PRIORITY

If time becomes limited, implement in this exact order:

P0 — MUST WORK:
1. Local batch model
2. Create batch
3. Local persistence
4. QR generation
5. QR scanning
6. Checkpoint recording
7. Split
8. Merge
9. Quantity reconciliation
10. Genealogy
11. Forward/backward trace
12. Recall
13. Consumer verification

P1 — IMPORTANT:
14. Safety rules
15. Safety alerts
16. Dashboard
17. Regulator dashboard
18. Demo dataset

P2 — POLISH:
19. Animations
20. Advanced graph visualization
21. UI refinements
22. Additional metrics

Do not sacrifice P0 functionality for visual polish.

---

# 28. FUTURE ARCHITECTURE — DO NOT IMPLEMENT TONIGHT

The production version can later replace the local layer with:

Flutter
  ↓
FastAPI
  ↓
Authentication / RBAC
  ↓
Traceability Engine
  ↓
PostgreSQL
  ↓
Audit/Event Store

Offline devices can synchronize events when connectivity returns.

The current MVP should therefore keep the business logic modular so that local storage can later be replaced by an API repository without rewriting the UI and traceability concepts.

---

# 29. ACCEPTANCE CRITERIA

The MVP is considered successful only if a fresh run can demonstrate:

1. Create or load a batch.
2. Generate a real QR code.
3. Scan the QR code.
4. Retrieve the correct batch locally.
5. Record a checkpoint.
6. See the checkpoint in the timeline.
7. Split a batch.
8. Verify quantities.
9. Merge/process child batches.
10. See the resulting genealogy.
11. Perform forward trace.
12. Perform backward trace.
13. Trigger a food-safety alert.
14. Initiate a recall.
15. Automatically identify affected descendant batches.
16. Scan an affected QR.
17. Receive a recalled/unsafe result.
18. See the issue on the regulator dashboard.
19. Close/reopen the app and retain the demo data.
20. Perform the core flow without an internet connection.

---

# 30. FINAL DEVELOPMENT PRINCIPLE

This is a HACKATHON MVP.

Do not over-engineer it.

The winning demonstration is not:

"We have a PostgreSQL database."

The winning demonstration is:

"Watch this batch move through the supply chain."

"Now we split it."

"Now we merge it."

"Every relationship is preserved."

"Now there is a food-safety issue."

"TraceChain automatically identifies everything downstream."

"Now scan the product QR."

"The consumer immediately sees that the product has been recalled."

That proves the core Digital Food Traceability concept.

Build the smallest reliable system that makes this story work end-to-end.
