# Issues Tracker: ParkEasy

- The project has 38 issues in 8 milestones.
- Both pods build the 36 core issues.
- Pod A builds 2 variant issues of its own.
- `GITHUB_ISSUES.md` holds the full text of each issue.

## M1: Scaffold, Pipeline and Domain Model

| # | Title | Labels | Modules | Status |
|---|---|---|---|---|
| 1 | Complete the solution scaffold, branch rules and README | m1, infra | 3, 4 | Todo |
| 2 | Add the API Dockerfile and complete Docker Compose | m1, infra, docker | 18 | Todo |
| 3 | Make CI the gatekeeper for every PR | m1, infra, ci | 18, 8 | Todo |
| 4 | Build the domain model with tariffs and booking rules | m1, domain | 1, 2, 10 | Todo |
| 5 | Build the parking history generator and sensor simulator | m1, data | 2, 1 | Todo |

## M2: Database Design and Data

| # | Title | Labels | Modules | Status |
|---|---|---|---|---|
| 6 | Design the schema with EF Core migrations, constraints and seed data | m2, db | 5, 6 | Todo |
| 7 | Write occupancy and revenue views and procedures | m2, db | 5 | Todo |
| 8 | Check out and invoice in one transaction | m2, db | 5, 6 | Todo |

## M3: REST API

| # | Title | Labels | Modules | Status |
|---|---|---|---|---|
| 9 | Build the lots and slots API with search, paging and ProblemDetails | m3, api | 6 | Todo |
| 10 | Build the booking API with overlap checks under concurrency | m3, api, concurrency | 6 | Todo |
| 11 | Build gate, sensor and versioned quote endpoints | m3, api | 6 | Todo |
| 12 | Document the API with OpenAPI and add Razor admin pages | m3, api, mvc | 6 | Todo |

## M4: Security, Testing, Logging and Clean Code

| # | Title | Labels | Modules | Status |
|---|---|---|---|---|
| 13 | Add JWT authentication with refresh tokens and roles | m4, security | 7 | Todo |
| 14 | Add resource-based authorization policies | m4, security | 7, 20 | Todo |
| 15 | Add global error handling and structured logging | m4, quality, logging | 6, 9 | Todo |
| 16 | Reach 60% coverage and pass the Sonar quality gate | m4, testing, ci | 8 | Todo |
| 17 | Refactor tariffs and services to SOLID patterns | m4, design | 10 | Todo |

## M5: AI I - Train and Serve the Models

| # | Title | Labels | Modules | Status |
|---|---|---|---|---|
| 18 | Train the hourly occupancy forecast with SSA | m5, ai, ml | 21 | Todo |
| 19 | Train the stay-length regression model | m5, ai, ml | 21 | Todo |
| 20 | Serve predictions and the capped dynamic price | m5, ai, api | 21, 6 | Todo |
| 21 | Turn on the model quality gate in CI | m5, ai, ci | 18, 21 | Todo |

## M6: Angular Front End

| # | Title | Labels | Modules | Status |
|---|---|---|---|---|
| 22 | Build the Angular shell with routing, guards, interceptors and Bootstrap | m6, frontend | 13, 14 | Todo |
| 23 | Build the lot finder and live slot map | m6, frontend | 11, 14 | Todo |
| 24 | Build the booking flow with a live quote | m6, frontend | 14 | Todo |
| 25 | Build the attendant gate screen and the operator dashboard | m6, frontend | 14 | Todo |
| 26 | Write Angular unit tests for components and services | m6, frontend, testing | 15 | Todo |

## M7: Integration, Microservice and AI II

| # | Title | Labels | Modules | Status |
|---|---|---|---|---|
| 27 | Connect Angular to the backend end to end | m7, integration | 16 | Todo |
| 28 | Move billing into a microservice behind a YARP gateway | m7, microservices | 17 | Todo |
| 29 | Push live slot updates with SignalR | m7, integration | 16 | Todo |
| 30 | Build AI-native search and grounded price explanations | m7, ai, llm, frontend | 21, 14 | Todo |
| 31 | [Pod A] Add EV charging bays with charge-time limits | m7, variant-a | 6, 14 | Todo |
| 32 | [Pod A] Forecast EV bay demand | m7, variant-a, ai | 21 | Todo |

## M8: Production Readiness and Demo

| # | Title | Labels | Modules | Status |
|---|---|---|---|---|
| 33 | Build production images and the full Compose stack | m8, docker | 18 | Todo |
| 34 | Extend CI into a CI/CD pipeline | m8, ci, cd | 18 | Todo |
| 35 | Write Kubernetes manifests and run on kind or minikube | m8, k8s | 18 | Todo |
| 36 | Write the cloud architecture and cost plan | m8, cloud, docs | 19 | Todo |
| 37 | Run the OWASP Top 10 and LLM Top 10 security review | m8, security | 20 | Todo |
| 38 | Prepare the demo, runbook, AI usage log and retro | m8, docs, agile | 22 | Todo |
