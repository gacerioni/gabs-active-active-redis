# Redis Active-Active Failover Demo

A visual demonstration application showcasing Redis Enterprise Active-Active (CRDB) automatic failover capabilities using Jedis 7.0.0 MultiDbClient.

![Spring Boot](https://img.shields.io/badge/Spring%20Boot-3.5.7-brightgreen)
![Jedis](https://img.shields.io/badge/Jedis-7.0.0-red)
![Java](https://img.shields.io/badge/Java-17-orange)
![Docker](https://img.shields.io/badge/Docker-Ready-blue)

## 🎯 Features

- **Real-time Visual Dashboard** - Beautiful UI showing active/standby database status
- **Automatic Failover Detection** - Instantly detects and displays database switches
- **Auto-Increment Mode** - Simulates continuous operations for realistic demos
- **Activity Log** - Tracks all operations and failover events with timestamps
- **Statistics Dashboard** - Shows operation count, failover count, and uptime
- **Manual Controls** - Force database switches for controlled demonstrations
- **Health Monitoring** - Continuous health checks with visual indicators
- **Zero Downtime** - Operations continue seamlessly during failover

## 🚀 Quick Start

### Option 1: Docker (Recommended)

```bash
# Quick start with Docker
./docker-run.sh

# Or manually
docker-compose up -d --build

# Access the demo
open http://localhost:8080
```

### Option 2: Local Maven

```bash
# Run with Maven
./mvnw spring-boot:run

# Or use the convenience script
./run.sh
```

### Option 3: Build JAR and Run

```bash
# Build
./mvnw clean package -DskipTests

# Run
java -jar target/gabs-active-active-redis-0.0.1-SNAPSHOT.jar
```

## 🔧 Configuration

### Environment Variables

Configure Redis endpoints using environment variables (no recompilation needed!):

| Variable | Default | Description |
|----------|---------|-------------|
| `DEMO_REDIS_A_HOST` | `54.196.11.8` | Primary Redis database hostname/IP |
| `DEMO_REDIS_A_PORT` | `12000` | Primary Redis database port |
| `DEMO_REDIS_A_WEIGHT` | `1.0` | Primary database weight |
| `DEMO_REDIS_B_HOST` | `98.92.64.64` | Secondary Redis database hostname/IP |
| `DEMO_REDIS_B_PORT` | `12000` | Secondary Redis database port |
| `DEMO_REDIS_B_WEIGHT` | `0.5` | Secondary database weight |

### Quick Configuration Examples

**Docker:**
```bash
# Using environment variables
DEMO_REDIS_A_HOST=10.0.1.100 DEMO_REDIS_B_HOST=10.0.2.100 docker-compose up -d

# Using .env file
cp .env.example .env
# Edit .env with your Redis endpoints
docker-compose up -d
```

**Local:**
```bash
# Using environment variables
DEMO_REDIS_A_HOST=10.0.1.100 DEMO_REDIS_B_HOST=10.0.2.100 ./run.sh

# Or export them
export DEMO_REDIS_A_HOST=10.0.1.100
export DEMO_REDIS_B_HOST=10.0.2.100
./run.sh
```

## 🎬 Running the Demo

1. **Start the application** (see Quick Start above)
2. **Open browser** to `http://localhost:8080`
3. **Enable auto-increment** to simulate continuous operations
4. **Observe the active database** (highlighted in green)
5. **Simulate a failure** by:
   - Stopping the active Redis instance
   - Blocking network traffic with iptables
   - Using Redis CLI: `redis-cli -h <host> -p <port> DEBUG SLEEP 30`
6. **Watch automatic failover** happen in real-time
7. **Restore the failed database** and observe automatic failback

## 📊 UI Features

### Database Status Cards
- **Green highlight** = Active database (currently serving traffic)
- **Gray** = Standby database (healthy, ready for failover)
- **Red** = Unhealthy database

### Auto-Increment Toggle
- Enable to simulate continuous operations (1 per second)
- Perfect for demonstrating failover under load

### Statistics Dashboard
- **Operations** - Total number of Redis operations performed
- **Failovers** - Number of database switches detected
- **Uptime** - How long the application has been running

### Activity Log
- Real-time log of all events
- Timestamps for each operation
- Failover events clearly marked

## 🐳 Docker Deployment

### Local Development
```bash
./docker-run.sh up      # Start
./docker-run.sh logs    # View logs
./docker-run.sh down    # Stop
```

### EC2 Deployment
```bash
# 1. Install Docker on EC2
sudo yum update -y
sudo yum install -y docker
sudo service docker start

# 2. Clone and configure
git clone <your-repo> && cd <repo-dir>
cp .env.example .env
# Edit .env with your Redis endpoints

# 3. Run
./docker-run.sh up

# 4. Access via EC2 public IP
open http://<ec2-public-ip>:8080
```

See [DOCKER-GUIDE.md](DOCKER-GUIDE.md) for comprehensive Docker documentation.

## 📚 Documentation

- **[DOCKER-GUIDE.md](DOCKER-GUIDE.md)** - Complete Docker deployment guide
- **[DEMO-SETUP.md](DEMO-SETUP.md)** - Non-Docker deployment options
- **[.env.example](.env.example)** - Environment variable template

## 🏗️ Architecture

### Technology Stack
- **Spring Boot 3.5.7** - Application framework
- **Jedis 7.0.0** - Redis client with MultiDbClient for Active-Active
- **Resilience4j 2.2.0** - Circuit breaker and retry logic
- **Thymeleaf** - Server-side template engine
- **Bootstrap 5** - UI framework

### Key Components
- **MultiDbClient** - Jedis 7.0.0 client supporting multiple Redis databases
- **Circuit Breaker** - Detects failures and triggers failover
- **Health Checks** - Continuous monitoring of database health
- **Automatic Failover** - Seamless switching between databases
- **Automatic Failback** - Returns to preferred database when recovered

## 🔍 How It Works

1. **Initial Connection**: Application connects to the database with highest weight
2. **Health Monitoring**: Continuous health checks every 1 second
3. **Failure Detection**: Circuit breaker detects failures (5 failures in 20 requests)
4. **Automatic Failover**: Switches to healthy database automatically
5. **Operation Continuity**: Operations continue without interruption
6. **Automatic Failback**: Returns to preferred database after grace period (3 seconds)

## 🛠️ Development

### Prerequisites
- Java 17 or higher
- Maven 3.6+
- Docker (optional, for containerized deployment)
- Redis Enterprise with Active-Active CRDB setup

### Build
```bash
./mvnw clean package
```

### Run Tests
```bash
./mvnw test
```

### Run Locally
```bash
./mvnw spring-boot:run
```

## 🐛 Troubleshooting

### Can't connect to Redis
- Verify Redis endpoints are correct
- Check network connectivity: `telnet <host> <port>`
- Verify security groups/firewall rules
- Check Redis is running: `redis-cli -h <host> -p <port> PING`

### Port 8080 already in use
```bash
# Find and kill the process
lsof -ti:8080 | xargs kill -9

# Or change the port
SERVER_PORT=8081 ./run.sh
```

### Docker container won't start
```bash
# Check logs
docker-compose logs

# Rebuild from scratch
docker-compose down --rmi all
docker-compose up --build
```

## 📝 Configuration Files

- **application.properties** - Spring Boot configuration
- **Dockerfile** - Multi-stage Docker build
- **docker-compose.yml** - Docker Compose configuration
- **.env.example** - Environment variable template
- **pom.xml** - Maven dependencies

## 🤝 Contributing

This is a demo application. Feel free to fork and customize for your needs!

## 📄 License

This project is provided as-is for demonstration purposes.

## 🎓 Learn More

- [Redis Enterprise Active-Active](https://redis.io/docs/latest/operate/rs/databases/active-active/)
- [Jedis Documentation](https://github.com/redis/jedis)
- [Spring Boot Documentation](https://spring.io/projects/spring-boot)
- [Resilience4j Documentation](https://resilience4j.readme.io/)

## 💡 Tips

- **Use DNS names** instead of IPs for easier updates
- **Monitor logs** to see failover events: `docker-compose logs -f`
- **Test locally first** before deploying to EC2
- **Keep one JAR** and use environment variables for different configs
- **Enable auto-increment** for more realistic failover demonstrations

---

**Built with ❤️ for Redis Enterprise Active-Active demonstrations**

