# Enterprise E-Commerce Microservices Platform

**Author**: Avaneesh Malviya

This repository contains a production-ready **Java Spring Boot Microservices** backend for a highly scalable, distributed e-commerce platform. It also includes a companion cross-platform mobile and web client (**CommerceOS**) built with Flutter.

This project showcases advanced backend engineering, distributed systems design, synchronous and asynchronous communication, event-driven architecture, and robust DevOps practices using the Spring Cloud ecosystem.

---

## 🏛️ Comprehensive Architecture Overview

The system is built on a **Domain-Driven Design (DDD)** and **Microservices Architecture**. It separates business domains into independent services that scale autonomously, ensuring fault tolerance and high availability.

### Architecture Diagram Flow
```text
[ CommerceOS Flutter App ]  -->  [ API Gateway (Spring Cloud Gateway) ]
                                      |
                                      +--> [ User Service ]       (PostgreSQL)
                                      |
                                      +--> [ Product Service ]    (MongoDB)
                                      |
                                      +--> [ Order Service ]      (PostgreSQL)
                                                |
                                          (Kafka Event Bus)
                                                |
                                                v
                                        [ Notification Service ]  (MongoDB/PostgreSQL)

================ Infrastructure Layer ================
[ Eureka Discovery Server ]  <-- (Service Registration) --> All Microservices
[ Spring Cloud Config Server ] <-- (Centralized Config) --> All Microservices
[ Keycloak ]                 <-- (Identity Provider)  --> API Gateway / User Service
```

---

## 🧩 Backend Components & Microservices Breakdown

### 1. Core Infrastructure Services
These services form the backbone of the distributed architecture, handling traffic, configuration, and service discovery.

- **API Gateway (`gateway`)**: Built with **Spring Cloud Gateway**. Acts as the single entry point for all clients. It handles routing, load balancing, CORS, and token validation. It protects internal microservices from direct exposure to the internet.
- **Service Registry (`eureka`)**: Built with **Netflix Eureka**. Every microservice dynamically registers itself here upon startup. This allows services to communicate using logical names (e.g., `http://product-service`) rather than hardcoded IP addresses.
- **Config Server (`configserver`)**: Built with **Spring Cloud Config**. Centralizes application configurations (`application.yml`) across all microservices. It dynamically serves environment-specific variables, eliminating the need to rebuild services when configurations change.

### 2. Business Microservices
Independent deployable units managing distinct e-commerce domains.

- **User Service (`user`)**: 
  - **Responsibilities**: Manages customer profiles, addresses, and user-specific metadata.
  - **Security**: Integrates with Keycloak (OAuth2.0/OIDC) for Identity and Access Management. Issues and validates JWTs.
  - **Database**: **PostgreSQL** (ACID compliance ensures strict data integrity for user records).

- **Product Service (`product`)**:
  - **Responsibilities**: Manages the product catalog, inventory tracking, categories, variations, and search.
  - **Database**: **MongoDB**. Selected for its flexible schema, allowing diverse product attributes and rapid read operations for catalog browsing.

- **Order Service (`order`)**:
  - **Responsibilities**: The heart of the e-commerce flow. Handles cart management, checkout logic, price calculations, and transaction states (Pending, Paid, Shipped).
  - **Communication**: Synchronously calls the Product Service via **OpenFeign** to verify inventory and real-time pricing before confirming an order.
  - **Database**: **PostgreSQL** (Crucial for transactional consistency during checkout).

- **Notification Service (`notification`)**:
  - **Responsibilities**: Dispatches emails, SMS, and push notifications to users.
  - **Architecture**: Purely event-driven. It does not expose REST APIs to the frontend. Instead, it listens to Kafka topics for system events.

---

## ⚡ Event-Driven Architecture (Apache Kafka)

To ensure the Order Service isn't blocked by slow third-party email providers, the system utilizes an **Event-Driven Architecture** via Apache Kafka.

1. **Order Placed**: When a user successfully checks out, the Order Service commits the transaction to PostgreSQL.
2. **Event Publishing**: The Order Service publishes an `OrderPlacedEvent` to a Kafka topic (e.g., `order-events-topic`).
3. **Asynchronous Consumption**: The Notification Service acts as a Kafka consumer. It picks up the event and processes the email dispatch in the background, ensuring high throughput and zero latency impact on the user's checkout experience.

---

## 🛡️ Resilience & Fault Tolerance

In distributed systems, network failures and service downtime are inevitable. This project implements **Resilience4j** to handle failures gracefully:
- **Circuit Breaker**: Prevents cascading failures. If the Product Service is down, the Order Service's circuit breaker opens, returning a fallback response instead of hanging and exhausting thread pools.
- **Retry Mechanism**: Automatically retries transient network failures.
- **Rate Limiting**: Protects the API Gateway from DDoS attacks and abusive scraping.

---

## 🔐 Security

- **Identity Provider**: **Keycloak**.
- **Mechanism**: OAuth 2.0 with JSON Web Tokens (JWT).
- **Flow**: The client authenticates via Keycloak to receive a JWT. The API Gateway intercepts incoming requests, validates the JWT signature, and passes the claims (e.g., User ID, Roles) downstream to the microservices via HTTP Headers.

---

## 📱 Frontend Overview (CommerceOS)

While the backend drives the logic, the platform features a visually stunning, cyberpunk-themed **Flutter Application** located in the `commerce_os/` directory.

- **Tech Stack**: Flutter 3.19+, Riverpod (State Management), GoRouter (Navigation), Dio (Networking).
- **Architecture**: Domain-Driven Design (DDD) complementing the backend structure.
- **Features**: Features a deep dark theme, neon glassmorphism accents, and fluid 60FPS animations. It consumes the API Gateway, maintaining access tokens securely via `flutter_secure_storage`.

---

## 🛠️ Deployment & DevOps

The `deploy/` folder contains infrastructure as code (IaC) to spin up the required databases and brokers locally.

### Tech Stack:
- **Docker & Docker Compose**: Containerizes databases (Postgres, Mongo), message brokers (Kafka, Zookeeper), and IAM (Keycloak).
- **Observability**: Ready for Zipkin (Distributed Tracing) and Prometheus/Grafana integration for monitoring JVM metrics and latency.

### How to Run Locally:

1. **Spin up Infrastructure**:
   ```bash
   cd deploy/docker
   docker-compose -f docker-compose-infra.yml up -d
   ```
2. **Start Spring Boot Services** (in order):
   - `configserver` (Wait to initialize)
   - `eureka` (Wait to initialize)
   - `user`, `product`, `order`, `notification`
   - `gateway`
3. **Run the Frontend Client**:
   ```bash
   cd commerce_os
   flutter pub get
   flutter run
   ```

---
*Developed by Avaneesh Malviya to demonstrate expertise in Java, Spring Boot, Microservices, and Distributed Systems engineering.*
