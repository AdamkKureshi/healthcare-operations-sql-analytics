-- 09_executive_reporting_queries.sql
-- Purpose:
-- Create executive-level SQL queries for healthcare operations reporting.
-- These queries are designed for senior management, programme teams,
-- health department leadership, and dashboard users.

------------------------------------------------------------
-- 1. Executive KPI Snapshot
------------------------------------------------------------

SELECT
    COUNT(DISTINCT f.facility_id) AS total_facilities,
    COUNT(DISTINCT p.patient_id) AS total_patients,
    COUNT(DISTINCT v.visit_id) AS total_visits,
    COUNT(DISTINCT r.referral_id) AS total_referrals,
    COUNT(DISTINCT l.lab_order_id) AS total_lab_orders,

    ROUND(
        100.0 *
        COUNT(DISTINCT CASE WHEN v.visit_status = 'Completed' THEN v.visit_id END)
        / COUNT(DISTINCT v.visit_id),
        2
    ) AS visit_completion_rate_percent,

    ROUND(
        100.0 *
        COUNT(DISTINCT CASE WHEN r.referral_status = 'Completed' THEN r.referral_id END)
        / COUNT(DISTINCT r.referral_id),
        2
    ) AS referral_completion_rate_percent,

    COUNT(DISTINCT CASE WHEN r.referral_status IN ('Pending', 'Delayed') THEN r.referral_id END) AS unresolved_referrals,
    COUNT(DISTINCT CASE WHEN l.lab_status IN ('Pending', 'Delayed') THEN l.lab_order_id END) AS unresolved_lab_orders

FROM facilities f
LEFT JOIN visits v
    ON f.facility_id = v.facility_id
LEFT JOIN patients p
    ON v.patient_id = p.patient_id
LEFT JOIN referrals r
    ON f.facility_id = r.origin_facility_id
LEFT JOIN lab_orders l
    ON v.visit_id = l.visit_id;


------------------------------------------------------------
-- 2. District-Level Operational Summary
------------------------------------------------------------

SELECT
    f.district,
    COUNT(DISTINCT f.facility_id) AS total_facilities,
    COUNT(DISTINCT v.visit_id) AS total_visits,
    COUNT(DISTINCT r.referral_id) AS total_referrals,

    ROUND(
        100.0 *
        COUNT(DISTINCT CASE WHEN r.referral_status = 'Completed' THEN r.referral_id END)
        / NULLIF(COUNT(DISTINCT r.referral_id), 0),
        2
    ) AS referral_completion_rate_percent,

    COUNT(DISTINCT CASE WHEN r.referral_status IN ('Pending', 'Delayed') THEN r.referral_id END) AS unresolved_referrals,

    ROUND(
        AVG(
            (strftime('%s', v.consultation_start_time) - strftime('%s', v.registration_time)) / 60.0
        ),
        2
    ) AS avg_waiting_minutes

FROM facilities f
LEFT JOIN visits v
    ON f.facility_id = v.facility_id
LEFT JOIN referrals r
    ON f.facility_id = r.origin_facility_id

GROUP BY f.district
ORDER BY total_visits DESC;


------------------------------------------------------------
-- 3. Facilities Requiring Executive Attention
------------------------------------------------------------

WITH facility_risk AS (
    SELECT
        f.facility_name,
        f.facility_type,
        f.district,

        ROUND(
            AVG(
                (strftime('%s', v.consultation_start_time) - strftime('%s', v.registration_time)) / 60.0
            ),
            2
        ) AS avg_waiting_minutes,

        COUNT(DISTINCT CASE WHEN v.visit_status = 'Delayed' THEN v.visit_id END) AS delayed_visits,
        COUNT(DISTINCT CASE WHEN r.referral_status IN ('Pending', 'Delayed') THEN r.referral_id END) AS unresolved_referrals,
        COUNT(DISTINCT CASE WHEN l.lab_status IN ('Pending', 'Delayed') THEN l.lab_order_id END) AS unresolved_lab_orders

    FROM facilities f
    LEFT JOIN visits v
        ON f.facility_id = v.facility_id
    LEFT JOIN referrals r
        ON f.facility_id = r.origin_facility_id
    LEFT JOIN lab_orders l
        ON v.visit_id = l.visit_id

    GROUP BY
        f.facility_name,
        f.facility_type,
        f.district
)

SELECT
    facility_name,
    facility_type,
    district,
    avg_waiting_minutes,
    delayed_visits,
    unresolved_referrals,
    unresolved_lab_orders,

    (
        COALESCE(delayed_visits, 0)
        + COALESCE(unresolved_referrals, 0)
        + COALESCE(unresolved_lab_orders, 0)
    ) AS executive_attention_score,

    CASE
        WHEN (
            COALESCE(delayed_visits, 0)
            + COALESCE(unresolved_referrals, 0)
            + COALESCE(unresolved_lab_orders, 0)
        ) >= 3
        THEN 'Immediate Review Required'

        WHEN (
            COALESCE(delayed_visits, 0)
            + COALESCE(unresolved_referrals, 0)
            + COALESCE(unresolved_lab_orders, 0)
        ) BETWEEN 1 AND 2
        THEN 'Monitor Closely'

        ELSE 'Stable'
    END AS executive_attention_flag

FROM facility_risk
ORDER BY executive_attention_score DESC;


------------------------------------------------------------
-- 4. Referral Pathway Summary for Executive Review
------------------------------------------------------------

SELECT
    origin.facility_name AS origin_facility,
    destination.facility_name AS destination_facility,
    origin.district AS origin_district,
    destination.district AS destination_district,

    COUNT(r.referral_id) AS total_referrals,

    COUNT(
        CASE
            WHEN r.referral_status = 'Completed'
            THEN 1
        END
    ) AS completed_referrals,

    COUNT(
        CASE
            WHEN r.referral_status IN ('Pending', 'Delayed')
            THEN 1
        END
    ) AS unresolved_referrals,

    ROUND(
        100.0 *
        COUNT(CASE WHEN r.referral_status = 'Completed' THEN 1 END)
        / COUNT(r.referral_id),
        2
    ) AS referral_completion_rate_percent

FROM referrals r

JOIN facilities origin
    ON r.origin_facility_id = origin.facility_id

JOIN facilities destination
    ON r.destination_facility_id = destination.facility_id

GROUP BY
    origin.facility_name,
    destination.facility_name,
    origin.district,
    destination.district

ORDER BY unresolved_referrals DESC;


------------------------------------------------------------
-- 5. Executive Service Demand Summary
------------------------------------------------------------

SELECT
    s.service_category,
    s.service_name,

    COUNT(v.visit_id) AS total_service_visits,

    COUNT(
        CASE
            WHEN v.visit_status = 'Completed'
            THEN 1
        END
    ) AS completed_visits,

    COUNT(
        CASE
            WHEN v.visit_status = 'Delayed'
            THEN 1
        END
    ) AS delayed_visits,

    ROUND(
        100.0 *
        COUNT(CASE WHEN v.visit_status = 'Delayed' THEN 1 END)
        / COUNT(v.visit_id),
        2
    ) AS service_delay_rate_percent

FROM visits v

JOIN services s
    ON v.service_id = s.service_id

GROUP BY
    s.service_category,
    s.service_name

ORDER BY total_service_visits DESC;


------------------------------------------------------------
-- 6. Executive Operational Health Index View
------------------------------------------------------------

CREATE VIEW executive_operational_health_index_view AS

WITH facility_metrics AS (
    SELECT
        f.facility_id,
        f.facility_name,
        f.facility_type,
        f.district,

        COUNT(DISTINCT v.visit_id) AS total_visits,

        ROUND(
            AVG(
                (strftime('%s', v.consultation_start_time) - strftime('%s', v.registration_time)) / 60.0
            ),
            2
        ) AS avg_waiting_minutes,

        COUNT(DISTINCT CASE WHEN v.visit_status = 'Delayed' THEN v.visit_id END) AS delayed_visits,

        COUNT(DISTINCT r.referral_id) AS total_referrals,

        COUNT(DISTINCT CASE WHEN r.referral_status = 'Completed' THEN r.referral_id END) AS completed_referrals,

        COUNT(DISTINCT CASE WHEN r.referral_status IN ('Pending', 'Delayed') THEN r.referral_id END) AS unresolved_referrals,

        COUNT(DISTINCT CASE WHEN l.lab_status IN ('Pending', 'Delayed') THEN l.lab_order_id END) AS unresolved_lab_orders

    FROM facilities f

    LEFT JOIN visits v
        ON f.facility_id = v.facility_id

    LEFT JOIN referrals r
        ON f.facility_id = r.origin_facility_id

    LEFT JOIN lab_orders l
        ON v.visit_id = l.visit_id

    GROUP BY
        f.facility_id,
        f.facility_name,
        f.facility_type,
        f.district
),

scored_facilities AS (
    SELECT
        facility_id,
        facility_name,
        facility_type,
        district,
        total_visits,
        avg_waiting_minutes,
        delayed_visits,
        total_referrals,
        completed_referrals,
        unresolved_referrals,
        unresolved_lab_orders,

        CASE
            WHEN avg_waiting_minutes IS NULL THEN 20
            WHEN avg_waiting_minutes < 30 THEN 25
            WHEN avg_waiting_minutes BETWEEN 30 AND 59 THEN 15
            ELSE 5
        END AS waiting_time_score,

        CASE
            WHEN total_referrals = 0 THEN 20
            WHEN ROUND(100.0 * completed_referrals / total_referrals, 2) >= 80 THEN 25
            WHEN ROUND(100.0 * completed_referrals / total_referrals, 2) BETWEEN 50 AND 79 THEN 15
            ELSE 5
        END AS referral_score,

        CASE
            WHEN unresolved_lab_orders = 0 THEN 25
            WHEN unresolved_lab_orders = 1 THEN 15
            ELSE 5
        END AS lab_score,

        CASE
            WHEN delayed_visits = 0 AND unresolved_referrals = 0 THEN 25
            WHEN delayed_visits <= 1 AND unresolved_referrals <= 1 THEN 15
            ELSE 5
        END AS operational_friction_score

    FROM facility_metrics
)

SELECT
    facility_name,
    facility_type,
    district,
    total_visits,
    avg_waiting_minutes,
    total_referrals,
    completed_referrals,
    unresolved_referrals,
    unresolved_lab_orders,

    waiting_time_score,
    referral_score,
    lab_score,
    operational_friction_score,

    (
        waiting_time_score
        + referral_score
        + lab_score
        + operational_friction_score
    ) AS executive_operational_health_index,

    CASE
        WHEN (
            waiting_time_score
            + referral_score
            + lab_score
            + operational_friction_score
        ) >= 80
        THEN 'Strong'

        WHEN (
            waiting_time_score
            + referral_score
            + lab_score
            + operational_friction_score
        ) BETWEEN 60 AND 79
        THEN 'Moderate'

        ELSE 'Weak'
    END AS executive_health_category

FROM scored_facilities;