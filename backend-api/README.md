# AutoAid Mechanics backend API

Spring Boot + PostgreSQL (Neon) API for AutoAid, deployed on Render with Docker.

**Live API:** https://csc340-team12.onrender.com

**Note:** The app runs on Render's free tier, which sleeps when idle. The first request can take up to a minute to respond.

## UML Class Diagram
<img width="1751" height="1362" alt="uml-class (2)" src="https://github.com/user-attachments/assets/4612317a-f77a-4442-a550-55d4a0fd6251" />

## Use Cases → MVC Implementation

The app follows Spring MVC: a **controller** handles the request, a **service** holds the business rules, a **repository** reads and writes the database through a JPA **entity**, and a FreeMarker **template** renders the page. Java packages are under `src/main/java/com/team12/AutoAid/`; templates are under `src/main/resources/templates/`.

There is no login yet, so customer pages carry the customer's id in the URL (`/customers/{id}/...`).

| Use case | Controller | Service | Repository / Entity | View (template) | Status | Implemented by |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| US-1 Create/modify customer profile | `CustomerPageController` (pages), `CustomerController` (REST) | `CustomerService` | `CustomerRepository` / `Customer` | `public/register`, `customer/profile` | Done | Za'Kwon Hall |
| US-2 Search for providers | `MechanicPageController` | `ProviderService` | `ProviderRepository`, `ServiceRepository` / `Provider`, `Service` | `customer/mechanics`, `customer/mechanic-profile` | Done | Za'Kwon Hall |
| US-3 Book a service | `BookingPageController` (pages), `BookingController` (REST) | `BookingService` | `BookingRepository` / `Booking`; form: `dto/BookingForm` | `customer/book`, `customer/history` | Done | Za'Kwon Hall |
| US-4 Write a review | `ReviewPageController` (pages), `ReviewController` (REST) | `ReviewService` | `ReviewRepository` / `Review` | `customer/review`, `customer/history`, `customer/mechanic-profile` | Done | Za'Kwon Hall (pages), Devin Hawkins (REST API) |
| US-5 Create/modify provider profile | `ProviderController` (REST) | `ProviderService` | `ProviderRepository` / `Provider` | Provider pages in progress | REST API done | Devin Hawkins |
| US-6 Define services and pricing | In progress | `ServiceService` / `ServiceServiceImpl` | `ServiceRepository` / `Service` | In progress | In progress | Devin Hawkins |
| US-7 Reply to reviews | `ReviewController` (REST) | `ReviewService` | `ReviewRepository` / `Review` | Reply shown on `customer/mechanic-profile`; reply page in progress | REST API done | Devin Hawkins |
| US-8 View customer statistics | In progress | — | `BookingRepository`, `ReviewRepository` | `provider/dashboard` (in progress) | In progress | Devin Hawkins |

## Web Pages

| Path | Page | Use case |
| :--- | :--- | :--- |
| `/` | Home | — |
| `/customers/new` | Customer registration | US-1 |
| `/customers/{id}` | Customer profile (edit or delete) | US-1 |
| `/mechanics?name=&specialty=` | Find Mechanics (search and filter) | US-2 |
| `/mechanics/{id}` | Mechanic profile with services and reviews | US-2, US-4, US-7 |
| `/customers/{id}/bookings` | My Requests (bookings, cancel, review) | US-3, US-4 |
| `/customers/{id}/bookings/new` | Book a Service | US-3 |
| `/customers/{id}/bookings/{bookingId}/review` | Write a Review | US-4 |




## REST API Endpoints

Errors: `400` for invalid input, `404` for a missing ID.

| Method | Path | Description | Use case | Success | Implemented by |
| :--- | :--- | :--- | :--- | :--- | :--- |
| POST | /api/customers | Create a customer profile | US-1 | 201 | Za'Kwon Hall |
| GET | /api/customers | List customers | US-1 | 200 | Za'Kwon Hall |
| GET | /api/customers/{id} | View a customer profile | US-1 | 200 | Za'Kwon Hall |
| PUT | /api/customers/{id} | Update a customer profile | US-1 | 200 | Za'Kwon Hall |
| DELETE | /api/customers/{id} | Delete a customer | US-1 | 204 | Za'Kwon Hall |
| POST | /api/bookings | Book a service session | US-3 | 201 | Za'Kwon Hall |
| GET | /api/bookings | List all bookings | US-3 | 200 | Za'Kwon Hall |
| GET | /api/bookings/{id} | View one booking | US-3 | 200 | Za'Kwon Hall |
| GET | /api/customers/{customerId}/bookings | View a customer's bookings | US-3 | 200 | Za'Kwon Hall |
| POST | /customers/{customerId}/reviews?providerId=&bookingId= | Review a booked session | US-4 | 201 | Devin Hawkins, Za'Kwon Hall |
| GET | /customers/{customerId}/reviews | View a customer's reviews | US-4 | 200 | Devin Hawkins |
| POST | /providers | Create a provider profile | US-5 | 201 | Devin Hawkins |
| GET | /providers?specialty= | List or filter providers | US-5 | 200 | Devin Hawkins |
| GET | /providers/{id} | View a provider profile | US-5 | 200 | Devin Hawkins |
| PUT | /providers/{id} | Update a provider profile | US-5 | 200 | Devin Hawkins |
| DELETE | /providers/{id} | Delete a provider | US-5 | 204 | Devin Hawkins |
| GET | /providers/{providerId}/reviews | View a provider's reviews | US-7 | 200 | Devin Hawkins |
| PATCH | /providers/{providerId}/reviews/{reviewId}/reply | Reply to a review | US-7 | 200 | Devin Hawkins |




## Example Request Bodies

### POST /api/customers
```json
{
  "name": "Jordan Smith",
  "email": "jordan@example.com",
  "phoneNumber": "336-555-0111"
}
```

### PUT /api/customers/{id}
```json
{
  "name": "Jordan Smith",
  "email": "jordan@example.com",
  "phoneNumber": "336-555-0999"
}
```

### POST /api/bookings
```json
{
  "scheduledTime": "2026-11-05T10:30:00",
  "issueDescription": "Brakes are squeaking",
  "customer": { "id": 1 },
  "provider": { "id": 1 },
  "service": { "id": 1 }
}
```

### POST /customers/{customerId}/reviews?providerId=1&bookingId=1
```json
{
  "rating": 5,
  "comment": "Fast and friendly"
}
```

### POST /providers
```json
{
  "name": "Alex Rivera",
  "email": "alex@example.com",
  "password": "examplePassword",
  "phoneNumber": "336-555-0300",
  "profession": "Detailer",
  "specialties": ["Detailing"],
  "certifications": []
}
```

### PUT /providers/{id}
```json
{
  "name": "Alex Rivera",
  "email": "alex@example.com",
  "password": "examplePassword",
  "phoneNumber": "336-555-0999",
  "profession": "Detailer",
  "specialties": ["Detailing"],
  "certifications": []
}
```

### PATCH /providers/{providerId}/reviews/{reviewId}/reply
```json
{
  "reply": "Thanks for the feedback!"
}
```
