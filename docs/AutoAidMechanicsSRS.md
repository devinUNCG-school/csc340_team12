# Requirements – AutoAid

**Project Name:** AutoAid \
**Team:** Devin Hawkins - Provider, Za'kwon Hall - Customer \
**Course:** CSC 340\
**Version:** 2.0\
**Date:** 2026-12-10

---

## 1. Overview
**Vision.** AutoAid is a mobile app that delivers on-site mobile mechanics and detailing services to drivers whenever they need them. The system supports customers seeking on-site vehicle maintenance, repairs, or detailing services, as well as providers (mobile mechanics and detailers) who want to offer tailored automotive services.

**Glossary:** Terms used in the project
- **Provider:** A professional mobile mechanic or detailer who offers and performs automotive services.
- **Customer:** A driver seeking on-site vehicle maintenance, repairs, or detailing services.
- **Profile:** A collection of information about a user, including personal details and account type.
- **Parts:** The replacement components or materials required to service a vehicle issue.
- **Booking:** The scheduled arrangement connecting a customer's car issue request with a service provider.

**Primary Users and Roles:**
- **Customer** - Request and manage on-site car maintenance or repair services quickly when vehicle issues occur.
- **Provider** — Receive, manage, and fulfill car service requests for drivers on the go.
- **SysAdmin** — Maintain platform quality, security, and user account integrity.

**Scope (this semester):**
- Profiles
- Provider search
- Booking
- Services and pricing
- Reviews and provider replies
- Provider dashboard (customer statistics)

**Out of scope (deferred):**
- Availability, portfolios, and profession-specific credentials
- Granular classifications of work types, specialized parts, and detailing packages
- Advanced time/location scheduling, work hours, and detailed needed parts management
- Variety in expertise tracking and personalized recommendations
- Parts management
- User login and authentication (customers and providers open their account from the home page)
- Payments

---

## 2. Functional Requirements (User Stories)

### 2.1 Customer Stories
- **US-1 - Create a customer profile**

  _Story:_ As a customer, I want to create a profile with my vehicle information so that providers know what they're working on.

  _Acceptance:_
  ```gherkin
  Scenario: Register with valid details
   Given I am not registered
   When I provide my name, email, phone number and vehicle information
   Then my profile should be created
   And I can view and update my profile
  ```

- **US-2 - Search for providers**

  _Story:_ As a customer, I want to search for providers by name, issue or specialty so that I can find help quickly.

  _Acceptance:_
  ```gherkin
  Scenario: Search for a provider
   Given I am on the Find Mechanics page
   When I search by name or issue, or filter by a specialty
   Then I should see a list of matching providers
   And I can open a provider's profile to see their specialties, certifications, services and reviews
  ```

- **US-3 - Book a service**

  _Story:_ As a customer, I want to schedule a service appointment with a provider in order to have my car problem fixed.

  _Acceptance:_
  ```gherkin
  Scenario: Book a service
   Given I have a customer profile
   When I choose a provider's service, a date and time, describe my issue, and choose one-time or recurring
   Then the booking should be saved with status Pending
   And I can view or cancel it under My Requests
  ```

- **US-4 - Write a review after a booking**

  _Story:_ As a customer, I want to write a review of a booking so that other customers can benefit from my experience.

  _Acceptance:_
  ```gherkin
  Scenario: Submit a review
   Given I have a booking with a provider that is not cancelled
   When I give it a rating from 1 to 5 stars and a comment
   Then the review should be saved and visible to other customers on the provider's profile
   And I cannot review the same booking twice
  ```

### 2.2 Provider (Mechanic) Stories

- **US-5 - Create and update provider profile**

  _Story:_ As a mechanic, I want to create and update my profile so that I can attract customers.

  _Acceptance:_
  ```gherkin
  Scenario: Create and update provider profile
    Given I do not have a profile
    When I provide my name, email, password, profession, specialties and certifications and submit the form
    Then my profile should be created
    And I can update it later
    And the profile should be visible to customers
  ```

- **US-6 - Define services and pricing**

  _Story:_ As a mechanic, I want to define my services and pricing so that customers understand my offerings.

  _Acceptance:_
  ```gherkin
  Scenario: Define services and pricing
    Given I have a provider profile
    When I add a service with a name, category, price and duration
    Then the service should be saved and visible to customers
    And I can hide it from customers or show it again
  ```

- **US-7 - Respond to reviews**

  _Story:_ As a mechanic, I want to respond to reviews so that I can engage with customers.

  _Acceptance:_
  ```gherkin
  Scenario: Respond to reviews
    Given a customer has reviewed one of my bookings
    When I submit a reply to the review
    Then the reply should be saved
    And it should appear under the review on my public profile
  ```

- **US-8 - View customer statistics**

  _Story:_ As a mechanic, I want to view customer statistics so that I can tailor my services.

  _Acceptance:_
  ```gherkin
  Scenario: View customer statistics
    Given I have a provider profile
    When I open my dashboard
    Then I should see my bookings and totals by status, number of customers, recurring checkups, most-booked services, customer vehicles and average rating
    And I can confirm a booking or mark it completed
  ```


---

## 3. Non-Functional Requirements
- **Performance:** 95% of search results should be returned in less than 2 seconds under typical load.
- **Availability/Reliability:** The system should be available 99.5% of the time, with planned maintenance windows communicated in advance.
- **Security/Privacy:** Provider passwords are never returned by the API or shown on any page. Input is validated before it is saved. Customers can only review their own bookings, once per booking. Data is sent over HTTPS on the deployed site.
- **Usability:** New users should be able to complete registration and book a service within 5 minutes without external assistance.

---

## 4. Assumptions, Constraints, and Policies
- Modern browsers/mobile OS (latest Chrome/Firefox/Edge/Safari, iOS/Android) and stable connectivity are assumed.
- Providers are responsible for verifying their own certifications.

---

## 5. Milestones (course-aligned)
- **M1 Requirements** — this file and related stories opened as issues.
- **M2 High-fidelity prototype** — core customer and provider UI flows are fully interactive.
- **M3 Design** — architecture, schema, and API outline.
- **M4 Backend API** — key endpoints and tests.
- **M5 Increment** — at least 2 use cases end-to-end.
- **M6 Final** — complete system and documentation.

---

## 6. Change Management
- Stories are living artifacts; changes are tracked via repository issues and linked pull requests.
- Major changes should update this SRS.
