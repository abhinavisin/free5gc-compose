#!/bin/bash

# Script to manage NF containers and observability stack
# Usage: ./manage.sh [start|stop|restart|status] [service|all]

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to check if docker is installed
check_docker() {
    if ! command -v docker &> /dev/null; then
        print_error "Docker is not installed. Please install Docker first."
        exit 1
    fi
    
    # Check for docker-compose command (older versions) or docker compose (newer versions)
    if command -v docker-compose &> /dev/null; then
        DOCKER_COMPOSE_CMD="docker-compose"
    elif docker compose version &> /dev/null; then
        DOCKER_COMPOSE_CMD="docker compose"
    else
        print_error "Docker Compose is not installed. Please install Docker Compose first."
        exit 1
    fi
}

# Function to start services
start_services() {
    local service=$1
    
    if [ "$service" = "all" ] || [ -z "$service" ]; then
        print_status "Starting all NF containers and observability stack..."
        $DOCKER_COMPOSE_CMD -f docker-compose-observability.yaml up -d \
            free5gc-smf free5gc-amf free5gc-webui free5gc-chf free5gc-pcf free5gc-udm free5gc-udr \
            zookeeper kafka kafka-ui kafka-connect kafka-connect-init opensearch opensearch-dashboards \
            clickhouse prometheus grafana
        if [ $? -eq 0 ]; then
            print_status "All services started successfully!"
            print_status "Access URLs:"
            print_status "  WebUI: http://localhost:5001"
            print_status "  Kafka UI: http://localhost:8080"
            print_status "  Kafka Connect: http://localhost:8083"
            print_status "  OpenSearch Dashboards: http://localhost:5601"
            print_status "  Prometheus: http://localhost:9090"
            print_status "  Grafana: http://localhost:3000 (default user: admin, password: admin)"
        else
            print_error "Failed to start all services"
            exit 1
        fi
    elif [ "$service" = "core" ]; then
        print_status "Starting core NF containers..."
        $DOCKER_COMPOSE_CMD -f docker-compose-observability.yaml up -d \
            free5gc-smf free5gc-amf free5gc-webui free5gc-chf free5gc-pcf free5gc-udm free5gc-udr
        if [ $? -eq 0 ]; then
            print_status "Core NF containers started successfully!"
        else
            print_error "Failed to start core NF containers"
            exit 1
        fi
    elif [ "$service" = "observability" ]; then
        print_status "Starting observability stack..."
        $DOCKER_COMPOSE_CMD -f docker-compose-observability.yaml up -d \
            zookeeper kafka kafka-ui kafka-connect kafka-connect-init opensearch opensearch-dashboards \
            clickhouse prometheus grafana
        if [ $? -eq 0 ]; then
            print_status "Observability stack started successfully!"
            print_status "Access URLs:"
            print_status "  Kafka UI: http://localhost:8080"
            print_status "  Kafka Connect: http://localhost:8083"
            print_status "  OpenSearch Dashboards: http://localhost:5601"
            print_status "  Prometheus: http://localhost:9090"
            print_status "  Grafana: http://localhost:3000 (default user: admin, password: admin)"
        else
            print_error "Failed to start observability stack"
            exit 1
        fi
    else
        print_status "Starting service: $service"
        $DOCKER_COMPOSE_CMD -f docker-compose-observability.yaml up -d $service
        if [ $? -eq 0 ]; then
            print_status "Service $service started successfully!"
        else
            print_error "Failed to start service $service"
            exit 1
        fi
    fi
}

# Function to stop services
stop_services() {
    local service=$1
    
    if [ "$service" = "all" ] || [ -z "$service" ]; then
        print_status "Stopping all NF containers and observability stack..."
        $DOCKER_COMPOSE_CMD -f docker-compose-observability.yaml stop \
            free5gc-smf free5gc-amf free5gc-webui free5gc-chf free5gc-pcf free5gc-udm free5gc-udr \
            zookeeper kafka kafka-ui kafka-connect kafka-connect-init opensearch opensearch-dashboards \
            clickhouse prometheus grafana
        if [ $? -eq 0 ]; then
            print_status "All services stopped successfully!"
        else
            print_error "Failed to stop all services"
            exit 1
        fi
    elif [ "$service" = "core" ]; then
        print_status "Stopping core NF containers..."
        $DOCKER_COMPOSE_CMD -f docker-compose-observability.yaml stop \
            free5gc-smf free5gc-amf free5gc-webui free5gc-chf free5gc-pcf free5gc-udm free5gc-udr
        if [ $? -eq 0 ]; then
            print_status "Core NF containers stopped successfully!"
        else
            print_error "Failed to stop core NF containers"
            exit 1
        fi
    elif [ "$service" = "observability" ]; then
        print_status "Stopping observability stack..."
        $DOCKER_COMPOSE_CMD -f docker-compose-observability.yaml stop \
            zookeeper kafka kafka-ui kafka-connect kafka-connect-init opensearch opensearch-dashboards \
            clickhouse prometheus grafana
        if [ $? -eq 0 ]; then
            print_status "Observability stack stopped successfully!"
        else
            print_error "Failed to stop observability stack"
            exit 1
        fi
    else
        print_status "Stopping service: $service"
        $DOCKER_COMPOSE_CMD -f docker-compose-observability.yaml stop $service
        if [ $? -eq 0 ]; then
            print_status "Service $service stopped successfully!"
        else
            print_error "Failed to stop service $service"
            exit 1
        fi
    fi
}

# Function to restart services
restart_services() {
    local service=$1
    
    if [ "$service" = "all" ] || [ -z "$service" ]; then
        print_status "Restarting all NF containers and observability stack..."
        stop_services "all"
        sleep 5
        start_services "all"
    elif [ "$service" = "core" ]; then
        print_status "Restarting core NF containers..."
        stop_services "core"
        sleep 5
        start_services "core"
    elif [ "$service" = "observability" ]; then
        print_status "Restarting observability stack..."
        stop_services "observability"
        sleep 5
        start_services "observability"
    else
        print_status "Restarting service: $service"
        stop_services "$service"
        sleep 5
        start_services "$service"
    fi
}

# Function to show status
show_status() {
    local service=$1
    
    if [ "$service" = "all" ] || [ -z "$service" ]; then
        print_status "Current status of all NF containers and observability stack:"
        $DOCKER_COMPOSE_CMD -f docker-compose-observability.yaml ps \
            free5gc-smf free5gc-amf free5gc-webui free5gc-chf free5gc-pcf free5gc-udm free5gc-udr \
            zookeeper kafka kafka-ui kafka-connect kafka-connect-init opensearch opensearch-dashboards \
            clickhouse prometheus grafana
    elif [ "$service" = "core" ]; then
        print_status "Current status of core NF containers:"
        $DOCKER_COMPOSE_CMD -f docker-compose-observability.yaml ps \
            free5gc-smf free5gc-amf free5gc-webui free5gc-chf free5gc-pcf free5gc-udm free5gc-udr
    elif [ "$service" = "observability" ]; then
        print_status "Current status of observability stack:"
        $DOCKER_COMPOSE_CMD -f docker-compose-observability.yaml ps \
            zookeeper kafka kafka-ui kafka-connect kafka-connect-init opensearch opensearch-dashboards \
            clickhouse prometheus grafana
    else
        print_status "Current status of service: $service"
        $DOCKER_COMPOSE_CMD -f docker-compose-observability.yaml ps $service
    fi
}

# Function to show help
show_help() {
    echo "Usage: $0 [start|stop|restart|status] [service|all]"
    echo ""
    echo "Commands:"
    echo "  start     Start specified service or all services"
    echo "  stop      Stop specified service or all services"
    echo "  restart   Restart specified service or all services"
    echo "  status    Show status of specified service or all services"
    echo "  help      Show this help message"
    echo ""
    echo "Services:"
    echo "  all       All NF containers and observability services"
    echo "  core      Core NF containers (amf, smf, webui, chf, pcf, udm, udr)"
    echo "  observability  All observability services (zookeeper, kafka, kafka-ui, kafka-connect, kafka-connect-init,"
    echo "                 opensearch, opensearch-dashboards, clickhouse, prometheus, grafana)"
    echo ""
    echo "Individual services:"
    echo "  free5gc-amf, free5gc-smf, free5gc-webui, free5gc-chf, free5gc-pcf, free5gc-udm, free5gc-udr"
    echo "  zookeeper, kafka, kafka-ui, kafka-connect, kafka-connect-init"
    echo "  opensearch, opensearch-dashboards, clickhouse, prometheus, grafana"
}

# Function to validate service name
validate_service() {
    local service=$1
    local valid_services="all core observability free5gc-amf free5gc-smf free5gc-webui free5gc-chf free5gc-pcf free5gc-udm free5gc-udr zookeeper kafka kafka-ui kafka-connect kafka-connect-init opensearch opensearch-dashboards clickhouse prometheus grafana"
    
    if [ -z "$service" ]; then
        return 0  # Empty service is valid (means "all")
    fi
    
    for valid in $valid_services; do
        if [ "$service" = "$valid" ]; then
            return 0
        fi
    done
    
    return 1
}

# Main script logic
main() {
    check_docker
    
    # Validate service parameter if provided
    if [ -n "$2" ] && ! validate_service "$2"; then
        print_error "Invalid service: $2"
        print_error "Use '$0 help' to see valid services"
        exit 1
    fi
    
    case "$1" in
        start)
            start_services "$2"
            ;;
        stop)
            stop_services "$2"
            ;;
        restart)
            restart_services "$2"
            ;;
        status)
            show_status "$2"
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            print_warning "No command specified. Showing help."
            show_help
            exit 1
            ;;
    esac
}

# Run main function with all arguments
main "$@"

