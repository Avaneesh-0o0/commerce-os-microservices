# E-Commerce Microservices Architecture

**Author**: Avaneesh Malviya

This repository contains a comprehensive **Java Spring Boot Microservices** backend for an enterprise-level e-commerce platform, along with its companion cross-platform mobile & web client (`commerce_os`). 

This project demonstrates expertise in distributed systems, backend scalability, synchronous and asynchronous communication, and robust infrastructure using the Spring ecosystem.

---

## 🏛️ Backend Architecture Overview

The backend is structured using a robust microservices pattern, designed for high availability, fault tolerance, and independent scalability.

### Core Infrastructure Services
1. **Eureka Server (`eureka`)**: Service Registry and Discovery. Allows all microservices to dynamically discover and communicate with each other without hardcoded IP addresses.
2. **Config Server (`configserver`)**: Centralized configuration management using Spring Cloud Config. Fetches environment-specific configurations dynamically.
3. **API Gateway (`gateway`)**: The single entry point for all client requests. Handles routing, load balancing, cross-origin resource sharing (CORS), and authentication filtering.

### Business Microservices
1. **User Service (`user`)**: Manages user profiles, authentication, authorization (via Keycloak/JWT), and customer metadata.
2. **Product Service (`product`)**: Manages the product catalog, inventory tracking, categories, and product details.
3. **Order Service (`order`)**: Handles the order lifecycle, cart management, pricing calculations, and transaction processing.
4. **Notification Service (`notification`)**: An asynchronous, event-driven service (listening to Kafka/RabbitMQ topics) to dispatch emails, SMS, and in-app alerts for order updates and user events.

---

## 🚀 Tech Stack (Backend)

- **Language**: Java 17+
- **Framework**: Spring Boot 3.x
- **Microservices Ecosystem**: Spring Cloud (Eureka, Config, Gateway, OpenFeign)
- **Database**:
  - PostgreSQL / MySQL (Relational data for Orders, Users)
  - MongoDB (NoSQL for flexible Product catalog)
- **Message Broker**: Apache Kafka (for asynchronous, event-driven communication between Order, Product, and Notification services)
- **Security**: OAuth2.0 / JWT Authentication (integrated with Keycloak)
- **Resilience**: Resilience4j (Circuit Breakers, Retry, Rate Limiting)
- **Observability**: Micrometer, Zipkin, and ELK Stack for distributed tracing and centralized logging.
- **Containerization**: Docker & Docker Compose (`deploy` directory)

---

## 🔌 API Communication & Data Flow

1. **Synchronous Communication**: Services communicate via REST APIs using **Spring Cloud OpenFeign**. For example, the Order Service fetches real-time product prices from the Product Service.
2. **Asynchronous Communication**: Event-driven patterns using **Apache Kafka**. When an order is placed, an `OrderPlacedEvent` is published. The Notification Service consumes this event and asynchronously sends a confirmation email, decoupling it from the main request thread.
3. **Client Interactions**: The `commerce_os` Flutter application calls the API Gateway, which validates the JWT token and routes the request to the appropriate downstream microservice.

---

## 💻 Running the Application

### 1. Infrastructure Services
Navigate to the `deploy` directory and start the core infrastructure components (Databases, Kafka, Keycloak) using Docker Compose:
```bash
docker-compose up -d
```

### 2. Spring Boot Services
Services must be started in a specific order to ensure proper registration:
1. Start **Config Server**
2. Start **Eureka Server**
3. Start **Microservices** (`user`, `product`, `order`, `notification`)
4. Start **API Gateway**

*Note: You can run them via your IDE (IntelliJ/Eclipse) or using Maven/Gradle from the CLI (`mvn spring-boot:run`).*

### 3. Client Application (Flutter)
The frontend application is located in the `commerce_os` directory.
```bash
cd commerce_os
flutter pub get
flutter run
```

---

## 📂 Repository Structure

```
d:\ecom-microservices
├── configserver/         # Centralized Config Service
├── eureka/               # Service Registry (Eureka)
├── gateway/              # Spring Cloud API Gateway
├── user/                 # User & Authentication Service
├── product/              # Product & Inventory Service
├── order/                # Order Processing Service
├── notification/         # Event-driven Notification Service
├── commerce_os/          # Flutter Frontend Dashboard & App
├── deploy/               # Docker Compose files & infrastructure setup
├── logs/                 # Centralized logs directory
└── README.md             # Project documentation (You are here)
```

---
*Developed by Avaneesh Malviya for showcasing robust Java backend microservices engineering.*
