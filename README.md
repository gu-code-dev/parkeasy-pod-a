# ParkEasy

Smart parking with live occupancy, demand forecasts and fair prices.

> Galgotias University · .NET Full Stack capstone · Build, Understand, Defend

## Contents

- [Start here](#start-here)
- [Words you will see](#words-you-will-see)
- [The problem](#the-problem)
- [What you will build](#what-you-will-build)
- [The final demo as a story](#the-final-demo-as-a-story)
- [Why not just ask a chatbot?](#why-not-just-ask-a-chatbot)
- [The big picture](#the-big-picture)
- [One request, step by step](#one-request-step-by-step)
- [AI in this project](#ai-in-this-project)
- [Tech stack](#tech-stack)
- [Your first day](#your-first-day)
- [Solution structure](#solution-structure)
- [How you work on an issue](#how-you-work-on-an-issue)
- [The road: 8 milestones](#the-road-8-milestones)
- [Your pod's variant](#your-pods-variant)
- [Explore ideas](#explore-ideas)
- [Documents](#documents)
- [Course coverage](#course-coverage)

---

## Start here

- This repo holds your pod's capstone project: **ParkEasy**.
- Your pod builds it in 8 milestones, about one week each.
- Read this README first. It explains the words, the parts and your first day.
- Then read `POD_GUIDE.md` for roles and `CONTRIBUTING.md` for the PR rules.
- Then open issue #1 with your whole pod.

## Words you will see

- The word **project** has two meanings here. The table keeps them apart.

| Word | What it means | In this repo |
|---|---|---|
| Capstone project | The whole product your pod builds in 8 milestones | ParkEasy |
| Repo (repository) | The GitHub folder that holds all code, docs and issues | `parkeasy-pod-a` |
| Pod | Your team of 4 or 5 students. The pod shares this repo | Pod A |
| Solution | One `.sln` file that lists every .NET project | `ParkEasy.sln` |
| .NET project | One folder with a `.csproj` file. It builds one part of the system | `src/ParkEasy.Api` |
| Layer | A group of .NET projects with one job, such as rules or database | Domain, Application, Infrastructure, Api |
| Issue | One task with a why, steps, files, tests and a done list | #1 to #38 |
| Milestone | A group of issues for one week, with a Q&A at the end | M1 to M8 |
| Branch | Your own line of work. It keeps `dev` safe until review | `feature/issue-4-domain-model` |
| PR (pull request) | Your request to merge a branch into `dev` | Opened on GitHub |
| CI | GitHub Actions builds and tests every PR | The green or red check |
| Maintainer | The person who reviews and merges PRs | Faculty, later a student co-maintainer too |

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

## The final demo as a story

- At the end, your pod shows the panel this story:

1. A driver searches in plain words and books an EV slot.
2. A second driver tries the same slot at the same moment and gets a clear 409.
3. The sensor simulator fills the lot, and the price explains its rise.
4. Check-out creates the bill through BillingService.

## Why not just ask a chatbot?

- A chatbot cannot hold a slot or stop two drivers booking it.
- A chatbot cannot read a sensor or compute a bill.
- In ParkEasy, the database and API enforce the booking rules.
- The occupancy history trains the forecast.
- The LLM only turns a driver's sentence into search filters.

---

## The big picture

```mermaid
flowchart LR
  U0(["Driver"]) --> Web
  U1(["Operator"]) --> Web
  U2(["Attendant"]) --> Web
  U3(["Admin"]) --> Web
  Web["Angular web app"] --> GW["YARP gateway"]
  GW --> Api["ParkEasy.Api"]
  GW --> Svc["ParkEasy.BillingService"]
  Api --> SQL[("SQL Server")]
  Api -- events --> MQ[["RabbitMQ"]] --> Svc
  Svc --> SQL2[("BillingService database")]
  Api --> ML["trained ML.NET models"]
  Api --> LLM["LLM through IChatClient"]
```

- **Users** (Driver, Operator, Attendant, Admin) open the Angular app in a browser.
- **The gateway** is the one front door. It sends each call to the right service.
- **ParkEasy.Api** holds most features. It saves data in SQL Server.
- **ParkEasy.BillingService** is a separate service. It gets events through RabbitMQ.
- **Trained models** give numbers. **The LLM** helps only with words.

## One request, step by step

- This is the main path through the system. The end-to-end issue builds it.

1. The user starts at the search form.
2. The call reaches `SearchController`.
3. The booking service runs the rules.
4. EF Core and SQL Server save the change.
5. The answer goes back to the slot map.

```mermaid
sequenceDiagram
  participant U as Driver
  participant W as the search form
  participant A as SearchController
  participant S as the booking service
  participant D as EF Core and SQL Server
  U->>W: fill and submit
  W->>A: HTTP call with JWT
  A->>S: call the use case
  S->>D: save
  D-->>S: saved
  S-->>A: result
  A-->>W: 201 Created
  W-->>U: show the result
```

## AI in this project

| Feature | Approach | Why this approach |
|---|---|---|
| Hourly occupancy forecast | Trained: ML.NET time-series (SSA) | Uses the lot's own history. Free and offline. |
| Expected stay length | Trained: ML.NET regression (FastTree) | Predicts when a slot frees up |
| Demand-based price | Rules that use the forecast, within operator caps | Prices must stay fair and easy to explain |
| Plain-language search | AI call: LLM turns a sentence into JSON filters | LLMs handle messy sentences well |
| Number-plate reading (explore) | Pre-trained OCR model run locally (ONNX) | Optional extra |

- **Trained model:** you train it on data with ML.NET. It gives numbers, ranges and labels.
- **LLM call:** a language model turns words into fields or writes a sentence.
- The LLM provider is a setting: Ollama (local and free), Azure OpenAI, OpenAI or a fake client.
- Tests and CI use the fake client. They need no key.
- Numbers come from the database or a trained model. The LLM never makes up a number.
- `AI_GUIDE.md` explains the models, the LLM calls and the AI-native UX rules.

```mermaid
flowchart LR
  Q{"What does the feature need?"} -- a number or a label --> M["trained ML.NET model"]
  Q -- words --> L["LLM call"] --> C["your code checks the reply"]
```

## Tech stack

| Layer | Tools | What it does for you |
|---|---|---|
| Backend API | ASP.NET Core Web API on .NET 10 (LTS), controllers, Razor admin pages | Answers every request from the app |
| Data | SQL Server 2022, EF Core, migrations, views, stored procedures | Stores data and keeps it correct |
| Validation and errors | FluentValidation, ProblemDetails, global exception middleware | Rejects bad input with clear messages |
| Auth | JWT access tokens, refresh tokens, role and resource policies | Knows who you are and what you may do |
| Logging | Serilog with correlation ids | Records what happened, so you can find bugs |
| Messaging | RabbitMQ | Carries messages between services |
| Gateway | YARP reverse proxy | One front door for all services |
| Machine learning | ML.NET, Microsoft.Extensions.ML | Trains and runs your own models in C# |
| LLM | Microsoft.Extensions.AI (`IChatClient`) | Calls a language model for words, never numbers |
| Real time | ASP.NET Core SignalR | Extra tool for this project |
| Frontend | Angular 22, TypeScript, RxJS, signals, Bootstrap 5 | The screens users see on phone and laptop |
| Tests | xUnit, Moq, WebApplicationFactory, Testcontainers, Jasmine, Karma | Prove the code works, on every PR |
| Quality | dotnet format, SonarCloud or SonarQube, coverlet | Check style, coverage and risky code |
| DevOps | Docker, Docker Compose, GitHub Actions, GHCR, Kubernetes (kind or minikube) | Build, ship and run the system the same way everywhere |
| Cloud (design only) | Azure | Where the system would run for real users |

---

## Your first day

1. **Install the tools**
   - Git, the .NET 10 SDK, Node.js 22 LTS and Docker Desktop.
   - Check with `dotnet --version`, `node --version` and `docker --version`.
2. **Get the code**
   - Run the clone commands below.
   - You should see the solution file and the `src` folder.
3. **Create your settings**
   - Copy `.env.example` to `.env`.
   - `.env` holds local passwords. Git never commits it.
4. **Start the databases**
   - Docker starts SQL Server, RabbitMQ and Ollama.
   - Wait until `docker compose ps` shows `healthy`.
5. **Build and test**
   - `dotnet build` should end with `0 Warning(s)` and `0 Error(s)`.
   - `dotnet test` should show every test as passed.
6. **Run the API**
   - Open http://localhost:5080/swagger.
   - You should see the Swagger page.
7. **Run the web app**
   - Open http://localhost:4200.
   - You should see the Angular start page.
8. **Pick your first issue**
   - Open the Issues tab. Start with #1 as a pod.
   - Read `CONTRIBUTING.md` before your first PR.

```bash
git clone https://github.com/gu-code-dev/parkeasy-pod-a.git
cd parkeasy-pod-a
cp .env.example .env                    # set local passwords

docker compose --profile infra up -d    # SQL Server, RabbitMQ, Ollama
docker compose ps                       # wait for "healthy"
dotnet build                            # expect 0 warnings, 0 errors
dotnet test                             # expect all tests passed

dotnet run --project src/ParkEasy.Api        # terminal 1: http://localhost:5080/swagger

cd web/parkeasy-web                       # terminal 2
npm ci
npx ng serve                            # http://localhost:4200
```

- The repo starts as a scaffold.
- Every .NET project exists, builds and passes its first tests.
- The issues add the features, one milestone at a time.
- The Compose `full` profile works after you add the Dockerfiles.
- `DEVELOPMENT_GUIDE.md` has the full setup and fixes for common problems.
### Windows PowerShell setup notes

- Ensure .NET 10 SDK and Node.js 22 LTS are installed and active.
- Use `Copy-Item .env.example .env` to create the local environment file.
- Replace placeholder passwords and generate a random JWT signing key of at least 32 characters. Never commit `.env`.
- If PowerShell blocks npm scripts, use `npm.cmd ci` and `npx.cmd ng serve` instead.
- Run the backend and frontend in separate terminals.
- At the scaffold stage, Swagger may display "No operations defined in spec!", and Angular displays its default welcome page. Both are expected.
- If RabbitMQ exits during initial startup, inspect its logs using `docker compose logs --tail=50 rabbitmq`. If necessary, try `docker compose restart rabbitmq` and verify its health using `docker compose ps -a`.

### Scaffold verification

Run the following commands from the repository root:

```bash
dotnet build
dotnet test
dotnet format --verify-no-changes
dotnet list src/ParkEasy.Domain reference
dotnet list src/ParkEasy.Domain package
```

The build should report zero warnings and errors, all tests should pass, formatting should pass, and the Domain project should have no project or package references.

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

- Each folder under `src/`, `tests/` and `tools/` is one **.NET project** with a `.csproj` file.
- The table shows the job of each one and what it may reference.

| .NET project | Its job | What goes inside | May reference |
|---|---|---|---|
| `ParkEasy.Domain` | The business rules | Entities, value objects, enums, rules, events | Nothing |
| `ParkEasy.Application` | The use cases | Services, DTOs, validators, interfaces | Domain |
| `ParkEasy.Infrastructure` | Talks to the outside world | EF Core, repositories, RabbitMQ, ML and LLM clients | Application, ML |
| `ParkEasy.Api` | Answers HTTP requests | Controllers, middleware, auth, Razor admin pages | Application, Infrastructure |
| `ParkEasy.BillingService` | Billing service (reads events, writes invoices) | Message handlers, its own DbContext | Domain |
| `ParkEasy.Gateway` | The single front door | YARP routes and clusters | Nothing |
| `ParkEasy.ML` | Model input and output shapes | Input and output classes | Nothing |
| `ParkEasy.ML.Trainer` | Trains and checks the models | Training commands, metrics, the quality gate | ML |
| `ParkEasy.DataGen` | Makes and imports data | Import and generate commands | Domain |
| `ParkEasy.UnitTests` | Fast tests with no database | xUnit and Moq tests | Domain, Application |
| `ParkEasy.IntegrationTests` | Tests with a real API and database | WebApplicationFactory and Testcontainers tests | Api |

```mermaid
flowchart TB
  Api["ParkEasy.Api"] --> App["ParkEasy.Application"]
  Api --> Infra["ParkEasy.Infrastructure"]
  Infra --> App
  App --> Dom["ParkEasy.Domain"]
  Infra --> MLp["ParkEasy.ML"]
  Trainer["ParkEasy.ML.Trainer"] --> MLp
  Svc["ParkEasy.BillingService"] --> Dom
```

- Arrows point from the user to the used .NET project.
- `ParkEasy.Domain` has no arrows out. It must stay free of EF Core, HTTP and other .NET projects.

---

## How you work on an issue

```mermaid
flowchart LR
  A["Pick an issue"] --> B["Create a branch from dev"]
  B --> C["Code + tests"] --> D["Run build, format, tests"]
  D --> E["Open a PR to dev"] --> F{"CI green?"}
  F -- no --> C
  F -- yes --> G["Maintainer reviews"] --> H{"Changes asked?"}
  H -- yes --> C
  H -- no --> I["Merge into dev"] --> J["Close the issue"]
```

1. Assign the issue to yourself on GitHub.
2. Create the branch named in the issue: `git switch dev && git pull && git switch -c <branch>`.
3. Write the code and the tests. Commit in small steps.
4. Run `dotnet build`, `dotnet format` and `dotnet test` before you push.
5. Open a PR to `dev`. Write `Closes #<number>` in the description.
6. Fix any red CI check and any review comment.
7. The maintainer merges. GitHub closes the issue.

## The road: 8 milestones

```mermaid
flowchart LR
  M1["M1 Scaffold"] --> M2["M2 Database"] --> M3["M3 REST API"] --> M4["M4 Security and tests"]
  M4 --> M5["M5 AI models"] --> M6["M6 Angular"] --> M7["M7 Integration and AI"] --> M8["M8 Production and demo"]
```

| Milestone | You build | You have at the end |
|---|---|---|
| M1 | Scaffold, Pipeline and Domain Model | A layered solution in Docker and CI, a parking domain model and a year of generated history. |
| M2 | Database Design and Data | A clean schema for lots, bookings, sensor events and invoices, with reports and a safe check-out. |
| M3 | REST API | A documented booking API that never double-books, with gate and sensor endpoints. |
| M4 | Security, Testing, Logging and Clean Code | A secure, tested and observable backend that passes the quality gate. |
| M5 | AI I - Train and Serve the Models | Two trained models, served by the API and checked in CI. |
| M6 | Angular Front End | A responsive Angular app for drivers, attendants and operators, with a live slot map. |
| M7 | Integration, Microservice and AI II | Live updates, a billing service, and AI-native search and price explanations. |
| M8 | Production Readiness and Demo | Images, CI/CD, local Kubernetes, a cloud plan, a security review and the final demo. |

- `MILESTONES.md` lists the acceptance criteria and defense questions for each milestone.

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

## Database Reporting

The following SQL objects support parking occupancy, revenue reports and tariff calculations:

| SQL Object | Purpose |
|---|---|
| `vw_LiveOccupancy` | Total and occupied slots by lot, level and slot type |
| `sp_DailyRevenue` | Daily invoice revenue for a selected parking lot |
| `fn_TariffFor` | Parking charges based on slot type and duration |

### Apply migrations

```bash
dotnet ef database update --project src/ParkEasy.Infrastructure --startup-project src/ParkEasy.Api
```

### Example queries

```sql
SELECT * FROM dbo.vw_LiveOccupancy;

DECLARE @LotId UNIQUEIDENTIFIER;
SELECT TOP 1 @LotId = Id FROM dbo.Lots;
EXEC dbo.sp_DailyRevenue @LotId, '2026-12-29';

SELECT dbo.fn_TariffFor('Standard', 150);
```

The tariff function uses reference rates from the existing tariff unit tests: 40 per hour for Compact and Standard, 200 flat for Large, and 40 per hour plus 50 surcharge for EV. Production rates are not yet confirmed.

### Run reporting tests

Ensure Docker is running, then execute:

```bash
dotnet test tests/ParkEasy.IntegrationTests --filter "FullyQualifiedName~ReportingTests"
```

The integration tests use an isolated SQL Server through Testcontainers and compare SQL reporting results with LINQ calculations.

For indexing details and before/after query plans, see [Query Plans](docs/query-plans.md).
