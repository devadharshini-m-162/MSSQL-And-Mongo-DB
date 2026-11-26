# Cursor versus Set-Based Processing

The cursor procedure updates and logs one overdue policy at a time. It is useful for row-specific procedural work but has row-by-row overhead.

The set-based procedure updates every qualifying policy in one operation. The `OUTPUT` clause stores the updated policy IDs, then one insert creates all audit rows. This is usually faster and easier to maintain.

## Function versus Procedure

`fn_PremiumWithNoClaimDiscount` returns one recalculated premium. `fn_AgentRenewalQuotes` returns a table that can be queried in a `SELECT` statement. `usp_RenewPolicy` validates the renewal, updates the policy, and writes an audit row inside a transaction.

## MongoDB View

The MongoDB view filters documents through an aggregation pipeline and is read-only. The SQL Server policy-due view is based on relational tables and joins, while the MongoDB complaint view is based on a collection of communication documents.
