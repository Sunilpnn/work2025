package com.example.auth2.repository;

import com.example.auth2.entity.OtpChallenge;
import com.example.auth2.entity.OtpChallenge.Channel;
import java.time.Instant;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface OtpChallengeRepository extends JpaRepository<OtpChallenge, Long> {

    Optional<OtpChallenge> findTopByDestinationAndChannelAndConsumedFalseOrderByCreatedAtDesc(
            String destination,
            Channel channel);

    long deleteByExpiresAtBefore(Instant cutoff);
}