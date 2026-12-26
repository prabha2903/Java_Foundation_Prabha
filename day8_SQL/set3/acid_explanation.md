# Task 5: ACID Properties 

## 1. ACID Properties in Retail Inventory Reservation

### Atomicity (All-or-Nothing Execution)
- **Scenario Example:** Placing an order executes three operations inside one transaction: decrementing `products.stock_qty`, inserting a row into `orders`, and inserting rows into `order_items`. If payment authorization fails or stock runs out on the second item in the cart, `ROLLBACK` reverts all prior updates so stock is released and no partial order remains.

### Consistency (Valid State Transitions)
- **Scenario Example:** Database constraints (`CHECK (stock_qty >= 0)` and foreign keys) together with validation logic guarantee that reserved inventory never drops below zero and total order amounts always equal the sum of their `order_items.line_total` rows before and after every transaction.

### Isolation (Concurrency Control)
- **Scenario Example:** When two customers simultaneously try to buy the last remaining unit of `27-inch Monitor` (`product_id = 104`), `SELECT ... FOR UPDATE` locks the product row for the first transaction. The second transaction waits until the first commits, then sees `stock_qty = 0` and fails cleanly instead of overselling.

### Durability (Permanent Persistence)
- **Scenario Example:** Once the customer's payment succeeds and `COMMIT` completes, InnoDB flushes the transaction changes to the redo log and disk. Even if the database server crashes or loses power immediately afterward, the confirmed order and reduced stock count remain intact upon recovery.

---

## 2. How a Non-Transactional Design Breaks ACID (e.g., `ENGINE=MyISAM` or Autocommit Without Transactions)


1. **Broken Atomicity:** During a multi-step checkout, `UPDATE products SET stock_qty = stock_qty - 2` executes and persists immediately. If the application crashes or payment fails before `INSERT INTO order_items` completes, the database cannot roll back the `UPDATE`. Two units of inventory vanish permanently without an associated order record.
2. **Broken Isolation:** MyISAM only supports table-level locks and does not support MVCC snapshots. Concurrent read and write queries block entire tables or read intermediate, inconsistent states during multi-row order updates, leading to severe contention and race conditions during flash sales.
