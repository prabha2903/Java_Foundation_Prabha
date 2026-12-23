# Day 6 – Set 3: Telecom Usage and Billing 

## Task 1: Eight Reporting Queries (Purpose & Expected Outputs)

### 1.1 Total Call Minutes per Plan
* **Purpose:** Measures voice usage across different tariff plans.

| plan_name | total_call_minutes |
| :--- | :--- |
| Super 499 | 1080 |
| Ultra 799 | 1560 |
| Basic 299 | 415 |

### 1.2 Subscribers Exceeding Their Data Limit
* **Purpose:** Identifies users who consumed more GB than their plan allowance.

| subscriber_name | phone_number | plan_name | data_limit_gb | total_data_used_gb |
| :--- | :--- | :--- | :--- | :--- |
| Arun Kumar | 9840100001 | Super 499 | 50.00 | 62.50 |
| Vikram Seth | 9840100003 | Basic 299 | 15.00 | 22.00 |
| Karthik Raja | 9840100005 | Ultra 799 | 100.00 | 115.00 |

### 1.3 Month-Wise Revenue
* **Purpose:** Tracks total billed revenue per billing month.

| billing_month | total_revenue |
| :--- | :--- |
| 2026-11 | 3245.00 |
| 2026-12 | 3193.00 |

### 1.4 Invoices Overdue by More Than 15 Days
* **Purpose:** Flags unpaid bills past the 15-day grace period for collections.

| invoice_id | subscriber_id | due_date | amount | days_overdue |
| :--- | :--- | :--- | :--- | :--- |
| 1 | 1 | 2026-11-20 | 599.00 | 33 |
| 3 | 3 | 2026-11-25 | 399.00 | 28 |

### 1.5 Subscribers with No Usage
* **Purpose:** Finds inactive subscribers with zero call or data records (`LEFT JOIN`).

| subscriber_id | subscriber_name | phone_number | circle |
| :--- | :--- | :--- | :--- |
| 11 | Rahul Dravid | 9840100011 | Karnataka |
| 12 | Pooja Hegde | 9840100012 | Maharashtra |

### 1.6 ARPU (Average Revenue Per User) by Circle
* **Purpose:** Calculates average billed revenue per subscriber across telecom circles.

| circle | total_subscribers | total_revenue | arpu |
| :--- | :--- | :--- | :--- |
| Maharashtra | 2 | 1298.00 | 649.00 |
| Tamil Nadu | 4 | 2246.00 | 561.50 |
| Karnataka | 4 | 2096.00 | 524.00 |
| Kerala | 2 | 798.00 | 399.00 |

### 1.7 Plan Popularity
* **Purpose:** Shows total active subscribers enrolled in each plan.

| plan_name | subscriber_count |
| :--- | :--- |
| Super 499 | 5 |
| Basic 299 | 4 |
| Ultra 799 | 3 |

### 1.8 Top-10 Data Consumers
* **Purpose:** Ranks the top 10 subscribers by total data consumed (GB).

| subscriber_name | circle | total_data_gb |
| :--- | :--- | :--- |
| Karthik Raja | Tamil Nadu | 115.00 |
| Priya Sharma | Karnataka | 95.00 |
| Suresh Raina | Maharashtra | 88.00 |
| Arun Kumar | Tamil Nadu | 62.50 |
| Ramesh Babu | Karnataka | 48.00 |
| Ananya Rao | Karnataka | 45.00 |
| Sneha Nair | Kerala | 40.00 |
| Vikram Seth | Tamil Nadu | 22.00 |
| Meera Krishnan | Tamil Nadu | 14.50 |
| Divya Menon | Kerala | 12.00 |

---

## Task 2: Formatted Invoice Numbers & Due-Date Status
* **Purpose:** Uses `CONCAT`, `DATE_FORMAT`, `LPAD`, and `DATEDIFF` to generate readable invoice IDs and live payment statuses.

| formatted_invoice_no | subscriber_id | amount | status | due_date_status |
| :--- | :--- | :--- | :--- | :--- |
| INV-202611-0001 | 1 | 599.00 | UNPAID | Overdue by 33 days |
| INV-202611-0002 | 2 | 799.00 | PAID | Settled |
| INV-202611-0003 | 3 | 399.00 | UNPAID | Overdue by 28 days |
| INV-202612-0006 | 6 | 299.00 | UNPAID | Overdue by 3 days |
| INV-202612-0007 | 7 | 499.00 | UNPAID | Due in 5 days |

*(Remaining paid December invoices display `Settled`.)*

---

## Task 3: `NULL` Effect on `SUM` and `AVG` (Fixed with `COALESCE` / `IFNULL`)
* **Purpose:** Shows how `LEFT JOIN` creates `NULL` usage rows for inactive subscribers (`Rahul Dravid` & `Pooja Hegde`) and skews `AVG()`.

| total_subscribers | active_usage_rows | raw_sum_minutes | avg_ignoring_nulls | avg_with_coalesce_zero | avg_data_with_ifnull |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 12 | 10 | 3055 | 305.50 | 254.58 | 45.17 |

* **Explanation:** `SUM(call_minutes)` ignores `NULL`s (`3055`). `AVG(call_minutes)` divides `3055` by `10` active users (`305.50`), overstating average usage. Wrapping with `COALESCE(call_minutes, 0)` divides by all `12` subscribers (`254.58`).

---

## Task 4: Revenue per Plan and Circle (`JOIN` + `GROUP BY`)
* **Purpose:** Breaks down total revenue across each circle and plan combination.

| circle | plan_name | invoice_count | total_revenue |
| :--- | :--- | :--- | :--- |
| Karnataka | Ultra 799 | 1 | 799.00 |
| Karnataka | Super 499 | 2 | 998.00 |
| Karnataka | Basic 299 | 1 | 299.00 |
| Kerala | Super 499 | 1 | 499.00 |
| Kerala | Basic 299 | 1 | 299.00 |
| Maharashtra | Ultra 799 | 1 | 799.00 |
| Maharashtra | Super 499 | 1 | 499.00 |
| Tamil Nadu | Ultra 799 | 1 | 949.00 |
| Tamil Nadu | Basic 299 | 2 | 698.00 |
| Tamil Nadu | Super 499 | 1 | 599.00 |

---

## Task 5: Deliverables Summary
* `reports.sql`: Contains database setup, sample data, and all SQL queries for Tasks 1–4.
* `README.md`: Documents each query's purpose and expected output for Tasks 1–5.
