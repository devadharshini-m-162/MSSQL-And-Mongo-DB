# Cursor versus Set-Based Processing

The cursor procedure fetches and processes one pending order at a time. It is simple when each row needs individual procedural work, but it has row-by-row overhead and is usually slower for many records.

The set-based procedure inserts all missing follow-ups with one `INSERT ... SELECT`. SQL Server can optimize the complete operation as a set, so it is generally faster, shorter, and easier to maintain.

## SQL Server View versus MongoDB View

`vw_order_summary` and `vw_low_stock` are SQL Server views defined by `SELECT` statements over relational tables. `vw_low_stock` is updatable because it reads one base table and uses `WITH CHECK OPTION` to prevent updates that would make a row disappear from that view.

MongoDB `db.createView()` defines a read-only view over a collection using an aggregation pipeline. `vw_order_status_counts` groups documents by status; it cannot be updated like the SQL Server low-stock view.

## Function versus Procedure

`fn_OrderTotalWithTax` returns one value and `fn_CustomerOrders` returns a queryable table, so both can be used in `SELECT` statements. `usp_PlaceOrder` performs a transaction, inserts records, updates stock, and returns an output order number; that work belongs in a stored procedure rather than a function.
