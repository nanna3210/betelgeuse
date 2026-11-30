---
notion_page_id: 3f5db6aa-17a8-81e5-abae-d268033ced0d
---
# 04 Access Token Filter Code Step 4

This step adds stateless JWT request authentication and a protected endpoint: `GET /api/v1/auth/me`.

## 1) `pom.xml` dependency added

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-security</artifactId>
</dependency>
```

## 2) New file: `src/main/java/com/sribank/authservice/config/SecurityConfig.java`

```java
package com.sribank.authservice.config;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.sribank.authservice.interfaces.rest.response.ApiErrorResponse;
import com.sribank.authservice.infrastructure.security.JwtAuthenticationFilter;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;

import java.io.IOException;
import java.time.Instant;

@Configuration
public class SecurityConfig {

    private final JwtAuthenticationFilter jwtAuthenticationFilter;
    private final ObjectMapper objectMapper;

    public SecurityConfig(JwtAuthenticationFilter jwtAuthenticationFilter, ObjectMapper objectMapper) {
        this.jwtAuthenticationFilter = jwtAuthenticationFilter;
        this.objectMapper = objectMapper;
    }

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        return http
                .csrf(csrf -> csrf.disable())
                .httpBasic(httpBasic -> httpBasic.disable())
                .formLogin(form -> form.disable())
                .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .authorizeHttpRequests(auth -> auth
                        .requestMatchers(
                                "/api/v1/auth/register",
                                "/api/v1/auth/login",
                                "/api/v1/auth/refresh",
                                "/api/v1/auth/logout",
                                "/api/v1/health/**",
                                "/actuator/health",
                                "/actuator/info"
                        ).permitAll()
                        .requestMatchers("/api/v1/auth/me").authenticated()
                        .anyRequest().authenticated()
                )
                .exceptionHandling(ex -> ex
                        .authenticationEntryPoint((request, response, authException) ->
                                writeError(response, HttpStatus.UNAUTHORIZED, "AUTH_UNAUTHORIZED", "Authentication required"))
                        .accessDeniedHandler((request, response, accessDeniedException) ->
                                writeError(response, HttpStatus.FORBIDDEN, "AUTH_FORBIDDEN", "Access denied"))
                )
                .addFilterBefore(jwtAuthenticationFilter, UsernamePasswordAuthenticationFilter.class)
                .build();
    }

    private void writeError(HttpServletResponse response,
                            HttpStatus status,
                            String code,
                            String message) throws IOException {
        response.setStatus(status.value());
        response.setContentType(MediaType.APPLICATION_JSON_VALUE);
        response.getWriter().write(objectMapper.writeValueAsString(
                new ApiErrorResponse(code, message, Instant.now())
        ));
    }
}
```

## 3) New file: `src/main/java/com/sribank/authservice/infrastructure/security/JwtAuthenticationFilter.java`

```java
package com.sribank.authservice.infrastructure.security;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.http.HttpHeaders;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.authentication.WebAuthenticationDetailsSource;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.List;

@Component
public class JwtAuthenticationFilter extends OncePerRequestFilter {

    private static final String BEARER_PREFIX = "Bearer ";

    private final JwtTokenProvider jwtTokenProvider;

    public JwtAuthenticationFilter(JwtTokenProvider jwtTokenProvider) {
        this.jwtTokenProvider = jwtTokenProvider;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain filterChain) throws ServletException, IOException {
        String authorizationHeader = request.getHeader(HttpHeaders.AUTHORIZATION);

        if (authorizationHeader != null && authorizationHeader.startsWith(BEARER_PREFIX)
                && SecurityContextHolder.getContext().getAuthentication() == null) {
            String token = authorizationHeader.substring(BEARER_PREFIX.length());
            if (jwtTokenProvider.isTokenValid(token)) {
                String subject = jwtTokenProvider.extractSubject(token);
                UsernamePasswordAuthenticationToken authenticationToken =
                        new UsernamePasswordAuthenticationToken(subject, null, List.of());
                authenticationToken.setDetails(new WebAuthenticationDetailsSource().buildDetails(request));
                SecurityContextHolder.getContext().setAuthentication(authenticationToken);
            }
        }

        filterChain.doFilter(request, response);
    }
}
```

## 4) Change in `JwtTokenProvider.java`

```java
public boolean isTokenValid(String token) {
    try {
        Jwts.parser()
                .verifyWith(secretKey)
                .build()
                .parseSignedClaims(token);
        return true;
    } catch (JwtException | IllegalArgumentException ex) {
        return false;
    }
}
```

## 5) New use case and DTO for `/me`

### `src/main/java/com/sribank/authservice/application/dto/CurrentUserResult.java`

```java
package com.sribank.authservice.application.dto;

public record CurrentUserResult(
        String userId,
        String username,
        String email
) {
}
```

### `src/main/java/com/sribank/authservice/application/usecase/GetCurrentUserUseCase.java`

```java
package com.sribank.authservice.application.usecase;

import com.sribank.authservice.application.dto.CurrentUserResult;
import com.sribank.authservice.domain.exception.InvalidCredentialsException;
import com.sribank.authservice.domain.model.AuthUser;
import com.sribank.authservice.domain.repository.AuthUserRepository;
import org.springframework.stereotype.Service;

@Service
public class GetCurrentUserUseCase {

    private final AuthUserRepository authUserRepository;

    public GetCurrentUserUseCase(AuthUserRepository authUserRepository) {
        this.authUserRepository = authUserRepository;
    }

    public CurrentUserResult execute(String userId) {
        AuthUser user = authUserRepository.findById(userId)
                .orElseThrow(() -> new InvalidCredentialsException("Authenticated user not found"));

        return new CurrentUserResult(
                user.getId(),
                user.getUsername(),
                user.getEmail()
        );
    }
}
```

### `src/main/java/com/sribank/authservice/interfaces/rest/response/CurrentUserResponse.java`

```java
package com.sribank.authservice.interfaces.rest.response;

public record CurrentUserResponse(
        String userId,
        String username,
        String email
) {
}
```

## 6) `AuthController.java` change

```java
@GetMapping("/me")
@ResponseStatus(HttpStatus.OK)
public CurrentUserResponse me(Authentication authentication) {
    CurrentUserResult result = getCurrentUserUseCase.execute(String.valueOf(authentication.getPrincipal()));
    return new CurrentUserResponse(result.userId(), result.username(), result.email());
}
```

Constructor was also updated to inject `GetCurrentUserUseCase`.

## 7) Postman update for this step

- Added collection variable: `accessToken`
- Register/Login/Refresh tests now save `accessToken`
- Added request: `GET {{baseUrl}}/api/v1/auth/me` with header `Authorization: Bearer {{accessToken}}`
