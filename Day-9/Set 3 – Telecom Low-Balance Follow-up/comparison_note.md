# Cursor and Set-Based Timing Comparison

The cursor version inserts one notification per fetch. Record the execution time with `SET STATISTICS TIME ON` before executing `usp_CreateLowBalanceNotificationsCursor`.

The set-based version inserts all qualifying notifications through one `INSERT ... SELECT`. Record its time with `SET STATISTICS TIME ON` before executing `usp_CreateLowBalanceNotificationsSetBased`.

| Approach | Expected result |
|---|---|
| Cursor | Higher CPU time and elapsed time as subscriber count grows because each row is handled separately. |
| Set-based insert | Lower execution time for normal batch workloads because SQL Server optimizes one complete operation. |

Actual timings depend on table size, indexes, server load, and the number of subscribers below 50 units.
