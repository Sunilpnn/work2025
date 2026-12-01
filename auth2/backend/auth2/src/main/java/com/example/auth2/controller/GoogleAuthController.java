package com.example.auth2.controller;

import com.example.auth2.dto.AuthResponse;
import com.example.auth2.dto.GoogleLoginRequest;
import com.example.auth2.service.GoogleAuthService;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.io.IOException;
import java.security.GeneralSecurityException;

@RestController
@RequestMapping("/api/auth")

public class GoogleAuthController {

    private final GoogleAuthService googleAuthService;

    public GoogleAuthController(GoogleAuthService googleAuthService) {
        this.googleAuthService = googleAuthService;
    }

    @PostMapping("/google")
    public ResponseEntity<?> googleLogin(
            @RequestBody(required = false) GoogleLoginRequest request) {

        try {

            // Validate incoming request
            if (request == null ||
                    request.getIdToken() == null ||
                    request.getIdToken().isBlank()) {

                return ResponseEntity
                        .badRequest()
                        .body("Google ID token is required");
            }

            // Authenticate using Google ID token
            AuthResponse response =
                    googleAuthService.loginWithGoogle(
                            request.getIdToken()
                    );

            return ResponseEntity.ok(response);

        } catch (IllegalArgumentException e) {

            return ResponseEntity
                    .status(HttpStatus.UNAUTHORIZED)
                    .body("Invalid Google ID token");

        } catch (GeneralSecurityException | IOException e) {

            return ResponseEntity
                    .status(HttpStatus.UNAUTHORIZED)
                    .body("Google token verification failed");

        } catch (Exception e) {

            return ResponseEntity
                    .status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body("Authentication failed");
        }
    }
}