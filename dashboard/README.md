# QueryPulse Dashboard

A Streamlit dashboard for exploring subscription revenue and customer activity using the MySQL database.

## Requirements

- Python 3.10 or newer
- MySQL 8.0 or newer
- Database initialized with `database/schema.sql` and `database/seed.sql`

## Setup

From the repository root:

```bash
python -m pip install -r requirements.txt
```

Set the following environment variables before launching the dashboard:

- `MYSQL_HOST`
- `MYSQL_PORT`
- `MYSQL_DATABASE`
- `MYSQL_USER`
- `MYSQL_PASSWORD`

Use `.env.example` as a reference. Do not commit actual credentials. The application does not read a `.env` file automatically; export the variables in your shell or configure them in your deployment environment.

Run:

```bash
streamlit run dashboard/app.py
```

## Dashboard sections

- KPI cards for collected revenue, current MRR, active subscriptions and active customers.
- Monthly paid revenue trend.
- Active subscription mix by plan.
- Paid revenue by acquisition channel.
- Monthly cancellation counts.
- Top customers by historical paid revenue.
- Reporting-date filter for historical snapshots.

## Metric notes

- Collected revenue counts payments with status `paid` only.
- MRR includes subscriptions active on the selected reporting date. Annual plan prices are divided by 12.
- MRR is a run-rate estimate, not cash collected in the selected month.
- Cancellation chart shows cancelled subscription counts, not a churn-rate percentage.
- All sample data is fictional and uses USD.
