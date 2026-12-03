package com.example.auth2.dto;

public record RegisterRequest(
        String name,
        String email,
        String phone,
        String password,
        String emailOtp,
        String phoneOtp
) {
}