package com.example.auth2.clientapp;

import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.core.oidc.user.OidcUser;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
class ProfileController {

    @GetMapping("/")
    public String home() {
        return "Public home — visit /profile to sign in via SSO";
    }

    @GetMapping("/profile")
    public String profile(@AuthenticationPrincipal OidcUser user) {
        return "Logged in via SSO as: " + user.getName();
    }
}