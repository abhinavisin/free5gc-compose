#!/bin/bash

# Wait for Kafka Connect to start
echo "Waiting for Kafka Connect to start..."
sleep 30

# Deploy the OpenSearch sink connector
echo "Deploying OpenSearch sink connector..."
curl -X POST -H "Content-Type: application/json" \
  --data @/etc/kafka-connect/config/opensearch-connector.json \
  http://localhost:8083/connectors

# Keep the container running
wait