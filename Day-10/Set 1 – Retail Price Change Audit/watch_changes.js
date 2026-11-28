const priceChanges = db.products.watch(
  [
    {
      $match: {
        $or: [
          {
            operationType: "update",
            "updateDescription.updatedFields.price": { $exists: true }
          },
          { operationType: "replace" }
        ]
      }
    }
  ],
  { fullDocument: "updateLookup" }
);

while (priceChanges.hasNext()) {
  const change = priceChanges.next();
  printjson({
    operation: change.operationType,
    productId: change.documentKey._id,
    price: change.fullDocument.price,
    changedAt: change.clusterTime
  });
}
