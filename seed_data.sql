-- Healthcare Operations Intelligence Database
-- seed_data.sql

-- FACILITIES

INSERT INTO facilities VALUES
(1, 'Mayo Hospital Lahore', 'Tertiary Hospital', 'Lahore', 'Public'),
(2, 'Jinnah Hospital Lahore', 'Tertiary Hospital', 'Lahore', 'Public'),
(3, 'THQ Kasur', 'THQ Hospital', 'Kasur', 'Public'),
(4, 'BHU Pattoki', 'BHU', 'Kasur', 'Public'),
(5, 'CityCare Clinic', 'Private Clinic', 'Lahore', 'Private');

-- PATIENTS

INSERT INTO patients VALUES
(1, 'Ali Raza', 'Male', 32, 'Lahore'),
(2, 'Sara Khan', 'Female', 27, 'Kasur'),
(3, 'Ahmed Bilal', 'Male', 45, 'Kasur'),
(4, 'Hina Javed', 'Female', 51, 'Lahore'),
(5, 'Usman Tariq', 'Male', 39, 'Lahore'),
(6, 'Fatima Noor', 'Female', 22, 'Kasur');

-- PROVIDERS

INSERT INTO providers VALUES
(1, 'Dr. Hassan', 'Medical Officer', 1),
(2, 'Dr. Ayesha', 'Consultant', 2),
(3, 'Dr. Imran', 'Medical Officer', 3),
(4, 'Nurse Sana', 'Nurse', 4),
(5, 'Dr. Bilal', 'General Practitioner', 5);

-- SERVICES

INSERT INTO services VALUES
(1, 'General OPD', 'Outpatient'),
(2, 'TB Screening', 'Public Health'),
(3, 'Maternal Health', 'Women Health'),
(4, 'Emergency Care', 'Emergency'),
(5, 'Laboratory Testing', 'Diagnostics');

-- VISITS

INSERT INTO visits VALUES
(1, 1, 1, 1, 1, '2026-05-01', '08:00', '08:45', '09:10', 'Completed'),
(2, 2, 3, 3, 2, '2026-05-01', '09:10', '10:00', '10:20', 'Completed'),
(3, 3, 4, 4, 1, '2026-05-02', '08:30', '09:40', '10:00', 'Completed'),
(4, 4, 2, 2, 4, '2026-05-02', '11:00', '11:20', '12:10', 'Completed'),
(5, 5, 5, 5, 1, '2026-05-03', '10:15', '10:40', '11:00', 'Completed'),
(6, 6, 3, 3, 3, '2026-05-03', '09:00', '10:30', '11:10', 'Delayed');

-- REFERRALS

INSERT INTO referrals VALUES
(1, 2, 3, 1, '2026-05-01', 'Suspected TB complications', 'Completed', '2026-05-04'),
(2, 3, 4, 3, '2026-05-02', 'Diagnostic follow-up', 'Pending', NULL),
(3, 6, 3, 2, '2026-05-03', 'Maternal care escalation', 'Completed', '2026-05-05'),
(4, 1, 5, 1, '2026-05-04', 'Cardiology review', 'Delayed', NULL);

-- LAB ORDERS

INSERT INTO lab_orders VALUES
(1, 1, 'CBC', '2026-05-01', '2026-05-01', 'Completed'),
(2, 2, 'TB GeneXpert', '2026-05-01', '2026-05-03', 'Completed'),
(3, 3, 'Blood Sugar', '2026-05-02', NULL, 'Pending'),
(4, 6, 'Ultrasound', '2026-05-03', NULL, 'Delayed');

-- APPOINTMENT LOG

INSERT INTO appointment_log VALUES
(1, 1, 1, '2026-05-01', 'Completed', 'Walk-in'),
(2, 2, 3, '2026-05-01', 'Completed', 'Referral'),
(3, 3, 4, '2026-05-02', 'No Show', 'Walk-in'),
(4, 4, 2, '2026-05-02', 'Completed', 'Emergency'),
(5, 5, 5, '2026-05-03', 'Completed', 'Private Appointment'),
(6, 6, 3, '2026-05-03', 'Delayed', 'Referral');