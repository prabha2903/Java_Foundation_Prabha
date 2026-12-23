# Day 7 – Set 1: Logistics Shipment Analysis

## Task 3: Subquery vs Join Comparison

### 1. Readability
* **Subqueries (`IN` / `NOT IN`):** Easier to read for simple, single-table existence checks because the logic reads step-by-step from top to bottom.
* **Joins (`INNER JOIN` / `LEFT JOIN`):** Cleaner and easier to maintain when columns from multiple tables need to be displayed in the final output.

### 2. Performance on Our Dataset
* **`INNER JOIN` vs `IN`:** On small datasets, MySQL 8.4's optimizer transforms `IN` into a semi-join, giving nearly identical execution times (~0.001 sec). On larger datasets, `INNER JOIN` with indexes avoids repeated subquery evaluations.
* **`LEFT JOIN ... IS NULL` vs `NOT IN`:** `LEFT JOIN` is faster and safer because `NOT IN` performs poorly on large unindexed lists and fails if the subquery returns any `NULL` value.

---

## Task 4: Second-Highest Shipping Cost per Hub (Output)

| origin_hub | second_highest_cost |
| :--- | :--- |
| Chennai Central Hub | 5500.00 |
| Bengaluru Tech Hub | 4800.00 |
| Mumbai Port Hub | 6900.00 |
| Coimbatore South Hub | NULL |

---

## Task 5: Join-Choice Table for the Ten Business Questions

| Q# | Business Question | Join Type Used | Reason for Choosing Join Type |
| :--- | :--- | :--- | :--- |
| **Q1** | Shipments delayed > 2 days with carrier names | `INNER JOIN` | Only shipments with an assigned carrier and valid delivery date are relevant. |
| **Q2** | Hubs with no outbound shipments | `LEFT JOIN` | Preserves all rows from `hubs` so unmatched rows (`shipment_id IS NULL`) can be isolated. |
| **Q3** | Employees with their supervisors | `SELF JOIN` (`LEFT`) | Both employee and supervisor reside in the `employees` table; `LEFT` keeps top managers with `NULL` supervisor. |
| **Q4** | All carriers and shipment counts | `RIGHT JOIN` | Keeps every carrier from the right table (`carriers`), including those with zero shipments. |
| **Q5** | Shipments with origin & destination hub names | Multiple `INNER JOIN` | Joins `hubs` twice using aliases (`h1`, `h2`) to resolve two separate foreign keys. |
| **Q6** | Customers with no shipments | `LEFT JOIN` | Retains all customers and filters where no matching shipment exists (`IS NULL`). |
| **Q7** | Shipments without an assigned carrier | `LEFT JOIN` | Preserves shipments where `carrier_id` is `NULL` (`c.carrier_id IS NULL`). |
| **Q8** | Shipments with no delivery events | `RIGHT JOIN` | Keeps all shipments on the right side even if no event exists in `delivery_events`. |
| **Q9** | Colleagues working at the same hub | `SELF JOIN` (`INNER`) | Pairs distinct employees (`e1.emp_id < e2.emp_id`) sharing the same `hub_id`. |
| **Q10** | Complete shipment audit with carrier & status | `INNER` + `LEFT JOIN` | Every shipment has a valid customer (`INNER`), while carrier and events may be missing (`LEFT`). |
