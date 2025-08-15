# free5GC Observability Quick Start Guide

## Overview

This guide will help you set up a comprehensive observability stack for your free5GC core network running locally.

## Prerequisites

1. Docker and Docker Compose installed
2. free5GC core network running (AMF, SMF, NRF, etc.)
3. At least 8GB RAM available for all services

## Components Included

1. **Log Collection**: Filebeat agents for each Network Function
2. **Message Broker**: Kafka cluster for log/metric streaming
3. **Storage**: 
   - OpenSearch for log storage and search
   - ClickHouse for metrics and analytics
4. **Monitoring**: Prometheus for metrics collection
5. **Visualization**: Grafana for dashboards
6. **Management**: Kafka UI for cluster management
7. **Data Ingestion**: Kafka Connect for streaming data from Kafka to OpenSearch

## Setup Instructions

### 1. Start free5GC Core Network

```bash
docker-compose up -d
```

### 2. Start Observability Stack

```bash
docker-compose -f docker-compose-observability.yaml up -d
```

### 3. Initialize ClickHouse Database

```bash
# Wait for ClickHouse to be ready (check with docker logs clickhouse)
./clickhouse/init-db.sh
```

### 4. Configure Filebeat Log Collection

The Filebeat agents will automatically start collecting logs from the NF containers and forward them to Kafka.

## Accessing Services

- **Grafana**: http://localhost:3000 (admin/admin)
- **OpenSearch Dashboards**: http://localhost:5601
- **Kafka UI**: http://localhost:8080
- **Prometheus**: http://localhost:9090
- **Kafka**: localhost:9092

## Data Flow

1. **Logs**: NF containers → Filebeat → Kafka topics (logs-*) → Kafka Connect → OpenSearch
2. **Metrics**: NF containers → Filebeat → Kafka topics (metrics-*) → ClickHouse
3. **Visualization**: Grafana connects to both OpenSearch and ClickHouse

## Kafka Connect

Kafka Connect is configured to automatically ingest logs from Kafka topics into OpenSearch. The connector is deployed automatically when the services start.

To verify the connector is running:
```bash
curl http://localhost:8083/connectors
```

To check the connector status:
```bash
curl http://localhost:8083/connectors/opensearch-sink/status
```

## Next Steps

1. Create Grafana dashboards for 5G core metrics
2. Set up alerting rules in Prometheus
3. Implement log parsing and enrichment in Filebeat
4. Add more advanced analytics in ClickHouse
5. Integrate eBPF-based system monitoring
6. Customize the Kafka Connect OpenSearch connector configuration

## Troubleshooting

1. Check container logs: `docker logs <container_name>`
2. Verify Kafka topics: Use Kafka UI at http://localhost:8080
3. Check database connectivity: `curl http://localhost:9200` (OpenSearch) or `curl http://localhost:8123` (ClickHouse)
4. Verify Kafka Connect: `curl http://localhost:8083/connectors` (should show "opensearch-sink")
5. Check connector status: `curl http://localhost:8083/connectors/opensearch-sink/status`

## Scaling Considerations

For production use:
1. Use multi-node Kafka cluster
2. Use clustered OpenSearch
3. Use replicated ClickHouse
4. Add load balancing for Prometheus
5. Implement proper security (TLS, authentication)
