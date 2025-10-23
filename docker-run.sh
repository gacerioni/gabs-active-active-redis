#!/bin/bash

# Redis Active-Active Demo - Docker Quick Start Script

set -e

echo "=========================================="
echo "Redis Active-Active Demo - Docker"
echo "=========================================="
echo ""

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker first."
    echo "   Visit: https://docs.docker.com/get-docker/"
    exit 1
fi

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose is not installed. Please install Docker Compose first."
    echo "   Visit: https://docs.docker.com/compose/install/"
    exit 1
fi

# Check if .env file exists, if not create from example
if [ ! -f .env ]; then
    echo "📝 No .env file found. Creating from .env.example..."
    if [ -f .env.example ]; then
        cp .env.example .env
        echo "✅ Created .env file. Please edit it with your Redis endpoints."
        echo ""
        read -p "Press Enter to continue with default values, or Ctrl+C to edit .env first..."
    else
        echo "⚠️  No .env.example found. Using default environment variables."
    fi
fi

# Load environment variables from .env if it exists
if [ -f .env ]; then
    export $(cat .env | grep -v '^#' | xargs)
fi

# Display configuration
echo ""
echo "Configuration:"
echo "  Database A: ${DEMO_REDIS_A_HOST:-54.196.11.8}:${DEMO_REDIS_A_PORT:-12000} (weight: ${DEMO_REDIS_A_WEIGHT:-1.0})"
echo "  Database B: ${DEMO_REDIS_B_HOST:-98.92.64.64}:${DEMO_REDIS_B_PORT:-12000} (weight: ${DEMO_REDIS_B_WEIGHT:-0.5})"
echo ""

# Parse command line arguments
ACTION=${1:-up}

case $ACTION in
    up|start)
        echo "🚀 Building and starting the application..."
        docker-compose up -d --build
        echo ""
        echo "✅ Application started!"
        echo ""
        echo "📊 Access the demo at: http://localhost:8080"
        echo ""
        echo "Useful commands:"
        echo "  View logs:    docker-compose logs -f"
        echo "  Stop:         docker-compose down"
        echo "  Restart:      docker-compose restart"
        echo "  Status:       docker-compose ps"
        echo ""
        ;;
    
    down|stop)
        echo "🛑 Stopping the application..."
        docker-compose down
        echo "✅ Application stopped!"
        ;;
    
    restart)
        echo "🔄 Restarting the application..."
        docker-compose restart
        echo "✅ Application restarted!"
        ;;
    
    logs)
        echo "📋 Showing logs (Ctrl+C to exit)..."
        docker-compose logs -f
        ;;
    
    status|ps)
        echo "📊 Container status:"
        docker-compose ps
        ;;
    
    rebuild)
        echo "🔨 Rebuilding from scratch..."
        docker-compose down --rmi all
        docker-compose up -d --build
        echo "✅ Rebuild complete!"
        ;;
    
    clean)
        echo "🧹 Cleaning up everything..."
        docker-compose down --rmi all --volumes
        echo "✅ Cleanup complete!"
        ;;
    
    shell)
        echo "🐚 Opening shell in container..."
        docker-compose exec redis-demo sh
        ;;
    
    help|*)
        echo "Usage: $0 [command]"
        echo ""
        echo "Commands:"
        echo "  up, start     Build and start the application (default)"
        echo "  down, stop    Stop the application"
        echo "  restart       Restart the application"
        echo "  logs          Show application logs"
        echo "  status, ps    Show container status"
        echo "  rebuild       Rebuild from scratch"
        echo "  clean         Remove everything (containers, images, volumes)"
        echo "  shell         Open shell in container"
        echo "  help          Show this help message"
        echo ""
        echo "Examples:"
        echo "  $0                    # Start the application"
        echo "  $0 up                 # Start the application"
        echo "  $0 logs               # View logs"
        echo "  $0 down               # Stop the application"
        echo ""
        echo "Environment variables can be set in .env file or passed directly:"
        echo "  DEMO_REDIS_A_HOST=10.0.1.100 DEMO_REDIS_B_HOST=10.0.2.100 $0 up"
        ;;
esac

