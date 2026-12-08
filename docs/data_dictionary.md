# QueryPulse Data Dictionary

All records are synthetic. Starter data uses USD.

## Entity relationship overview

```text
customers 1 ─── many subscriptions many ─── 1 plans
                       |
                       1
                       |
                       many
                    payments
```

## Tables

### customers
One row per customer. customer_id is the primary key; email is unique. Signup date, country, acquisition channel and customer-level status support cohort and segment analysis.

### plans
One row per plan. plan_id is the primary key. billing_cycle is Monthly or Annual; price is DECIMAL and currency is an ISO currency code.

### subscriptions
One row per subscription contract. customer_id and plan_id are foreign keys. start_date and end_date describe its lifecycle. status can be Active, Cancelled, Past Due or Trial. Cancellation reason is optional.

### payments
One row per payment attempt or adjustment. subscription_id is a foreign key. payment_status can be Paid, Failed or Refunded. invoice_reference is unique.

## Metric definitions for Phase 2

- **Collected revenue:** sum of payment amounts where payment status is Paid. Report refunds separately or deduct them explicitly; do not mix them with failed payments.
- **MRR:** monthly-equivalent value of active subscriptions at a point in time. Monthly plans contribute their monthly price; annual plans contribute annual price divided by 12. This is a run-rate metric, not cash collected.
- **Churned subscription:** a subscription with status Cancelled. A period churn rate must define its opening base and cancellation window.
- **Customer lifetime revenue:** historical paid payment amounts associated with all subscriptions for a customer. This is not a forward-looking CLV prediction.

## Data limitations

The seed dataset is intentionally small for local learning. It includes failed and refunded transactions and cancelled subscriptions. It is not statistically representative. The sample uses a single reporting currency (USD); currency conversion is outside the initial scope.
