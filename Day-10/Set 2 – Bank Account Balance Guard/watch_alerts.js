const alerts = db.fraud_alerts.watch([
  {
    $match: {
      operationType: "insert"
    }
  }
]);

while (alerts.hasNext()) {
  const alert = alerts.next();
  printjson(alert.fullDocument);
}
