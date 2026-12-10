package com.team12.AutoAid.controller;
import java.time.format.DateTimeFormatter;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import com.team12.AutoAid.entity.Booking;
import com.team12.AutoAid.entity.Customer;
import com.team12.AutoAid.entity.Provider;
import com.team12.AutoAid.entity.Review;
import com.team12.AutoAid.repository.BookingRepository;
import com.team12.AutoAid.service.BookingService;
import com.team12.AutoAid.service.ProviderService;
import com.team12.AutoAid.service.ReviewService;

@Controller
@RequestMapping("/provider-portal/{providerId}")
public class ProviderDashboardController {
private static final DateTimeFormatter DISPLAY_FORMAT = DateTimeFormatter.ofPattern("EEE, MMM d 'at' h:mm a");
    /** Status a provider can move a booking to, from the status it must be in now. */
private static final Map<String, List<String>> ALLOWED_CHANGES = Map.of(
"CONFIRMED", List.of("PENDING"),
"COMPLETED", List.of("PENDING", "CONFIRMED"));
private final ProviderService providerService;
private final ReviewService reviewService;
private final BookingRepository bookingRepository;
public ProviderDashboardController(ProviderService providerService, ReviewService reviewService,
BookingRepository bookingRepository) {
this.providerService = providerService;
this.reviewService = reviewService;
this.bookingRepository = bookingRepository;
}
@GetMapping
public String dashboard(@PathVariable Long providerId, Model model) {
Optional<Provider> provider = providerService.getProviderById(providerId);
if (provider.isEmpty()) {
model.addAttribute("message", "Mechanic " + providerId + " was not found.");
return "error";
}
List<Booking> bookings = bookingsFor(providerId).stream()
.sorted(Comparator.comparing(Booking::getScheduledTime, Comparator.nullsLast(Comparator.naturalOrder())))
.toList();
List<Review> reviews = reviewService.getReviewsByProvider(providerId);
Map<String, Long> byStatus = bookings.stream()
.collect(Collectors.groupingBy(b -> status(b), Collectors.counting()));
List<Booking> active = bookings.stream().filter(b -> !status(b).equals("CANCELLED")).toList();
// Customers: how many, and how many came back more than once
Map<Long, Long> bookingsPerCustomer = active.stream()
.filter(b -> b.getCustomer() != null)
.collect(Collectors.groupingBy(b -> b.getCustomer().getId(), Collectors.counting()));
model.addAttribute("provider", provider.get());
model.addAttribute("bookings", bookings);
model.addAttribute("totalBookings", bookings.size());
model.addAttribute("pending", byStatus.getOrDefault("PENDING", 0L));
model.addAttribute("confirmed", byStatus.getOrDefault("CONFIRMED", 0L));
model.addAttribute("completed", byStatus.getOrDefault("COMPLETED", 0L));
model.addAttribute("cancelled", byStatus.getOrDefault("CANCELLED", 0L));
model.addAttribute("customerCount", bookingsPerCustomer.size());
model.addAttribute("repeatCustomers", bookingsPerCustomer.values().stream().filter(n -> n > 1).count());
model.addAttribute("recurring", active.stream()
.filter(b -> b.getFrequency() != null && !b.getFrequency().equals("ONE_TIME")).count());
model.addAttribute("topServices", countTop(active, b -> b.getService() == null ? null : b.getService().getName()));
model.addAttribute("topVehicles", countTop(active, b -> vehicle(b.getCustomer())));
model.addAttribute("reviewCount", reviews.size());
model.addAttribute("averageRating",
reviews.stream().filter(r -> r.getRating() != null).mapToInt(Review::getRating).average().orElse(0));
model.addAttribute("frequencies", BookingService.FREQUENCIES);
model.addAttribute("dateFmt", DISPLAY_FORMAT);
return "provider/portal-dashboard";
}
    /** Provider confirms a pending booking or marks it completed. */
@PostMapping("/bookings/{bookingId}/status")
public String changeBookingStatus(@PathVariable Long providerId, @PathVariable Long bookingId,
@RequestParam String status, Model model,
RedirectAttributes redirectAttributes) {
Optional<Booking> booking = bookingRepository.findById(bookingId)
.filter(b -> b.getProvider() != null && b.getProvider().getId().equals(providerId));
if (booking.isEmpty()) {
model.addAttribute("message", "Booking " + bookingId + " was not found for mechanic " + providerId + ".");
return "error";
}
Booking b = booking.get();
List<String> allowedFrom = ALLOWED_CHANGES.get(status);
if (allowedFrom == null || !allowedFrom.contains(status(b))) {
redirectAttributes.addFlashAttribute("error", "This booking is " + status(b).toLowerCase() + " and can't be changed to that.");
} else {
b.setStatus(status);
bookingRepository.save(b);
redirectAttributes.addFlashAttribute("success", "Booking marked " + status.toLowerCase() + ".");
}
return "redirect:/provider-portal/" + providerId;
}
private List<Booking> bookingsFor(Long providerId) {
return bookingRepository.findAll().stream()
.filter(b -> b.getProvider() != null && b.getProvider().getId().equals(providerId))
.toList();
}
private static String status(Booking b) {
return b.getStatus() == null ? "PENDING" : b.getStatus().toUpperCase();
}
    /** "2018 Honda Civic" from the customer's vehicle fields, or null if none are filled in. */
private static String vehicle(Customer c) {
if (c == null) {
return null;
}
String text = ((c.getVehicleYear() == null ? "" : c.getVehicleYear() + " ")
                + (c.getVehicleMake() == null ? "" : c.getVehicleMake() + " ")
                + (c.getVehicleModel() == null ? "" : c.getVehicleModel())).trim();
return text.isEmpty() ? null : text;
}
    /** The 3 most common values, most common first, as label -> count. */
private static Map<String, Long> countTop(List<Booking> bookings, Function<Booking, String> key) {
return bookings.stream()
.map(key)
.filter(k -> k != null && !k.isBlank())
.collect(Collectors.groupingBy(Function.identity(), Collectors.counting()))
.entrySet().stream()
.sorted(Map.Entry.<String, Long>comparingByValue().reversed())
.limit(3)
.collect(Collectors.toMap(Map.Entry::getKey, Map.Entry::getValue, (a, b) -> a, LinkedHashMap::new));
}
}
