package com.example.auth2.repository;

import com.example.auth2.entity.GoogleUser;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface GoogleUserRepository extends JpaRepository<GoogleUser, Long> {
    Optional<GoogleUser> findByEmail(String email);
    Optional<GoogleUser> findByGoogleSub(String googleSub);
}