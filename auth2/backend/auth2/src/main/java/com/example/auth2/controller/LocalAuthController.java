package com.example.auth2.controller;

import com.example.auth2.dto.AuthResponse;
import com.example.auth2.dto.LocalLoginRequest;
import com.example.auth2.dto.RegisterRequest;
import com.example.auth2.dto.SendOtpRequest;
import com.example.auth2.dto.VerifyOtpRequest;
import com.example.auth2.service.LocalAuthService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/auth/local")
public class LocalAuthController {

    private final LocalAuthService localAuthService;

    public LocalAuthController(LocalAuthService localAuthService) {
        this.localAuthService = localAuthService;
    }

    public record OtpActionResponse(
            boolean success,
            boolean verified,
            String message
    ) {
    }

    @PostMapping("/send-otp")
    public ResponseEntity<OtpActionResponse> sendOtp(@RequestBody SendOtpRequest request) {
        localAuthService.sendOtp(request.destination(), request.channel());
        return ResponseEntity.ok(new OtpActionResponse(true, false, "OTP sent successfully"));
    }

    @PostMapping("/verify-otp")
    public ResponseEntity<OtpActionResponse> verifyOtp(@RequestBody VerifyOtpRequest request) {
        boolean verified = localAuthService.verifyOtp(
                request.destination(),
                request.channel(),
                request.otp()
        );

        if (!verified) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                    .body(new OtpActionResponse(false, false, "Invalid or expired OTP"));
        }

        return ResponseEntity.ok(new OtpActionResponse(true, true, "OTP verified successfully"));
    }

    @PostMapping("/register")
    public ResponseEntity<AuthResponse> register(@RequestBody RegisterRequest request) {
        AuthResponse response = localAuthService.register(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @PostMapping("/login")
    public ResponseEntity<AuthResponse> login(@RequestBody LocalLoginRequest request) {
        AuthResponse response = localAuthService.login(request);
        return ResponseEntity.ok(response);
    }
}