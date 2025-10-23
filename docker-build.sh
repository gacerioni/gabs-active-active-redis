#!/bin/bash

# Redis Active-Active Demo - Docker Build & Push Script

set -e

# Configuration
DOCKER_USERNAME="gacerioni"
IMAGE_NAME="redis-jedis-active-active-demo"
VERSION="${1:-0.0.1}"
PLATFORMS="linux/amd64,linux/arm64"

echo "=========================================="
echo "Docker Multi-Architecture Build & Push"
echo "=========================================="
echo ""
echo "Image: ${DOCKER_USERNAME}/${IMAGE_NAME}:${VERSION}"
echo "Platforms: ${PLATFORMS}"
echo ""

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker first."
    exit 1
fi

# Check if buildx is available
if ! docker buildx version &> /dev/null; then
    echo "❌ Docker buildx is not available. Please update Docker."
    exit 1
fi

# Create buildx builder if it doesn't exist
if ! docker buildx inspect multiarch-builder &> /dev/null 2>&1; then
    echo "📦 Creating buildx builder 'multiarch-builder'..."
    docker buildx create --name multiarch-builder --use
    echo "✅ Builder created!"
else
    echo "📦 Using existing buildx builder 'multiarch-builder'..."
    docker buildx use multiarch-builder
fi

# Bootstrap the builder (downloads QEMU if needed)
echo "🔧 Bootstrapping builder..."
docker buildx inspect --bootstrap

echo ""
echo "🏗️  Building multi-architecture image..."
echo ""

# Build and push
docker buildx build \
    --platform ${PLATFORMS} \
    -f Dockerfile \
    -t ${DOCKER_USERNAME}/${IMAGE_NAME}:${VERSION} \
    -t ${DOCKER_USERNAME}/${IMAGE_NAME}:latest \
    --push \
    .

echo ""
echo "✅ Build and push complete!"
echo ""
echo "📦 Image pushed to Docker Hub:"
echo "   ${DOCKER_USERNAME}/${IMAGE_NAME}:${VERSION}"
echo "   ${DOCKER_USERNAME}/${IMAGE_NAME}:latest"
echo ""
echo "🚀 Pull and run on any platform:"
echo "   docker pull ${DOCKER_USERNAME}/${IMAGE_NAME}:${VERSION}"
echo "   docker run -p 8080:8080 \\"
echo "     -e DEMO_REDIS_A_HOST=your-redis-a.com \\"
echo "     -e DEMO_REDIS_B_HOST=your-redis-b.com \\"
echo "     ${DOCKER_USERNAME}/${IMAGE_NAME}:${VERSION}"
echo ""
echo "📋 Supported platforms:"
echo "   - linux/amd64 (Intel/AMD x86_64)"
echo "   - linux/arm64 (Apple Silicon, AWS Graviton, Raspberry Pi)"
echo ""

