package io.platformengineer.gabs_active_active_redis.core;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import redis.clients.jedis.*;

@Slf4j
@Service
@RequiredArgsConstructor
public class RedisService {
    private final MultiDbClient client;
    private static final String KEY = "aa-demo:counter";

    public long incr() {
        try {
            long result = client.incr(KEY);
            log.debug("INCR operation successful: {}", result);
            return result;
        } catch (Exception e) {
            log.error("INCR operation failed", e);
            throw e;
        }
    }

    public String read() {
        try {
            String v = client.get(KEY);
            return v == null ? "0" : v;
        } catch (Exception e) {
            log.error("GET operation failed", e);
            return "error";
        }
    }

    public String activeEndpoint() {
        try {
            Endpoint ep = client.getActiveDatabaseEndpoint();
            return ep.getHost() + ":" + ep.getPort();
        } catch (Exception e) {
            log.error("Failed to get active endpoint", e);
            return "unknown";
        }
    }

    public void setActive(String host, int port) {
        try {
            log.info("Manually switching to {}:{}", host, port);
            client.setActiveDatabase(new HostAndPort(host, port));
        } catch (Exception e) {
            log.error("Failed to switch active database to {}:{}", host, port, e);
            throw e;
        }
    }
}