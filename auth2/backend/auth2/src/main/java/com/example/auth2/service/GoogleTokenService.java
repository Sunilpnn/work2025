package com.example.auth2.service;

import com.google.api.client.googleapis.auth.oauth2.GoogleIdToken;
import com.google.api.client.googleapis.auth.oauth2.GoogleIdTokenVerifier;
import com.google.api.client.http.javanet.NetHttpTransport;
import com.google.api.client.json.gson.GsonFactory;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.security.GeneralSecurityException;
import java.util.Collections;

@Service
public class GoogleTokenService {

    private final GoogleIdTokenVerifier verifier;

    public GoogleTokenService(
            @Value("${app.google.client-id:875947536680-e04c173hf9hqmimhsndq6pdp72p6e5e5.apps.googleusercontent.com}") String googleClientId) {

        if (googleClientId == null || googleClientId.isBlank()) {
            throw new IllegalArgumentException(
                    "Google client ID must not be empty"
            );
        }

        this.verifier = new GoogleIdTokenVerifier.Builder(
                new NetHttpTransport(),
                GsonFactory.getDefaultInstance()
        )
        .setAudience(Collections.singletonList(googleClientId))
        .build();
    }

    public GoogleUserInfo verifyGoogleToken(String idToken)
            throws GeneralSecurityException, IOException {

        if (idToken == null || idToken.isBlank()) {
            throw new IllegalArgumentException(
                    "Google ID token is required"
            );
        }

        // 1. Verify Google ID token
        GoogleIdToken googleIdToken = verifier.verify(idToken);

        if (googleIdToken == null) {
            throw new IllegalArgumentException(
                    "Invalid Google ID token"
            );
        }

        // 2. Extract token payload
        GoogleIdToken.Payload payload = googleIdToken.getPayload();

        // 3. Validate Google user ID
        String googleId = payload.getSubject();

        if (googleId == null || googleId.isBlank()) {
            throw new IllegalArgumentException(
                    "Google user ID is missing"
            );
        }

        // 4. Validate email
        String email = payload.getEmail();

        if (email == null || email.isBlank()) {
            throw new IllegalArgumentException(
                    "Google email is missing"
            );
        }

        // 5. Validate verified email
        if (!Boolean.TRUE.equals(payload.getEmailVerified())) {
            throw new IllegalArgumentException(
                    "Google email is not verified"
            );
        }

        // 6. Extract profile information
        String name = (String) payload.get("name");
        String picture = (String) payload.get("picture");

        return new GoogleUserInfo(
                googleId,
                email,
                name,
                picture
        );
    }

    public record GoogleUserInfo(
            String googleId,
            String email,
            String name,
            String picture
    ) {}
}