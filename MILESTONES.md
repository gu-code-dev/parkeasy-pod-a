# Milestones: ParkEasy

## How milestones work

- The project has 8 milestones.
- Plan one week for each milestone.
- For a 4-week capstone, pair them: M1+M2, M3+M4, M5+M6, M7+M8.
- Each milestone ends with a Q&A.
- Faculty can ask any member any defense question about any code in the repo.

---

## M1: Scaffold, Pipeline and Domain Model

- **Week:** 1
- **Course modules:** 1 to 4 (C#, modern .NET, Git, tooling) and 18 (Docker, CI)
- **Issues:** #1 to #5

### Key output

- A layered solution in Docker and CI, a parking domain model and a year of generated history.

### Acceptance criteria

- [ ] Domain classes cover Lot, Level, Slot, Booking and Tariff.
- [ ] `TimeRange` handles overlap rules.
- [ ] A factory picks the tariff: hourly, flat or EV.
- [ ] DataGen creates 12 months of bookings and sensor events for 3 lots.
- [ ] `docker compose --profile infra up -d` starts SQL Server, RabbitMQ and Ollama.
- [ ] All three containers report healthy.
- [ ] CI builds the code, checks the format and runs all tests on every PR to `dev`.
- [ ] Branch rules protect `main` and `dev`.
- [ ] At least 15 unit tests cover the domain rules.

### Defense questions

1. Why is `TimeRange` a struct? Show an overlap edge case from your tests.
2. How does the factory pick a tariff? How would you add a new one?
3. How does your generator create realistic peaks?
4. Walk through the solution layers. Why does Domain not reference Infrastructure?
5. Explain the multi-stage Dockerfile. What goes into the final image?

---

## M2: Database Design and Data

- **Week:** 2
- **Course modules:** 5 (SQL) and 2 (file handling)
- **Issues:** #6 to #8

### Key output

- A clean schema for lots, bookings, sensor events and invoices, with reports and a safe check-out.

### Acceptance criteria

- [ ] An index covers Bookings (SlotId, StartTime, EndTime).
- [ ] An index covers SensorEvents (SlotId, OccurredAt).
- [ ] The database has `vw_LiveOccupancy` and `sp_DailyRevenue`.
- [ ] Check-out and invoice creation run in one transaction. A test proves the rollback.
- [ ] EF Core migrations create the full schema on an empty database.
- [ ] `docs/query-plans.md` shows the two heaviest queries before and after indexing.
- [ ] `docs/er-diagram.png` shows the full schema.

### Defense questions

1. Why is live occupancy a view and revenue a stored procedure?
2. Which isolation level does check-out use? What would a lower level allow?
3. How fast will the sensor events table grow? What would you do about it?
4. Show how your schema reaches 3NF. Where did you denormalise, and why?
5. Read the plan of your heaviest query. What changed after indexing?

---

## M3: REST API

- **Week:** 3
- **Course modules:** 6 (ASP.NET Core, EF Core, REST, versioning, concurrency, MVC)
- **Issues:** #9 to #12

### Key output

- A documented booking API that never double-books, with gate and sensor endpoints.

### Acceptance criteria

- [ ] The booking check holds under parallel requests. The loser gets a 409.
- [ ] Drivers check in and out with a booking code.
- [ ] Device keys protect the sensor endpoint.
- [ ] Quote v1 and v2 both work. v2 adds the dynamic price.
- [ ] Each endpoint uses the right verb and status code (201, 204, 400, 404, 409, 422).
- [ ] Requests and responses use DTOs. The API never returns an entity.
- [ ] FluentValidation checks every write.
- [ ] Every error comes back as ProblemDetails.
- [ ] Swagger UI shows examples and error responses for each endpoint.

### Defense questions

1. Show the SQL that EF Core sends for your concurrency check.
2. When would pessimistic locking work better here?
3. Why is a booking code different from the booking id?
4. Trace one request through the middleware, from Kestrel to the controller and back.
5. Why version the API? What counts as a breaking change?

---

## M4: Security, Testing, Logging and Clean Code

- **Week:** 4
- **Course modules:** 7 (security), 8 (testing), 9 (logging) and 10 (SOLID, patterns)
- **Issues:** #13 to #17
- **Checkpoint:** Assessment 3

### Key output

- A secure, tested and observable backend that passes the quality gate.

### Acceptance criteria

- [ ] The app has Driver, Operator, Attendant and Admin roles.
- [ ] Operators manage only their own lots.
- [ ] Tariffs use a strategy and a factory. Data access uses a repository and a unit of work.
- [ ] Tests cover every tariff across midnight and month end.
- [ ] Login returns a 15-minute JWT and a refresh token.
- [ ] Each refresh rotates the token. Reuse of an old token ends the session.
- [ ] Global middleware catches errors. No stack trace reaches the client.
- [ ] Serilog writes structured logs with a correlation id. Logs mask private data.
- [ ] Unit tests use xUnit and Moq.
- [ ] Integration tests use WebApplicationFactory and Testcontainers.
- [ ] CI reports at least 60% line coverage on Application and Api.
- [ ] The Sonar quality gate passes with no blocker or critical issue.

### Defense questions

1. Why is "operator owns lot" a policy with a handler?
2. Show a Moq test. What does it check that a plain assert cannot?
3. Pick one SOLID principle. Show the code before and after.
4. Walk through the refresh-token flow. How do you stop a stolen refresh token?
5. Why use Testcontainers and not the EF Core in-memory provider?
6. What does 60% coverage not tell you?

---

## M5: AI I - Train and Serve the Models

- **Week:** 5
- **Course modules:** 21 (AI), 2 (async, configuration) and 8 (testing)
- **Issues:** #18 to #21

### Key output

- Two trained models, served by the API and checked in CI.

### Acceptance criteria

- [ ] The SSA forecast beats the same-hour-last-week baseline on MAE.
- [ ] The stay-length model beats the booked-duration baseline.
- [ ] The price rule uses the forecast and never goes above the operator cap.
- [ ] The trainer splits data by time.
- [ ] Each model beats a simple baseline.
- [ ] The trainer writes all metrics to `models/metrics.json`.
- [ ] The API serves models through `PredictionEnginePool`.
- [ ] Each prediction shows a range or confidence and the model version.
- [ ] CI retrains on generated data and fails if a metric drops below its threshold.

### Defense questions

1. Which SSA settings did you tune? Why?
2. By how much does your forecast beat the baseline? Is that enough to change prices?
3. How does the price rule stay fair to drivers?
4. Why split the data by time? What would a random split hide?
5. How does `PredictionEnginePool` handle many requests? How do you roll back a bad model?

---

## M6: Angular Front End

- **Week:** 6
- **Course modules:** 11 to 15 (HTML, CSS, JavaScript, TypeScript, Angular, Angular testing)
- **Issues:** #22 to #26
- **Checkpoint:** Assessment 4

### Key output

- A responsive Angular app for drivers, attendants and operators, with a live slot map.

### Acceptance criteria

- [ ] CSS Grid draws the slot map, coloured by status.
- [ ] The booking form checks that the end time comes after the start time.
- [ ] The booking form shows a live price quote.
- [ ] The operator dashboard shows occupancy and forecast charts.
- [ ] The app uses standalone components, lazy routes and role guards.
- [ ] An HTTP interceptor adds the token and refreshes it once on a 401.
- [ ] Reactive forms use at least two custom validators.
- [ ] The layout works at 360 px width, with ARIA labels and keyboard support.
- [ ] Jasmine and Karma tests cover at least 4 components and 3 services.

### Defense questions

1. How does CSS Grid lay out the slot map?
2. Why does the quote use `switchMap`?
3. Show a signal you used. Why not a BehaviorSubject?
4. Where do you unsubscribe? Where is it not needed? Why?
5. How does your interceptor avoid a loop when the refresh call itself returns 401?

---

## M7: Integration, Microservice and AI II

- **Week:** 7
- **Course modules:** 16 (integration), 17 (microservices) and 21 (LLM features, AI-native UX)
- **Issues:** #27 to #32

### Key output

- Live updates, a billing service, and AI-native search and price explanations.

### Acceptance criteria

- [ ] SignalR pushes slot changes to the map.
- [ ] BillingService reads `CheckedOut` events and writes invoices to its own database.
- [ ] Plain-language search fills the filters through `IChatClient`.
- [ ] Price explanations pass the grounding check.
- [ ] Angular calls only the YARP gateway.
- [ ] Environment files exist for Development, Staging and Production.
- [ ] An error interceptor shows ProblemDetails from any service in one consistent way.
- [ ] Services publish messages after commit. Consumers handle duplicate messages safely.
- [ ] A dead-letter queue holds messages that fail 3 times.
- [ ] LLM calls go through `IChatClient` with a timeout, retry, daily limit, cache and fallback.
- [ ] Tests and CI use a fake LLM client.
- [ ] The app meets the AI-native UX rules in `AI_GUIDE.md`.
- [ ] `docs/usability.md` holds notes from a usability test with 3 people.
- [ ] Your pod's variant issues are complete.

### Defense questions

1. What happens if BillingService is down at check-out?
2. Why SignalR and not polling?
3. How do you stop the LLM from making up a lot or a gate?
4. Why is this a separate service? What did the split cost you?
5. Show your system prompt. How does it handle user text that says "ignore previous instructions"?
6. Which AI-native UX rule was hardest? What did your usability test show?

---

## M8: Production Readiness and Demo

- **Week:** 8
- **Course modules:** 18 (Docker, CI/CD, Kubernetes), 19 (cloud), 20 (OWASP) and 22 (Agile)
- **Issues:** #33 to #38
- **Checkpoint:** Assessment 5 and the capstone panel

### Key output

- Images, CI/CD, local Kubernetes, a cloud plan, a security review and the final demo.

### Acceptance criteria

- [ ] A HorizontalPodAutoscaler manifest covers the API, with a note on how it works.
- [ ] The sensor simulator runs as its own Deployment.
- [ ] Every service and the Angular app have multi-stage images.
- [ ] Images run as non-root. Each .NET image stays under 250 MB.
- [ ] One Compose command starts the whole system with health checks.
- [ ] GitHub Actions builds, tests, scans and pushes images to GHCR on merge to `main`.
- [ ] A manual approval guards the staging deploy.
- [ ] Kubernetes manifests run the system on kind or minikube.
- [ ] `docs/cloud-architecture.md` shows the diagram, the services and the monthly cost.
- [ ] `docs/security-review.md` covers the OWASP Top 10 and the OWASP Top 10 for LLM Applications.
- [ ] `docs/ai-usage-log.md` is complete.
- [ ] The pod gives a 15-minute demo with a code walkthrough.

### Defense questions

1. How would the system cope with 10 times the evening traffic?
2. Which managed service did you pick for live updates? Why?
3. Why does your image run as non-root? How did you set it up?
4. What is the difference between a Deployment and a Pod?
5. What do your CronJobs do? Who finds out when one fails?
6. Pick two OWASP findings. Show the fix in code.
