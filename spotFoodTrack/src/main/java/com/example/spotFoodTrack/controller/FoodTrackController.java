package com.example.spotFoodTrack.controller;


import com.example.spotFoodTrack.Entity.FoodTrack;
import com.example.spotFoodTrack.service.FoodTrackService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import com.example.spotFoodTrack.dto.FoodTrackDto;
import java.util.List;



@RestController
@RequestMapping("/api/foodTrack")


public class FoodTrackController {

    @Autowired
    private  FoodTrackService ftService;


    @PostMapping
    public FoodTrackDto createFoodTrack(@RequestBody FoodTrackDto foodtrack){


      return  ftService.saveTrack(foodtrack);


    }


@GetMapping("/nearBy")
public List<FoodTrack> distanceWiseFlterTracks(
@RequestParam double longitude,
@RequestParam double latitude,
@RequestParam double distanceMeter
){

return ftService.getNearByTracks(longitude,latitude,distanceMeter);

}





}
