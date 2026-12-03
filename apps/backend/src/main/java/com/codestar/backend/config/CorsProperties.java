package com.codestar.backend.config;

import jakarta.validation.constraints.NotEmpty;
import java.util.List;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@ConfigurationProperties(prefix = "codestar.cors")
@Validated
public record CorsProperties(@NotEmpty List<String> allowedOrigins) {}
