#!/bin/bash

# Health Check Script for Demo App
# This script verifies the application is running and healthy

APP_URL="http://localhost:3000"
HEALTH_ENDPOINT="${APP_URL}/health"
MAX_RETRIES=5
RETRY_INTERVAL=2

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Starting health check..."

for i in $(seq 1 $MAX_RETRIES); do
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Attempt $i/$MAX_RETRIES..."
    
    if curl -s -f "${HEALTH_ENDPOINT}" > /dev/null 2>&1; then
        RESPONSE=$(curl -s "${HEALTH_ENDPOINT}")
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] ✓ Health check PASSED"
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] Response: $RESPONSE"
        exit 0
    fi
    
    if [ $i -lt $MAX_RETRIES ]; then
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] Health check failed, retrying in ${RETRY_INTERVAL}s..."
        sleep $RETRY_INTERVAL
    fi
done

echo "[$(date '+%Y-%m-%d %H:%M:%S')] ✗ Health check FAILED after $MAX_RETRIES attempts"
exit 1
