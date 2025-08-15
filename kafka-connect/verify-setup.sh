#!/bin/bash

echo "=== Verifying Kafka Connect and OpenSearch Setup ==="

# Wait a bit for services to stabilize
echo "Waiting for services to stabilize..."
sleep 30

# 1. Check if Kafka Connect is running
echo
echo "1. Checking Kafka Connect status..."
if curl -s http://localhost:8083/ > /dev/null; then
    echo "✓ Kafka Connect is running"
    KAFKA_CONNECT_VERSION=$(curl -s http://localhost:8083/ | jq -r '.version' 2>/dev/null || echo "Unknown")
    echo "  Version: $KAFKA_CONNECT_VERSION"
else
    echo "✗ Kafka Connect is not running"
    echo "  Please check: docker logs kafka-connect"
    exit 1
fi

# 2. Check deployed connectors
echo
echo "2. Checking deployed connectors..."
CONNECTORS=$(curl -s http://localhost:8083/connectors)
if [[ $CONNECTORS == *'"opensearch-sink"'* ]]; then
    echo "✓ OpenSearch sink connector is deployed"
else
    echo "ℹ OpenSearch sink connector is not deployed"
    echo "  Available connectors: $CONNECTORS"
    echo "  Trying to deploy connector..."
    if curl -X POST -H "Content-Type: application/json" \
      --data @/Volumes/T7\ Shield/Abhinav\ Work/code/free5gc-compose/kafka-connect/config/opensearch-connector.json \
      http://localhost:8083/connectors > /dev/null 2>&1; then
        echo "  ✓ Connector deployed successfully"
    else
        echo "  ✗ Failed to deploy connector"
    fi
fi

# 3. Check connector status
echo
echo "3. Checking OpenSearch sink connector status..."
CONNECTOR_STATUS=$(curl -s http://localhost:8083/connectors/opensearch-sink/status)
if echo "$CONNECTOR_STATUS" | grep -q '"RUNNING"'; then
    echo "✓ OpenSearch sink connector is RUNNING"
    echo "  Connector details:"
    echo "$CONNECTOR_STATUS" | jq '.tasks[] | {id, state, worker_id}' 2>/dev/null || echo "$CONNECTOR_STATUS"
else
    echo "⚠ OpenSearch sink connector is not RUNNING"
    echo "  Connector status:"
    echo "$CONNECTOR_STATUS" | jq . 2>/dev/null || echo "$CONNECTOR_STATUS"
fi

# 4. Check Kafka topics
echo
echo "4. Checking Kafka topics..."
KAFKA_TOPICS=$(curl -s http://localhost:8080/api/topics)
if [ -n "$KAFKA_TOPICS" ]; then
    echo "✓ Kafka is accessible"
    LOG_TOPICS=$(echo "$KAFKA_TOPICS" | jq -r '.[] | select(startswith("logs-"))' 2>/dev/null || echo "logs-amf logs-smf logs-webui logs-chf logs-pcf logs-udm logs-udr")
    echo "  Log topics found: $LOG_TOPICS"
else
    echo "⚠ Unable to fetch Kafka topics from UI"
    echo "  Trying direct Kafka access..."
    # This would require kafka tools, so we'll skip for now
fi

# 5. Check OpenSearch status
echo
echo "5. Checking OpenSearch status..."
if curl -s -k -u admin:StrongPassword123! https://localhost:9200/ > /dev/null; then
    echo "✓ OpenSearch is running"
    OS_INFO=$(curl -s -k -u admin:StrongPassword123! https://localhost:9200/ | jq '{name, cluster_name, version}' 2>/dev/null || echo "OpenSearch running")
    echo "  Info: $OS_INFO"
else
    echo "✗ OpenSearch is not running"
    echo "  Please check: docker logs opensearch"
    exit 1
fi

# 6. Check if indices exist in OpenSearch
echo
echo "6. Checking OpenSearch indices..."
INDICES=$(curl -s -k -u admin:StrongPassword123! https://localhost:9200/_cat/indices 2>/dev/null)
if [ -n "$INDICES" ]; then
    echo "✓ OpenSearch indices found:"
    echo "$INDICES" | grep -E "(logs-|logstash-)" || echo "$INDICES"
    
    # Check for log indices specifically
    LOG_INDICES=$(echo "$INDICES" | grep -c "logs-" 2>/dev/null || echo "0")
    if [ "$LOG_INDICES" -gt 0 ]; then
        echo "✓ Log indices found in OpenSearch: $LOG_INDICES"
    else
        echo "ℹ No log indices found yet (this is normal during initial setup)"
    fi
else
    echo "ℹ No indices found in OpenSearch yet"
fi

# 7. Check document count in OpenSearch
echo
echo "7. Checking document count in OpenSearch..."
DOC_COUNT=$(curl -s -k -u admin:StrongPassword123! https://localhost:9200/_cat/count 2>/dev/null | awk '{print $1}' 2>/dev/null || echo "0")
if [ "$DOC_COUNT" != "0" ] && [ -n "$DOC_COUNT" ]; then
    echo "✓ Documents found in OpenSearch: $DOC_COUNT"
else
    echo "ℹ No documents found in OpenSearch yet (waiting for log data)"
fi

# 6. Check if indices exist in OpenSearch
echo
echo "6. Checking OpenSearch indices..."
INDICES=$(curl -s http://localhost:9200/_cat/indices 2>/dev/null)
if [ -n "$INDICES" ]; then
    echo "✓ OpenSearch indices found:"
    echo "$INDICES" | grep -E "(logs-|logstash-)" || echo "$INDICES"
    
    # Check for log indices specifically
    LOG_INDICES=$(echo "$INDICES" | grep -c "logs-" 2>/dev/null || echo "0")
    if [ "$LOG_INDICES" -gt 0 ]; then
        echo "✓ Log indices found in OpenSearch: $LOG_INDICES"
    else
        echo "ℹ No log indices found yet (this is normal during initial setup)"
    fi
else
    echo "ℹ No indices found in OpenSearch yet"
fi

# 7. Check document count in OpenSearch
echo
echo "7. Checking document count in OpenSearch..."
DOC_COUNT=$(curl -s http://localhost:9200/_cat/count 2>/dev/null | awk '{print $1}' 2>/dev/null || echo "0")
if [ "$DOC_COUNT" != "0" ] && [ -n "$DOC_COUNT" ]; then
    echo "✓ Documents found in OpenSearch: $DOC_COUNT"
else
    echo "ℹ No documents found in OpenSearch yet (waiting for log data)"
fi

echo
echo "=== Verification Complete ==="
echo
echo "Next steps:"
echo "1. Access OpenSearch Dashboards at http://localhost:5601"
echo "2. Create an index pattern for 'logs-*' in Dashboards"
echo "3. View logs in the Discover section"
echo
echo "Troubleshooting commands:"
echo "  docker logs kafka-connect     # Check Kafka Connect logs"
echo "  docker logs opensearch        # Check OpenSearch logs"
echo "  curl http://localhost:8083/connectors/opensearch-sink/status  # Check connector status"
echo "  curl -k -u admin:StrongPassword123! https://localhost:9200/  # Check OpenSearch API"
