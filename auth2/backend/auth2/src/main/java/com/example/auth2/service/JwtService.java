package com.example.auth2.service;

import com.example.auth2.entity.User;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import java.nio.charset.StandardCharsets;
import java.util.Date;
import java.util.Objects;
import javax.crypto.SecretKey;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

@Service
public class JwtService {

    private final SecretKey signingKey;
    private final long jwtExpiration;
    private final String googleClientId;

    public JwtService(
            @Value("${app.jwt.secret:dev-local-jwt-secret-key-at-least-32-bytes-long}") String jwtSecret,
            @Value("${app.jwt.expiration:86400000}") long jwtExpiration,
            @Value("${app.google.client-id:}") String googleClientId) {

        if (jwtSecret == null || jwtSecret.isBlank()) {
            throw new IllegalArgumentException(
                    "JWT secret must not be empty"
            );
        }

        byte[] keyBytes = jwtSecret.getBytes(StandardCharsets.UTF_8);

        if (keyBytes.length < 32) {
            throw new IllegalArgumentException(
                    "JWT secret must be at least 32 bytes for HS256"
            );
        }

        if (jwtExpiration <= 0) {
            throw new IllegalArgumentException(
                    "JWT expiration must be greater than zero"
            );
        }

        this.signingKey = Keys.hmacShaKeyFor(keyBytes);
        this.jwtExpiration = jwtExpiration;
        this.googleClientId = googleClientId;
    }

    // Generate JWT token from user ID and email
    public String generateToken(Long userId, String email) {

        Objects.requireNonNull(userId, "userId must not be null");
        Objects.requireNonNull(email, "email must not be null");

        Date now = new Date();
        Date expiration = new Date(now.getTime() + jwtExpiration);

        return Jwts.builder()
                .subject(userId.toString())
                .claim("email", email)
                .issuedAt(now)
                .expiration(expiration)
                .signWith(signingKey)
                .compact();
    }

    // Generate JWT token from User entity including auth provider claim
    public String generateToken(User user) {

        Objects.requireNonNull(user, "user must not be null");
        Objects.requireNonNull(user.getId(), "userId must not be null");
        Objects.requireNonNull(user.getEmail(), "email must not be null");

        Date now = new Date();
        Date expiration = new Date(now.getTime() + jwtExpiration);

        var builder = Jwts.builder()
                .subject(user.getId().toString())
                .claim("email", user.getEmail())
                .issuedAt(now)
                .expiration(expiration);

        if (user.getAuthProvider() != null) {
            builder.claim("provider", user.getAuthProvider().name());
        }

        return builder
                .signWith(signingKey)
                .compact();
    }

    // Validate JWT token
    public boolean validateToken(String token) {

        if (token == null || token.isBlank()) {
            return false;
        }

        try {
            parseClaims(token);
            return true;
        } catch (Exception e) {
            return false;
        }
    }

    // Extract user ID
    public Long extractUserId(String token) {

        String subject = parseClaims(token).getSubject();

        return Long.parseLong(subject);
    }

    // Extract email
    public String extractEmail(String token) {

        return parseClaims(token).get("email", String.class);
    }

    // Extract auth provider ("LOCAL" or "GOOGLE") if present
    public String extractProvider(String token) {

        return parseClaims(token).get("provider", String.class);
    }

    // Configured Google OAuth client ID from application.properties
    public String getGoogleClientId() {

        return googleClientId;
    }

    // Parse JWT claims
    private Claims parseClaims(String token) {

        return Jwts.parser()
                .verifyWith(signingKey)
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }
}