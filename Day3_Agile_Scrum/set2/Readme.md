# Day 3 – Agile and Scrum: Foundations and Backlog 
**Set 2 – Self-Service Insurance Claims Portal (ClaimEase)**

---

## 1. Product Vision & Waterfall vs. Agile Comparison

### Product Vision Statement
> "For policyholders who experience the stress of filing and waiting on insurance claims, **ClaimEase** is a self-service digital portal that enables fast online claim lodging, effortless document uploads, and transparent real-time settlement tracking. Unlike traditional paper-heavy or call-center-dependent claims processes, our portal empowers customers to manage their claims end-to-end with zero branch visits."

### Waterfall vs. Agile: Why Agile Suits This Programme

| Factor | Waterfall Approach | Agile (Scrum) Approach (Why It Suits ClaimEase) |
| :--- | :--- | :--- |
| **Requirement & Rule Changes** | Locks all policy rules and claim workflows upfront; regulatory or policy updates require costly change requests. | Adapts smoothly to evolving insurance compliance rules, new policy types, and customer feedback every Sprint. |
| **Time to Market** | Policyholders wait 9–12 months until the entire portal is built before lodging a single claim online. | Delivers a usable MVP (basic claim lodging + tracking) in 4–6 weeks, reducing call-center load early. |
| **Risk Management** | Integration issues with legacy core-insurance systems and OCR scanners surface very late during final testing. | Continuous Sprint Reviews uncover legacy API, file-upload, and PII security risks in the first few Sprints. |
| **Customer Validation** | User experience is tested only at the end, risking high drop-offs during complex document uploads. | Iterative Sprint Demos allow real policyholders to test upload and status-tracking flows early. |

---

## 2. Four Epics & 13 User Stories

### Epic 1: Claim Registration
* **US-01:** As a policyholder, I want to log in using my policy number and registered mobile OTP, so that I can securely access my claims dashboard.
* **US-02:** As a policyholder, I want to select my active policy and enter incident details (date, time, description), so that I can initiate a new claim.
* **US-03 *(Too Large — Split in Section 3)*:** As a policyholder, I want to submit motor, health, and property claims with dynamic forms, bank account verification, and instant claim ID generation, so that my claim is registered.
* **US-04:** As a policyholder, I want to save an incomplete claim as a draft, so that I can resume and submit it later without losing entered details.

### Epic 2: Document Upload
* **US-05:** As a policyholder, I want to see a checklist of mandatory documents based on my claim type, so that I know the exact proofs required.
* **US-06 *(Too Large — Split in Section 3)*:** As a policyholder, I want to upload, preview, compress, and auto-verify all claim documents (PDF, JPG, PNG) using OCR, so that my files are accepted immediately.
* **US-07:** As a policyholder, I want to delete or replace an uploaded document before final submission, so that I can fix incorrect file uploads.

### Epic 3: Claim Tracking
* **US-08:** As a policyholder, I want to view a dashboard listing all my past and active claims with their current status, so that I can check progress at a glance.
* **US-09:** As a policyholder, I want to view a step-by-step timeline (Submitted, Under Review, Approved, Settled) for a specific claim, so that I know which stage my claim is in.
* **US-10:** As a claims adjuster, I want to update claim statuses and add reviewer remarks, so that the customer sees accurate progress updates.

### Epic 4: Settlement Notifications
* **US-11:** As a policyholder, I want to receive an SMS and email confirmation with my Claim Reference ID upon submission, so that I have proof of registration.
* **US-12:** As a policyholder, I want to receive an alert when additional documents are requested by the adjuster, so that I can upload them without delaying settlement.
* **US-13:** As a policyholder, I want to receive a settlement breakdown notification once my payout is approved, so that I know the exact approved amount and transfer date.

---

## 3. INVEST Review & Vertical Slicing

All stories were reviewed against **INVEST** (**I**ndependent, **N**egotiable, **V**aluable, **E**stimable, **S**mall, **T**estable). **US-03** and **US-06** failed the **Small** criterion and were split **vertically** (delivering end-to-end user value in every slice rather than splitting into "Frontend" and "Database" tasks):

### Vertical Split 1: US-03 (Oversized Multi-Product Claim Submission)
* **Why it failed INVEST:** Violates **Small** and **Estimable** because combining multiple insurance lines (motor, health, property) with bank verification is too large for one Sprint.
* **Vertical Slice US-03A:** *"As a motor policyholder, I want to submit a motor claim form with incident details and generate a Claim Reference ID, so that I can register my vehicle claim."*
* **Vertical Slice US-03B:** *"As a policyholder, I want to enter and verify my bank account details (Account Number & IFSC) for NEFT payout during claim submission, so that approved funds reach my account."*

### Vertical Split 2: US-06 (Oversized Document Upload & OCR)
* **Why it failed INVEST:** Violates **Small** because building basic file upload alongside automated OCR text extraction mixes core functionality with complex AI/OCR integration.
* **Vertical Slice US-06A:** *"As a policyholder, I want to upload PDF/JPG/PNG files up to 5 MB and preview them on screen, so that I can attach supporting documents to my claim."*
* **Vertical Slice US-06B:** *"As a policyholder, I want the system to automatically validate document clarity and extract policy dates via OCR upon upload, so that blurry or mismatched documents are flagged immediately."*

---

## 4. Acceptance Criteria (Claim Registration Stories)

1. **US-01: Policyholder OTP Login (Positive)**
   * **Given** the policyholder is on the ClaimEase login page,
   * **When** they enter a valid active Policy Number and the correct 6-digit OTP sent to their registered mobile,
   * **Then** they are authenticated and redirected to their Claims Dashboard.

2. **US-02: Enter Incident Details — Validation Failure (Negative Scenario)**
   * **Given** the policyholder is filling out the incident details form for Policy #POL-9981,
   * **When** they select an Incident Date that is in the future (or outside the active policy coverage period) and click "Next",
   * **Then** the system blocks progression and displays the validation error: *"Incident date must fall within your active policy period and cannot be a future date."*

3. **US-03A: Submit Motor Claim & Generate ID (Positive)**
   * **Given** the policyholder has completed all mandatory motor claim fields and attached required proofs,
   * **When** they check the declaration box and click "Submit Claim",
   * **Then** the system registers the claim with status "Submitted" and displays a unique Claim ID (e.g., `CLM-2026-0451`).

4. **US-03B: Bank Account Verification (Positive)**
   * **Given** the policyholder is on the payout details step of claim registration,
   * **When** they enter a valid 11-character IFSC code and matching bank account number and click "Verify",
   * **Then** the system validates the bank details via IFSC/penny-drop lookup and displays the verified bank branch name.

5. **US-04: Save Claim as Draft (Positive)**
   * **Given** the policyholder has partially filled out a claim form,
   * **When** they click "Save as Draft" and log out,
   * **Then** the claim appears under "Draft Claims" on their dashboard with all previously entered fields intact upon next login.

---

## 5. Planning Poker Estimation, Outlier Discussion & Total Backlog Size

### Outlier Discussion Record (US-06B: Automated OCR Validation)
* **Initial Planning Poker Votes:** Developer A voted **3**, Developer B voted **5**, and Developer C (Backend/Integration Lead) voted **13**.
* **Discussion Summary:** Developer A assumed a simple file-extension check. Developer C highlighted that integrating a third-party OCR API to parse handwritten hospital bills and repair estimates involves handling API timeouts, low-resolution image retries, and PII data masking.
* **Consensus Reached:** After re-voting, the team agreed on **8 Story Points** (after scoping OCR to typed PDFs and clear images for the initial release).

### Estimated Product Backlog Table (Total: 50 Story Points)

| ID | Epic | User Story Summary | Story Points |
| :--- | :--- | :--- | :---: |
| **US-01** | Claim Registration | Login via Policy Number & Mobile OTP | 3 |
| **US-02** | Claim Registration | Select active policy & enter incident details | 3 |
| **US-03A** | Claim Registration | Submit motor claim & generate Claim ID | 5 |
| **US-03B** | Claim Registration | Enter & verify bank account details for payout | 3 |
| **US-04** | Claim Registration | Save incomplete claim as a draft | 2 |
| **US-05** | Document Upload | View mandatory document checklist by claim type | 2 |
| **US-06A** | Document Upload | Upload & preview PDF/JPG/PNG files (up to 5 MB) | 3 |
| **US-06B** | Document Upload | Auto-validate clarity & extract dates via OCR *(Outlier)* | 8 |
| **US-07** | Document Upload | Delete or replace uploaded document before submission | 2 |
| **US-08** | Claim Tracking | View dashboard of past & active claims | 3 |
| **US-09** | Claim Tracking | View step-by-step claim status timeline | 3 |
| **US-10** | Claim Tracking | Adjuster updates claim status & adds remarks | 5 |
| **US-11** | Settlement Notifications | SMS/Email confirmation with Claim ID on submission | 2 |
| **US-12** | Settlement Notifications | Alert when adjuster requests additional documents | 3 |
| **US-13** | Settlement Notifications | Settlement breakdown alert on payout approval | 3 |
| **TOTAL** | **4 Epics** | **15 Vertical User Stories** | **50 Story Points** |

---

## 6. One-Page Note: Scrum Roles, Events & Artifacts Used

### Scrum Roles
* **Product Owner (PO):** Represents insurance business stakeholders and policyholders; maximizes portal value by ordering the Product Backlog (prioritizing core claim registration and tracking first) and clarifying acceptance criteria.
* **Scrum Master (SM):** Facilitates Scrum events, coaches the team on vertical story slicing and Planning Poker estimation, and removes organizational impediments (such as legacy core-insurance API access and compliance sign-offs).
* **Developers:** Cross-functional engineers, UI/UX designers, and QA testers accountable for building, testing, and delivering a usable Increment each Sprint.

### Scrum Events
* **Sprint (2-Week Cadence):** Fixed timebox where a potentially releasable slice of the ClaimEase portal is built and verified.
* **Sprint Planning:** Team selects top-priority stories from the Product Backlog (e.g., ~16–20 points for Sprint 1 covering Login, Claim Lodging, and Basic Upload) and crafts the Sprint Goal.
* **Daily Scrum (15 Mins):** Developers inspect progress toward the Sprint Goal daily and surface technical blockers early.
* **Sprint Review:** Team demonstrates working portal features (e.g., live OTP login and motor claim submission) to insurance claims managers and gathers feedback.
* **Sprint Retrospective:** Team inspects collaboration, testing, and workflow bottlenecks from the Sprint and commits to actionable improvements for the next Sprint.

### Scrum Artifacts & Commitments
* **Product Backlog *(Commitment: Product Goal)*:** Ordered list of all 15 vertical stories required to launch the self-service insurance claims portal.
* **Sprint Backlog *(Commitment: Sprint Goal)*:** Subset of stories selected for the current Sprint along with the team's delivery plan.
* **Increment *(Commitment: Definition of Done)*:** Working portal functionality that satisfies our Definition of Done (peer-reviewed, >80% test coverage, PII-encrypted, QA-verified, and PO-accepted).

---

## 7. JIRA Board & Backlog Export
* View the exported backlog CSV: [jira_backlog_export.csv](./jira_backlog_export.csv)

### JIRA Board Screenshot (To Do | In Progress | In Review | Done)
![JIRA Board Screenshot](jira_board.png)


