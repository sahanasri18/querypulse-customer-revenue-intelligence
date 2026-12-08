# QueryPulse — Customer & Revenue Intelligence Platform

QueryPulse is a SQL-first analytics project for a fictional subscription business. It models customers, subscription plans, subscription history and payments so analysts can investigate recurring revenue, customer value, retention and churn.

## Project goals

- Build a normalized relational database in MySQL 8.4.
- Use realistic, reproducible synthetic data.
- Answer business questions with advanced SQL.
- Track recurring revenue, customer lifetime revenue, retention and churn.
- Present validated findings in an interactive analytics dashboard.

## Technology

- **Database:** MySQL 8.4
- **Primary skill:** SQL (joins, aggregations, CTEs, window functions)
- **Planned analytics layer:** Python, Pandas and Streamlit
- **Planned charts:** Plotly
- **Testing:** SQL validation and Python tests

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
│   └── phase2_sql_guide.md
├── dashboard/               # Added in Phase 3
├── tests/                   # Added in Phase 4
├── .gitignore
└── README.md
```

## Project progress

1. **Phase 1 — Database foundation:** completed. Includes relational tables, keys, constraints, indexes and fictional seed records.
2. **Phase 2 — SQL intelligence:** completed. Includes customer lifetime revenue, MRR, churn, cohort retention, RFM segmentation and acquisition-channel performance.
3. **Phase 3 — Dashboard:** next. Interactive revenue and customer analytics.
4. **Phase 4 — Validation and delivery:** planned. Tests, final documentation and screenshots.

## Getting started

1. Install MySQL 8.4.
2. Run `database/schema.sql` to create the database and tables.
3. Run `database/seed.sql` to load the sample records.
4. Run `sql/phase2_analytics.sql` in MySQL Workbench or another MySQL 8.0+ client.
5. Read `docs/phase2_sql_guide.md` for metric definitions and interpretation.

Run the schema before the seed script. The Phase 2 SQL file sets a reporting date in `@analysis_date`; change it to calculate a different MRR snapshot and RFM recency.

## Business context

The fictional company sells monthly and annual software subscriptions. The dataset includes customers, plans, subscription lifecycle events and payment transactions. Monetary values are stored as `DECIMAL`, not floating-point values.

## Data and scope

All names, email addresses and transaction references are synthetic. Email addresses use the reserved `example.com` domain. No real customer or personal information is used. QueryPulse is an educational portfolio project; churn and revenue indicators are descriptive analytics, not guaranteed predictions.

## License

MIT
