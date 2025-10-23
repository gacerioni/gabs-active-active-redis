package io.platformengineer.gabs_active_active_redis.config;

import java.time.Duration;
import java.util.function.Consumer;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import redis.clients.jedis.*;
import redis.clients.jedis.MultiDbConfig.*;
import redis.clients.jedis.exceptions.JedisConnectionException;

@Configuration
public class JedisConfig {

    @Bean
    public MultiDbClient multiDbClient(DemoRedisProps p) {
        DefaultJedisClientConfig.Builder configBuilder = DefaultJedisClientConfig.builder()
                .socketTimeoutMillis(p.getSocketTimeout())
                .connectionTimeoutMillis(p.getConnectTimeout());

        // Only set credentials if they're not empty
        if (p.getUsername() != null && !p.getUsername().isEmpty()) {
            configBuilder.user(p.getUsername());
        }
        if (p.getPassword() != null && !p.getPassword().isEmpty()) {
            configBuilder.password(p.getPassword());
        }

        JedisClientConfig base = configBuilder.build();

        ConnectionPoolConfig pool = new ConnectionPoolConfig();
        pool.setMaxTotal(16);
        pool.setMaxIdle(16);
        pool.setMinIdle(0);
        pool.setBlockWhenExhausted(true);
        pool.setMaxWait(Duration.ofSeconds(2));
        pool.setTestWhileIdle(true);
        pool.setTimeBetweenEvictionRuns(Duration.ofSeconds(1));

        HostAndPort A = new HostAndPort(p.getA().getHost(), p.getA().getPort());
        HostAndPort B = new HostAndPort(p.getB().getHost(), p.getB().getPort());

        MultiDbConfig.Builder m = MultiDbConfig.builder()
                .database(MultiDbConfig.DatabaseConfig.builder(A, base)
                        .connectionPoolConfig(pool)
                        .weight(p.getA().getWeight())
                        .build())
                .database(MultiDbConfig.DatabaseConfig.builder(B, base)
                        .connectionPoolConfig(pool)
                        .weight(p.getB().getWeight())
                        .build())
                .failureDetector(MultiDbConfig.CircuitBreakerConfig.builder()
                        .slidingWindowSize(p.getCbSlidingWindowSize())
                        .failureRateThreshold(p.getCbFailureRatePct())
                        .minNumOfFailures(p.getCbMinFailures())
                        .build())
                .commandRetry(MultiDbConfig.RetryConfig.builder()
                        .maxAttempts(p.getRetryMaxAttempts())
                        .waitDuration(p.getRetryWaitMs())
                        .exponentialBackoffMultiplier(p.getRetryBackoffMultiplier())
                        .build())
                .failbackSupported(p.isFailbackSupported())
                .failbackCheckInterval(p.getHealthCheckIntervalMs())
                .gracePeriod(p.getGracePeriodMs())
                .fastFailover(p.isFastFailover())
                .retryOnFailover(p.isRetryOnFailover());

        // Database switch listener 3- comment out until we find the correct event type
        // Consumer<DatabaseSwitchEvent> listener = evt ->
        //         System.out.printf(">> FAILOVER: Switched to %s (reason: %s)%n",
        //                 evt.getEndpoint(), evt.getReason());

        return MultiDbClient.builder()
                .multiDbConfig(m.build())
                // .databaseSwitchListener(listener)
                .build();
    }
}