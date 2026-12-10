**Project Name:** AutoAid Mechanics \
**Version:** 1.0 \
**Date:** 2026-12-10 \
**Purpose:** Requirements test plan for the AutoAid Mechanics application

**Live app:** https://csc340-team12.onrender.com (free tier: the first request can take up to a minute while the server wakes up)

## Actors

- Provider P: Mobile mechanic, detailer, or body/paint specialist who offers automotive services
- Customer C: Driver who needs maintenance, repair, or detailing for their vehicle
- Service S: An automotive service published by a Provider (e.g. Oil Change, Brake Repair, Full Detail)
- Booking B: A scheduled appointment connecting a Customer's vehicle issue to a Provider's Service
- Review R: A Customer's rating (1–5) and comment on a Booking, with an optional Provider reply

## Use Cases

#### 1. Provider: US-5 — Create and update provider profile, US-6 — Define services and pricing

1. Provider P1 opens the home page, selects **I'm a Mechanic**, and creates a profile with name, email, password, phone number, profession ("Mobile Mechanic"), specialties ("Brakes", "Oil Change") and certifications ("ASE Certified"), then selects **Create My Profile**.
2. On **My Mechanic Profile**, P1 adds the specialty "Battery" and selects **Save Changes**.
3. On **My Services**, P1 adds service S1 "Oil Change" with category, description, price ($49.99) and duration, and selects **Add Service**.
4. P1 adds a second service S2 "Brake Inspection" ($79.99). Both services now show on P1's public profile.
5. P1 returns to the home page.

#### 2. Customer: US-1 — Create and manage customer profile

1. Customer C1 opens the home page and selects **Sign up** to register.
2. C1 enters name, email, phone number and vehicle information (make "Honda", model "Civic", year 2018).
3. C1 submits the form and is taken to their profile, which shows the vehicle information.
4. C1 edits their profile to add engine type ("4-cylinder") and color ("Silver"), saves, and sees the "Profile updated" message.
5. C1 exits.

#### 3. Customer: US-2 — Search for providers

1. Customer C1 selects **Find Mechanics**.
2. C1 searches by name or issue (e.g. "brakes") and sees only matching providers.
3. C1 filters by the specialty "Oil Change" and sees P1 in the results.
4. C1 selects P1 to view their profile, specialties, certifications, services S1 and S2, and reviews.

#### 4. Customer: US-3 — Book a service session, US-4 — Write a review after a session

1. Customer C2 registers for the first time and creates a profile with their vehicle information.
2. C2 goes to **My Requests** and selects **+ Book a Service**.
3. C2 chooses service S1 from P1, picks a date and time, enters an issue description ("Oil change light is on"), chooses **One-time service**, and submits.
4. Booking B1 appears under **My Requests** with status **Pending**.
5. C2 books a second service S2 as a **Monthly** recurring checkup, then cancels it; it shows as **Cancelled**.
6. After the session, C2 selects **Write a Review** on B1, gives 5 stars and the comment "Fast and friendly, fixed it in my driveway," and submits.
7. Review R1 is saved: B1 shows the rating under **My Requests**, and R1 is visible to other customers on P1's profile.
8. C2 cannot write a second review for B1, and cannot review the cancelled booking.

#### 5. Provider: US-7 — Respond to reviews

1. Provider P1 opens **I'm a Mechanic**, picks their account under "Already a mechanic on AutoAid?", and opens **Reviews**.
2. P1 finds review R1 under "Waiting for a reply", enters "Thanks for choosing AutoAid!" and selects **Post Reply**.
3. The reply is saved and appears under R1 on P1's public profile.

#### 6. Provider: US-8 — View customer statistics

1. Provider P1 opens their account from **I'm a Mechanic** and lands on the **Dashboard**.
2. P1 views their customers' bookings: customer name, vehicle, service, scheduled time, issue description and status.
3. P1 views totals: total bookings, pending, confirmed, completed and cancelled bookings, number of customers, recurring checkups, most-booked services, customer vehicles and average rating.
4. P1 selects **Confirm** on booking B1, then **Mark completed**; C2 now sees B1 as **Completed** under **My Requests**.
5. P1 returns to the home page.

## CROSS-CUTTING TEST SCENARIOS (Non-Functional Requirements)

### Performance Requirements

**Scenario P1:** Find Mechanics search results returned in < 2 seconds

- **Setup:** Server awake (not cold-starting) under typical load, with 5+ providers and 10+ services
- **Steps:**
  1. Open **Find Mechanics** and search by specialty.
  2. Measure the response time in the browser's network tab.
  3. Repeat 10 times.
- **Expected Outcome:** 95% of requests ≤ 2 seconds

**Scenario P2:** Mechanic profile page loads in < 2 seconds

- **Setup:** Server awake under typical load; a provider with 3+ services and 5+ reviews
- **Steps:**
  1. Open the provider's profile page from the search results.
  2. Measure the response time.
  3. Repeat 10 times.
- **Expected Outcome:** 95% of requests ≤ 2 seconds

### Security & Privacy Requirements

**Scenario S1:** Provider password is never exposed

- **Setup:** Provider P1 exists with a password
- **Steps:**
  1. Request P1's profile (`GET /providers/{id}`) and the provider list (`GET /providers`).
  2. Inspect the response.
- **Expected Outcome:**
  - No password is returned in any response.

**Scenario S2:** Customers can only review their own bookings, once

- **Setup:** Customer C2 has booking B1 with review R1; Customer C1 has no bookings with P1
- **Steps:**
  1. C1 tries to open the review form for B1 by changing the URL to C2's booking.
  2. C2 tries to submit a second review for B1.
- **Expected Outcome:**
  - Both attempts are rejected with an error message.
  - No duplicate or unauthorized review is saved.

**Scenario S3:** Invalid input is rejected

- **Setup:** Registration, booking and review forms
- **Steps:**
  1. Submit the registration form with a missing name or invalid email.
  2. Submit a booking with a time in the past or no issue description.
  3. Submit a review without a rating.
- **Expected Outcome:**
  - Each form is shown again with a clear error message, keeping the values already entered.
  - Nothing invalid is saved.

### Usability Requirements

**Scenario U1:** New customer registers and books a service within 5 minutes

- **Setup:** A new user with no instructions, with a facilitator observing
- **Steps:**
  1. User opens the home page and registers with their vehicle information.
  2. User finds a mechanic for their issue.
  3. User books a service.
  4. Record the time from opening the home page to the booking confirmation.
- **Expected Outcome:**
  - Registration and booking are completed in ≤ 5 minutes without help.

**Scenario U2:** Customer leaves a review without help

- **Setup:** A customer with a booking, with a facilitator observing
- **Steps:**
  1. User opens **My Requests**.
  2. User finds and submits a review for their booking.
- **Expected Outcome:**
  - Review submitted in ≤ 1 minute without help, and the user can see it on the mechanic's profile.
