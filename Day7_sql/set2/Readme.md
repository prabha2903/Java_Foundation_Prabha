# Day 7 – Set 2: Bank Loan Portfolio

## Task 5: Justification Note for Joins & Subqueries Chosen

### 1. Join Choices (Task 1)

| Q# | Business Question | Join Type | Justification |
| :--- | :--- | :--- | :--- |
| **Q1** | Loans overdue > 3 instalments | `INNER JOIN` | Only loans with valid customer and branch records are needed. |
| **Q2** | Customers with loans in > 1 branch | `INNER JOIN` + `HAVING` | Counts distinct `branch_id`s per borrower and filters groups `> 1`. |
| **Q3** | Guarantors who are also borrowers | `SELF JOIN` + `INNER JOIN` | Joins `customers` to itself (`guarantor_id = customer_id`) and links to `loans` to verify borrower status. |
| **Q4** | Branches with no loans | `LEFT JOIN` | Preserves all rows from `branches` so unmatched branches (`loan_id IS NULL`) can be found. |
| **Q5** | Total exposure per branch | `LEFT JOIN` | Keeps zero-loan branches in the report with `0.00` exposure using `COALESCE`. |
| **Q6** | Loans with no repayments | `LEFT JOIN` | Retains all loans and isolates rows where `repayment_id IS NULL`. |
| **Q7** | Customers with no loans | `RIGHT JOIN` | Keeps every customer on the right side even if no loan exists on the left. |
| **Q8** | Repayments per loan type | `LEFT JOIN` | Ensures loan types with zero repayments still appear in the summary. |
| **Q9** | Borrowers and their guarantors | `SELF JOIN` (`LEFT`) | Displays all borrowers including those without a guarantor (`NULL`). |
| **Q10** | High-value active loans | `INNER JOIN` | Retrieves matching customer and branch details for filtered active loans. |

### 2. Subquery Choices (Tasks 2, 3 & 4)
* **Correlated Subquery (Task 2A):** Chosen because each loan must be compared dynamically against the average loan amount of its **own specific branch** (`l2.branch_id = l.branch_id`).
* **Uncorrelated Subquery (Task 2B):** Chosen because the overall average across branches is a single constant value evaluated once and compared in `HAVING`.
* **`EXISTS` & `NOT EXISTS` (Task 3):** Chosen for semi-join and anti-join checks—`EXISTS` confirms the customer holds a loan, while `NOT EXISTS` safely excludes customers with repayments in the last 60 days without `NULL` pitfalls.
* **Nested Subquery (Task 4):** Chosen because SQL does not allow nesting aggregate functions directly (`AVG(MAX(...))`); the inner query computes each branch's maximum loan first, and the outer subquery averages those maximums.

---

##  Outputs

### Task 1 (Q3): Guarantors Who Are Also Borrowers

| guarantor_id | guarantor_name | guaranteed_borrower |
| :--- | :--- | :--- |
| 1 | Arjun Nair | Priya Sharma |
| 2 | Priya Sharma | Vikram Seth |

### Task 3: Borrowers with No Repayment in the Last 60 Days

| customer_id | customer_name |
| :--- | :--- |
| 2 | Priya Sharma |

### Task 4: Branches Whose Highest Loan > Average of All Branch Maximums

| branch_name | highest_branch_loan |
| :--- | :--- |
| Bandra West Branch | 3200000.00 |

