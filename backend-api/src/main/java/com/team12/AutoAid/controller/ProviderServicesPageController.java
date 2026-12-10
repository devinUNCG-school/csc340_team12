package com.team12.AutoAid.controller;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Comparator;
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
import com.team12.AutoAid.entity.Service;
import com.team12.AutoAid.repository.ServiceRepository;
import com.team12.AutoAid.service.ProviderService;
import com.team12.AutoAid.service.ServiceService;

@Controller
@RequestMapping("/provider-portal/{providerId}/services")
public class ProviderServicesPageController {
private static final List<String> STATUSES = List.of("PUBLISHED", "ARCHIVED");
private final ProviderService providerService;
private final ServiceService serviceService;
private final ServiceRepository serviceRepository;
public ProviderServicesPageController(ProviderService providerService, ServiceService serviceService,
ServiceRepository serviceRepository) {
this.providerService = providerService;
this.serviceService = serviceService;
this.serviceRepository = serviceRepository;
}
@GetMapping
public String listServices(@PathVariable Long providerId, Model model) {
Optional<Provider> provider = providerService.getProviderById(providerId);
if (provider.isEmpty()) {
return notFound(providerId, model);
}
return render(provider.get(), new Service(), "", "", null, model);
}
@PostMapping
public String createService(@PathVariable Long providerId,
@RequestParam(required = false) String name,
@RequestParam(required = false) String category,
@RequestParam(required = false) String description,
@RequestParam(required = false) String price,
@RequestParam(required = false) String durationMinutes,
Model model, RedirectAttributes redirectAttributes) {
Optional<Provider> provider = providerService.getProviderById(providerId);
if (provider.isEmpty()) {
return notFound(providerId, model);
}
Service service = new Service();
service.setName(clean(name));
service.setCategory(clean(category));
service.setDescription(clean(description));
List<String> errors = new ArrayList<>();
if (service.getName() == null || service.getName().isEmpty()) {
errors.add("Please enter a service name.");
}
if (service.getCategory() == null || service.getCategory().isEmpty()) {
errors.add("Please choose a category.");
}
try {
BigDecimal amount = new BigDecimal(clean(price).replace("$", ""));
if (amount.signum() < 0) {
errors.add("Price can't be negative.");
} else {
service.setPrice(amount);
}
} catch (RuntimeException e) {
errors.add("Please enter a price, like 49.99.");
}
if (durationMinutes != null && !durationMinutes.isBlank()) {
try {
int minutes = Integer.parseInt(durationMinutes.trim());
if (minutes <= 0) {
errors.add("Duration must be more than 0 minutes.");
} else {
service.setDurationMinutes(minutes);
}
} catch (NumberFormatException e) {
errors.add("Duration must be a whole number of minutes.");
}
}
if (!errors.isEmpty()) {
return render(provider.get(), service, price, durationMinutes, errors, model);
}
service.setProvider(provider.get());
service.setStatus("PUBLISHED");
serviceService.saveService(service);
redirectAttributes.addFlashAttribute("success", "\"" + service.getName() + "\" is now listed on your profile.");
return "redirect:/provider-portal/" + providerId + "/services";
}
    /** Archive a service (hide it from customers) or publish it again. */
@PostMapping("/{serviceId}/status")
public String changeStatus(@PathVariable Long providerId, @PathVariable Long serviceId,
@RequestParam String status, Model model,
RedirectAttributes redirectAttributes) {
Optional<Service> service = serviceRepository.findById(serviceId)
.filter(s -> s.getProvider() != null && s.getProvider().getId().equals(providerId));
if (service.isEmpty() || !STATUSES.contains(status)) {
model.addAttribute("message", "Service " + serviceId + " was not found for mechanic " + providerId + ".");
return "error";
}
service.get().setStatus(status);
serviceService.saveService(service.get());
redirectAttributes.addFlashAttribute("success", "ARCHIVED".equals(status)
? "\"" + service.get().getName() + "\" is hidden from customers."
: "\"" + service.get().getName() + "\" is listed again.");
return "redirect:/provider-portal/" + providerId + "/services";
}
private String render(Provider provider, Service form, String priceText, String durationText,
List<String> errors, Model model) {
List<Service> services = serviceRepository.findByProviderId(provider.getId()).stream()
.sorted(Comparator.comparing((Service s) -> "ARCHIVED".equalsIgnoreCase(s.getStatus()))
.thenComparing(Service::getName, Comparator.nullsLast(String.CASE_INSENSITIVE_ORDER)))
.toList();
model.addAttribute("provider", provider);
model.addAttribute("services", services);
model.addAttribute("form", form);
model.addAttribute("priceText", priceText == null ? "" : priceText);
model.addAttribute("durationText", durationText == null ? "" : durationText);
if (errors != null) {
model.addAttribute("errors", errors);
}
return "provider/services";
}
private static String clean(String text) {
return text == null ? "" : text.trim();
}
private String notFound(Long providerId, Model model) {
model.addAttribute("message", "Mechanic " + providerId + " was not found.");
return "error";
}
}
