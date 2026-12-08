# Phase 2 — SQL Analytics Guide

The Phase 2 query pack is in [`sql/phase2_analytics.sql`](../sql/phase2_analytics.sql).

## Run order

1. Run `database/schema.sql` once to create the database and tables.
2. Run `database/seed.sql` to insert the fictional sample records.
3. Open `sql/phase2_analytics.sql` in MySQL Workbench or another MySQL 8.0+ client.
4. Execute the script. It sets `@analysis_date` near the top; change that date when you need another reporting snapshot.

## Analysis included

| Analysis | SQL techniques | Business question |
|---|---|---|
| Customer lifetime revenue | CTE, conditional aggregation, LEFT JOIN, DENSE_RANK | Which customers have generated the most paid revenue? |
| Current MRR | CASE, SUM, joins | What is the monthly run-rate of active subscriptions? |
| MRR by plan | GROUP BY, conditional calculation | Which plans contribute most to recurring revenue? |
| Monthly churn | Recursive CTE, date functions, NULLIF | What share of the opening subscription base cancelled each month? |
| Cohort retention | CTEs, date arithmetic, DISTINCT | How many customers from each signup cohort remain active over time? |
| RFM segmentation | CTE, DATEDIFF, NTILE, CASE | Which customers are recent, frequent and high-value? |
| Channel performance | Conditional aggregation, COUNT DISTINCT | Which acquisition channels bring in paid revenue? |

## Metric rules

- **Paid revenue:** only rows with `payment_status = 'paid'` are included. Failed and refunded transactions are not counted as collected revenue.
- **MRR:** monthly plan price is counted as-is; annual plan price is divided by 12. Only subscriptions active on the selected analysis date are included.
- **Churn rate:** cancellations in a calendar month divided by subscriptions active at the start of that month. Months with an opening base of zero return NULL rather than dividing by zero.
- **Retention:** a customer counts as active in a calendar month if at least one subscription overlaps any part of that month.
- **RFM:** recency is days since the last paid payment; frequency is the number of paid payments; monetary is total paid amount. Scores are relative quintiles within this small sample.

## Important interpretation notes

- MRR is a run-rate estimate, not money received during the month.
- Customer lifetime revenue is historical paid revenue, not predictive customer lifetime value.
- The seed dataset is deliberately small and synthetic. RFM groups and cohort percentages are demonstrations, not statistically reliable business conclusions.
- All sample amounts are USD. Do not combine currencies without first converting them to a common currency.
- The churn query uses the 2025 sample period. Extend the month calendar when adding more sample history.
