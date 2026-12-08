# QueryPulse — Customer & Revenue Intelligence Platform

QueryPulse is a SQL-first analytics project for a fictional subscription business. It models customers, subscription plans, subscription history and payments so analysts can investigate recurring revenue, customer value, retention and churn.

## Project goals

- Build a normalized relational database in MySQL 8.4.
- Use reproducible synthetic data.
- Answer business questions with advanced SQL.
- Track recurring revenue, customer lifetime revenue, retention and churn.
- Present findings in an interactive analytics dashboard.

## Technology

- **Database:** MySQL 8.4
- **Primary skill:** SQL (joins, aggregations, CTEs, window functions)
- **Dashboard:** Python, Pandas, Streamlit and Plotly
- **Database access:** SQLAlchemy and PyMySQL
- **Testing:** SQL validation and Python tests (Phase 4)

## Repository structure

```
querypulse-customer-revenue-intelligence/
├── database/
│   ├── schema.sql
│   └── seed.sql
├── sql/
│   └── phase2_analytics.sql
├── docs/
│   ├── data_dictionary.md
│   ├── phase2_sql_guide.md
│   └── validation.md
├── dashboard/
│   ├── app.py
│   └── README.md
├── tests/
│   └── test_database.py
├── scripts/
│   └── init_test_db.py
├── .github/
│   └── workflows/
│       └── validate.yml
├── requirements.txt
├── .env.example
├── .gitignore
└── README.md
```

## Project progress

1. **Phase 1 — Database foundation:** completed. Relational tables, keys, constraints, indexes and fictional seed records.
2. **Phase 2 — SQL intelligence:** completed. Customer lifetime revenue, MRR, churn, cohort retention, RFM segmentation and acquisition-channel performance.
3. **Phase 3 — Interactive dashboard:** completed. Streamlit dashboard with KPI cards, revenue trends, plan mix, acquisition-channel performance, cancellation counts, RFM segments and top customers.
4. **Phase 4 — Validation and delivery:** completed. Six automated tests passed against MySQL 8.4 through GitHub Actions.

## Getting started

### 1. Create and load the database

Run these scripts in MySQL in this order:

1. `database/schema.sql`
2. `database/seed.sql`

### 2. Install dashboard dependencies

From the repository root:

```bash
python -m pip install -r requirements.txt
```

### 3. Configure the database connection

Set the environment variables listed in `.env.example`:

- `MYSQL_HOST`
- `MYSQL_PORT`
- `MYSQL_DATABASE`
- `MYSQL_USER`
- `MYSQL_PASSWORD`

Use your own local MySQL credentials. Do not commit passwords or secret values.

### 4. Run the dashboard

```bash
streamlit run dashboard/app.py
```

For dashboard-specific setup and metric notes, see [dashboard/README.md](dashboard/README.md). For automated test coverage, see [docs/validation.md](docs/validation.md).

To run the SQL analysis separately, open `sql/phase2_analytics.sql` in MySQL Workbench or another MySQL 8.0+ client. See [docs/phase2_sql_guide.md](docs/phase2_sql_guide.md).

## Business context

The fictional company sells monthly and annual software subscriptions. The dataset includes customers, plans, subscription lifecycle events and payment transactions. Monetary values are stored as `DECIMAL`, not floating-point values.

## Data and scope

All names, email addresses and transaction references are synthetic. Email addresses use the reserved `example.com` domain. No real customer or personal information is used. QueryPulse is an educational portfolio project; churn and revenue indicators are descriptive analytics, not guaranteed predictions.

## License

MIT
