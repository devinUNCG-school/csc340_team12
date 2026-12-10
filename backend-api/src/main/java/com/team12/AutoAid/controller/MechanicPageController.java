package com.team12.AutoAid.controller;

import com.team12.AutoAid.entity.Provider;
import com.team12.AutoAid.entity.Review;
import com.team12.AutoAid.service.ProviderService;
import com.team12.AutoAid.service.ReviewService;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;

import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Optional;

@Controller
@RequestMapping("/mechanics")
public class MechanicPageController {

    private static final DateTimeFormatter REVIEW_DATE_FORMAT = DateTimeFormatter.ofPattern("MMM d, yyyy");

    private final ProviderService providerService;
    private final ReviewService reviewService;

    public MechanicPageController(ProviderService providerService, ReviewService reviewService) {
        this.providerService = providerService;
        this.reviewService = reviewService;
    }

    @GetMapping
    public String listMechanics(@RequestParam(required = false) String name,
            @RequestParam(required = false) String specialty,
            Model model) {
        model.addAttribute("providers", providerService.searchProviders(name, specialty));
        model.addAttribute("specialties", providerService.getAllSpecialties());
        // Send the typed values back so the search inputs stay filled in
        model.addAttribute("name", name == null ? "" : name);
        model.addAttribute("specialty", specialty == null ? "" : specialty);
        return "customer/mechanics";
    }

    @GetMapping("/{id}")
    public String showMechanic(@PathVariable Long id, Model model) {
        Optional<Provider> provider = providerService.getProviderById(id);
        if (provider.isEmpty()) {
            model.addAttribute("message", "Mechanic " + id + " was not found.");
            return "error";
        }
        model.addAttribute("provider", provider.get());
        model.addAttribute("services", providerService.getPublishedServices(id));

        List<Review> reviews = reviewService.getReviewsByProvider(id);
        model.addAttribute("reviews", reviews);
        model.addAttribute("averageRating",
                reviews.stream().filter(r -> r.getRating() != null).mapToInt(Review::getRating).average().orElse(0));
        model.addAttribute("reviewDateFmt", REVIEW_DATE_FORMAT);
        return "customer/mechanic-profile";
    }
}
