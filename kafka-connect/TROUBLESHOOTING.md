# Kafka Connect and OpenSearch Troubleshooting Guide

## Common Issues and Solutions

### 1. Authentication Issues

**Problem**: Kafka Connect cannot connect to OpenSearch due to authentication errors.

**Solution**: 
- Verify the username and password in the connector configuration
- Check that OpenSearch is configured to accept the provided credentials
- Ensure the password doesn't contain special characters that need escaping

**Commands to check**:
```bash
# Test OpenSearch authentication
curl -k -u admin:StrongPassword123! https://localhost:9200/

# Check connector configuration
cat /Volumes/T7\ Shield/Abhinav\ Work/code/free5gc-compose/kafka-connect/config/opensearch-connector.json

# Check connector status
curl http://localhost:8083/connectors/opensearch-sink/status
```

### 2. SSL/TLS Connection Issues

**Problem**: Kafka Connect cannot establish a secure connection to OpenSearch.

**Solution**:
- The docker-compose configuration includes `CONNECT_SSL_ENDPOINT_IDENTIFICATION_ALGORITHM: ""` to disable hostname verification for self-signed certificates
- Check that both services can communicate over HTTPS

**Commands to check**:
```bash
# Test SSL connection
openssl s_client -connect localhost:9200

# Check Kafka Connect SSL settings
docker exec kafka-connect env | grep CONNECT_SSL
```

### 3. Connector Not Deploying

**Problem**: The OpenSearch sink connector is not automatically deployed.

**Solution**:
- Manually deploy the connector using the API
- Check the kafka-connect-init service logs

**Commands to check**:
```bash
# Check kafka-connect-init logs
docker logs kafka-connect-init

# Manually deploy connector
curl -X POST -H "Content-Type: application/json" \
  --data @/Volumes/T7\ Shield/Abhinav\ Work/code/free5gc-compose/kafka-connect/config/opensearch-connector.json \
  http://localhost:8083/connectors

# Verify deployment
curl http://localhost:8083/connectors
```

### 4. No Data in OpenSearch

**Problem**: Logs are not appearing in OpenSearch indices.

**Solution**:
- Check that Filebeat is sending data to Kafka
- Verify that Kafka topics exist and have data
- Check the connector task status for errors

**Commands to check**:
```bash
# Check Kafka topics
curl http://localhost:8080/api/topics

# Check connector task status
curl http://localhost:8083/connectors/opensearch-sink/status

# Check OpenSearch indices
curl -k -u admin:StrongPassword123! https://localhost:9200/_cat/indices
```

### 5. Service Not Starting

**Problem**: Kafka Connect or related services fail to start.

**Solution**:
- Check Docker logs for specific error messages
- Verify that all required volumes and configurations are available
- Ensure sufficient system resources

**Commands to check**:
```bash
# Check service logs
docker logs kafka-connect
docker logs kafka-connect-init
docker logs opensearch

# Validate docker-compose configuration
docker-compose -f docker-compose-observability.yaml config
```

## Verification Commands

### Check All Services
```bash
cd "/Volumes/T7 Shield/Abhinav Work/code/free5gc-compose"
./script/manage.sh status
```

### Run Automated Verification
```bash
cd "/Volumes/T7 Shield/Abhinav Work/code/free5gc-compose"
./kafka-connect/verify-setup.sh
```

### Manual Verification Steps

1. **Kafka Connect Status**:
   ```bash
   curl http://localhost:8083/
   ```

2. **Deployed Connectors**:
   ```bash
   curl http://localhost:8083/connectors
   ```

3. **Connector Status**:
   ```bash
   curl http://localhost:8083/connectors/opensearch-sink/status
   ```

4. **OpenSearch Status**:
   ```bash
   curl -k -u admin:StrongPassword123! https://localhost:9200/
   ```

5. **OpenSearch Indices**:
   ```bash
   curl -k -u admin:StrongPassword123! https://localhost:9200/_cat/indices
   ```

## Common Error Messages

### "Connection refused" to Kafka Connect (localhost:8083)
- Kafka Connect service is not running
- Check `docker logs kafka-connect`

### "Unauthorized" or "401" errors with OpenSearch
- Incorrect username/password in connector configuration
- Check the `opensearch-connector.json` file

### "SSL handshake failed" with OpenSearch
- Certificate verification issue
- The configuration includes `CONNECT_SSL_ENDPOINT_IDENTIFICATION_ALGORITHM: ""` to disable hostname verification

### Connector task shows "FAILED" status
- Check the specific error in task details
- Common causes: network issues, authentication failures, incorrect topic names

## Restarting Services

If you need to restart the Kafka Connect services:

```bash
cd "/Volumes/T7 Shield/Abhinav Work/code/free5gc-compose"
./script/manage.sh restart
```

Or restart just the Kafka Connect services:

```bash
docker-compose -f docker-compose-observability.yaml restart kafka-connect kafka-connect-init
```