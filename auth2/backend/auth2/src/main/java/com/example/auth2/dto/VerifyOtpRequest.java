package com.example.auth2.dto;

import com.example.auth2.entity.OtpChallenge.Channel;

public record VerifyOtpRequest(
        String destination,
        Channel channel,
        String otp
) {
}