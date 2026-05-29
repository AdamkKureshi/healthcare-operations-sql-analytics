-- 02_referral_completion.sql
-- Purpose: Analyze referral volume, completion rates, delays, and unresolved referrals.

-- 1. Total referrals by origin facility

SELECT
    f.facility_name AS origin_facility,
    f.district,
    COUNT(r.referral_id) AS total_referrals
FROM referrals r
JOIN facilities f
    ON r.origin_facility_id = f.facility_id
GROUP BY
    f.facility_name,
    f.district
ORDER BY total_referrals DESC;


-- 2. Referral completion rate by district

SELECT
    f.district,
    COUNT(r.referral_id) AS total_referrals,
    SUM(CASE WHEN r.referral_status = 'Completed' THEN 1 ELSE 0 END) AS completed_referrals,
    ROUND(
        100.0 * SUM(CASE WHEN r.referral_status = 'Completed' THEN 1 ELSE 0 END) / COUNT(r.referral_id),
        2
    ) AS completion_rate_percent
FROM referrals r
JOIN facilities f
    ON r.origin_facility_id = f.facility_id
GROUP BY f.district
ORDER BY completion_rate_percent DESC;


-- 3. Referral status distribution

SELECT
    referral_status,
    COUNT(*) AS total_referrals,
    ROUND(
        100.0 * COUNT(*) / (SELECT COUNT(*) FROM referrals),
        2
    ) AS percentage_of_referrals
FROM referrals
GROUP BY referral_status
ORDER BY total_referrals DESC;


-- 4. Average referral completion time

SELECT
    f.facility_name AS origin_facility,
    ROUND(
        AVG(julianday(r.completion_date) - julianday(r.referral_date)),
        2
    ) AS avg_completion_days
FROM referrals r
JOIN facilities f
    ON r.origin_facility_id = f.facility_id
WHERE r.referral_status = 'Completed'
GROUP BY f.facility_name
ORDER BY avg_completion_days DESC;


-- 5. Pending and delayed referrals

SELECT
    r.referral_id,
    p.patient_name,
    origin.facility_name AS origin_facility,
    destination.facility_name AS destination_facility,
    r.referral_date,
    r.referral_reason,
    r.referral_status
FROM referrals r
JOIN patients p
    ON r.patient_id = p.patient_id
JOIN facilities origin
    ON r.origin_facility_id = origin.facility_id
JOIN facilities destination
    ON r.destination_facility_id = destination.facility_id
WHERE r.referral_status IN ('Pending', 'Delayed')
ORDER BY r.referral_date;