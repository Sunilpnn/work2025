package com.example.auth2.service;

import com.example.auth2.dto.AuthResponse;
import com.example.auth2.dto.LocalLoginRequest;
import com.example.auth2.dto.RegisterRequest;
import com.example.auth2.entity.AuthProvider;
import com.example.auth2.entity.OtpChallenge.Channel;
import com.example.auth2.entity.User;
import com.example.auth2.repository.UserRepository;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class LocalAuthService {

    private final UserRepository userRepository;
    private final OtpProvider otpProvider;
    private final JwtService jwtService;
    private final PasswordEncoder passwordEncoder;

    public LocalAuthService(
            UserRepository userRepository,
            OtpProvider otpProvider,
            JwtService jwtService,
            PasswordEncoder passwordEncoder) {
        this.userRepository = userRepository;
        this.otpProvider = otpProvider;
        this.jwtService = jwtService;
        this.passwordEncoder = passwordEncoder;
    }

    public void sendRegistrationOtps(String email, String phone) {
        String normalizedEmail = normalizeEmail(email);
        String normalizedPhone = normalizePhone(phone);

        if (userRepository.existsByEmail(normalizedEmail)) {
            throw new IllegalArgumentException("Email is already registered");
        }
        if (userRepository.existsByPhone(normalizedPhone)) {
            throw new IllegalArgumentException("Phone number is already registered");
        }

        otpProvider.sendOtp(normalizedEmail, Channel.EMAIL);
        otpProvider.sendOtp(normalizedPhone, Channel.PHONE);
    }

    public void sendOtp(String destination, Channel channel) {
        String normalized = channel == Channel.EMAIL
                ? normalizeEmail(destination)
                : normalizePhone(destination);
        otpProvider.sendOtp(normalized, channel);
    }

    public boolean verifyOtp(String destination, Channel channel, String otp) {
        String normalized = channel == Channel.EMAIL
                ? normalizeEmail(destination)
                : normalizePhone(destination);
        return otpProvider.verifyOtp(normalized, channel, otp);
    }

    @Transactional
    public AuthResponse register(RegisterRequest request) {
        String normalizedEmail = normalizeEmail(request.email());
        String normalizedPhone = normalizePhone(request.phone());

        if (request.name() == null || request.name().isBlank()) {
            throw new IllegalArgumentException("Name is required");
        }
        if (request.password() == null || request.password().length() < 8) {
            throw new IllegalArgumentException("Password must be at least 8 characters");
        }
        if (userRepository.existsByEmail(normalizedEmail)) {
            throw new IllegalArgumentException("Email is already in use");
        }
        if (userRepository.existsByPhone(normalizedPhone)) {
            throw new IllegalArgumentException("Phone number is already in use");
        }

        boolean emailVerified = otpProvider.verifyOtp(normalizedEmail, Channel.EMAIL, request.emailOtp());
        if (!emailVerified) {
            throw new IllegalArgumentException("Invalid or expired email OTP");
        }

        boolean phoneVerified = otpProvider.verifyOtp(normalizedPhone, Channel.PHONE, request.phoneOtp());
        if (!phoneVerified) {
            throw new IllegalArgumentException("Invalid or expired phone OTP");
        }

        User user = new User();
        user.setName(request.name().trim());
        user.setEmail(normalizedEmail);
        user.setPhone(normalizedPhone);
        user.setPasswordHash(passwordEncoder.encode(request.password()));
        user.setAuthProvider(AuthProvider.LOCAL);
        user.setEmailVerified(true);
        user.setPhoneVerified(true);

        User saved = userRepository.save(user);
        String jwt = jwtService.generateToken(saved);

        return new AuthResponse(
                jwt,
                saved.getId(),
                saved.getEmail(),
                saved.getName(),
                saved.getPicture()
        );
    }

    @Transactional
    public AuthResponse login(LocalLoginRequest request) {
        if (request.identifier() == null || request.identifier().isBlank()) {
            throw new IllegalArgumentException("Email or phone is required");
        }

        String rawIdentifier = request.identifier().trim();
        User user = findByEmailOrPhone(rawIdentifier);

        if (user.getPasswordHash() == null) {
            throw new IllegalArgumentException("Password login is not enabled for this account");
        }
        if (request.password() == null
                || !passwordEncoder.matches(request.password(), user.getPasswordHash())) {
            throw new IllegalArgumentException("Invalid credentials");
        }

        if (request.otp() != null && !request.otp().isBlank()) {
            Channel channel = rawIdentifier.contains("@") ? Channel.EMAIL : Channel.PHONE;
            String normalizedDestination = channel == Channel.EMAIL
                    ? normalizeEmail(rawIdentifier)
                    : normalizePhone(rawIdentifier);

            boolean otpValid = otpProvider.verifyOtp(normalizedDestination, channel, request.otp());
            if (!otpValid) {
                throw new IllegalArgumentException("Invalid or expired OTP");
            }

            if (channel == Channel.EMAIL) {
                user.setEmailVerified(true);
            } else {
                user.setPhoneVerified(true);
            }
            userRepository.save(user);
        }

        String jwt = jwtService.generateToken(user);
        return new AuthResponse(
                jwt,
                user.getId(),
                user.getEmail(),
                user.getName(),
                user.getPicture()
        );
    }

    private User findByEmailOrPhone(String identifier) {
        if (identifier.contains("@")) {
            return userRepository
                    .findByEmail(normalizeEmail(identifier))
                    .orElseThrow(() -> new IllegalArgumentException("User not found"));
        }
        return userRepository
                .findByPhone(normalizePhone(identifier))
                .orElseThrow(() -> new IllegalArgumentException("User not found"));
    }

    private String normalizeEmail(String email) {
        if (email == null || email.isBlank()) {
            throw new IllegalArgumentException("Email is required");
        }
        return email.trim().toLowerCase();
    }

    private String normalizePhone(String phone) {
        if (phone == null || phone.isBlank()) {
            throw new IllegalArgumentException("Phone number is required");
        }
        return phone.trim().replaceAll("[\\s\\-()]", "");
    }
}