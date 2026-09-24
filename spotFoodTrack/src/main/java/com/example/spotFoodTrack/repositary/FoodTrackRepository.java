package com.example.spotFoodTrack.repositary;


import com.example.spotFoodTrack.Entity.FoodTrack;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

@Repository
public interface FoodTrackRepository extends JpaRepository<FoodTrack,Long> {



@Query(value = "SELECT * FROM food_track WHERE ST_DWithin(location::geography, ST_SetSRID(ST_MakePoint(:longitude, :latitude), 4326)::geography, :distanceInMeters)", nativeQuery = true)
public List<FoodTrack> findNearByFoodTracks(
@Param("longitude") double longitude,
@Param("latitude") double latitude,
@Param("distanceInMeters") double distanceInMeters

);


}
