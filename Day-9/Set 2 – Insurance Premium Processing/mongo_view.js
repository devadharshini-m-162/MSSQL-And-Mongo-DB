db.createView(
  "vw_unresolved_complaints",
  "customer_communications",
  [
    {
      $match: {
        communicationType: "Complaint",
        resolved: false
      }
    },
    {
      $project: {
        _id: 0,
        communicationId: 1,
        customerId: 1,
        subject: 1,
        createdAt: 1,
        priority: 1,
        assignedTo: 1
      }
    }
  ]
);

db.vw_unresolved_complaints.find();
