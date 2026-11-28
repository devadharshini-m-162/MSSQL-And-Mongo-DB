# Trigger Pitfalls

Triggers contain hidden logic. A normal `UPDATE` can write audit data or reject a change without the application code showing that behaviour clearly.

Triggers can cascade when one trigger updates another table that has its own trigger. This may cause unexpected work, recursion, or slower multi-row operations.

Application code is better when a price change needs an approval workflow, a user-facing validation message, or a call to an external pricing service. Those steps are easier to trace, test, and present in the application layer.

## MongoDB Change Stream

The change stream requires the MongoDB deployment to run as a replica set or sharded cluster. It observes changes after they occur and sends events to a watcher. A SQL Server trigger runs synchronously inside the write transaction and can alter or block that write.
