import sqlite3
import pandas as pd
import streamlit as st
from pathlib import Path

st.set_page_config(
    page_title="Healthcare Operations Intelligence Dashboard",
    layout="wide"
)

DB_PATH = Path(__file__).resolve().parent.parent / "healthcare_operations.db"

st.title("Healthcare Operations Intelligence Dashboard")
st.caption("SQL-based dashboard for patient flow, referrals, facility performance, and operational bottlenecks")


@st.cache_data
def run_query(query):
    conn = sqlite3.connect(DB_PATH)
    df = pd.read_sql_query(query, conn)
    conn.close()
    return df


# -----------------------------
# Executive KPIs
# -----------------------------

kpi_query = """
SELECT
    COUNT(DISTINCT f.facility_id) AS total_facilities,
    COUNT(DISTINCT p.patient_id) AS total_patients,
    COUNT(DISTINCT v.visit_id) AS total_visits,
    COUNT(DISTINCT r.referral_id) AS total_referrals,
    COUNT(DISTINCT l.lab_order_id) AS total_lab_orders,
    COUNT(DISTINCT CASE WHEN r.referral_status IN ('Pending', 'Delayed') THEN r.referral_id END) AS unresolved_referrals,
    COUNT(DISTINCT CASE WHEN l.lab_status IN ('Pending', 'Delayed') THEN l.lab_order_id END) AS unresolved_lab_orders
FROM facilities f
LEFT JOIN visits v ON f.facility_id = v.facility_id
LEFT JOIN patients p ON v.patient_id = p.patient_id
LEFT JOIN referrals r ON f.facility_id = r.origin_facility_id
LEFT JOIN lab_orders l ON v.visit_id = l.visit_id;
"""

kpis = run_query(kpi_query)

st.subheader("Executive KPI Snapshot")

col1, col2, col3, col4 = st.columns(4)
col1.metric("Facilities", int(kpis.loc[0, "total_facilities"]))
col2.metric("Patients", int(kpis.loc[0, "total_patients"]))
col3.metric("Visits", int(kpis.loc[0, "total_visits"]))
col4.metric("Referrals", int(kpis.loc[0, "total_referrals"]))

col5, col6, col7 = st.columns(3)
col5.metric("Lab Orders", int(kpis.loc[0, "total_lab_orders"]))
col6.metric("Unresolved Referrals", int(kpis.loc[0, "unresolved_referrals"]))
col7.metric("Unresolved Lab Orders", int(kpis.loc[0, "unresolved_lab_orders"]))


# -----------------------------
# Tabs
# -----------------------------

tab1, tab2, tab3, tab4 = st.tabs([
    "Facility Rankings",
    "Operational Risk Flags",
    "Health Index",
    "Referral Analytics"
])


# -----------------------------
# Facility Rankings
# -----------------------------

with tab1:
    st.subheader("Facility Visit Rankings")

    query = """
    SELECT
        f.facility_name,
        f.district,
        COUNT(v.visit_id) AS total_visits,
        RANK() OVER (
            ORDER BY COUNT(v.visit_id) DESC
        ) AS visit_rank
    FROM visits v
    JOIN facilities f ON v.facility_id = f.facility_id
    GROUP BY f.facility_name, f.district
    ORDER BY visit_rank;
    """

    df = run_query(query)
    st.dataframe(df, use_container_width=True)
    st.bar_chart(df.set_index("facility_name")["total_visits"])


# -----------------------------
# Risk Flags
# -----------------------------

with tab2:
    st.subheader("Operational Risk Flags")

    query = """
    WITH facility_metrics AS (
        SELECT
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
        LEFT JOIN visits v ON f.facility_id = v.facility_id
        LEFT JOIN referrals r ON f.facility_id = r.origin_facility_id
        LEFT JOIN lab_orders l ON v.visit_id = l.visit_id
        GROUP BY f.facility_name, f.facility_type, f.district
    )
    SELECT
        facility_name,
        facility_type,
        district,
        avg_waiting_minutes,
        unresolved_referrals,
        unresolved_lab_orders,
        CASE
            WHEN avg_waiting_minutes >= 60
              OR unresolved_referrals >= 2
              OR unresolved_lab_orders >= 2
            THEN 'High Risk'
            WHEN avg_waiting_minutes BETWEEN 30 AND 59
              OR unresolved_referrals = 1
              OR unresolved_lab_orders = 1
            THEN 'Moderate Risk'
            ELSE 'Low Risk'
        END AS operational_risk_flag
    FROM facility_metrics
    ORDER BY avg_waiting_minutes DESC;
    """

    df = run_query(query)
    st.dataframe(df, use_container_width=True)


# -----------------------------
# Health Index
# -----------------------------

with tab3:
    st.subheader("Healthcare Operations Health Index")

    query = """
    WITH facility_metrics AS (
        SELECT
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
        LEFT JOIN visits v ON f.facility_id = v.facility_id
        LEFT JOIN referrals r ON f.facility_id = r.origin_facility_id
        LEFT JOIN lab_orders l ON v.visit_id = l.visit_id
        GROUP BY f.facility_name, f.facility_type, f.district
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
    """

    df = run_query(query)
    st.dataframe(df, use_container_width=True)
    st.bar_chart(df.set_index("facility_name")["healthcare_operations_health_index"])


# -----------------------------
# Referral Analytics
# -----------------------------

with tab4:
    st.subheader("Referral Completion Summary")

    query = """
    SELECT
        f.district,
        COUNT(r.referral_id) AS total_referrals,
        SUM(CASE WHEN r.referral_status = 'Completed' THEN 1 ELSE 0 END) AS completed_referrals,
        ROUND(
            100.0 * SUM(CASE WHEN r.referral_status = 'Completed' THEN 1 ELSE 0 END)
            / COUNT(r.referral_id),
            2
        ) AS completion_rate_percent
    FROM referrals r
    JOIN facilities f ON r.origin_facility_id = f.facility_id
    GROUP BY f.district
    ORDER BY completion_rate_percent DESC;
    """

    df = run_query(query)
    st.dataframe(df, use_container_width=True)
    st.bar_chart(df.set_index("district")["completion_rate_percent"])