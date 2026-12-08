-- QueryPulse database schema
-- All records are fictional; no personal data is used.

CREATE DATABASE IF NOT EXISTS querypulse
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

USE querypulse;

CREATE TABLE IF NOT EXISTS customers (
    customer_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    customer_code VARCHAR(20) NOT NULL UNIQUE,
    full_name VARCHAR(120) NOT NULL,
    email VARCHAR(254) NOT NULL UNIQUE,
    signup_date DATE NOT NULL,
    country_code CHAR(2) NOT NULL,
    acquisition_channel VARCHAR(40) NOT NULL,
    customer_status ENUM('active', 'inactive') NOT NULL DEFAULT 'active',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_customer_email_example
      CHECK (email LIKE '%@example.com')
);

CREATE TABLE IF NOT EXISTS plans (
    plan_id SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    plan_code VARCHAR(20) NOT NULL UNIQUE,
    plan_name VARCHAR(80) NOT NULL,
    billing_cycle ENUM('monthly', 'annual') NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    currency CHAR(3) NOT NULL DEFAULT 'USD',
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_plan_price CHECK (price >= 0)
);

CREATE TABLE IF NOT EXISTS subscriptions (
    subscription_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    subscription_code VARCHAR(24) NOT NULL UNIQUE,
    customer_id BIGINT UNSIGNED NOT NULL,
    plan_id SMALLINT UNSIGNED NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NULL,
    subscription_status ENUM('active', 'cancelled', 'paused', 'expired') NOT NULL,
    cancellation_reason VARCHAR(120) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_subscriptions_customer
      FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    CONSTRAINT fk_subscriptions_plan
      FOREIGN KEY (plan_id) REFERENCES plans(plan_id),
    CONSTRAINT chk_subscription_dates
      CHECK (end_date IS NULL OR end_date >= start_date),
    INDEX idx_subscriptions_customer_status (customer_id, subscription_status),
    INDEX idx_subscriptions_dates (start_date, end_date)
);

CREATE TABLE IF NOT EXISTS payments (
    payment_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    invoice_reference VARCHAR(30) NOT NULL UNIQUE,
    subscription_id BIGINT UNSIGNED NOT NULL,
    payment_date DATE NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    currency CHAR(3) NOT NULL DEFAULT 'USD',
    payment_status ENUM('paid', 'failed', 'refunded') NOT NULL,
    payment_method ENUM('card', 'bank_transfer', 'wallet') NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_payments_subscription
      FOREIGN KEY (subscription_id) REFERENCES subscriptions(subscription_id),
    CONSTRAINT chk_payment_amount CHECK (amount >= 0),
    INDEX idx_payments_date_status (payment_date, payment_status),
    INDEX idx_payments_subscription (subscription_id)
);
