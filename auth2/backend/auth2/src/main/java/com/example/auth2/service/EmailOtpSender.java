package com.example.auth2.service;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.stereotype.Component;

@Component
public class EmailOtpSender {

    private static final Logger log = LoggerFactory.getLogger(EmailOtpSender.class);

    private final JavaMailSender mailSender;
    private final String fromAddress;
    private final long ttlMinutes;

    public EmailOtpSender(
            @Autowired(required = false) JavaMailSender mailSender,
            @Value("${app.mail.from:no-reply@example.com}") String fromAddress,
            @Value("${app.otp.ttl-seconds:300}") long ttlSeconds) {
        this.mailSender = mailSender;
        this.fromAddress = fromAddress;
        this.ttlMinutes = Math.max(1L, ttlSeconds / 60L);
    }

    public void sendEmailOtp(String toEmail, String otpCode) {
        if (mailSender == null) {
            log.warn("JavaMailSender bean not configured; OTP for {} is {}", toEmail, otpCode);
            return;
        }

        SimpleMailMessage message = new SimpleMailMessage();
        message.setFrom(fromAddress);
        message.setTo(toEmail);
        message.setSubject("Your Verification OTP Code");
        message.setText(
                "Your one-time verification code is: " + otpCode + "\n"
                        + "It expires in " + ttlMinutes + " minute(s).\n"
                        + "If you did not request this code, please ignore this email.");

        mailSender.send(message);
        log.info("Dispatched email OTP to {}", toEmail);
    }
}