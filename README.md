# QueryPulse — Customer & Revenue Intelligence Platform

QueryPulse is a SQL-first analytics project for a fictional subscription business. It models customers, subscription plans, subscription history and payments so analysts can investigate recurring revenue, customer value, retention and churn.

## Project goals

- Build a normalized relational database in MySQL 8.4.
- Use realistic, reproducible sample data.
- Answer business questions with advanced SQL.
- Track recurring revenue, customer lifetime value, retention and churn.
- Present validated findings in a compact analytics dashboard.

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
├── docs/
│   └── data_dictionary.md
├── analysis/
│   └── queries/             # Added in Phase 2
├── dashboard/               # Added in Phase 3
├── tests/                   # Added in Phase 4
├── .gitignore
└── README.md
```

## Phase plan

1. **Database foundation:** relational schema, constraints, indexes and seed data.
2. **SQL intelligence:** customer segmentation, MRR, CLV, churn and retention analysis.
3. **Dashboard:** interactive revenue and customer analytics.
4. **Validation and delivery:** tests, documentation, screenshots and reproducible setup.

## Getting started

1. Install MySQL 8.4.
2. Create the database and tables by running `database/schema.sql`.
3. Load the sample records with `database/seed.sql`.
4. Start with the analytical SQL files added in Phase 2.

The SQL scripts are designed for a fresh local MySQL database. Run the schema before the seed script.

## Business context

The fictional company sells monthly and annual software subscriptions. The dataset includes customers, plans, subscription lifecycle events and payment transactions. Monetary values are stored as `DECIMAL`, not floating-point values.

## Data and scope

All names and records are synthetic and created for learning and demonstration. QueryPulse is an educational portfolio project; its churn and revenue indicators are descriptive analytics, not guaranteed predictions.

## License

MIT
