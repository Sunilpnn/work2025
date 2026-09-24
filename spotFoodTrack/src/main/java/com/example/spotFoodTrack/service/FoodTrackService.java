package com.example.spotFoodTrack.service;

import com.example.spotFoodTrack.Entity.FoodTrack;
import com.example.spotFoodTrack.repositary.FoodTrackRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import org.locationtech.jts.geom.Coordinate;
import org.locationtech.jts.geom.GeometryFactory;
import org.locationtech.jts.geom.Point;
import com.example.spotFoodTrack.dto.FoodTrackDto;


import java.util.List;


@Service
public class FoodTrackService {

private final GeometryFactory geometryFactory  = new GeometryFactory();

    @Autowired
    private FoodTrackRepository ftRepository;


public FoodTrackDto saveTrack(FoodTrackDto foodTrackDto){

Point location = geometryFactory.createPoint(new Coordinate(foodTrackDto.getLongitude(),foodTrackDto.getLatitude()));

location.setSRID(4326);

FoodTrack ft = new FoodTrack();

ft.setName(foodTrackDto.getName());
ft.setLocation(location);




        FoodTrack savedTrack = ftRepository.save(ft);

       return new FoodTrackDto(
            savedTrack.getName(),
            savedTrack.getLocation().getX(), // Longitude (X)
            savedTrack.getLocation().getY()  // Latitude (Y)
        );

    }


public List<FoodTrack> getNearByTracks(double longitude,double latitude,double distanceMeter){


return ftRepository.findNearByFoodTracks(longitude,latitude,distanceMeter);




}




}
