# QueryPulse validation

Phase 4 adds automated checks against a disposable MySQL 8.4 database.

## What the test suite checks

- Expected synthetic seed row counts for customers, plans, subscriptions and payments.
- Email values remain within the reserved `example.com` domain.
- Subscription and payment foreign keys do not contain orphan records.
- Paid revenue excludes failed and refunded payment rows.
- Current MRR uses monthly prices directly and annual prices divided by 12.
- Every query in `sql/phase2_analytics.sql` executes against MySQL 8.4.

## Run locally

Install the project dependencies:

```bash
python -m pip install -r requirements.txt
```

Configure the MySQL environment variables described in the root `.env.example`, then initialize the database:

```bash
python scripts/init_test_db.py
pytest -q
```

The initialization script creates the schema and inserts the fictional seed records. Use a disposable development database: the seed script is intended for a clean database and is not an idempotent data migration.

## Continuous integration

The GitHub Actions workflow at `.github/workflows/validate.yml` starts a MySQL 8.4 service, installs Python dependencies, initializes the synthetic database and runs pytest on pushes, pull requests and manual dispatches.

The workflow's database password is a throwaway test value used only inside the CI service. Never reuse it outside CI.

## Validation status

The GitHub Actions validation run completed successfully on MySQL 8.4. Result: **6 tests passed**. The run initializes a fresh synthetic database, executes the Phase 2 analytics SQL, and checks the seed data, foreign keys, paid revenue and MRR. The monthly churn grouping was corrected after the first live run exposed a strict SQL-mode issue.
