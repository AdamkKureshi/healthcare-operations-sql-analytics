-- 04_bottleneck_analysis.sql
-- Purpose: Identify operational bottlenecks, delays, workflow friction points,
-- and service inefficiencies across the healthcare system.

-- 1. Facilities with the highest average waiting times

SELECT
    f.facility_name,
    f.facility_type,
    f.district,
    ROUND(
        AVG(
            (strftime('%s', v.consultation_start_time) - strftime('%s', v.registration_time)) / 60.0
        ),
        2
    ) AS avg_waiting_minutes
FROM visits v
JOIN facilities f
    ON v.facility_id = f.facility_id
GROUP BY
    f.facility_name,
    f.facility_type,
    f.district
ORDER BY avg_waiting_minutes DESC;


-- 2. Delayed and unresolved referrals

SELECT
    r.referral_id,
    p.patient_name,
    origin.facility_name AS origin_facility,
    destination.facility_name AS destination_facility,
    r.referral_status,
    r.referral_date
FROM referrals r
JOIN patients p
    ON r.patient_id = p.patient_id
JOIN facilities origin
    ON r.origin_facility_id = origin.facility_id
JOIN facilities destination
    ON r.destination_facility_id = destination.facility_id
WHERE r.referral_status IN ('Pending', 'Delayed')
ORDER BY r.referral_date;


-- 3. Laboratory processing delays

SELECT
    l.lab_order_id,
    p.patient_name,
    l.test_name,
    l.order_date,
    l.result_date,
    l.lab_status,
    f.facility_name
FROM lab_orders l
JOIN visits v
    ON l.visit_id = v.visit_id
JOIN patients p
    ON v.patient_id = p.patient_id
JOIN facilities f
    ON v.facility_id = f.facility_id
WHERE l.lab_status IN ('Pending', 'Delayed')
ORDER BY l.order_date;


-- 4. No-show appointment analysis

SELECT
    f.facility_name,
    COUNT(a.appointment_id) AS no_show_count
FROM appointment_log a
JOIN facilities f
    ON a.facility_id = f.facility_id
WHERE a.appointment_status = 'No Show'
GROUP BY f.facility_name
ORDER BY no_show_count DESC;


-- 5. Facilities with high operational friction
-- Combined indicator:
-- delayed referrals + delayed labs + delayed visits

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
        COALESCE(dv.delayed_visit_count, 0) +
        COALESCE(dr.delayed_referral_count, 0) +
        COALESCE(dl.delayed_lab_count, 0)
    ) AS operational_friction_score
FROM facilities f
LEFT JOIN delayed_visits dv
    ON f.facility_id = dv.facility_id
LEFT JOIN delayed_referrals dr
    ON f.facility_id = dr.facility_id
LEFT JOIN delayed_labs dl
    ON f.facility_id = dl.facility_id
ORDER BY operational_friction_score DESC;


-- 6. Bottleneck trend by service category

SELECT
    s.service_category,
    COUNT(CASE WHEN v.visit_status = 'Delayed' THEN 1 END) AS delayed_visits,
    COUNT(v.visit_id) AS total_visits,
    ROUND(
        100.0 *
        COUNT(CASE WHEN v.visit_status = 'Delayed' THEN 1 END)
        / COUNT(v.visit_id),
        2
    ) AS delay_rate_percent
FROM visits v
JOIN services s
    ON v.service_id = s.service_id
GROUP BY s.service_category
ORDER BY delay_rate_percent DESC;