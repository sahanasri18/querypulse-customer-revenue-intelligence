"""QueryPulse interactive customer and revenue dashboard.

Configure MySQL with environment variables. Never commit database credentials.
"""
from __future__ import annotations

import os
from datetime import date

import pandas as pd
import plotly.express as px
import streamlit as st
from sqlalchemy import create_engine, text
from sqlalchemy.engine import Engine, URL


st.set_page_config(
    page_title="QueryPulse | Customer & Revenue Intelligence",
    page_icon="📊",
    layout="wide",
)

st.title("QueryPulse")
st.caption("Customer & Revenue Intelligence | Subscription business analytics")


@st.cache_resource
def get_engine() -> Engine:
    """Create a reusable SQLAlchemy engine from environment configuration."""
    host = os.getenv("MYSQL_HOST", "localhost")
    port = os.getenv("MYSQL_PORT", "3306")
    database = os.getenv("MYSQL_DATABASE", "querypulse")
    username = os.getenv("MYSQL_USER", "root")
    password = os.getenv("MYSQL_PASSWORD", "")
    url = URL.create(
        "mysql+pymysql",
        username=username,
        password=password,
        host=host,
        port=int(port),
        database=database,
    )
    return create_engine(url, pool_pre_ping=True)


@st.cache_data(ttl=300)
def load_data(_engine: Engine, snapshot_date: date) -> dict[str, pd.DataFrame]:
    """Load dashboard datasets. Cached briefly to avoid repeated DB queries."""
    params = {"snapshot_date": snapshot_date}

    revenue = pd.read_sql(
        text("""
            SELECT
                COALESCE(SUM(CASE WHEN payment_status = 'paid' THEN amount ELSE 0 END), 0)
                    AS collected_revenue,
                COUNT(CASE WHEN payment_status = 'paid' THEN 1 END) AS paid_payments,
                COUNT(CASE WHEN payment_status = 'failed' THEN 1 END) AS failed_payments
            FROM payments
            WHERE payment_date <= :snapshot_date
        """),
        _engine,
        params=params,
    )

    mrr = pd.read_sql(
        text("""
            SELECT
                COALESCE(SUM(
                    CASE
                        WHEN pl.billing_cycle = 'monthly' THEN pl.price
                        WHEN pl.billing_cycle = 'annual' THEN pl.price / 12
                    END
                ), 0) AS current_mrr,
                COUNT(*) AS active_subscriptions
            FROM subscriptions s
            JOIN plans pl ON pl.plan_id = s.plan_id
            WHERE s.start_date <= :snapshot_date
              AND (s.end_date IS NULL OR s.end_date > :snapshot_date)
              AND s.subscription_status = 'active'
        """),
        _engine,
        params=params,
    )

    customer_count = pd.read_sql(
        text("""
            SELECT
                COUNT(*) AS total_customers,
                COUNT(CASE WHEN customer_status = 'active' THEN 1 END) AS active_customers
            FROM customers
            WHERE signup_date <= :snapshot_date
        """),
        _engine,
        params=params,
    )

    monthly_revenue = pd.read_sql(
        text("""
            SELECT DATE_FORMAT(payment_date, '%Y-%m-01') AS month,
                   SUM(CASE WHEN payment_status = 'paid' THEN amount ELSE 0 END) AS revenue
            FROM payments
            WHERE payment_date <= :snapshot_date
            GROUP BY DATE_FORMAT(payment_date, '%Y-%m-01')
            ORDER BY month
        """),
        _engine,
        params=params,
    )

    plan_mix = pd.read_sql(
        text("""
            SELECT pl.plan_name,
                   COUNT(s.subscription_id) AS active_subscriptions,
                   SUM(CASE
                       WHEN pl.billing_cycle = 'monthly' THEN pl.price
                       WHEN pl.billing_cycle = 'annual' THEN pl.price / 12
                   END) AS plan_mrr
            FROM subscriptions s
            JOIN plans pl ON pl.plan_id = s.plan_id
            WHERE s.start_date <= :snapshot_date
              AND (s.end_date IS NULL OR s.end_date > :snapshot_date)
              AND s.subscription_status = 'active'
            GROUP BY pl.plan_id, pl.plan_name
            ORDER BY plan_mrr DESC
        """),
        _engine,
        params=params,
    )

    channel_revenue = pd.read_sql(
        text("""
            SELECT c.acquisition_channel,
                   COUNT(DISTINCT c.customer_id) AS customers,
                   COALESCE(SUM(CASE WHEN p.payment_status = 'paid' THEN p.amount ELSE 0 END), 0)
                       AS collected_revenue
            FROM customers c
            LEFT JOIN subscriptions s ON s.customer_id = c.customer_id
            LEFT JOIN payments p ON p.subscription_id = s.subscription_id
            WHERE c.signup_date <= :snapshot_date
              AND (p.payment_date IS NULL OR p.payment_date <= :snapshot_date)
            GROUP BY c.acquisition_channel
            ORDER BY collected_revenue DESC
        """),
        _engine,
        params=params,
    )

    customer_value = pd.read_sql(
        text("""
            SELECT c.customer_code,
                   COALESCE(SUM(CASE WHEN p.payment_status = 'paid' THEN p.amount ELSE 0 END), 0)
                       AS lifetime_revenue,
                   COUNT(CASE WHEN p.payment_status = 'paid' THEN 1 END) AS paid_payments
            FROM customers c
            LEFT JOIN subscriptions s ON s.customer_id = c.customer_id
            LEFT JOIN payments p ON p.subscription_id = s.subscription_id
            WHERE c.signup_date <= :snapshot_date
              AND (p.payment_date IS NULL OR p.payment_date <= :snapshot_date)
            GROUP BY c.customer_id, c.customer_code
            ORDER BY lifetime_revenue DESC
            LIMIT 10
        """),
        _engine,
        params=params,
    )

    rfm_segments = pd.read_sql(
        text("""
            WITH customer_metrics AS (
                SELECT
                    c.customer_id,
                    DATEDIFF(
                        :snapshot_date,
                        MAX(CASE WHEN p.payment_status = 'paid' THEN p.payment_date END)
                    ) AS recency_days,
                    COUNT(CASE WHEN p.payment_status = 'paid' THEN p.payment_id END) AS frequency,
                    COALESCE(SUM(CASE WHEN p.payment_status = 'paid' THEN p.amount END), 0) AS monetary
                FROM customers c
                LEFT JOIN subscriptions s ON s.customer_id = c.customer_id
                LEFT JOIN payments p ON p.subscription_id = s.subscription_id
                    AND p.payment_date <= :snapshot_date
                WHERE c.signup_date <= :snapshot_date
                GROUP BY c.customer_id
            ),
            scored AS (
                SELECT *,
                    5 - NTILE(5) OVER (ORDER BY recency_days DESC, customer_id) AS r_score,
                    NTILE(5) OVER (ORDER BY frequency, customer_id) AS f_score,
                    NTILE(5) OVER (ORDER BY monetary, customer_id) AS m_score
                FROM customer_metrics
            )
            SELECT
                CASE
                    WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
                    WHEN r_score >= 3 AND f_score >= 3 THEN 'Loyal Customers'
                    WHEN r_score >= 4 AND f_score <= 2 THEN 'Recent Customers'
                    WHEN r_score <= 2 AND f_score >= 3 THEN 'At Risk'
                    WHEN r_score <= 2 AND f_score <= 2 THEN 'Needs Attention'
                    ELSE 'Developing'
                END AS customer_segment,
                COUNT(*) AS customer_count
            FROM scored
            GROUP BY customer_segment
            ORDER BY customer_count DESC
        """),
        _engine,
        params=params,
    )

    churn = pd.read_sql(
        text("""
            SELECT DATE_FORMAT(end_date, '%Y-%m-01') AS month,
                   COUNT(*) AS cancelled_subscriptions
            FROM subscriptions
            WHERE subscription_status = 'cancelled'
              AND end_date IS NOT NULL
              AND end_date <= :snapshot_date
            GROUP BY DATE_FORMAT(end_date, '%Y-%m-01')
            ORDER BY month
        """),
        _engine,
        params=params,
    )

    return {
        "revenue": revenue,
        "mrr": mrr,
        "customers": customer_count,
        "monthly_revenue": monthly_revenue,
        "plan_mix": plan_mix,
        "channel_revenue": channel_revenue,
        "customer_value": customer_value,
        "rfm_segments": rfm_segments,
        "churn": churn,
    }


with st.sidebar:
    st.header("Dashboard filters")
    snapshot_date = st.date_input("Reporting date", value=date.today())
    st.caption("Data refreshes every 5 minutes. Change the date to view a historical snapshot.")
    if st.button("Refresh dashboard", use_container_width=True):
        st.cache_data.clear()
        st.rerun()

try:
    engine = get_engine()
    data = load_data(engine, snapshot_date)
except Exception as exc:  # Show a useful setup message without exposing credentials.
    st.error("Could not connect to the QueryPulse database.")
    st.markdown(
        "Check that MySQL is running, Phase 1 schema and seed scripts have been "
        "executed, and the connection variables are configured."
    )
    st.code(
        "MYSQL_HOST=localhost\n"
        "MYSQL_PORT=3306\n"
        "MYSQL_DATABASE=querypulse\n"
        "MYSQL_USER=your_mysql_user\n"
        "MYSQL_PASSWORD=your_mysql_password",
        language="bash",
    )
    with st.expander("Technical error"):
        st.code(str(exc))
    st.stop()

revenue_row = data["revenue"].iloc[0]
mrr_row = data["mrr"].iloc[0]
customer_row = data["customers"].iloc[0]

k1, k2, k3, k4 = st.columns(4)
k1.metric("Collected revenue", f"$ {revenue_row['collected_revenue']:,.2f}")
k2.metric("Current MRR", f"$ {mrr_row['current_mrr']:,.2f}")
k3.metric("Active subscriptions", f"{int(mrr_row['active_subscriptions']):,}")
k4.metric("Active customers", f"{int(customer_row['active_customers']):,}")

st.divider()

left, right = st.columns(2)
with left:
    st.subheader("Collected revenue over time")
    monthly = data["monthly_revenue"].copy()
    if not monthly.empty:
        monthly["month"] = pd.to_datetime(monthly["month"])
        fig = px.line(monthly, x="month", y="revenue", markers=True,
                      labels={"month": "Month", "revenue": "Paid revenue (USD)"})
        fig.update_layout(margin=dict(l=10, r=10, t=20, b=10))
        st.plotly_chart(fig, use_container_width=True)
    else:
        st.info("No payment records are available for this reporting date.")

with right:
    st.subheader("Active subscription plan mix")
    plans = data["plan_mix"]
    if not plans.empty:
        fig = px.pie(plans, names="plan_name", values="active_subscriptions",
                     hole=0.48, title=None)
        fig.update_layout(margin=dict(l=10, r=10, t=20, b=10))
        st.plotly_chart(fig, use_container_width=True)
    else:
        st.info("No active subscriptions found for this reporting date.")

left, right = st.columns(2)
with left:
    st.subheader("Revenue by acquisition channel")
    channels = data["channel_revenue"]
    if not channels.empty:
        fig = px.bar(channels, x="acquisition_channel", y="collected_revenue",
                     labels={"acquisition_channel": "Channel", "collected_revenue": "Paid revenue (USD)"})
        fig.update_layout(margin=dict(l=10, r=10, t=20, b=10))
        st.plotly_chart(fig, use_container_width=True)
    else:
        st.info("No acquisition-channel data is available.")

with right:
    st.subheader("Subscription cancellations")
    churn = data["churn"]
    if not churn.empty:
        churn["month"] = pd.to_datetime(churn["month"])
        fig = px.bar(churn, x="month", y="cancelled_subscriptions",
                     labels={"month": "Month", "cancelled_subscriptions": "Cancelled subscriptions"})
        fig.update_layout(margin=dict(l=10, r=10, t=20, b=10))
        st.plotly_chart(fig, use_container_width=True)
    else:
        st.info("No cancelled subscriptions found for this reporting date.")

st.subheader("RFM customer segments")
segments = data["rfm_segments"]
if not segments.empty:
    fig = px.bar(
        segments,
        x="customer_segment",
        y="customer_count",
        labels={"customer_segment": "Segment", "customer_count": "Customers"},
    )
    fig.update_layout(margin=dict(l=10, r=10, t=20, b=10))
    st.plotly_chart(fig, use_container_width=True)
else:
    st.info("RFM segments are not available for this reporting date.")

st.subheader("Top customers by historical paid revenue")
top_customers = data["customer_value"]
if not top_customers.empty:
    st.dataframe(
        top_customers.rename(columns={
            "customer_code": "Customer",
            "lifetime_revenue": "Lifetime paid revenue (USD)",
            "paid_payments": "Paid transactions",
        }),
        use_container_width=True,
        hide_index=True,
    )
else:
    st.info("No customer payment data is available.")

st.caption(
    "Definitions: collected revenue includes paid transactions only. MRR is the "
    "monthly run-rate of active subscriptions; annual plan prices are divided by 12. "
    "This dashboard uses synthetic demonstration data."
)
