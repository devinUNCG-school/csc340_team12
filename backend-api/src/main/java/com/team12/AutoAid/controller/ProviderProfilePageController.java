package com.team12.AutoAid.controller;
import java.util.ArrayList;
import java.util.Arrays;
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
import com.team12.AutoAid.service.ProviderService;

@Controller
@RequestMapping("/provider-portal")
public class ProviderProfilePageController {
private static final String EMAIL_PATTERN = "^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$";
private final ProviderService providerService;
public ProviderProfilePageController(ProviderService providerService) {
this.providerService = providerService;
}
@GetMapping
public String portalHome() {
return "redirect:/provider-portal/new";
}
    /** Register as a mechanic, or choose an existing mechanic account. */
@GetMapping("/new")
public String showRegisterForm(Model model) {
return renderForm(new Provider(), "", "", null, true, model);
}
@PostMapping
public String register(@RequestParam(required = false) String name,
@RequestParam(required = false) String email,
@RequestParam(required = false) String password,
@RequestParam(required = false) String phoneNumber,
@RequestParam(required = false) String profession,
@RequestParam(required = false) String specialties,
@RequestParam(required = false) String certifications,
Model model, RedirectAttributes redirectAttributes) {
Provider provider = new Provider();
provider.setName(clean(name));
provider.setEmail(clean(email));
provider.setPassword(password == null ? "" : password);
provider.setPhoneNumber(clean(phoneNumber));
provider.setProfession(clean(profession));
provider.setSpecialties(splitList(specialties));
provider.setCertifications(splitList(certifications));
List<String> errors = validate(provider, true);
if (errors.isEmpty()) {
try {
Provider saved = providerService.registerProvider(provider);
redirectAttributes.addFlashAttribute("success", "Welcome to AutoAid! Your mechanic profile is live.");
return "redirect:/provider-portal/" + saved.getId() + "/profile";
} catch (IllegalArgumentException e) {
errors.add(e.getMessage());
}
}
provider.setPassword(null);
return renderForm(provider, specialties, certifications, errors, true, model);
}
    /** Edit profile form. */
@GetMapping("/{providerId}/profile")
public String showProfile(@PathVariable Long providerId, Model model) {
Optional<Provider> provider = providerService.getProviderById(providerId);
if (provider.isEmpty()) {
return notFound(providerId, model);
}
Provider p = provider.get();
return renderForm(p, String.join(", ", p.getSpecialties()), String.join(", ", p.getCertifications()),
null, false, model);
}
@PostMapping("/{providerId}/profile")
public String updateProfile(@PathVariable Long providerId,
@RequestParam(required = false) String name,
@RequestParam(required = false) String phoneNumber,
@RequestParam(required = false) String profession,
@RequestParam(required = false) String specialties,
@RequestParam(required = false) String certifications,
Model model, RedirectAttributes redirectAttributes) {
Optional<Provider> existing = providerService.getProviderById(providerId);
if (existing.isEmpty()) {
return notFound(providerId, model);
}
Provider changes = new Provider();
changes.setName(clean(name));
changes.setPhoneNumber(clean(phoneNumber));
changes.setProfession(clean(profession));
changes.setSpecialties(splitList(specialties));
changes.setCertifications(splitList(certifications));
List<String> errors = validate(changes, false);
if (!errors.isEmpty()) {
// Show what they typed, but keep the saved email (it can't be changed here)
changes.setId(providerId);
changes.setEmail(existing.get().getEmail());
return renderForm(changes, specialties, certifications, errors, false, model);
}
providerService.updateProvider(providerId, changes);
redirectAttributes.addFlashAttribute("success", "Profile updated.");
return "redirect:/provider-portal/" + providerId + "/profile";
}
private String renderForm(Provider provider, String specialties, String certifications,
List<String> errors, boolean isNew, Model model) {
model.addAttribute("provider", provider);
model.addAttribute("specialtiesText", specialties == null ? "" : specialties);
model.addAttribute("certificationsText", certifications == null ? "" : certifications);
model.addAttribute("isNew", isNew);
if (isNew) {
List<Provider> accounts = providerService.getAllProviders(null);
model.addAttribute("accounts", accounts);
}
if (errors != null && !errors.isEmpty()) {
model.addAttribute("errors", errors);
}
return "provider/profile-form";
}
private List<String> validate(Provider p, boolean isNew) {
List<String> errors = new ArrayList<>();
if (p.getName() == null || p.getName().isEmpty()) {
errors.add("Please enter your name or business name.");
}
if (isNew) {
if (p.getEmail() == null || !p.getEmail().matches(EMAIL_PATTERN)) {
errors.add("Please enter a valid email address.");
}
if (p.getPassword() == null || p.getPassword().length() < 6) {
errors.add("Password must be at least 6 characters.");
}
}
if (p.getProfession() == null || p.getProfession().isEmpty()) {
errors.add("Please choose your profession.");
}
if (p.getSpecialties().isEmpty()) {
errors.add("Please list at least one specialty so customers can find you.");
}
return errors;
}
    /** "Brakes, Oil Change , ,Battery" -> [Brakes, Oil Change, Battery] */
private static List<String> splitList(String text) {
if (text == null || text.isBlank()) {
return new ArrayList<>();
}
return new ArrayList<>(Arrays.stream(text.split(","))
.map(String::trim)
.filter(s -> !s.isEmpty())
.distinct()
.toList());
}
private static String clean(String text) {
return text == null ? null : text.trim();
}
private String notFound(Long providerId, Model model) {
model.addAttribute("message", "Mechanic " + providerId + " was not found.");
return "error";
}
}
