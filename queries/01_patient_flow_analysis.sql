-- 01_patient_flow_analysis.sql
-- Purpose: Analyze patient flow, waiting time, consultation time, and visit volume.

-- 1. Total visits by facility

SELECT
    f.facility_name,
    f.facility_type,
    f.district,
    COUNT(v.visit_id) AS total_visits
FROM visits v
JOIN facilities f
    ON v.facility_id = f.facility_id
GROUP BY
    f.facility_name,
    f.facility_type,
    f.district
ORDER BY total_visits DESC;


-- 2. Average waiting time by facility
-- Waiting time = consultation start time - registration time

SELECT
    f.facility_name,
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
    f.district
ORDER BY avg_waiting_minutes DESC;


-- 3. Average consultation duration by facility
-- Consultation duration = consultation end time - consultation start time

SELECT
    f.facility_name,
    f.district,
    ROUND(
        AVG(
            (strftime('%s', v.consultation_end_time) - strftime('%s', v.consultation_start_time)) / 60.0
        ),
        2
    ) AS avg_consultation_minutes
FROM visits v
JOIN facilities f
    ON v.facility_id = f.facility_id
GROUP BY
    f.facility_name,
    f.district
ORDER BY avg_consultation_minutes DESC;


-- 4. Patient flow summary by visit status

SELECT
    visit_status,
    COUNT(*) AS total_visits,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM visits),
        2
    ) AS percentage_of_visits
FROM visits
GROUP BY visit_status
ORDER BY total_visits DESC;


-- 5. Daily OPD volume

SELECT
    visit_date,
    COUNT(visit_id) AS daily_visit_count
FROM visits
GROUP BY visit_date
ORDER BY visit_date;