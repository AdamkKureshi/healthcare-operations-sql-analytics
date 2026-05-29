-- 03_facility_performance.sql
-- Purpose: Evaluate operational and service performance across healthcare facilities.

-- 1. Facility-wise completed visits

SELECT
    f.facility_name,
    f.facility_type,
    f.district,
    COUNT(v.visit_id) AS completed_visits
FROM visits v
JOIN facilities f
    ON v.facility_id = f.facility_id
WHERE v.visit_status = 'Completed'
GROUP BY
    f.facility_name,
    f.facility_type,
    f.district
ORDER BY completed_visits DESC;


-- 2. Provider workload analysis

SELECT
    p.provider_name,
    p.role,
    f.facility_name,
    COUNT(v.visit_id) AS total_consultations
FROM visits v
JOIN providers p
    ON v.provider_id = p.provider_id
JOIN facilities f
    ON p.facility_id = f.facility_id
GROUP BY
    p.provider_name,
    p.role,
    f.facility_name
ORDER BY total_consultations DESC;


-- 3. Service utilization analysis

SELECT
    s.service_name,
    s.service_category,
    COUNT(v.visit_id) AS service_usage_count
FROM visits v
JOIN services s
    ON v.service_id = s.service_id
GROUP BY
    s.service_name,
    s.service_category
ORDER BY service_usage_count DESC;


-- 4. Appointment completion performance

SELECT
    f.facility_name,
    a.appointment_status,
    COUNT(a.appointment_id) AS total_appointments
FROM appointment_log a
JOIN facilities f
    ON a.facility_id = f.facility_id
GROUP BY
    f.facility_name,
    a.appointment_status
ORDER BY
    f.facility_name,
    total_appointments DESC;


-- 5. Facility operational summary

SELECT
    f.facility_name,
    f.facility_type,
    COUNT(DISTINCT v.visit_id) AS total_visits,
    COUNT(DISTINCT r.referral_id) AS total_referrals_generated,
    COUNT(DISTINCT p.provider_id) AS total_providers
FROM facilities f
LEFT JOIN visits v
    ON f.facility_id = v.facility_id
LEFT JOIN referrals r
    ON f.facility_id = r.origin_facility_id
LEFT JOIN providers p
    ON f.facility_id = p.facility_id
GROUP BY
    f.facility_name,
    f.facility_type
ORDER BY total_visits DESC;


-- 6. High-performing facilities by referral completion

SELECT
    origin.facility_name AS facility_name,
    COUNT(r.referral_id) AS total_referrals,
    SUM(CASE WHEN r.referral_status = 'Completed' THEN 1 ELSE 0 END) AS completed_referrals,
    ROUND(
        100.0 *
        SUM(CASE WHEN r.referral_status = 'Completed' THEN 1 ELSE 0 END)
        / COUNT(r.referral_id),
        2
    ) AS referral_completion_rate
FROM referrals r
JOIN facilities origin
    ON r.origin_facility_id = origin.facility_id
GROUP BY origin.facility_name
ORDER BY referral_completion_rate DESC;