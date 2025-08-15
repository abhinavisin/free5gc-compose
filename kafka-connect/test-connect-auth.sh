#!/bin/bash

echo "Testing Kafka Connect setup with OpenSearch authentication..."

# Wait a bit for services to stabilize
echo "Waiting for services to stabilize..."
sleep 30

# Check if Kafka Connect is running
echo "Checking Kafka Connect status..."
if curl -s http://localhost:8083/ > /dev/null; then
    echo "✓ Kafka Connect is running"
else
    echo "✗ Kafka Connect is not running"
    exit 1
fi

# Check if the OpenSearch connector is deployed
echo "Checking if OpenSearch connector is deployed..."
CONNECTORS=$(curl -s http://localhost:8083/connectors)
if [[ $CONNECTORS == *'"opensearch-sink"'* ]]; then
    echo "✓ OpenSearch sink connector is deployed"
else
    echo "ℹ OpenSearch sink connector is not yet deployed"
    echo "Deploying connector..."
    curl -X POST -H "Content-Type: application/json" \
      --data @/Volumes/T7\ Shield/Abhinav\ Work/code/free5gc-compose/kafka-connect/config/opensearch-connector.json \
      http://localhost:8083/connectors
fi

# Check connector status
echo "Checking connector status..."
STATUS=$(curl -s http://localhost:8083/connectors/opensearch-sink/status)
if echo "$STATUS" | grep -q '"RUNNING"'; then
    echo "✓ OpenSearch sink connector is running"
else
    echo "ℹ OpenSearch sink connector status:"
    echo "$STATUS" | jq . || echo "$STATUS"
fi

# Check OpenSearch connectivity
echo "Checking OpenSearch connectivity..."
if curl -s -k -u admin:StrongPassword123! https://localhost:9200/ > /dev/null; then
    echo "✓ OpenSearch is accessible with provided credentials"
else
    echo "✗ Cannot access OpenSearch with provided credentials"
fi

echo "Test completed."