# Day 5 – Set 3: Hospital Patient Records

## Task 1: Normalisation (3NF) & Decomposition Steps

### 1NF (First Normal Form)
* Removed repeating groups and ensured every column holds atomic values (single diagnosis/prescription per visit row) with a primary key.

### 2NF (Second Normal Form)
* Removed partial dependencies by separating patient details and doctor details from visit transactions:
  * **`patients`** (`patient_id`, `patient_name`, `address`, `phone`)
  * **`doctors`** (`doctor_id`, `doctor_name`, `dept_id`, `specialization`)

### 3NF (Third Normal Form)
* Removed transitive dependencies:
  * **Department separation:** `department` depends on `doctor_id`, not `visit_id`. Separated into **`departments`** (`dept_id`, `dept_name`).
  * **Visit & Billing separation:** Each visit has its own clinical record and separate financial transaction. Split into **`visits`** (`visit_id`, `patient_id`, `doctor_id`, `visit_date`, `diagnosis`, `prescription`, `status`) and **`billing`** (`bill_id`, `visit_id`, `bill_amount`, `payment_status`).

### ER Diagram
![ER Diagram](ER_Diagram.png)

---

## Task 3: Database & Table File-System Effects (InnoDB)
1. **`CREATE DATABASE temp_clinic_db;`:** Creates a new subdirectory named `temp_clinic_db` inside MySQL's `datadir` (`C:\ProgramData\MySQL\MySQL Server 8.4\Data\`).
2. **`RENAME TABLE temp_staff TO clinic_staff;`:** Renames the underlying tablespace file from `temp_staff.ibd` to `clinic_staff.ibd` and updates the data dictionary metadata.
3. **`DROP DATABASE temp_clinic_db;`:** Permanently deletes all `.ibd` table files inside the folder and removes the `temp_clinic_db` directory from disk.
4. **`CREATE DATABASE temp_clinic_db;` (Recreate):** Creates a brand-new empty directory with no previous tables or data.

---

## Task 4: Query Outputs

### 1. Patients Visited in November 2026

| visit_id | patient_name | phone | visit_date | diagnosis | status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | Suresh Kumar | 9840111111 | 2026-11-10 | Hypertension | CLOSED |
| 2 | Lakshmi Narayanan | 9840222222 | 2026-11-18 | Knee Osteoarthritis | OPEN |

### 2. Doctors by Department

| department | doctor_name | specialization |
| :--- | :--- | :--- |
| Cardiology | Dr. Arvind Swamy | Interventional Cardiologist |
| Cardiology | Dr. Meena Kumari | Pediatric Cardiologist |
| Neurology | Dr. Priya Darshini | Neurologist |
| Orthopedics | Dr. Rajesh Khanna | Joint Replacement Surgeon |
| Pediatrics | Dr. Karthik Subramanian | General Pediatrician |

---

## Task 5: SQL vs NoSQL Comparison for Hospital Patient Records

| Feature | SQL (MySQL 8.4) | NoSQL (e.g., MongoDB) |
| :--- | :--- | :--- |
| **Structure** | Fixed relational schema with normalized tables (`patients`, `visits`, `billing`) linked via foreign keys. | Flexible JSON-like documents; a patient's visits and prescriptions can be embedded inside one document. |
| **Consistency** | Strict ACID compliance; guarantees accurate billing totals and valid foreign key references. | Eventual consistency by default (tunable); better suited where slight delays are acceptable. |
| **Scalability** | Primarily vertical scaling (upgrading CPU/RAM); horizontal sharding is complex due to joins. | Built for horizontal scaling across distributed servers/clusters. |
| **Typical Use** | Core hospital billing, financial audits, structured reporting, and strict relational integrity. | Storing unstructured clinical notes, lab PDFs, IoT vitals streams, and rapidly changing medical forms. |
