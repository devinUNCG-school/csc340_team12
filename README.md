## Title
> AutoAid Mechanics

## Team Members
> Za'Kwon Hall — Customer role

> Devin Hawkins — Provider role

## Description
> AutoAid is a web app that connects drivers with mechanics and detailers. Customers create a profile with their vehicle information, search mechanics by name, issue or specialty, book a one-time service or a recurring checkup, and review the mechanic afterward. Mechanics (providers) keep a profile with their profession, specialties and certifications, publish the services they offer with pricing, reply to reviews, and see statistics about their customers.

**Live app:** https://csc340-team12.onrender.com (free tier: the first request can take up to a minute while the server wakes up)

Built with Spring Boot, FreeMarker templates and PostgreSQL (Neon), deployed on Render with Docker.

## App Functions
1. Customer (the user with the customer role):
    1. **US-1** Create/modify customer profile - Register with contact and vehicle information (make, model, year, engine, color), edit it, or delete the account.
    2. **US-2** Search for providers - Browse mechanics, search by name or issue, filter by specialty, and view a mechanic's profile, services, certifications and reviews.
    3. **US-3** Book a service - Book a one-time service or a recurring checkup (monthly, every 3 months, every 6 months) with an issue description, see bookings under My Requests, and cancel a booking.
    4. **US-4** Write a review - Rate a booking 1–5 stars with a comment; the review appears on the mechanic's profile.
2. Provider (the user with the provider role):
    1. **US-5** Create/modify/remove provider profile - Profession, specialties and certifications that customers see when searching.
    2. **US-6** Define services and pricing - Publish services with a category, description, price and duration, and hide a service from customers or show it again.
    3. **US-7** Reply to reviews - Respond to a customer's review; the reply shows under the review on the mechanic's profile.
    4. **US-8** View customer statistics - Bookings, customers' vehicles and issues, and totals for the provider's services, plus confirming a booking or marking it completed.

See [backend-api/README.md](backend-api/README.md) for how each use case maps to the code and its current status, and [docs/AutoAidTestingPlan.md](docs/AutoAidTestingPlan.md) for the test scenarios.

## Project Structure
```
csc340_team12/
├── README.md                  This file: project summary and structure
├── Zhall.md, DevinHawkins.md  Team member bios (with zhall.png, d-hawkins.png)
├── docs/                      Project documents
│   ├── AutoAidMechanicsSRS.md        Requirements (user stories and non-functional requirements)
│   ├── AutoAidTestingPlan.md         Requirements test plan used for the final demo
│   ├── uml-class.png                 UML class diagram
│   └── AutoAid-Prototype-Presentation.pptx
├── high-fidelity-prototype/   Milestone 2 clickable HTML/CSS prototype of the customer and provider screens
└── backend-api/               The Spring Boot application
    ├── Dockerfile             Container build used by Render
    ├── pom.xml                Maven build and dependencies
    ├── README.md              Use case to MVC mapping and REST API reference
    └── src/main/
        ├── java/com/team12/AutoAid/
        │   ├── controller/    Web page controllers (*PageController) and REST API controllers
        │   ├── service/       Business logic and validation
        │   ├── repository/    Spring Data JPA repositories (database access)
        │   ├── entity/        JPA entities: Customer, Provider, Service, Booking, Review
        │   └── dto/           Form objects for the web pages
        └── resources/
            ├── templates/     FreeMarker views: public/ (home, register, login),
            │                  customer/, provider/, and error.ftlh
            ├── static/        CSS and images
            └── application.properties
```
