# Healthcare Operations Intelligence Database

A SQL-based healthcare operations analytics project designed to model patient flow, referral systems, facility performance, and operational bottlenecks within healthcare delivery environments.

The project simulates a healthcare operations environment and demonstrates how SQL can be used to support patient flow monitoring, referral pathway analysis, operational risk identification, executive reporting, and healthcare performance management.

This project demonstrates how relational databases and analytical SQL can be used to generate operational visibility, workflow intelligence, and dashboard-oriented reporting for healthcare systems.

> Note: This repository includes a pre-populated SQLite database (`healthcare_operations.db`) containing entirely fictional healthcare data for demonstration and portfolio purposes. In production environments, database files would typically be managed separately from source control.

---

# Interactive Dashboard

The repository includes a Streamlit dashboard that provides:

- Executive KPI monitoring
- Facility rankings
- Operational risk flags
- Healthcare Operations Health Index
- Referral analytics

Run locally:

```bash
streamlit run dashboard/app.py
```

---

# Project Objectives

The project was developed to demonstrate practical capabilities in:

- Relational database design
- Healthcare workflow modeling
- SQL analytics
- Operational reporting
- KPI engineering
- Bottleneck analysis
- Dashboard-ready SQL views
- Systems thinking and operational intelligence

---

# Operational Context

Healthcare systems often face operational challenges related to:

- referral delays
- fragmented workflows
- patient flow congestion
- laboratory turnaround bottlenecks
- appointment no-shows
- limited operational visibility

This project models these dynamics through a simplified healthcare operations database architecture.

---

# Database Structure

The database includes the following core entities:

| Table | Purpose |
|---|---|
| facilities | Healthcare facilities |
| patients | Patient demographics |
| providers | Healthcare personnel |
| services | Healthcare service categories |
| visits | Patient encounters and consultations |
| referrals | Inter-facility referrals |
| lab_orders | Diagnostic investigations |
| appointment_log | Appointment scheduling and attendance |

---

# Key Analytical Areas

## Patient Flow Analysis

- Waiting time analysis
- Consultation duration
- OPD volume trends
- Visit completion tracking

## Referral Systems Analytics

- Referral completion rates
- Pending and delayed referrals
- Referral turnaround analysis
- Escalation pathway visibility

## Facility Performance Monitoring

- Provider workload analysis
- Service utilization analysis
- Facility operational summaries
- Appointment completion tracking

## Bottleneck Detection

- Delayed referrals
- Laboratory processing delays
- No-show appointments
- Operational friction scoring

---

# SQL Concepts Demonstrated

This project demonstrates:

- INNER JOINs
- LEFT JOINs
- Aggregations
- CASE statements
- Common Table Expressions (CTEs)
- Reusable SQL Views
- KPI calculations
- Operational scoring logic
- Dashboard-oriented query architecture

---

# Repository Structure

```text
healthcare-operations-sql-analytics/
│
├── README.md
├── LICENSE
├── .gitignore
├── schema.sql
├── seed_data.sql
├── healthcare_operations.db
│
├── dashboard/
│   └── app.py
│
├── queries/
│   ├── 01_patient_flow_analysis.sql
│   ├── 02_referral_completion.sql
│   ├── 03_facility_performance.sql
│   ├── 04_bottleneck_analysis.sql
│   ├── 05_dashboard_views.sql
│   ├── 06_window_functions_and_rankings.sql
│   ├── 07_operational_risk_flags.sql
│   ├── 08_healthcare_operations_health_index.sql
│   ├── 09_executive_reporting_queries.sql
│   │
│   └── export_queries/
│       ├── facility_rankings_export.sql
│       ├── health_index_export.sql
│       └── risk_flags_export.sql
│
├── docs/
│   ├── business_questions.md
│   ├── data_dictionary.md
│   ├── erd_description.md
│   ├── business_requirements_summary.md
│   ├── project_summary.md
│   ├── security_notes.md
│   ├── setup_instructions.md
│   ├── ERD.png
│   └── architecture_diagram.png
│
└── outputs/
    ├── csv/
    │   ├── facility_rankings.csv
    │   ├── health_index.csv
    │   ├── risk_flags.csv              → Executive Risk Summary Export
    |   ├── operational_risk_flags.csv  → Detailed Operational Risk Analysis
    │   ├── executive_kpis.csv
    │   └── bottleneck_analysis.csv
    │
    ├── screenshots/
    │   ├── facility_rankings.png
    │   ├── operational_risk_flags.png
    │   ├── healthcare_operations_health_index.png
    │   ├── executive_kpi_snapshot.png
    │   └── operational_friction_analysis.png
    │
    ├── insights_summary.md
    └── output_interpretation.md
```
---
# Sample Outputs

## Facility Rankings

![Facility Rankings](outputs/screenshots/facility_rankings.png)

## Operational Risk Flags

![Operational Risk Flags](outputs/screenshots/operational_risk_flags.png)

## Healthcare Operations Health Index

![Healthcare Operations Health Index](outputs/screenshots/healthcare_operations_health_index.png)

## Executive KPI Snapshot

![Executive KPI Snapshot](outputs/screenshots/executive_kpi_snapshot.png)

## Operational Friction Analysis

![Operational Friction Analysis](outputs/screenshots/operational_friction_analysis.png)

---

# Interactive Dashboard

The repository includes a Streamlit dashboard that provides:

- Executive KPI monitoring
- Facility rankings
- Operational risk flags
- Healthcare Operations Health Index
- Referral analytics

Run locally:

```bash
streamlit run dashboard/app.py

---

# Phase 2 Enhancements 

The project was expanded to include advanced SQL analytics and operational intelligence capabilities.

Enhancements include:

- Window functions
- Facility and provider ranking systems
- Operational risk flagging
- Composite healthcare operations health index
- Rolling operational metrics
- Dashboard-oriented analytical views
- KPI scoring logic
- Operational friction analysis

---

## Strategic Positioning

This project was developed as a portfolio artifact demonstrating the intersection of:

- SQL analytics
- healthcare systems
- operational intelligence
- business analysis
- workflow analytics
- systems thinking
- transformation-oriented reporting

---

## Potential Future Extensions

- Power BI integration
- Tableau dashboards
- Streamlit operational dashboard
- Real-world healthcare datasets
- GIS integration
- Referral network visualization
- Predictive operational analytics
- Machine learning-based operational forecasting
- Healthcare demand modeling

---

## Portfolio Relevance

This repository demonstrates practical SQL implementation within a healthcare operations context and reflects analytical approaches commonly used in:

- healthcare analytics
- operational transformation
- monitoring and evaluation
- business intelligence
- digital health systems
- workflow optimization
- systems performance analysis

The project was designed to showcase both technical SQL capability and operational systems thinking within a structured portfolio environment.

## License

This project is licensed under the MIT License. See the LICENSE file for details.