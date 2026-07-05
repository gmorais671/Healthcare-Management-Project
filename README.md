# 🏥 Healthcare Management Platform

**A full-stack clinical management platform for elderly patients,
built as a portfolio project showcasing Flutter (mobile/desktop) and NestJS (REST API) integration.**

---

## 🚀 Stack & Architecture

| Layer     | Technology                                           |
|-----------|------------------------------------------------------|
| Frontend  | Flutter • Dart • BLoC • Riverpod • Dio • Clean Arch  |
| Backend   | NestJS • TypeScript • Prisma ORM • JWT • Passport    |
| Database  | PostgreSQL • Prisma Migrate                          |
| Testing   | Jest • flutter_test • Supertest                      |

**Repository structure:**

```
healthcare-management-project/
├── healthcare_management_platform/   → Flutter app
├── healthcare_management_api/         → NestJS API
└── README.md
```

---

## ✨ Features

- 🔐 **JWT Authentication** — persistent login with token + auto-refresh
- 🧪 **Demo Mode** — one-click login with pre-defined credentials
- 👥 **Patient CRUD** — registration, text search, adaptive grid listing
- 📋 **Medical Appointments** — HMA recording + treatment plan with dedicated form
- 🩺 **Medical History** — allergies, comorbidities, and MUC tracking per patient
- 📸 **Auto Snapshot** — patient history is frozen into the appointment at creation time
- 📜 **Full History** — chronological timeline of all appointments per patient
- 🛡️ **Access Control** — admin/doctor roles with guarded routes
- 📝 **Audit Trail** — all operations logged via `audit_log` table
- 📱 **Responsive Layout** — adapts to mobile, tablet, and desktop screens

---

## ⚙️ How to Run

### Prerequisites

- Flutter SDK `^3.11` → [flutter.dev](https://flutter.dev)
- Node.js `^22` → [nodejs.org](https://nodejs.org)
- PostgreSQL `18` → `winget install PostgreSQL.PostgreSQL.18`
- npm (included with Node.js)

### 1. Database

Create the database and configure **`healthcare_management_api/.env`**:

```env
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/healthcare_management
SHADOW_DATABASE_URL=postgresql://postgres:postgres@localhost:5432/healthcare_management_shadow
JWT_SECRET=replace_with_a_random_secret
PORT=3000
EMAIL_DEFAULT=admin@healthcare.com
PASSWORD_DEFAULT=123456
```

### 2. Backend (API)

```bash
cd healthcare_management_api
npm install
npx prisma generate
npx prisma migrate deploy
npx ts-node scripts/seed-admin.ts
npm run start:dev
```

➡️ API available at **http://localhost:3000**

### 3. Frontend (Flutter)

```bash
cd healthcare_management_platform
flutter pub get
# Edit .env if needed:
#   API_BASE_URL=http://localhost:3000
flutter run
```

### 🔑 Default Credentials

| Role  | Email                | Password |
|-------|----------------------|----------|
| Admin | admin@healthcare.com | 123456   |

> 💡 Click **"Demo Mode"** on the login screen to log in instantly.

---

## 🧪 Running Tests

```bash
# API
cd healthcare_management_api
npm test                  # Unit tests (Jest)
npm run test:e2e          # End-to-end tests

# Flutter
cd healthcare_management_platform
flutter test
```

---

## 📌 Technical Highlights

- **Clean Architecture** in Flutter with clear separation between `data`, `domain`, and `presentation`
- **Two state management patterns**: BLoC for authentication, Riverpod (AsyncNotifier) for domain data
- **Prisma ORM** with native PostgreSQL adapter, transactions, and raw queries
- **BigInt handling**: global interceptor that serializes BigInt to String (JSON-safe)
- **Medical history snapshot**: patient clinical data is frozen at appointment creation time (immutable history)
- **Responsive layout**: same codebase adapts between mobile, tablet, and desktop
- **Audit trail**: all critical operations logged with JSONB metadata

---

## 👨‍💻 Author

**Gabriel Morais Marcondes** — Full Stack Developer

[![LinkedIn](https://img.shields.io/badge/LinkedIn-0077B5?style=flat&logo=linkedin&logoColor=white)](https://linkedin.com/in/gabrielmoraisdev)
[![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat&logo=github&logoColor=white)](https://github.com/gabrielmoraisdev)

---

📄 **License:** This project is open source and was built for portfolio purposes.
