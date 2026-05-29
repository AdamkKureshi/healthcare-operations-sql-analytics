# Data Dictionary

This document describes the tables, fields, and operational purpose of the Healthcare Operations Intelligence Database.

---

# 1. facilities

Stores information about healthcare facilities.

| Column | Data Type | Description |
|---|---|---|
| facility_id | INTEGER | Unique identifier for each facility |
| facility_name | TEXT | Name of the healthcare facility |
| facility_type | TEXT | Type of facility (BHU, THQ, tertiary hospital, clinic, etc.) |
| district | TEXT | District where facility is located |
| ownership | TEXT | Public or private ownership |

---

# 2. patients

Stores patient demographic information.

| Column | Data Type | Description |
|---|---|---|
| patient_id | INTEGER | Unique patient identifier |
| patient_name | TEXT | Patient full name |
| gender | TEXT | Patient gender |
| age | INTEGER | Patient age |
| district | TEXT | District of residence |

---

# 3. providers

Stores healthcare provider information.

| Column | Data Type | Description |
|---|---|---|
| provider_id | INTEGER | Unique provider identifier |
| provider_name | TEXT | Name of healthcare provider |
| role | TEXT | Clinical role/designation |
| facility_id | INTEGER | Linked healthcare facility |

---

# 4. services

Stores service categories and healthcare service types.

| Column | Data Type | Description |
|---|---|---|
| service_id | INTEGER | Unique service identifier |
| service_name | TEXT | Name of healthcare service |
| service_category | TEXT | Service classification/category |

---

# 5. visits

Stores patient encounter and consultation records.

| Column | Data Type | Description |
|---|---|---|
| visit_id | INTEGER | Unique visit identifier |
| patient_id | INTEGER | Linked patient |
| facility_id | INTEGER | Linked healthcare facility |
| provider_id | INTEGER | Linked provider |
| service_id | INTEGER | Linked service |
| visit_date | DATE | Date of visit |
| registration_time | TIME | Patient registration timestamp |
| consultation_start_time | TIME | Consultation start timestamp |
| consultation_end_time | TIME | Consultation end timestamp |
| visit_status | TEXT | Visit completion status |

Operational Use:
- Patient flow analysis
- Waiting time analysis
- Consultation duration analysis
- Facility workload analysis

---

# 6. referrals

Stores referral transactions between facilities.

| Column | Data Type | Description |
|---|---|---|
| referral_id | INTEGER | Unique referral identifier |
| patient_id | INTEGER | Linked patient |
| origin_facility_id | INTEGER | Referring facility |
| destination_facility_id | INTEGER | Receiving facility |
| referral_date | DATE | Date of referral |
| referral_reason | TEXT | Reason for referral |
| referral_status | TEXT | Referral completion status |
| completion_date | DATE | Referral completion date |

Operational Use:
- Referral pathway analysis
- Referral leakage analysis
- Escalation tracking
- Continuity of care assessment

---

# 7. lab_orders

Stores laboratory investigation records.

| Column | Data Type | Description |
|---|---|---|
| lab_order_id | INTEGER | Unique laboratory order identifier |
| visit_id | INTEGER | Linked patient visit |
| test_name | TEXT | Name of ordered laboratory test |
| order_date | DATE | Date test was ordered |
| result_date | DATE | Date result became available |
| lab_status | TEXT | Test processing status |

Operational Use:
- Diagnostic delay analysis
- Laboratory turnaround monitoring
- Service bottleneck analysis

---

# 8. appointment_log

Stores appointment scheduling and attendance data.

| Column | Data Type | Description |
|---|---|---|
| appointment_id | INTEGER | Unique appointment identifier |
| patient_id | INTEGER | Linked patient |
| facility_id | INTEGER | Linked healthcare facility |
| appointment_date | DATE | Date of appointment |
| appointment_status | TEXT | Appointment outcome |
| appointment_type | TEXT | Type of appointment |

Operational Use:
- Appointment adherence analysis
- No-show monitoring
- Service utilization tracking

---

# Relationships Overview

Main relational structure:

- patients → visits
- facilities → visits
- providers → visits
- services → visits
- visits → lab_orders
- facilities → referrals
- patients → referrals
- patients → appointments

The database is designed to support:
- Operational analytics
- Workflow analysis
- Referral systems analysis
- Healthcare performance monitoring
- SQL portfolio demonstrations
- Dashboard-oriented reporting