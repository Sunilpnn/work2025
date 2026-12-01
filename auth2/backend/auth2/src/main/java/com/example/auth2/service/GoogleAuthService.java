package com.example.auth2.service;

import com.example.auth2.dto.AuthResponse;
import com.example.auth2.entity.User;
import com.example.auth2.repository.UserRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.io.IOException;
import java.security.GeneralSecurityException;

@Service
public class GoogleAuthService {

    private final GoogleTokenService googleTokenService;
    private final JwtService jwtService;
    private final UserRepository userRepository;

    public GoogleAuthService(
            GoogleTokenService googleTokenService,
            JwtService jwtService,
            UserRepository userRepository) {

        this.googleTokenService = googleTokenService;
        this.jwtService = jwtService;
        this.userRepository = userRepository;
    }

    @Transactional
    public AuthResponse loginWithGoogle(String idToken)
            throws GeneralSecurityException, IOException {

        // 1. Verify Google ID token
        GoogleTokenService.GoogleUserInfo googleUser =
                googleTokenService.verifyGoogleToken(idToken);

        // 2. Validate Google account information
        if (googleUser.googleId() == null ||
                googleUser.googleId().isBlank()) {

            throw new IllegalArgumentException(
                    "Google account ID is missing"
            );
        }

        if (googleUser.email() == null ||
                googleUser.email().isBlank()) {

            throw new IllegalArgumentException(
                    "Google account email is missing"
            );
        }

        // 3. Find existing user or create a new user
        User user = userRepository
                .findByGoogleId(googleUser.googleId())
                .orElseGet(() -> userRepository
                        .findByEmail(googleUser.email())
                        .orElseGet(User::new));

        // 4. Update user information
        user.setGoogleId(googleUser.googleId());
        user.setEmail(googleUser.email());
        user.setName(googleUser.name());
        user.setPicture(googleUser.picture());

        // 5. Save user in PostgreSQL
        User savedUser = userRepository.save(user);

        // 6. Generate application JWT
        String accessToken = jwtService.generateToken(
                savedUser.getId(),
                savedUser.getEmail()
        );

        // 7. Return authentication response
        return new AuthResponse(
                accessToken,
                savedUser.getId(),
                savedUser.getEmail(),
                savedUser.getName(),
                savedUser.getPicture()
        );
    }
}