"""Integration checks for the QueryPulse MySQL database."""
from __future__ import annotations

import os
from pathlib import Path

import pymysql
import pytest


ROOT = Path(__file__).resolve().parents[1]


@pytest.fixture()
def db():
    connection = pymysql.connect(
        host=os.getenv("MYSQL_HOST", "127.0.0.1"),
        port=int(os.getenv("MYSQL_PORT", "3306")),
        user=os.getenv("MYSQL_USER", "root"),
        password=os.getenv("MYSQL_PASSWORD", "querypulse_test"),
        database=os.getenv("MYSQL_DATABASE", "querypulse"),
        cursorclass=pymysql.cursors.DictCursor,
        autocommit=True,
    )
    try:
        yield connection
    finally:
        connection.close()


def execute_script(connection, path: Path) -> None:
    """Execute a simple semicolon-delimited SQL script statement by statement."""
    source = path.read_text(encoding="utf-8")
    statements = []
    for chunk in source.split(";"):
        lines = [
            line for line in chunk.splitlines()
            if not line.lstrip().startswith("--")
        ]
        statement = "\n".join(lines).strip()
        if statement:
            statements.append(statement)

    with connection.cursor() as cursor:
        for statement in statements:
            cursor.execute(statement)
            if cursor.description:
                cursor.fetchall()


def test_expected_seed_record_counts(db):
    expected = {
        "customers": 12,
        "plans": 4,
        "subscriptions": 12,
        "payments": 16,
    }
    with db.cursor() as cursor:
        for table, count in expected.items():
            cursor.execute(f"SELECT COUNT(*) AS row_count FROM {table}")
            assert cursor.fetchone()["row_count"] == count


def test_seed_emails_use_reserved_example_domain(db):
    with db.cursor() as cursor:
        cursor.execute(
            "SELECT COUNT(*) AS invalid_count FROM customers "
            "WHERE email NOT LIKE '%@example.com'"
        )
        assert cursor.fetchone()["invalid_count"] == 0


def test_no_orphaned_foreign_keys(db):
    checks = [
        ("subscriptions", "customer_id", "customers", "customer_id"),
        ("subscriptions", "plan_id", "plans", "plan_id"),
        ("payments", "subscription_id", "subscriptions", "subscription_id"),
    ]
    with db.cursor() as cursor:
        for child, child_key, parent, parent_key in checks:
            query = (
                f"SELECT COUNT(*) AS orphan_count FROM {child} c "
                f"LEFT JOIN {parent} p ON c.{child_key} = p.{parent_key} "
                f"WHERE p.{parent_key} IS NULL"
            )
            cursor.execute(query)
            assert cursor.fetchone()["orphan_count"] == 0


def test_paid_revenue_excludes_failed_and_refunded_payments(db):
    with db.cursor() as cursor:
        cursor.execute(
            "SELECT COUNT(*) AS paid_count, ROUND(SUM(amount), 2) AS paid_total "
            "FROM payments WHERE payment_status = 'paid'"
        )
        result = cursor.fetchone()
    assert result["paid_count"] == 14
    assert float(result["paid_total"]) == pytest.approx(2516.00)


def test_active_subscription_mrr_snapshot(db):
    with db.cursor() as cursor:
        cursor.execute("""
            SELECT
                COUNT(*) AS active_count,
                ROUND(SUM(CASE
                    WHEN p.billing_cycle = 'monthly' THEN p.price
                    WHEN p.billing_cycle = 'annual' THEN p.price / 12
                END), 2) AS mrr
            FROM subscriptions s
            JOIN plans p ON p.plan_id = s.plan_id
            WHERE s.subscription_status = 'active'
              AND s.start_date <= '2026-12-08'
              AND (s.end_date IS NULL OR s.end_date > '2026-12-08')
        """)
        result = cursor.fetchone()
    assert result["active_count"] == 10
    assert float(result["mrr"]) == pytest.approx(557.75)


def test_phase_two_analytics_script_executes(db):
    execute_script(db, ROOT / "sql" / "phase2_analytics.sql")
