#!/bin/bash

# Redis Active-Active Demo - Startup Script
# This script allows you to easily change Redis endpoints without recompiling

# Set default values (can be overridden by environment variables)
export DEMO_REDIS_A_HOST=${DEMO_REDIS_A_HOST:-54.196.11.8}
export DEMO_REDIS_A_PORT=${DEMO_REDIS_A_PORT:-12000}
export DEMO_REDIS_A_WEIGHT=${DEMO_REDIS_A_WEIGHT:-1.0}

export DEMO_REDIS_B_HOST=${DEMO_REDIS_B_HOST:-98.92.64.64}
export DEMO_REDIS_B_PORT=${DEMO_REDIS_B_PORT:-12000}
export DEMO_REDIS_B_WEIGHT=${DEMO_REDIS_B_WEIGHT:-0.5}

echo "=========================================="
echo "Redis Active-Active Demo"
echo "=========================================="
echo "Database A: ${DEMO_REDIS_A_HOST}:${DEMO_REDIS_A_PORT} (weight: ${DEMO_REDIS_A_WEIGHT})"
echo "Database B: ${DEMO_REDIS_B_HOST}:${DEMO_REDIS_B_PORT} (weight: ${DEMO_REDIS_B_WEIGHT})"
echo "=========================================="
echo ""

# Check if JAR exists
JAR_FILE="target/gabs-active-active-redis-0.0.1-SNAPSHOT.jar"

if [ ! -f "$JAR_FILE" ]; then
    echo "JAR file not found. Building application..."
    ./mvnw clean package -DskipTests
    echo ""
fi

# Run the application
echo "Starting application on http://localhost:8080"
echo "Press Ctrl+C to stop"
echo ""

java -jar "$JAR_FILE"

