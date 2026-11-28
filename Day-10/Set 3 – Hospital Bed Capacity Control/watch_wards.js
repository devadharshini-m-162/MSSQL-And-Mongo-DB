const criticalAlerts = db.ward_alerts.watch([
  {
    $match: {
      operationType: "insert",
      "fullDocument.severity": "critical"
    }
  }
]);

while (criticalAlerts.hasNext()) {
  const alert = criticalAlerts.next();
  printjson({
    ward: alert.fullDocument.ward,
    time: alert.fullDocument.createdAt
  });
}
