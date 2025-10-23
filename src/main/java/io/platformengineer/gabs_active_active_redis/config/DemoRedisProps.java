package io.platformengineer.gabs_active_active_redis.config;

import lombok.Data;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.context.annotation.Configuration;

@Data
@Configuration
@ConfigurationProperties(prefix = "demo.redis")
public class DemoRedisProps {
    private String username;
    private String password;

    private Endpoint a = new Endpoint();
    private Endpoint b = new Endpoint();

    private int socketTimeout;
    private int connectTimeout;

    private int healthCheckIntervalMs;
    private int gracePeriodMs;

    private int cbSlidingWindowSize;
    private float cbFailureRatePct;
    private int cbMinFailures;

    private int retryMaxAttempts;
    private int retryWaitMs;
    private int retryBackoffMultiplier;

    private boolean fastFailover;
    private boolean retryOnFailover;
    private boolean failbackSupported;

    @Data
    public static class Endpoint {
        private String host;
        private int port;
        private float weight;
    }
}