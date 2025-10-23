package io.platformengineer.gabs_active_active_redis.web;

import io.platformengineer.gabs_active_active_redis.config.DemoRedisProps;
import io.platformengineer.gabs_active_active_redis.core.RedisService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api")
public class FailoverController {
    private final RedisService svc;
    private final DemoRedisProps props;

    @PostMapping("/incr")
    public Record incr() { return new Record("value", String.valueOf(svc.incr())); }

    @GetMapping("/read")
    public Record read() { return new Record("value", svc.read()); }

    @GetMapping("/active")
    public Record active() { return new Record("endpoint", svc.activeEndpoint()); }

    @GetMapping("/endpoints")
    public EndpointsResponse endpoints() {
        return new EndpointsResponse(
            props.getA().getHost() + ":" + props.getA().getPort(),
            props.getB().getHost() + ":" + props.getB().getPort()
        );
    }

    @PostMapping("/force/a")
    public void forceA() { svc.setActive(props.getA().getHost(), props.getA().getPort()); }

    @PostMapping("/force/b")
    public void forceB() { svc.setActive(props.getB().getHost(), props.getB().getPort()); }

    public record Record(String key, String value) {}
    public record EndpointsResponse(String endpointA, String endpointB) {}
}