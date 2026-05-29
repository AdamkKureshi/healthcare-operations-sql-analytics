# Business Requirements Summary

## 1. Project Title

Healthcare Operations Intelligence Database

---

## 2. Business Problem

Healthcare managers often need timely visibility into patient flow, referral completion, facility workload, service demand, and operational bottlenecks.

However, operational data is often fragmented across facility registers, appointment logs, referral records, laboratory records, and provider-level reporting formats. This limits the ability to monitor performance, identify delays, and support evidence-informed decision-making.

---

## 3. Business Objective

The objective of this project is to design a SQL-based healthcare operations database that enables structured reporting on:

- facility performance
- patient flow
- referral completion
- laboratory delays
- provider workload
- appointment attendance
- operational bottlenecks
- executive KPIs

---

## 4. Stakeholders

| Stakeholder | Reporting Need |
|---|---|
| Health Department Leadership | Executive KPI summaries and facility performance |
| Programme Managers | Operational trends, risks, and bottlenecks |
| Facility Managers | Patient flow, waiting time, and provider workload |
| Monitoring & Evaluation Teams | Indicator tracking and performance summaries |
| Data Analysts | Query-ready relational database and reporting views |
| Digital Health Teams | Dashboard-ready SQL outputs |

---

## 5. Functional Requirements

| Requirement ID | Requirement |
|---|---|
| FR-001 | The system should store facility-level information |
| FR-002 | The system should store patient demographic information |
| FR-003 | The system should track patient visits |
| FR-004 | The system should track provider workload |
| FR-005 | The system should track referrals between facilities |
| FR-006 | The system should track laboratory orders and status |
| FR-007 | The system should track appointments and attendance |
| FR-008 | The system should calculate facility-level KPIs |
| FR-009 | The system should identify delayed referrals and lab orders |
| FR-010 | The system should support dashboard-ready SQL views |

---

## 6. Key Performance Indicators

| KPI | Description |
|---|---|
| Total Visits | Number of patient visits recorded |
| Average Waiting Time | Time between registration and consultation start |
| Referral Completion Rate | Percentage of completed referrals |
| Unresolved Referrals | Pending or delayed referrals |
| Unresolved Lab Orders | Pending or delayed diagnostic orders |
| Provider Workload | Number of consultations per provider |
| Appointment No-Show Count | Number of missed appointments |
| Operational Friction Score | Combined indicator of visits, referral, and lab delays |
| Healthcare Operations Health Index | Composite facility-level operational performance score |

---

## 7. Reporting Outputs

The database supports the following reporting outputs:

- patient flow reports
- referral completion reports
- facility performance summaries
- operational bottleneck reports
- executive KPI snapshots
- dashboard-ready SQL views
- operational risk flags
- facility ranking outputs
- healthcare operations health index

---

## 8. Business Rules

| Rule ID | Business Rule |
|---|---|
| BR-001 | Each patient visit must be linked to a facility |
| BR-002 | Each patient visit must be linked to a provider |
| BR-003 | Each patient visit must be linked to a service |
| BR-004 | Each referral must have an origin and destination facility |
| BR-005 | Referral completion rate should only count referrals marked as Completed |
| BR-006 | Pending and delayed referrals should be treated as unresolved |
| BR-007 | Pending and delayed lab orders should be treated as diagnostic bottlenecks |
| BR-008 | Facilities with multiple unresolved operational items should be flagged for review |
| BR-009 | Average waiting time should be calculated from registration time to consultation start time |
| BR-010 | Facility health index should combine patient flow, referral, lab, and friction indicators |

---

## 9. Non-Functional Requirements

| Requirement | Description |
|---|---|
| Usability | SQL outputs should be understandable for dashboard and reporting use |
| Maintainability | Queries should be organized into separate analytical files |
| Scalability | Database structure should allow more facilities, patients, and visits to be added |
| Transparency | KPI calculations should be visible and explainable |
| Reusability | SQL views should support repeated dashboard reporting |
| Portability | Project should be executable in SQLite-compatible environments |

---

## 10. Assumptions

- The dataset is simulated for portfolio demonstration purposes.
- The database represents a simplified healthcare operations model.
- The project is intended to demonstrate SQL analytics and business analysis capability.
- KPI scoring thresholds are illustrative and can be modified for real-world implementation.
- Patient and facility data are fictional and do not represent actual health records.

---

## 11. Portfolio Value

This business requirements summary connects the SQL database to a business analysis use case.

It demonstrates the ability to:

- translate operational problems into data requirements
- define stakeholders and reporting needs
- structure functional requirements
- identify business rules
- define KPIs
- connect SQL outputs to decision-making needs