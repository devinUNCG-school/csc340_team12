package com.team12.AutoAid.service;

import com.team12.AutoAid.entity.Review;
import com.team12.AutoAid.repository.CustomerRepository;
import com.team12.AutoAid.repository.ProviderRepository;
import com.team12.AutoAid.repository.ReviewRepository;
import org.springframework.stereotype.Service;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;
import com.team12.AutoAid.repository.BookingRepository;

import com.team12.AutoAid.entity.Booking;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@Service
public class ReviewService {

    /** Matches the default length of the comment column. */
    public static final int MAX_COMMENT_LENGTH = 255;

    private final ReviewRepository reviewRepository;
    private final CustomerRepository customerRepository;
    private final ProviderRepository providerRepository;
    private final BookingRepository bookingRepository;

    public ReviewService(ReviewRepository reviewRepository,
                     CustomerRepository customerRepository,
                     ProviderRepository providerRepository,
                     BookingRepository bookingRepository) {
    this.reviewRepository = reviewRepository;
    this.customerRepository = customerRepository;
    this.providerRepository = providerRepository;
    this.bookingRepository = bookingRepository;
}


    public Review createReview(Long customerId, Long providerId, Long bookingId, Review review) {
        var customer = customerRepository.findById(customerId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Customer not found"));
        var provider = providerRepository.findById(providerId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Provider not found"));
        var booking = bookingRepository.findById(bookingId)
            .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Booking not found"));

        if (!booking.getCustomer().getId().equals(customerId)
            || !booking.getProvider().getId().equals(providerId)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                "Booking does not match this customer and provider");
        }

        review.setId(null);
        review.setCustomer(customer);
        review.setProvider(provider);
        review.setBookingId(bookingId);
        return reviewRepository.save(review);
    }

    public List<Review> getReviewsByProvider(Long providerId) {
        return reviewRepository.findByProviderIdOrderByCreatedAtDesc(providerId);
    }

    public List<Review> getReviewsByCustomer(Long customerId) {
        return reviewRepository.findByCustomerIdOrderByCreatedAtDesc(customerId);
    }

    /** The review left on one booking, if any. */
    public Optional<Review> getReviewForBooking(Long bookingId) {
        return reviewRepository.findByBookingId(bookingId);
    }

    /** A customer's reviews keyed by booking id (as text, so the template can look them up). */
    public Map<String, Review> getReviewsByBookingForCustomer(Long customerId) {
        Map<String, Review> byBooking = new HashMap<>();
        for (Review r : reviewRepository.findByCustomerIdOrderByCreatedAtDesc(customerId)) {
            if (r.getBookingId() != null) {
                byBooking.put(r.getBookingId().toString(), r);
            }
        }
        return byBooking;
    }

    /**
     * Customer reviews one of their own bookings from the website.
     * Throws ResponseStatusException(NOT_FOUND) if the booking isn't theirs, and
     * IllegalArgumentException with a user-friendly message for anything else.
     */
    public Review submitReviewForBooking(Long customerId, Long bookingId, Integer rating, String comment) {
        Booking booking = getReviewableBooking(customerId, bookingId);
        if (rating == null || rating < 1 || rating > 5) {
            throw new IllegalArgumentException("Please choose a rating from 1 to 5 stars.");
        }
        String text = comment == null ? "" : comment.trim();
        if (text.length() > MAX_COMMENT_LENGTH) {
            throw new IllegalArgumentException("Please keep your comment under " + MAX_COMMENT_LENGTH + " characters.");
        }

        Review review = new Review();
        review.setRating(rating);
        review.setComment(text.isEmpty() ? null : text);
        review.setCustomer(booking.getCustomer());
        review.setProvider(booking.getProvider());
        review.setBookingId(bookingId);
        return reviewRepository.save(review);
    }

    /**
     * The booking a customer is about to review, after checking they're allowed to:
     * it must be theirs, not cancelled, and not already reviewed.
     */
    public Booking getReviewableBooking(Long customerId, Long bookingId) {
        Booking booking = bookingRepository.findById(bookingId)
                .filter(b -> b.getCustomer() != null && b.getCustomer().getId().equals(customerId))
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Booking not found"));
        if ("CANCELLED".equalsIgnoreCase(booking.getStatus())) {
            throw new IllegalArgumentException("You can't review a cancelled booking.");
        }
        if (booking.getProvider() == null) {
            throw new IllegalArgumentException("This booking has no mechanic to review.");
        }
        if (reviewRepository.findByBookingId(bookingId).isPresent()) {
            throw new IllegalArgumentException("You already reviewed this booking.");
        }
        return booking;
    }

    public Review replyToReview(Long reviewId, String replyText) {
        Review review = reviewRepository.findById(reviewId)
               .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Review not found"));   
        review.setProviderReply(replyText);
        return reviewRepository.save(review);
    }
}
