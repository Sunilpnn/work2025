package com.example.auth2.service;

import com.example.auth2.entity.OtpChallenge;
import com.example.auth2.entity.OtpChallenge.Channel;
import com.example.auth2.repository.OtpChallengeRepository;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.time.Instant;
import java.util.HexFormat;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class OtpProvider {

    private static final SecureRandom SECURE_RANDOM = new SecureRandom();

    private final OtpChallengeRepository otpChallengeRepository;
    private final EmailOtpSender emailOtpSender;
    private final SmsOtpSender smsOtpSender;
    private final String otpPepper;
    private final long ttlSeconds;
    private final int maxAttempts;

    public OtpProvider(
            OtpChallengeRepository otpChallengeRepository,
            EmailOtpSender emailOtpSender,
            SmsOtpSender smsOtpSender,
            @Value("${app.otp.pepper:change-this-otp-pepper}") String otpPepper,
            @Value("${app.otp.ttl-seconds:300}") long ttlSeconds,
            @Value("${app.otp.max-attempts:5}") int maxAttempts) {
        this.otpChallengeRepository = otpChallengeRepository;
        this.emailOtpSender = emailOtpSender;
        this.smsOtpSender = smsOtpSender;
        this.otpPepper = otpPepper;
        this.ttlSeconds = ttlSeconds;
        this.maxAttempts = maxAttempts;
    }

    @Transactional
    public void sendOtp(String destination, Channel channel) {
        String normalized = normalizeDestination(destination, channel);
        String rawOtp = generateSixDigitOtp();

        otpChallengeRepository
                .findTopByDestinationAndChannelAndConsumedFalseOrderByCreatedAtDesc(normalized, channel)
                .ifPresent(existing -> {
                    existing.setConsumed(true);
                    otpChallengeRepository.save(existing);
                });

        OtpChallenge challenge = new OtpChallenge();
        challenge.setDestination(normalized);
        challenge.setChannel(channel);
        challenge.setOtpHash(hashOtp(normalized, channel, rawOtp));
        challenge.setExpiresAt(Instant.now().plusSeconds(ttlSeconds));
        challenge.setMaxAttempts(maxAttempts);
        challenge.setAttempts(0);
        challenge.setConsumed(false);

        otpChallengeRepository.save(challenge);

        if (channel == Channel.EMAIL) {
            emailOtpSender.sendEmailOtp(normalized, rawOtp);
        } else {
            smsOtpSender.sendSmsOtp(normalized, rawOtp);
        }
    }

    @Transactional
    public boolean verifyOtp(String destination, Channel channel, String submittedOtp) {
        if (submittedOtp == null || submittedOtp.isBlank()) {
            return false;
        }

        String normalized = normalizeDestination(destination, channel);

        OtpChallenge challenge = otpChallengeRepository
                .findTopByDestinationAndChannelAndConsumedFalseOrderByCreatedAtDesc(normalized, channel)
                .orElse(null);

        if (challenge == null || challenge.isExpired() || challenge.isMaxAttemptsReached()) {
            return false;
        }

        challenge.incrementAttempts();

        String expectedHash = challenge.getOtpHash();
        String actualHash = hashOtp(normalized, channel, submittedOtp);

        boolean matches = MessageDigest.isEqual(
                expectedHash.getBytes(StandardCharsets.UTF_8),
                actualHash.getBytes(StandardCharsets.UTF_8));

        if (!matches) {
            otpChallengeRepository.save(challenge);
            return false;
        }

        challenge.setConsumed(true);
        otpChallengeRepository.save(challenge);
        return true;
    }

    private String generateSixDigitOtp() {
        int code = SECURE_RANDOM.nextInt(1_000_000);
        return String.format("%06d", code);
    }

    private String normalizeDestination(String destination, Channel channel) {
        if (destination == null || destination.isBlank()) {
            throw new IllegalArgumentException("OTP destination is required");
        }
        String trimmed = destination.trim();
        return channel == Channel.EMAIL ? trimmed.toLowerCase() : trimmed.replaceAll("[\\s\\-()]", "");
    }

    private String hashOtp(String destination, Channel channel, String rawOtp) {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            String payload = destination + ":" + channel.name() + ":" + rawOtp.trim() + ":" + otpPepper;
            byte[] hashed = digest.digest(payload.getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(hashed);
        } catch (Exception ex) {
            throw new IllegalStateException("Failed to hash OTP", ex);
        }
    }
}