-- TASK 3: CREATE USER-DEFINED DB, RENAME TABLE, DROP & RECREATE DB

CREATE DATABASE IF NOT EXISTS temp_clinic_db;
USE temp_clinic_db;

CREATE TABLE temp_staff (
    staff_id INT AUTO_INCREMENT PRIMARY KEY,
    staff_name VARCHAR(100)
) ENGINE=InnoDB;

-- Rename table (Renames temp_staff.ibd file in MySQL data directory)
RENAME TABLE temp_staff TO clinic_staff;
SHOW TABLES;

-- Drop & recreate database (Deletes directory & all .ibd files, then creates fresh folder)
DROP DATABASE temp_clinic_db;
CREATE DATABASE temp_clinic_db;
DROP DATABASE temp_clinic_db; -- Clean up after test

-- TASK 4: INSERT, UPDATE, DELETE & RETRIEVAL QUERIES

USE hospital_db;

-- 1. Insert Departments
INSERT INTO departments (dept_name) VALUES
('Cardiology'),
('Orthopedics'),
('Neurology'),
('Pediatrics');

-- 2. Insert Doctors
INSERT INTO doctors (doctor_name, dept_id, specialization) VALUES
('Dr. Arvind Swamy', 1, 'Interventional Cardiologist'),
('Dr. Meena Kumari', 1, 'Pediatric Cardiologist'),
('Dr. Rajesh Khanna', 2, 'Joint Replacement Surgeon'),
('Dr. Priya Darshini', 3, 'Neurologist'),
('Dr. Karthik Subramanian', 4, 'General Pediatrician');

-- 3. Insert Patients
INSERT INTO patients (patient_name, address, phone) VALUES
('Suresh Kumar', '14 Anna Nagar, Chennai', '9840111111'),
('Lakshmi Narayanan', '22 RS Puram, Coimbatore', '9840222222'),
('Divya Bharathi', '88 KK Nagar, Madurai', '9840333333'),
('Ramesh Babu', '55 Adyar, Chennai', '9840444444'),
('Kavitha Krishnan', '19 Trichy Road, Salem', '9840555555');

-- 4. Insert Visits
INSERT INTO visits (patient_id, doctor_id, visit_date, diagnosis, prescription, status) VALUES
(1, 1, '2026-11-10', 'Hypertension', 'Amlodipine 5mg daily', 'OPEN'),
(2, 3, '2026-11-18', 'Knee Osteoarthritis', 'Physiotherapy + Calcium supplements', 'OPEN'),
(3, 4, '2026-12-05', 'Migraine', 'Sumatriptan 50mg SOS', 'OPEN'),
(4, 5, '2026-12-12', 'Viral Fever', 'Paracetamol 650mg', 'OPEN'),
(5, 2, '2026-10-25', 'Arrhythmia Checkup', 'ECG + Beta blocker', 'CLOSED');

-- 5. Insert Billing
INSERT INTO billing (visit_id, bill_amount, payment_status) VALUES
(1, 1500.00, 'PAID'),
(2, 3200.00, 'OPEN'),
(3, 2100.00, 'OPEN'),
(4, 800.00, 'PAID'),
(5, 4500.00, 'PAID');

-- 6. UPDATE & DELETE Operations
UPDATE visits SET status = 'CLOSED' WHERE visit_id = 1;
UPDATE billing SET payment_status = 'PAID' WHERE visit_id = 2;

-- Delete child row in billing first before deleting visit (due to ON DELETE RESTRICT)
DELETE FROM billing WHERE visit_id = 5;
DELETE FROM visits WHERE visit_id = 5;

-- 7. Retrieval Query A: Patients visited in a given month (November 2026)
SELECT 
    v.visit_id,
    p.patient_name,
    p.phone,
    v.visit_date,
    v.diagnosis,
    v.status
FROM visits v
JOIN patients p ON v.patient_id = p.patient_id
WHERE v.visit_date BETWEEN '2026-11-01' AND '2026-11-30';

-- 8. Retrieval Query B: Doctors grouped/listed by department
SELECT 
    d.dept_name AS department,
    doc.doctor_name,
    doc.specialization
FROM doctors doc
JOIN departments d ON doc.dept_id = d.dept_id
ORDER BY d.dept_name, doc.doctor_name;
