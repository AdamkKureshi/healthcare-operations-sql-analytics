-- 06_window_functions_and_rankings.sql
-- Purpose:
-- Demonstrate advanced SQL analytics using:
-- ROW_NUMBER()
-- RANK()
-- DENSE_RANK()
-- Window functions
-- Operational performance rankings
-- Rolling metrics
-- Executive operational intelligence reporting

------------------------------------------------------------
-- 1. Facility Visit Rankings
-- Rank facilities by total patient visits
------------------------------------------------------------

SELECT
    f.facility_name,
    f.district,
    COUNT(v.visit_id) AS total_visits,

    RANK() OVER (
        ORDER BY COUNT(v.visit_id) DESC
    ) AS visit_rank

FROM visits v
JOIN facilities f
    ON v.facility_id = f.facility_id

GROUP BY
    f.facility_name,
    f.district;

------------------------------------------------------------
-- 2. Provider Workload Rankings
-- Rank providers by consultation volume
------------------------------------------------------------

SELECT
    p.provider_name,
    p.role,
    f.facility_name,
    COUNT(v.visit_id) AS total_consultations,

    DENSE_RANK() OVER (
        ORDER BY COUNT(v.visit_id) DESC
    ) AS provider_workload_rank

FROM visits v
JOIN providers p
    ON v.provider_id = p.provider_id
JOIN facilities f
    ON p.facility_id = f.facility_id

GROUP BY
    p.provider_name,
    p.role,
    f.facility_name;

------------------------------------------------------------
-- 3. Waiting Time Rankings
-- Identify facilities with highest average waiting times
------------------------------------------------------------

SELECT
    f.facility_name,

    ROUND(
        AVG(
            (
                strftime('%s', v.consultation_start_time)
                -
                strftime('%s', v.registration_time)
            ) / 60.0
        ),
        2
    ) AS avg_waiting_minutes,

    RANK() OVER (
        ORDER BY
            AVG(
                (
                    strftime('%s', v.consultation_start_time)
                    -
                    strftime('%s', v.registration_time)
                ) / 60.0
            ) DESC
    ) AS waiting_time_rank

FROM visits v
JOIN facilities f
    ON v.facility_id = f.facility_id

GROUP BY f.facility_name;

------------------------------------------------------------
-- 4. Referral Completion Performance Rankings
------------------------------------------------------------

SELECT
    f.facility_name,

    COUNT(r.referral_id) AS total_referrals,

    SUM(
        CASE
            WHEN r.referral_status = 'Completed'
            THEN 1
            ELSE 0
        END
    ) AS completed_referrals,

    ROUND(
        100.0 *
        SUM(
            CASE
                WHEN r.referral_status = 'Completed'
                THEN 1
                ELSE 0
            END
        ) / COUNT(r.referral_id),
        2
    ) AS completion_rate_percent,

    DENSE_RANK() OVER (
        ORDER BY
            ROUND(
                100.0 *
                SUM(
                    CASE
                        WHEN r.referral_status = 'Completed'
                        THEN 1
                        ELSE 0
                    END
                ) / COUNT(r.referral_id),
                2
            ) DESC
    ) AS referral_performance_rank

FROM referrals r
JOIN facilities f
    ON r.origin_facility_id = f.facility_id

GROUP BY f.facility_name;

------------------------------------------------------------
-- 5. Daily Operational Volume Trend
-- Rolling cumulative visits
------------------------------------------------------------

SELECT
    visit_date,

    COUNT(*) AS daily_visits,

    SUM(COUNT(*)) OVER (
        ORDER BY visit_date
    ) AS cumulative_visits

FROM visits

GROUP BY visit_date
ORDER BY visit_date;

------------------------------------------------------------
-- 6. Operational Friction Rankings
-- Composite operational bottleneck scoring
------------------------------------------------------------

WITH delayed_visits AS (

    SELECT
        facility_id,
        COUNT(*) AS delayed_visit_count

    FROM visits

    WHERE visit_status = 'Delayed'

    GROUP BY facility_id
),

delayed_referrals AS (

    SELECT
        origin_facility_id AS facility_id,
        COUNT(*) AS delayed_referral_count

    FROM referrals

    WHERE referral_status IN ('Pending', 'Delayed')

    GROUP BY origin_facility_id
),

delayed_labs AS (

    SELECT
        v.facility_id,
        COUNT(*) AS delayed_lab_count

    FROM lab_orders l

    JOIN visits v
        ON l.visit_id = v.visit_id

    WHERE l.lab_status IN ('Pending', 'Delayed')

    GROUP BY v.facility_id
)

SELECT
    f.facility_name,

    COALESCE(dv.delayed_visit_count, 0) AS delayed_visits,
    COALESCE(dr.delayed_referral_count, 0) AS delayed_referrals,
    COALESCE(dl.delayed_lab_count, 0) AS delayed_labs,

    (
        COALESCE(dv.delayed_visit_count, 0)
        +
        COALESCE(dr.delayed_referral_count, 0)
        +
        COALESCE(dl.delayed_lab_count, 0)
    ) AS operational_friction_score,

    RANK() OVER (
        ORDER BY
            (
                COALESCE(dv.delayed_visit_count, 0)
                +
                COALESCE(dr.delayed_referral_count, 0)
                +
                COALESCE(dl.delayed_lab_count, 0)
            ) DESC
    ) AS operational_friction_rank

FROM facilities f

LEFT JOIN delayed_visits dv
    ON f.facility_id = dv.facility_id

LEFT JOIN delayed_referrals dr
    ON f.facility_id = dr.facility_id

LEFT JOIN delayed_labs dl
    ON f.facility_id = dl.facility_id;

------------------------------------------------------------
-- 7. Sequential Patient Visit Tracking
-- Demonstrates ROW_NUMBER()
------------------------------------------------------------

SELECT
    p.patient_name,
    v.visit_date,
    f.facility_name,

    ROW_NUMBER() OVER (
        PARTITION BY p.patient_id
        ORDER BY v.visit_date
    ) AS patient_visit_sequence

FROM visits v

JOIN patients p
    ON v.patient_id = p.patient_id

JOIN facilities f
    ON v.facility_id = f.facility_id

ORDER BY
    p.patient_name,
    patient_visit_sequence;