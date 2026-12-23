# Day 6 – Set 2: Insurance Policy Reporting 

## Task 1: Eight Reporting Queries & Expected Outputs

### 1.1 Policies Expiring in the Next 30 Days

| policy_number | customer_name | product_name | end_date |
| :--- | :--- | :--- | :--- |
| POL10004521 | Arjun Nair | Health Shield | 2027-01-10 |
| POL10004523 | Meera Krishnan | Health Shield | 2027-01-15 |

### 1.2 Premium per Product

| product_name | total_premium |
| :--- | :--- |
| Term Life Plus | 55000.00 |
| Health Shield | 35000.00 |
| Home Protect | 18000.00 |
| Auto Secure | 12000.00 |

### 1.3 Customers with More Than One Active Policy

| customer_id | customer_name | active_policies |
| :--- | :--- | :--- |
| 1 | Arjun Nair | 2 |
| 2 | Meera Krishnan | 2 |

### 1.4 Claim Ratio per Product

| product_name | total_premium | total_claims | claim_ratio_pct |
| :--- | :--- | :--- | :--- |
| Health Shield | 35000.00 | 26000.00 | 74.29 |
| Term Life Plus | 55000.00 | 0.00 | 0.00 |
| Auto Secure | 12000.00 | 4000.00 | 33.33 |
| Home Protect | 18000.00 | 0.00 | 0.00 |

### 1.5 Policies Without Claims

| policy_number | customer_name | product_name |
| :--- | :--- | :--- |
| POL10004522 | Arjun Nair | Term Life Plus |
| POL10004525 | Divya Menon | Home Protect |
| POL10004526 | Meera Krishnan | Term Life Plus |

### 1.6 Average Premium by Age Band

| age_band | avg_premium |
| :--- | :--- |
| 18-30 | 20000.00 |
| 31-50 | 22666.67 |
| 51+ | 12000.00 |

### 1.7 Monthly New Policies

| policy_month | new_policies |
| :--- | :--- |
| 2026-01 | 2 |
| 2026-10 | 1 |
| 2026-11 | 2 |
| 2026-12 | 1 |

### 1.8 Top-5 Agents by Premium

| agent_name | total_premium |
| :--- | :--- |
| Pooja | 30000.00 |
| Ananya | 25000.00 |
| Karthik | 20000.00 |
| Rohan | 18000.00 |
| Vikram | 15000.00 |

---

## Task 2: Age Bands & Masked Policy Numbers (`DATE_ADD`, `DATEDIFF`, `CASE`, `CONCAT`, `SUBSTRING`)

| masked_policy_no | customer_name | age | age_band | renewal_due_date |
| :--- | :--- | :--- | :--- | :--- |
| XXXX-XXXX-4521 | Arjun Nair | 28 | Young Adult (18-30) | 2027-01-11 |
| XXXX-XXXX-4522 | Arjun Nair | 28 | Young Adult (18-30) | 2027-10-16 |
| XXXX-XXXX-4523 | Meera Krishnan | 41 | Mid-Career (31-50) | 2027-01-16 |
| XXXX-XXXX-4524 | Rajesh Verma | 56 | Senior (51+) | 2027-11-06 |
| XXXX-XXXX-4525 | Divya Menon | 34 | Mid-Career (31-50) | 2027-11-21 |
| XXXX-XXXX-4526 | Meera Krishnan | 41 | Mid-Career (31-50) | 2027-12-02 |

---

## Task 3: Products with Claim Ratio Above 60% (`GROUP BY` + `HAVING`)

| product_name | total_premium | total_claims | claim_ratio_pct |
| :--- | :--- | :--- | :--- |
| Health Shield | 35000.00 | 26000.00 | 74.29 |

---

## Task 4: Join Choices Explained

* **`INNER JOIN` (Used in Queries 1.1, 1.2, 1.3, 1.6, 1.8):** Chosen when only matching records across tables are valid—for example, linking policies to existing customers and paid premiums.
* **`LEFT JOIN` (Used in Queries 1.4, 1.5, 3):** Chosen to preserve all policies or products even when no matching row exists in `claims` (`NULL`), which is required to find unclaimed policies and include 0-claim products in claim ratio totals.
* **`CROSS JOIN` (Used in Query 4C):** Chosen to generate a Cartesian product of all agents and products, useful for building a sales target or product-training matrix where every agent must be paired with every product.

---

## Task 5: Deliverables Summary
* `reports.sql`: Contains schema setup, sample data, and all SQL queries for Tasks 1–4.
* `README.md`: Documents expected outputs and join explanations for Tasks 1–5.
