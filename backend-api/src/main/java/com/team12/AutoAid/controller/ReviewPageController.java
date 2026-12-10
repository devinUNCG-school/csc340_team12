package com.team12.AutoAid.controller;

import java.time.format.DateTimeFormatter;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.team12.AutoAid.entity.Booking;
import com.team12.AutoAid.service.CustomerService;
import com.team12.AutoAid.service.ReviewService;

/**
 * US-4: customer writes a review for one of their bookings.
 * Like the booking pages, routes sit under /customers/{customerId} because there is no login yet.
 * The REST API for reviews stays in ReviewController.
 */
@Controller
@RequestMapping("/customers/{customerId}/bookings/{bookingId}/review")
public class ReviewPageController {

    private static final DateTimeFormatter DISPLAY_FORMAT = DateTimeFormatter.ofPattern("EEE, MMM d, yyyy 'at' h:mm a");

    private final ReviewService reviewService;
    private final CustomerService customerService;

    public ReviewPageController(ReviewService reviewService, CustomerService customerService) {
        this.reviewService = reviewService;
        this.customerService = customerService;
    }

    @GetMapping
    public String showReviewForm(@PathVariable Long customerId, @PathVariable Long bookingId,
                                 Model model, RedirectAttributes redirectAttributes) {
        Booking booking;
        try {
            model.addAttribute("customer", customerService.getCustomerById(customerId));
            booking = reviewService.getReviewableBooking(customerId, bookingId);
        } catch (ResponseStatusException e) {
            return notFound(customerId, bookingId, model);
        } catch (IllegalArgumentException e) {
            redirectAttributes.addFlashAttribute("error", e.getMessage());
            return "redirect:/customers/" + customerId + "/bookings";
        }
        model.addAttribute("booking", booking);
        model.addAttribute("dateFmt", DISPLAY_FORMAT);
        model.addAttribute("maxComment", ReviewService.MAX_COMMENT_LENGTH);
        return "customer/review";
    }

    @PostMapping
    public String submitReview(@PathVariable Long customerId, @PathVariable Long bookingId,
                               @RequestParam(required = false) Integer rating,
                               @RequestParam(required = false) String comment,
                               Model model, RedirectAttributes redirectAttributes) {
        try {
            reviewService.submitReviewForBooking(customerId, bookingId, rating, comment);
        } catch (ResponseStatusException e) {
            return notFound(customerId, bookingId, model);
        } catch (IllegalArgumentException e) {
            // Show the form again with the message, keeping what they typed.
            // If the booking itself can't be reviewed, showReviewForm redirects with its own message.
            String page = showReviewForm(customerId, bookingId, model, redirectAttributes);
            if (page.startsWith("redirect:")) {
                return page;
            }
            model.addAttribute("error", e.getMessage());
            model.addAttribute("rating", rating);
            model.addAttribute("comment", comment == null ? "" : comment);
            return page;
        }
        redirectAttributes.addFlashAttribute("success", "Thanks! Your review was posted on the mechanic's profile.");
        return "redirect:/customers/" + customerId + "/bookings";
    }

    private String notFound(Long customerId, Long bookingId, Model model) {
        model.addAttribute("message", "Booking " + bookingId + " was not found for customer " + customerId + ".");
        return "error";
    }
}
