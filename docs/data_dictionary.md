# QueryPulse Data Dictionary

All records in this project are synthetic. Customer emails use the reserved `example.com` domain. No real customer or personal information is included. Sample monetary values use USD.

## Entity relationships

- `customers` has one-to-many relationships with `subscriptions`.
- `plans` has one-to-many relationships with `subscriptions`.
- `subscriptions` has one-to-many relationships with `payments`.

## Tables and key columns

### customers
- `customer_id`: internal primary key.
- `customer_code`: unique fictional customer reference.
- `full_name`: synthetic customer name.
- `email`: synthetic address at example.com; unique.
- `signup_date`: date the customer joined.
- `country_code`: two-letter country code.
- `acquisition_channel`: channel attributed to signup.
- `customer_status`: active or inactive.

### plans
- `plan_id`: internal primary key.
- `plan_code`: unique plan reference.
- `plan_name`: subscription plan label.
- `billing_cycle`: monthly or annual.
- `price`: plan price stored as DECIMAL.
- `currency`: ISO currency code.
- `is_active`: whether the plan is available.

### subscriptions
- `subscription_id`: internal primary key.
- `subscription_code`: unique fictional subscription reference.
- `customer_id`, `plan_id`: foreign keys to customers and plans.
- `start_date`, `end_date`: subscription lifecycle dates.
- `subscription_status`: active, cancelled, paused or expired.
- `cancellation_reason`: optional reason for cancellation.

### payments
- `payment_id`: internal primary key.
- `invoice_reference`: unique fictional invoice reference.
- `subscription_id`: foreign key to subscriptions.
- `payment_date`: transaction date.
- `amount`: transaction amount stored as DECIMAL.
- `currency`: ISO currency code.
- `payment_status`: paid, failed or refunded.
- `payment_method`: card, bank transfer or wallet.

## Metric definitions

- **Collected revenue:** sum of payments with status `paid`. Exclude failed and refunded transactions.
- **Monthly recurring revenue (MRR):** monthly value of active subscriptions. Monthly plans contribute their monthly price; annual plans contribute annual price divided by 12. MRR is a run-rate estimate, not cash collected.
- **Customer lifetime revenue:** historical paid payment value linked to a customer. This starter dataset does not calculate forward-looking customer lifetime value.
- **Churned subscriptions:** subscriptions whose status is `cancelled` or `expired` in the selected period.
- **Customer churn rate:** customers lost during a period divided by customers active at the beginning of that period. Always state the period and denominator.

## Data limitations

- Data is synthetic and intentionally small for SQL practice.
- All sample monetary values use USD; do not compare currencies without conversion.
- The sample is not a statistically representative customer population.
- Subscription status is a current-state field. Historical churn analysis should use lifecycle dates.
- Refunded transactions are excluded from collected revenue; partial refunds are not modelled.
