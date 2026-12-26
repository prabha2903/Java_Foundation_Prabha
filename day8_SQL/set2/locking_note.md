# Task 2 & Task 3: Observed Locking & Window Function 

## Task 2

### Execution Sequence
Seat `12A` on flight `AI-101` starts with `status = 'AVAILABLE'`.

| Step | Session A (Customer A) | Session B (Customer B) |
| :--- | :--- | :--- |
| 1 | `START TRANSACTION;`<br>`SELECT status FROM seats WHERE flight_id = 'AI-101' AND seat_no = '12A' FOR UPDATE;`<br>*Acquires exclusive lock (`X`) on row `12A`. Returns `'AVAILABLE'`.* | *(Idle)* |
| 2 | *(Transaction remains open)* | `START TRANSACTION;`<br>`SELECT status FROM seats WHERE flight_id = 'AI-101' AND seat_no = '12A' FOR UPDATE;`<br>*Blocked — waits for Session A's lock to release.* |
| 3 | `INSERT INTO bookings (flight_id, seat_no, passenger_name, fare) VALUES ('AI-101', '12A', 'Customer A', 8200.00);`<br>`UPDATE seats SET status = 'BOOKED' WHERE flight_id = 'AI-101' AND seat_no = '12A';`<br>`COMMIT;`<br>*Commits changes and releases row lock.* | *Lock acquired immediately after Session A commits. Query unblocks and returns `'BOOKED'`.* |
| 4 | *(Completed)* | Validation sees `status = 'BOOKED'` (not `'AVAILABLE'`).<br>`ROLLBACK;` *(or `SIGNAL` error via `sp_book_seat`).* |

### Observed Locking Behaviour
1. **Exclusive Row-Level Locking:** Because `(flight_id, seat_no)` has a `UNIQUE` index, InnoDB places an exclusive record lock (`LOCK_X | LOCK_REC_NOT_GAP`) strictly on the single seat row `('AI-101', '12A')` without locking other seats on the same flight.
2. **Serialization of Concurrent Requests:** Session B cannot read the latest lockable state via `SELECT ... FOR UPDATE` until Session A commits or rolls back. (If Session B waits longer than `innodb_lock_wait_timeout`, MySQL throws `ERROR 1205 (HY000): Lock wait timeout exceeded`).
3. **Prevention of Double Booking:** Under standard `REPEATABLE READ`, a plain `SELECT` would have shown `'AVAILABLE'` to both sessions from an MVCC snapshot, causing a lost update / double booking. `SELECT ... FOR UPDATE` forces a current read after acquiring the lock, ensuring Session B sees `'BOOKED'` and safely aborts.

---

## Task 3
On flight `AI-101`, two passengers (`Vikram Rao` and `Ananya Nair`) share the highest fare of `6500.00`, followed by `Karthik Iyer` at `4800.00`:

| flight_id | passenger_name | fare | fare_rank (`RANK`) | fare_dense_rank (`DENSE_RANK`) |
| :--- | :--- | :--- | :--- | :--- |
| AI-101 | Vikram Rao | 6500.00 | 1 | 1 |
| AI-101 | Ananya Nair | 6500.00 | 1 | 1 |
| AI-101 | Karthik Iyer | 4800.00 | **3** | **2** |

- **`RANK()`:** Assigns rank `1` to both tied passengers and skips rank `2`, assigning **`3`** to the next lower fare (reflecting positional rank).
- **`DENSE_RANK()`:** Assigns rank `1` to both tied passengers and continues sequentially without gaps, assigning **`2`** to the next lower fare.
