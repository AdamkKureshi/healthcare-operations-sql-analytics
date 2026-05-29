-- facility_rankings_export.sql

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
    f.district

ORDER BY visit_rank;