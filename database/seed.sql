-- QueryPulse synthetic seed data; all identities and transactions are fictional.
-- Email addresses use the reserved example.com domain.
USE querypulse;

INSERT INTO plans (plan_id, plan_code, plan_name, billing_cycle, price, currency) VALUES
(1,'START-M','Starter Monthly','monthly',19.00,'USD'),
(2,'PRO-M','Professional Monthly','monthly',49.00,'USD'),
(3,'TEAM-M','Team Monthly','monthly',99.00,'USD'),
(4,'PRO-Y','Professional Annual','annual',499.00,'USD');

INSERT INTO customers
(customer_id,customer_code,full_name,email,signup_date,country_code,acquisition_channel,customer_status)
VALUES
(1,'CUS-0001','Avery Morgan','avery.morgan@example.com','2025-01-05','US','organic','active'),
(2,'CUS-0002','Jordan Ellis','jordan.ellis@example.com','2025-02-05','GB','referral','active'),
(3,'CUS-0003','Taylor Brooks','taylor.brooks@example.com','2025-03-05','CA','paid_search','active'),
(4,'CUS-0004','Riley Bennett','riley.bennett@example.com','2025-04-05','AU','social','active'),
(5,'CUS-0005','Casey Parker','casey.parker@example.com','2025-05-05','DE','partner','active'),
(6,'CUS-0006','Morgan Reed','morgan.reed@example.com','2025-06-05','IN','organic','inactive'),
(7,'CUS-0007','Quinn Foster','quinn.foster@example.com','2025-07-05','SG','referral','active'),
(8,'CUS-0008','Cameron Hayes','cameron.hayes@example.com','2025-08-05','FR','paid_search','active'),
(9,'CUS-0009','Drew Collins','drew.collins@example.com','2025-09-05','US','social','inactive'),
(10,'CUS-0010','Reese Mitchell','reese.mitchell@example.com','2025-10-05','GB','partner','active'),
(11,'CUS-0011','Skyler Turner','skyler.turner@example.com','2025-11-05','CA','organic','active'),
(12,'CUS-0012','Peyton Ward','peyton.ward@example.com','2025-12-05','AU','referral','active');

INSERT INTO subscriptions
(subscription_id,subscription_code,customer_id,plan_id,start_date,end_date,subscription_status,cancellation_reason)
VALUES
(1,'SUB-0001',1,1,'2025-01-05',NULL,'active',NULL),
(2,'SUB-0002',2,2,'2025-02-05',NULL,'active',NULL),
(3,'SUB-0003',3,3,'2025-03-05',NULL,'active',NULL),
(4,'SUB-0004',4,4,'2025-04-05',NULL,'active',NULL),
(5,'SUB-0005',5,1,'2025-05-05',NULL,'active',NULL),
(6,'SUB-0006',6,2,'2025-06-05','2025-11-05,'cancelled','Budget constraints'),
(7,'SUB-0007',7,3,'2025-07-05',NULL,'active',NULL),
(8,'SUB-0008',8,4,'2025-08-05',NULL,'active',NULL),
(9,'SUB-0009',9,1,'2025-09-05','2025-14-05,'cancelled','Budget constraints'),
(10,'SUB-0010',10,2,'2025-10-05',NULL,'active',NULL),
(11,'SUB-0011',11,3,'2025-11-05',NULL,'active',NULL),
(12,'SUB-0012',12,4,'2025-12-05',NULL,'active',NULL);

INSERT INTO payments
(payment_id,invoice_reference,subscription_id,payment_date,amount,currency,payment_status,payment_method)
VALUES
(1,'INV-DEMO-0001',1,'2025-01-05',49.00,'USD','paid','card'),
(2,'INV-DEMO-0002',2,'2025-02-05',499.00,'USD','paid','bank_transfer'),
(3,'INV-DEMO-0003',3,'2025-03-05',19.00,'USD','paid','wallet'),
(4,'INV-DEMO-0004',4,'2025-04-05',99.00,'USD','paid','card'),
(5,'INV-DEMO-0005',5,'2025-05-05',49.00,'USD','paid','bank_transfer'),
(6,'INV-DEMO-0006',6,'2025-06-05',19.00,'USD','paid','wallet'),
(7,'INV-DEMO-0007',7,'2025-07-05',49.00,'USD','paid','card'),
(8,'INV-DEMO-0008',8,'2025-08-05',99.00,'USD','paid','bank_transfer'),
(9,'INV-DEMO-0009',9,'2025-09-05',19.00,'USD','paid','wallet'),
(10,'INV-DEMO-0010',10,'2025-10-05',499.00,'USD','paid','card'),
(11,'INV-DEMO-0011',11,'2025-11-05',49.00,'USD','paid','bank_transfer'),
(12,'INV-DEMO-0012',12,'2025-12-05',19.00,'USD','paid','wallet'),
(13,'INV-DEMO-0013',1,'2025-01-05',99.00,'USD','paid','card'),
(14,'INV-DEMO-0014',2,'2025-02-05',49.00,'USD','failed','bank_transfer'),
(15,'INV-DEMO-0015',3,'2025-03-05',19.00,'USD','refunded','wallet'),
(16,'INV-DEMO-0016',4,'2025-04-05',499.00,'USD','paid','card');
