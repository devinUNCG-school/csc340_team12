package com.team12.AutoAid.controller;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Optional;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import com.team12.AutoAid.entity.Provider;
import com.team12.AutoAid.entity.Review;
import com.team12.AutoAid.service.ProviderService;
import com.team12.AutoAid.service.ReviewService;

@Controller
@RequestMapping("/provider-portal/{providerId}/reviews")
public class ProviderReviewsPageController {
    /** Matches the default length of the provider_reply column. */
private static final int MAX_REPLY_LENGTH = 255;
private static final DateTimeFormatter DATE_FORMAT = DateTimeFormatter.ofPattern("MMM d, yyyy");
private final ProviderService providerService;
private final ReviewService reviewService;
public ProviderReviewsPageController(ProviderService providerService, ReviewService reviewService) {
this.providerService = providerService;
this.reviewService = reviewService;
}
@GetMapping
public String listReviews(@PathVariable Long providerId, Model model) {
Optional<Provider> provider = providerService.getProviderById(providerId);
if (provider.isEmpty()) {
model.addAttribute("message", "Mechanic " + providerId + " was not found.");
return "error";
}
List<Review> reviews = reviewService.getReviewsByProvider(providerId);
model.addAttribute("provider", provider.get());
model.addAttribute("reviews", reviews);
model.addAttribute("averageRating",
reviews.stream().filter(r -> r.getRating() != null).mapToInt(Review::getRating).average().orElse(0));
model.addAttribute("unanswered",
reviews.stream().filter(r -> r.getProviderReply() == null || r.getProviderReply().isBlank()).count());
model.addAttribute("dateFmt", DATE_FORMAT);
model.addAttribute("maxReply", MAX_REPLY_LENGTH);
return "provider/reviews";
}
@PostMapping("/{reviewId}/reply")
public String reply(@PathVariable Long providerId, @PathVariable Long reviewId,
@RequestParam(required = false) String reply,
Model model, RedirectAttributes redirectAttributes) {
boolean ownReview = reviewService.getReviewsByProvider(providerId).stream()
.anyMatch(r -> r.getId().equals(reviewId));
if (!ownReview) {
model.addAttribute("message", "Review " + reviewId + " was not found for mechanic " + providerId + ".");
return "error";
}
String text = reply == null ? "" : reply.trim();
if (text.isEmpty()) {
redirectAttributes.addFlashAttribute("error", "Please write a reply before posting.");
} else if (text.length() > MAX_REPLY_LENGTH) {
redirectAttributes.addFlashAttribute("error", "Please keep your reply under " + MAX_REPLY_LENGTH + " characters.");
} else {
reviewService.replyToReview(reviewId, text);
redirectAttributes.addFlashAttribute("success", "Reply posted. Customers can see it on your profile.");
}
return "redirect:/provider-portal/" + providerId + "/reviews";
}
}
