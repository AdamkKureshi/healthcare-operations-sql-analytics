-- Healthcare Operations Intelligence Database
-- schema.sql

DROP TABLE IF EXISTS lab_orders;
DROP TABLE IF EXISTS referrals;
DROP TABLE IF EXISTS appointment_log;
DROP TABLE IF EXISTS visits;
DROP TABLE IF EXISTS providers;
DROP TABLE IF EXISTS patients;
DROP TABLE IF EXISTS services;
DROP TABLE IF EXISTS facilities;

CREATE TABLE facilities (
    facility_id INTEGER PRIMARY KEY,
    facility_name TEXT NOT NULL,
    facility_type TEXT NOT NULL,
    district TEXT NOT NULL,
    ownership TEXT NOT NULL
);

CREATE TABLE patients (
    patient_id INTEGER PRIMARY KEY,
    patient_name TEXT NOT NULL,
    gender TEXT NOT NULL,
    age INTEGER NOT NULL,
    district TEXT NOT NULL
);

CREATE TABLE providers (
    provider_id INTEGER PRIMARY KEY,
    provider_name TEXT NOT NULL,
    role TEXT NOT NULL,
    facility_id INTEGER NOT NULL,
    FOREIGN KEY (facility_id) REFERENCES facilities(facility_id)
);

CREATE TABLE services (
    service_id INTEGER PRIMARY KEY,
    service_name TEXT NOT NULL,
    service_category TEXT NOT NULL
);

CREATE TABLE visits (
    visit_id INTEGER PRIMARY KEY,
    patient_id INTEGER NOT NULL,
    facility_id INTEGER NOT NULL,
    provider_id INTEGER NOT NULL,
    service_id INTEGER NOT NULL,
    visit_date DATE NOT NULL,
    registration_time TIME NOT NULL,
    consultation_start_time TIME NOT NULL,
    consultation_end_time TIME NOT NULL,
    visit_status TEXT NOT NULL,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (facility_id) REFERENCES facilities(facility_id),
    FOREIGN KEY (provider_id) REFERENCES providers(provider_id),
    FOREIGN KEY (service_id) REFERENCES services(service_id)
);

CREATE TABLE referrals (
    referral_id INTEGER PRIMARY KEY,
    patient_id INTEGER NOT NULL,
    origin_facility_id INTEGER NOT NULL,
    destination_facility_id INTEGER NOT NULL,
    referral_date DATE NOT NULL,
    referral_reason TEXT NOT NULL,
    referral_status TEXT NOT NULL,
    completion_date DATE,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (origin_facility_id) REFERENCES facilities(facility_id),
    FOREIGN KEY (destination_facility_id) REFERENCES facilities(facility_id)
);

CREATE TABLE lab_orders (
    lab_order_id INTEGER PRIMARY KEY,
    visit_id INTEGER NOT NULL,
    test_name TEXT NOT NULL,
    order_date DATE NOT NULL,
    result_date DATE,
    lab_status TEXT NOT NULL,
    FOREIGN KEY (visit_id) REFERENCES visits(visit_id)
);

CREATE TABLE appointment_log (
    appointment_id INTEGER PRIMARY KEY,
    patient_id INTEGER NOT NULL,
    facility_id INTEGER NOT NULL,
    appointment_date DATE NOT NULL,
    appointment_status TEXT NOT NULL,
    appointment_type TEXT NOT NULL,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (facility_id) REFERENCES facilities(facility_id)
);