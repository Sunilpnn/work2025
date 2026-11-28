package com.example.auth2.clientapp;

import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.client.OAuth2AuthorizedClient;
import org.springframework.security.oauth2.client.annotation.RegisteredOAuth2AuthorizedClient;
import org.springframework.security.oauth2.core.oidc.user.OidcUser;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
public class SsoSessionController {

    @GetMapping("/sso-details")
    public Map<String, Object> ssoDetails(
            @AuthenticationPrincipal OidcUser oidcUser,
            @RegisteredOAuth2AuthorizedClient("my-client") OAuth2AuthorizedClient authorizedClient) {

        return Map.of(
            "username", oidcUser.getName(),
            "claims", oidcUser.getClaims(),
            "accessTokenValue", authorizedClient.getAccessToken().getTokenValue(),
            "accessTokenExpiresAt", authorizedClient.getAccessToken().getExpiresAt()
        );
    }
}