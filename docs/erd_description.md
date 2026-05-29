# Entity Relationship Diagram (ERD) Description

## Project Overview

The Healthcare Operations Intelligence Database is designed as a relational SQL database to model healthcare service delivery workflows, operational coordination, patient movement, referrals, provider activity, and healthcare bottlenecks.

The database structure supports operational analytics, workflow analysis, dashboard reporting, and healthcare systems monitoring.

---

# Core Operational Workflow

The database models a simplified healthcare service delivery pathway:

1. A patient visits a healthcare facility
2. A provider delivers a healthcare service
3. The visit may generate:
   - laboratory investigations
   - referrals
   - appointments
4. Operational data is captured for analysis of:
   - patient flow
   - waiting time
   - service utilization
   - referral completion
   - operational delays
   - bottlenecks

---

# Entity Relationships

## 1. facilities

The facilities table acts as a central operational entity.

A facility:
- hosts providers
- receives patient visits
- generates referrals
- receives referrals
- manages appointments

### Relationships

| Relationship | Type |
|---|---|
| facilities → providers | One-to-Many |
| facilities → visits | One-to-Many |
| facilities → referrals | One-to-Many |
| facilities → appointment_log | One-to-Many |

---

## 2. patients

The patients table stores patient demographic information.

A patient may:
- attend multiple visits
- receive multiple referrals
- have multiple appointments

### Relationships

| Relationship | Type |
|---|---|
| patients → visits | One-to-Many |
| patients → referrals | One-to-Many |
| patients → appointment_log | One-to-Many |

---

## 3. providers

Providers represent healthcare personnel delivering services.

Each provider:
- belongs to one facility
- may conduct many patient visits

### Relationships

| Relationship | Type |
|---|---|
| providers → visits | One-to-Many |
| facilities → providers | One-to-Many |

---

## 4. services

The services table categorizes healthcare services.

Examples:
- OPD
- Emergency Care
- TB Screening
- Maternal Health

Each service:
- may be linked to many patient visits

### Relationships

| Relationship | Type |
|---|---|
| services → visits | One-to-Many |

---

## 5. visits

The visits table acts as the central transactional table.

This table connects:
- patients
- facilities
- providers
- services

Operational metrics derived from visits include:
- waiting times
- consultation duration
- service utilization
- facility workload
- patient flow analysis

### Relationships

| Relationship | Type |
|---|---|
| visits → lab_orders | One-to-Many |
| patients → visits | One-to-Many |
| facilities → visits | One-to-Many |
| providers → visits | One-to-Many |
| services → visits | One-to-Many |

---

## 6. referrals

The referrals table models inter-facility coordination and escalation workflows.

A referral:
- originates from one facility
- is sent to another facility
- belongs to one patient

Operational metrics include:
- referral completion rate
- unresolved referrals
- referral turnaround time
- referral leakage analysis

### Relationships

| Relationship | Type |
|---|---|
| patients → referrals | One-to-Many |
| facilities → referrals | One-to-Many |

---

## 7. lab_orders

The lab_orders table tracks diagnostic investigations.

Each lab order:
- belongs to one patient visit

Operational metrics include:
- pending diagnostics
- delayed results
- laboratory bottlenecks

### Relationships

| Relationship | Type |
|---|---|
| visits → lab_orders | One-to-Many |

---

## 8. appointment_log

The appointment_log table tracks appointment scheduling and attendance.

Operational metrics include:
- no-show rates
- appointment completion
- referral-linked appointments
- service utilization trends

### Relationships

| Relationship | Type |
|---|---|
| patients → appointment_log | One-to-Many |
| facilities → appointment_log | One-to-Many |

---

# Analytical Capabilities Enabled by the Database

The database supports:

## Operational Analytics

- Facility performance monitoring
- Waiting time analysis
- Provider workload analysis
- Patient flow analysis

## Referral Systems Analysis

- Referral completion monitoring
- Referral delay identification
- Escalation pathway analysis

## Bottleneck Detection

- Delayed laboratory orders
- High-friction facilities
- Workflow inefficiencies
- No-show patterns

## Dashboard Reporting

Reusable SQL views enable:
- executive KPI dashboards
- operational summaries
- district-level reporting
- facility performance monitoring

---

# Business Analysis & Systems Thinking Relevance

This project demonstrates:

- relational database design
- operational systems modeling
- workflow analysis
- healthcare systems thinking
- SQL analytics
- KPI engineering
- dashboard-oriented architecture
- bottleneck analysis
- service delivery analytics

The structure reflects real-world operational coordination patterns commonly observed in healthcare systems and public sector service delivery environments.