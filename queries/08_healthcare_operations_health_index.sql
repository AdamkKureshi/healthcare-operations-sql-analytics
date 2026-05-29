-- 08_healthcare_operations_health_index.sql
-- Purpose:
-- Create a composite Healthcare Operations Health Index using SQL.
-- The index combines patient flow, referral performance,
-- diagnostic delays, and operational friction.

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

        COUNT(
            DISTINCT CASE
                WHEN v.visit_status = 'Delayed'
                THEN v.visit_id
            END
        ) AS delayed_visits,

        COUNT(DISTINCT r.referral_id) AS total_referrals,

        COUNT(
            DISTINCT CASE
                WHEN r.referral_status = 'Completed'
                THEN r.referral_id
            END
        ) AS completed_referrals,

        COUNT(
            DISTINCT CASE
                WHEN r.referral_status IN ('Pending', 'Delayed')
                THEN r.referral_id
            END
        ) AS unresolved_referrals,

        COUNT(
            DISTINCT CASE
                WHEN l.lab_status IN ('Pending', 'Delayed')
                THEN l.lab_order_id
            END
        ) AS unresolved_lab_orders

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
        waiting_time_score +
        referral_score +
        lab_score +
        operational_friction_score
    ) AS healthcare_operations_health_index,

    CASE
        WHEN (
            waiting_time_score +
            referral_score +
            lab_score +
            operational_friction_score
        ) >= 80
        THEN 'Strong Operational Health'

        WHEN (
            waiting_time_score +
            referral_score +
            lab_score +
            operational_friction_score
        ) BETWEEN 60 AND 79
        THEN 'Moderate Operational Health'

        ELSE 'Weak Operational Health'
    END AS operational_health_category

FROM scored_facilities

ORDER BY healthcare_operations_health_index DESC;