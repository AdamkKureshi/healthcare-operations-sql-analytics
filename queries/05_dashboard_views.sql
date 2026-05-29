-- 05_dashboard_views.sql
-- Purpose: Create reusable SQL views for dashboard-ready healthcare operations reporting.

-- 1. Facility performance dashboard view

CREATE VIEW facility_performance_view AS
SELECT
    f.facility_id,
    f.facility_name,
    f.facility_type,
    f.district,
    COUNT(DISTINCT v.visit_id) AS total_visits,
    COUNT(DISTINCT p.provider_id) AS total_providers,
    COUNT(DISTINCT r.referral_id) AS total_referrals,
    ROUND(
        AVG(
            (strftime('%s', v.consultation_start_time) - strftime('%s', v.registration_time)) / 60.0
        ),
        2
    ) AS avg_waiting_minutes
FROM facilities f
LEFT JOIN visits v
    ON f.facility_id = v.facility_id
LEFT JOIN providers p
    ON f.facility_id = p.facility_id
LEFT JOIN referrals r
    ON f.facility_id = r.origin_facility_id
GROUP BY
    f.facility_id,
    f.facility_name,
    f.facility_type,
    f.district;


-- 2. Referral dashboard view

CREATE VIEW referral_dashboard_view AS
SELECT
    origin.facility_name AS origin_facility,
    destination.facility_name AS destination_facility,
    origin.district AS origin_district,
    r.referral_status,
    COUNT(r.referral_id) AS total_referrals,
    ROUND(
        AVG(
            CASE
                WHEN r.completion_date IS NOT NULL
                THEN julianday(r.completion_date) - julianday(r.referral_date)
            END
        ),
        2
    ) AS avg_completion_days
FROM referrals r
JOIN facilities origin
    ON r.origin_facility_id = origin.facility_id
JOIN facilities destination
    ON r.destination_facility_id = destination.facility_id
GROUP BY
    origin.facility_name,
    destination.facility_name,
    origin.district,
    r.referral_status;


-- 3. Patient flow dashboard view

CREATE VIEW patient_flow_view AS
SELECT
    v.visit_date,
    f.facility_name,
    f.district,
    s.service_category,
    COUNT(v.visit_id) AS total_visits,
    COUNT(CASE WHEN v.visit_status = 'Completed' THEN 1 END) AS completed_visits,
    COUNT(CASE WHEN v.visit_status = 'Delayed' THEN 1 END) AS delayed_visits,
    ROUND(
        AVG(
            (strftime('%s', v.consultation_start_time) - strftime('%s', v.registration_time)) / 60.0
        ),
        2
    ) AS avg_waiting_minutes
FROM visits v
JOIN facilities f
    ON v.facility_id = f.facility_id
JOIN services s
    ON v.service_id = s.service_id
GROUP BY
    v.visit_date,
    f.facility_name,
    f.district,
    s.service_category;


-- 4. Operational bottleneck dashboard view

CREATE VIEW operational_bottleneck_view AS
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
    f.facility_id,
    f.facility_name,
    f.facility_type,
    f.district,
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
    ON f.facility_id = dl.facility_id;


-- 5. Executive KPI summary view

CREATE VIEW executive_kpi_summary_view AS
SELECT
    (SELECT COUNT(*) FROM facilities) AS total_facilities,
    (SELECT COUNT(*) FROM patients) AS total_patients,
    (SELECT COUNT(*) FROM visits) AS total_visits,
    (SELECT COUNT(*) FROM referrals) AS total_referrals,
    (
        SELECT ROUND(
            100.0 *
            SUM(CASE WHEN referral_status = 'Completed' THEN 1 ELSE 0 END)
            / COUNT(*),
            2
        )
        FROM referrals
    ) AS referral_completion_rate_percent,
    (
        SELECT ROUND(
            AVG(
                (strftime('%s', consultation_start_time) - strftime('%s', registration_time)) / 60.0
            ),
            2
        )
        FROM visits
    ) AS avg_waiting_minutes,
    (
        SELECT COUNT(*)
        FROM referrals
        WHERE referral_status IN ('Pending', 'Delayed')
    ) AS unresolved_referrals,
    (
        SELECT COUNT(*)
        FROM lab_orders
        WHERE lab_status IN ('Pending', 'Delayed')
    ) AS unresolved_lab_orders;