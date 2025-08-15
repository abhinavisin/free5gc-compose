#!/bin/bash

echo "Testing Kafka Connect OpenSearch integration..."

# Check if Kafka Connect is running
echo "Checking Kafka Connect status..."
curl -s http://localhost:8083/ || { echo "Kafka Connect is not running"; exit 1; }

# Check if the connector is deployed
echo "Checking deployed connectors..."
CONNECTORS=$(curl -s http://localhost:8083/connectors)
if [[ $CONNECTORS == *'"opensearch-sink"'* ]]; then
    echo "OpenSearch sink connector is deployed"
else
    echo "OpenSearch sink connector is not deployed"
    echo "Deploying connector..."
    curl -X POST -H "Content-Type: application/json" \
      --data @/Volumes/T7\ Shield/Abhinav\ Work/code/free5gc-compose/kafka-connect/config/opensearch-connector.json \
      http://localhost:8083/connectors
fi

# Check connector status
echo "Checking connector status..."
curl -s http://localhost:8083/connectors/opensearch-sink/status | jq .

echo "Test completed."