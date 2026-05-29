-- 07_operational_risk_flags.sql
-- Purpose:
-- Create SQL-based operational risk flags for healthcare facilities
-- using waiting time, referral delays, lab delays, and visit delays.

------------------------------------------------------------
-- 1. Facility-level operational risk flag
------------------------------------------------------------

WITH facility_metrics AS (
    SELECT
        f.facility_id,
        f.facility_name,
        f.facility_type,
        f.district,

        ROUND(
            AVG(
                (strftime('%s', v.consultation_start_time) - strftime('%s', v.registration_time)) / 60.0
            ),
            2
        ) AS avg_waiting_minutes,

        COUNT(CASE WHEN v.visit_status = 'Delayed' THEN 1 END) AS delayed_visits,

        COUNT(DISTINCT r.referral_id) AS total_referrals,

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
)

SELECT
    facility_name,
    facility_type,
    district,
    avg_waiting_minutes,
    delayed_visits,
    unresolved_referrals,
    unresolved_lab_orders,

    CASE
        WHEN avg_waiting_minutes >= 60
          OR unresolved_referrals >= 2
          OR unresolved_lab_orders >= 2
          OR delayed_visits >= 2
        THEN 'High Risk'

        WHEN avg_waiting_minutes BETWEEN 30 AND 59
          OR unresolved_referrals = 1
          OR unresolved_lab_orders = 1
          OR delayed_visits = 1
        THEN 'Moderate Risk'

        ELSE 'Low Risk'
    END AS operational_risk_flag

FROM facility_metrics

ORDER BY
    CASE
        WHEN operational_risk_flag = 'High Risk' THEN 1
        WHEN operational_risk_flag = 'Moderate Risk' THEN 2
        ELSE 3
    END,
    avg_waiting_minutes DESC;


------------------------------------------------------------
-- 2. Referral risk flag
------------------------------------------------------------

SELECT
    r.referral_id,
    p.patient_name,
    origin.facility_name AS origin_facility,
    destination.facility_name AS destination_facility,
    r.referral_date,
    r.completion_date,
    r.referral_status,

    CASE
        WHEN r.referral_status IN ('Pending', 'Delayed')
        THEN 'Requires Follow-Up'

        WHEN r.referral_status = 'Completed'
          AND julianday(r.completion_date) - julianday(r.referral_date) > 3
        THEN 'Completed with Delay'

        ELSE 'On Track'
    END AS referral_risk_flag

FROM referrals r

JOIN patients p
    ON r.patient_id = p.patient_id

JOIN facilities origin
    ON r.origin_facility_id = origin.facility_id

JOIN facilities destination
    ON r.destination_facility_id = destination.facility_id

ORDER BY r.referral_date;


------------------------------------------------------------
-- 3. Laboratory risk flag
------------------------------------------------------------

SELECT
    l.lab_order_id,
    p.patient_name,
    f.facility_name,
    l.test_name,
    l.order_date,
    l.result_date,
    l.lab_status,

    CASE
        WHEN l.lab_status IN ('Pending', 'Delayed')
        THEN 'Diagnostic Delay Risk'

        WHEN l.result_date IS NOT NULL
          AND julianday(l.result_date) - julianday(l.order_date) > 2
        THEN 'Slow Turnaround'

        ELSE 'Completed On Time'
    END AS lab_risk_flag

FROM lab_orders l

JOIN visits v
    ON l.visit_id = v.visit_id

JOIN patients p
    ON v.patient_id = p.patient_id

JOIN facilities f
    ON v.facility_id = f.facility_id

ORDER BY l.order_date;


------------------------------------------------------------
-- 4. Appointment attendance risk flag
------------------------------------------------------------

SELECT
    a.appointment_id,
    p.patient_name,
    f.facility_name,
    a.appointment_date,
    a.appointment_type,
    a.appointment_status,

    CASE
        WHEN a.appointment_status = 'No Show'
        THEN 'Attendance Risk'

        WHEN a.appointment_status = 'Delayed'
        THEN 'Delayed Attendance'

        ELSE 'Completed'
    END AS appointment_risk_flag

FROM appointment_log a

JOIN patients p
    ON a.patient_id = p.patient_id

JOIN facilities f
    ON a.facility_id = f.facility_id

ORDER BY a.appointment_date;