# Kafka Connect for OpenSearch Integration

This directory contains the configuration files for Kafka Connect to ingest logs from Kafka topics into OpenSearch.

## Configuration Files

- `config/connect-distributed.properties`: Kafka Connect distributed worker configuration
- `config/opensearch-connector.json`: OpenSearch sink connector configuration
- `config/deploy-connector.sh`: Script to deploy the connector (not currently used)

## Services

The following services are added to the docker-compose-observability.yaml file:

1. `kafka-connect`: Kafka Connect distributed worker with OpenSearch connector plugin
2. `kafka-connect-init`: Initialization service that deploys the OpenSearch sink connector

## How it works

1. Filebeat collects logs from each network function container and sends them to Kafka topics
2. Kafka Connect consumes messages from these topics using the OpenSearch sink connector
3. The OpenSearch sink connector indexes the log messages into OpenSearch

## Topics

The OpenSearch connector is configured to consume from the following topics:
- logs-amf
- logs-smf
- logs-webui
- logs-chf
- logs-pcf
- logs-udm
- logs-udr

## Usage

To start the services with Kafka Connect and OpenSearch integration:

```bash
docker-compose -f docker-compose-observability.yaml up -d
```

After the services start, the kafka-connect-init service will automatically deploy the OpenSearch sink connector.