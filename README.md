# ParkEasy

Smart parking with live occupancy, demand forecasts and fair prices.

> Galgotias University · .NET Full Stack capstone · Build, Understand, Defend

## Contents

- [The problem](#the-problem)
- [What you will build](#what-you-will-build)
- [Why not just ask a chatbot?](#why-not-just-ask-a-chatbot)
- [AI in this project](#ai-in-this-project)
- [Tech stack](#tech-stack)
- [Quick start](#quick-start)
- [Solution structure](#solution-structure)
- [Your pod's variant](#your-pods-variant)
- [Explore ideas](#explore-ideas)
- [Documents](#documents)
- [Course coverage](#course-coverage)

---

## The problem

- Drivers in Indian cities spend 10 to 20 minutes looking for parking.
- Lot operators cannot see their own occupancy in real time.
- Prices stay the same at 9 am and at 7 pm, whatever the demand.
- ParkEasy books slots, shows live occupancy, forecasts demand and sets fair prices within operator limits.

## What you will build

- **Slot booking:** Drivers book a slot by type and time. Two bookings never overlap.
- **Gate flow:** Drivers check in and out with a booking code. The bill uses the right tariff.
- **Live occupancy:** A sensor simulator sends slot events. The map updates live.
- **Forecast and pricing:** A trained model forecasts hourly occupancy. Prices move within the operator's caps.
- **Plain-language search:** "EV slot near gate 2 after 6 pm for 2 hours" fills the search filters.
- **Operator dashboard:** Occupancy, revenue, tomorrow's forecast and overbooking alerts.

## Why not just ask a chatbot?

- A chatbot cannot hold a slot or stop two drivers booking it.
- A chatbot cannot read a sensor or compute a bill.
- In ParkEasy, the database and API enforce the booking rules.
- The occupancy history trains the forecast.
- The LLM only turns a driver's sentence into search filters.

---

## AI in this project

| Feature | Approach | Why this approach |
|---|---|---|
| Hourly occupancy forecast | Trained: ML.NET time-series (SSA) | Uses the lot's own history. Free and offline. |
| Expected stay length | Trained: ML.NET regression (FastTree) | Predicts when a slot frees up |
| Demand-based price | Rules that use the forecast, within operator caps | Prices must stay fair and easy to explain |
| Plain-language search | AI call: LLM turns a sentence into JSON filters | LLMs handle messy sentences well |
| Number-plate reading (explore) | Pre-trained OCR model run locally (ONNX) | Optional extra |

- The LLM provider is a setting: Ollama (local and free), Azure OpenAI, OpenAI or a fake client.
- Tests and CI use the fake client. They need no key.
- Numbers come from the database or a trained model. The LLM never makes up a number.
- `AI_GUIDE.md` explains the models, the LLM calls and the AI-native UX rules.

## Tech stack

| Layer | Tools |
|---|---|
| Backend API | ASP.NET Core Web API on .NET 10 (LTS), controllers, Razor admin pages |
| Data | SQL Server 2022, EF Core, migrations, views, stored procedures |
| Validation and errors | FluentValidation, ProblemDetails, global exception middleware |
| Auth | JWT access tokens, refresh tokens, role and resource policies |
| Logging | Serilog with correlation ids |
| Messaging | RabbitMQ |
| Gateway | YARP reverse proxy |
| Machine learning | ML.NET, Microsoft.Extensions.ML |
| LLM | Microsoft.Extensions.AI (`IChatClient`) |
| Real time | ASP.NET Core SignalR |
| Frontend | Angular 22, TypeScript, RxJS, signals, Bootstrap 5 |
| Tests | xUnit, Moq, WebApplicationFactory, Testcontainers, Jasmine, Karma |
| Quality | dotnet format, SonarCloud or SonarQube, coverlet |
| DevOps | Docker, Docker Compose, GitHub Actions, GHCR, Kubernetes (kind or minikube) |
| Cloud (design only) | Azure |

---

## Quick start

```bash
git clone https://github.com/gu-code-dev/parkeasy-pod-a.git
cd parkeasy-pod-a
cp .env.example .env                    # set local passwords

docker compose --profile infra up -d    # SQL Server, RabbitMQ, Ollama
dotnet build
dotnet test

cd web/parkeasy-web
npm ci
npx ng serve                            # http://localhost:4200
```

- The repo starts as a scaffold.
- Every project exists, builds and passes its first tests.
- The issues add the features, one milestone at a time.
- The Compose `full` profile works after you add the Dockerfiles.
- `DEVELOPMENT_GUIDE.md` has the full setup.

## Solution structure

```
ParkEasy.sln
src/
  ParkEasy.Domain/            entities, value objects, rules, events
  ParkEasy.Application/       services, DTOs, validators, interfaces
  ParkEasy.Infrastructure/    EF Core, repositories, RabbitMQ, ML and LLM clients
  ParkEasy.Api/               controllers, middleware, auth, Razor admin pages
  ParkEasy.BillingService/ billing service (reads events, writes invoices)
  ParkEasy.Gateway/           YARP gateway
  ParkEasy.ML/                model input and output classes
  ParkEasy.ML.Trainer/        console app that trains and checks models
tools/ParkEasy.DataGen/       data importer and generator
tests/
  ParkEasy.UnitTests/
  ParkEasy.IntegrationTests/
web/parkeasy-web/          Angular app
models/                  trained model files
data/                    sample data
deploy/k8s/              Kubernetes manifests
docs/                    plans, reviews and logs
```

---

## Your pod's variant

- This repository belongs to **Pod A**.
- Your variant: **EV charging bays**. EV slots with charge-time limits, idle fees and live charger status.
- The other pod builds **Residential society passes** in its own repository.
- Both pods build the same core issues.

## Explore ideas

- **When:** Start only after faculty accept M6.
- **How many:** Pick at most two.

### Ideas

- Read number plates at the gate with a local ONNX OCR model.
- Give route-to-slot directions inside a multi-level lot.
- Build an offline attendant app as a PWA.
- Estimate the time and fuel each booking saves.

## Documents

| File | Use it for |
|---|---|
| `MILESTONES.md` | Key output, acceptance criteria and defense questions for each milestone |
| `POD_GUIDE.md` | Roles, ways of working, timeline and Q&A rules |
| `ISSUES_TRACKER.md` | All issues at a glance |
| `GITHUB_ISSUES.md` | Full text of each issue |
| `AI_GUIDE.md` | Trained models, LLM calls and AI-native UX rules |
| `CONTRIBUTING.md` | Branches, commits, PRs and coding rules |
| `DEVELOPMENT_GUIDE.md` | Setup and daily workflow |

## Course coverage

| Course modules | Where you use them |
|---|---|
| 1 to 2: C#, modern .NET | M1 domain model, data generator, async, LINQ, configuration |
| 3 to 4: Git, tooling | M1 branches, PR flow, CI, debugging exercises |
| 5: SQL | M2 schema, constraints, views, procedures, transactions, indexes |
| 6: ASP.NET Core, EF Core | M3 REST API, DTOs, versioning, concurrency, Razor admin |
| 7, 9, 10: Security, logging, SOLID | M4 JWT, policies, Serilog, patterns |
| 8: Testing | M4 onward, coverage gate in CI |
| 11 to 15: HTML, CSS, JS, TS, Angular | M6 Angular app and tests |
| 16 to 17: Integration, microservices | M7 end-to-end flow, BillingService, gateway |
| 18: Docker, CI/CD, Kubernetes | M1 Compose and CI, M8 images, CD and Kubernetes |
| 19: Cloud | M8 cloud plan and cost |
| 20: OWASP | M4 and M8 security review, including the LLM Top 10 |
| 21: AI | M5 model training, M7 LLM features and AI-native UX |
| 22: Agile | Board, standups, PR reviews and retros |
