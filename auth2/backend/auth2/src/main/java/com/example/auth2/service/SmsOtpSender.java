package com.example.auth2.service;

import java.net.URI;
import java.nio.charset.StandardCharsets;
import java.util.Base64;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.util.LinkedMultiValueMap;
import org.springframework.util.MultiValueMap;
import org.springframework.web.client.RestClient;

@Component
public class SmsOtpSender {

    private static final Logger log = LoggerFactory.getLogger(SmsOtpSender.class);

    private final boolean enabled;
    private final String senderId;
    private final long ttlMinutes;
    private final String accountSid;
    private final String authToken;
    private final String fromNumber;
    private final RestClient restClient;

    public SmsOtpSender(
            @Value("${app.sms.enabled:false}") boolean enabled,
            @Value("${app.sms.sender-id:AUTH2}") String senderId,
            @Value("${app.otp.ttl-seconds:300}") long ttlSeconds,
            @Value("${app.sms.twilio.account-sid:}") String accountSid,
            @Value("${app.sms.twilio.auth-token:}") String authToken,
            @Value("${app.sms.twilio.from-number:}") String fromNumber) {
        this.enabled = enabled;
        this.senderId = senderId;
        this.ttlMinutes = Math.max(1L, ttlSeconds / 60L);
        this.accountSid = accountSid;
        this.authToken = authToken;
        this.fromNumber = fromNumber;
        this.restClient = RestClient.create();
    }

    public void sendSmsOtp(String phoneNumber, String otpCode) {
        String body = buildMessage(otpCode);

        if (!enabled) {
            log.warn("SMS provider disabled; OTP for {} is {} (message: {})", phoneNumber, otpCode, body);
            return;
        }

        if (accountSid.isBlank() || authToken.isBlank() || fromNumber.isBlank()) {
            log.warn("SMS credentials missing; OTP for {} is {} (message: {})", phoneNumber, otpCode, body);
            return;
        }

        String basicAuth = Base64.getEncoder()
                .encodeToString((accountSid + ":" + authToken).getBytes(StandardCharsets.UTF_8));

        MultiValueMap<String, String> formData = new LinkedMultiValueMap<>();
        formData.add("To", phoneNumber);
        formData.add("From", fromNumber);
        formData.add("Body", body);

        URI twilioMessagesUri = URI.create(
                "https://api.twilio.com/2010-04-01/Accounts/" + accountSid + "/Messages.json"
        );

        restClient.post()
                .uri(twilioMessagesUri)
                .header(HttpHeaders.AUTHORIZATION, "Basic " + basicAuth)
                .contentType(MediaType.APPLICATION_FORM_URLENCODED)
                .body(formData)
                .retrieve()
                .toBodilessEntity();

        log.info("Dispatched SMS OTP via sender [{}] to {}", senderId, phoneNumber);
    }

    private String buildMessage(String otpCode) {
        return "Your verification OTP is " + otpCode
                + ". Valid for " + ttlMinutes + " minute(s). Do not share it.";
    }
}