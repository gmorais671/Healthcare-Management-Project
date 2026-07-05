# CareFlow — Healthcare Management Platform

[![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=flat&logo=Flutter&logoColor=white)](https://flutter.dev)
[![Node.js](https://img.shields.io/badge/Node.js-339933?style=flat&logo=nodedotjs&logoColor=white)](https://nodejs.org/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-316192?style=flat&logo=postgresql&logoColor=white)](https://www.postgresql.org/)

**CareFlow** is a robust management system designed to digitize and streamline the care workflow in elderly care facilities. It replaces fragmented manual processes with a centralized, data-driven platform.

## 🚀 The Project
The platform was built to solve the lack of real-time monitoring and historical data tracking in caregiving environments. It consists of a multi-platform mobile application (Android/Windows) and a secure Node.js backend.

## 🏗 Architecture
This project follows **Clean Architecture** principles to ensure scalability, maintainability, and testability.

- **Presentation Layer**: Managed by **BLoC (Business Logic Component)**, ensuring total separation between UI and business logic.
- **Domain Layer**: The heart of the application, containing purely Dart code (Entities and Repository interfaces).
- **Data Layer**: Responsible for data fetching, containing Repository implementations, Models (Data Transfer Objects), and Providers (Dio/Remote).
- **Core**: Shared utilities, custom theme, and network configurations.

### Key Technical Decisions
- **BLoC Pattern**: Selected for its predictable state management and excellent testability for complex events.
- **Dependency Inversion**: High-level modules (Domain) do not depend on low-level modules (Data). Both depend on abstractions.
- **JWT Authentication**: Secure stateless authentication for the REST API.
- **PostgreSQL**: Chosen for its relational reliability and support for complex queries regarding patient evolution.

## 🛠 Tech Stack
- **Mobile**: Flutter, BLoC, Dio, SharedPreferences.
- **Backend**: Node.js, Express, JWT.
- **Database**: PostgreSQL.
- **Infrastructure**: DigitalOcean.

## 📸 Screenshots
*(Add your screenshots here later)*