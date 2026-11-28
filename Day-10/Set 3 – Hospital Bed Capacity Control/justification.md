# Rule Placement Justification

The capacity trigger is appropriate when admissions can be inserted by more than one application, because every direct database write is checked consistently.

A constraint is better for a row-only rule such as `Capacity >= 0` or `OccupiedBeds >= 0`. A standard check constraint cannot easily compare a new admission against the aggregated occupancy of another table.

A stored procedure is better when admission needs several business steps, such as checking insurance, reserving a bed, assigning a doctor, and presenting a detailed application response. It is more visible and easier to test than hidden trigger logic.

For the multi-row insert, the trigger groups the requested admissions by ward before comparing them with capacity. If even one ward would exceed capacity, `THROW` rejects the entire statement, so none of the rows are inserted and no occupied-bed count changes.

The MongoDB change stream requires a replica set or sharded cluster. It observes committed critical-alert inserts, whereas the SQL Server trigger runs within the insert transaction and can stop it.
