# Trigger Limits

The account-transaction audit trigger is set-based, so one batch can produce many audit rows. Audit-table permissions should prevent ordinary users from changing or deleting those rows if the audit must remain immutable.

Nested triggers occur when one trigger changes a table that has another trigger. Recursive triggers occur when a trigger directly or indirectly causes itself to fire again. These can multiply work or create loops.

Avoid loops by keeping triggers short, preventing writes back to the originating table, using `TRIGGER_NESTLEVEL()` as a guard where needed, and disabling recursive triggers at the database level when recursion is not required:

```sql
ALTER DATABASE CURRENT SET RECURSIVE_TRIGGERS OFF;
```

The five-account batch has one negative balance. The `THROW` rejects the statement, so none of the five balances are updated.

The MongoDB change stream requires a replica set or sharded cluster. It observes inserted alerts after they are committed, unlike a SQL Server trigger which runs inside the write transaction.
