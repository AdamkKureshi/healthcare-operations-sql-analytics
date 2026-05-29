-- health_index_export.sql

WITH facility_metrics AS (
    SELECT
        f.facility_id,
        f.facility_name,
        f.facility_type,
        f.district,

        ROUND(
            AVG(
                (strftime('%s', v.consultation_start_time)
                -
                strftime('%s', v.registration_time)) / 60.0
            ),
            2
        ) AS avg_waiting_minutes,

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
)

SELECT
    facility_name,
    facility_type,
    district,
    avg_waiting_minutes,
    completed_referrals,
    unresolved_referrals,
    unresolved_lab_orders,

    (
        CASE
            WHEN avg_waiting_minutes < 30 THEN 25
            WHEN avg_waiting_minutes BETWEEN 30 AND 59 THEN 15
            ELSE 5
        END

        +

        CASE
            WHEN unresolved_referrals = 0 THEN 25
            WHEN unresolved_referrals = 1 THEN 15
            ELSE 5
        END

        +

        CASE
            WHEN unresolved_lab_orders = 0 THEN 25
            WHEN unresolved_lab_orders = 1 THEN 15
            ELSE 5
        END
    ) AS healthcare_operations_health_index

FROM facility_metrics

ORDER BY healthcare_operations_health_index DESC;