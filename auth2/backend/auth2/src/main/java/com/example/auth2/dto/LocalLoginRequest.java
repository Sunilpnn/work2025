package com.example.auth2.dto;

public record LocalLoginRequest(
        String identifier,
        String password,
        String otp
) {
}