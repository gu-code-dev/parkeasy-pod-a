#!/usr/bin/env bash
# ParkEasy - create labels, milestones and all issues for one pod
# Requires: gh CLI signed in (gh auth login) with write access to the repo.
# Uses only `gh api` REST calls. Safe to re-run: it skips labels, milestones and issues that already exist.
# Usage: bash scripts/create_github_issues.sh <owner/repo>   (pod A by default)
set -euo pipefail
REPO="${1:?usage: $0 <owner/repo> [A|B]}"
POD="${2:-A}"

# Labels (an existing label is left as is)
gh api "repos/$REPO/labels" -f name="agile" -f color="c5def5" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="ai" -f color="fbca04" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="api" -f color="0e8a16" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="cd" -f color="c5def5" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="ci" -f color="c5def5" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="cloud" -f color="c5def5" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="concurrency" -f color="c5def5" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="data" -f color="c5def5" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="db" -f color="006b75" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="design" -f color="c5def5" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="docker" -f color="c5def5" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="docs" -f color="c5def5" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="domain" -f color="c5def5" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="frontend" -f color="1d76db" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="infra" -f color="c5def5" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="integration" -f color="c5def5" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="k8s" -f color="c5def5" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="llm" -f color="fbca04" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="logging" -f color="c5def5" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="m1" -f color="1f6feb" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="m2" -f color="1f6feb" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="m3" -f color="1f6feb" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="m4" -f color="1f6feb" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="m5" -f color="1f6feb" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="m6" -f color="1f6feb" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="m7" -f color="1f6feb" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="m8" -f color="1f6feb" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="microservices" -f color="c5def5" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="ml" -f color="fbca04" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="mvc" -f color="c5def5" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="quality" -f color="c5def5" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="security" -f color="b60205" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="testing" -f color="c5def5" >/dev/null 2>&1 || true
gh api "repos/$REPO/labels" -f name="variant-a" -f color="5319e7" >/dev/null 2>&1 || true

# Milestones
gh api "repos/$REPO/milestones" -f title="M1: Scaffold, Pipeline and Domain Model" >/dev/null 2>&1 || true
gh api "repos/$REPO/milestones" -f title="M2: Database Design and Data" >/dev/null 2>&1 || true
gh api "repos/$REPO/milestones" -f title="M3: REST API" >/dev/null 2>&1 || true
gh api "repos/$REPO/milestones" -f title="M4: Security, Testing, Logging and Clean Code" >/dev/null 2>&1 || true
gh api "repos/$REPO/milestones" -f title="M5: AI I - Train and Serve the Models" >/dev/null 2>&1 || true
gh api "repos/$REPO/milestones" -f title="M6: Angular Front End" >/dev/null 2>&1 || true
gh api "repos/$REPO/milestones" -f title="M7: Integration, Microservice and AI II" >/dev/null 2>&1 || true
gh api "repos/$REPO/milestones" -f title="M8: Production Readiness and Demo" >/dev/null 2>&1 || true

# Look up milestone numbers and existing issue titles once.
# Plain strings, not associative arrays, so the script also runs on the bash 3.2 of macOS.
MS_LIST=$(gh api "repos/$REPO/milestones?state=all&per_page=100" --jq '.[] | "\(.number)\t\(.title)"')
EXISTING=""
for page in 1 2 3; do
  EXISTING+=$(gh api "repos/$REPO/issues?state=all&per_page=100&page=$page" --jq '.[] | select(.pull_request == null) | .title')$'\n'
done

create_issue() {
  local num="$1" title="$2" milestone="$3" labels="$4"
  local full="Issue $num - $title"
  local body ms l ls try
  body=$(cat)
  if printf '%s\n' "$EXISTING" | grep -Fxq -- "$full"; then echo "Skipping #$num (already exists)"; return; fi
  ms=$(printf '%s\n' "$MS_LIST" | awk -F'\t' -v t="$milestone" '$2 == t { print $1; exit }')
  if [ -z "$ms" ]; then echo "Milestone not found: $milestone" >&2; exit 1; fi
  local args=(-f "title=$full" -F "milestone=$ms" -F "body=@-")
  IFS=',' read -ra ls <<< "$labels"
  for l in "${ls[@]}"; do args+=(-f "labels[]=$l"); done
  echo "Creating #$num: $title"
  for try in 1 2 3; do
    if printf '%s\n' "$body" | gh api "repos/$REPO/issues" "${args[@]}" >/dev/null; then sleep 1; return; fi
    echo "GitHub refused the request. Waiting 60 seconds, then trying again ($try of 3)." >&2
    sleep 60
  done
  echo "Stopped at #$num. Run the script again later. It skips the issues that exist." >&2
  exit 1
}

create_issue 1 "Complete the solution scaffold, branch rules and README" "M1: Scaffold, Pipeline and Domain Model" "m1,infra" <<'BODY'
- **Milestone:** M1: Scaffold, Pipeline and Domain Model
- **Course modules:** 3, 4
- **Branch:** `feature/issue-1-scaffold`
- **Depends on:** nothing. You can start now.

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- Clear layers and Git rules let the whole pod work in parallel.
- Five people will change this repo at the same time. Clear folders stop them from clashing.
- Layers keep the rules safe. A database change never breaks the business rules.
- Branch rules stop one person from breaking `main` for everyone.
- You learn how real .NET teams set up a repo on day one.

## Example

1. Asha clones the repo on Monday and runs `dotnet build`. It shows 2 warnings.
2. She fixes them and opens a PR from `feature/issue-1-scaffold` to `dev`.
3. CI turns green. The maintainer reviews and merges.
4. On Tuesday, every member builds the same code with 0 warnings.

## The idea in simple words

- The repo holds one **solution**: `ParkEasy.sln`.
- The solution holds about 10 **.NET projects**. Each `.csproj` folder builds one part, such as the API.
- Do not confuse a .NET project with the capstone project. The capstone is the whole repo.
- The parts sit in **layers**. An inner layer never knows about an outer layer.
- Domain sits in the middle. It holds the rules and references nothing.
- `Directory.Build.props` gives every .NET project the same settings. You write them once.

## The picture

```mermaid
flowchart LR
  Api["ParkEasy.Api<br/>HTTP endpoints"] --> App["ParkEasy.Application<br/>use cases"]
  Infra["ParkEasy.Infrastructure<br/>database, queue, AI"] --> App
  App --> Dom["ParkEasy.Domain<br/>rules, references nothing"]
  Api --> Infra
```

## Words to know

- **Branch rule:** A GitHub setting on `main` and `dev`. It blocks direct pushes and asks for a reviewed PR.
- **Layer:** A group of code with one job: Domain (rules), Application (use cases), Infrastructure (database), Api (HTTP).
- **.NET project (`.csproj`):** One folder of code that builds into one DLL or app, such as `ParkEasy.Api`. Do not confuse it with the capstone project.
- **Project reference:** A line in a `.csproj` that lets one .NET project use the code of another.
- **Solution (`.sln`):** One file that lists every .NET project in the repo. `dotnet build` reads it to build them all.
- **`Directory.Build.props`:** A settings file. Every .NET project below its folder reads it, so you set things like the .NET version once.
- **`.editorconfig`:** Code style rules, such as spaces and naming. `dotnet format` checks your code against them.
- **Pull request (PR):** A request to merge your branch into `dev`. Teammates review it, and CI tests it.

## What to build

- [ ] Check the layers and project references in `ParkEasy.sln`.
- [ ] Make sure the Domain project references nothing.
- [ ] Keep `Directory.Build.props` and `.editorconfig`. Fix every warning.
- [ ] Check the branch rules on `main` and `dev`. The publish script set them: a PR, one approval and green CI.
- [ ] Each member clones the repo, builds it and runs the tests.
- [ ] Check the README quick start on a clean machine.

## Files to create or update

### `ParkEasy.sln`

- **What it is:** The solution file. It lists every .NET project (each `.csproj` under `src/`, `tests/` and `tools/`).
- **What goes inside:** Nothing to type by hand. The `dotnet sln` command adds and lists the .NET projects.
- **Sample:** below.

```text
$ dotnet sln list
Project(s)
----------
src/ParkEasy.Domain/ParkEasy.Domain.csproj
src/ParkEasy.Application/ParkEasy.Application.csproj
src/ParkEasy.Infrastructure/ParkEasy.Infrastructure.csproj
src/ParkEasy.Api/ParkEasy.Api.csproj
tests/ParkEasy.UnitTests/ParkEasy.UnitTests.csproj
... and the rest
```

### `Directory.Build.props`

- **What it is:** Shared build settings that every .NET project in the repo reads.
- **What goes inside:** The .NET version and the strict build rules. It already exists. Read it and keep it.
- **Sample:** below.

```xml
<Project>
  <PropertyGroup>
    <TargetFramework>net10.0</TargetFramework>   <!-- every .NET project uses .NET 10 -->
    <Nullable>enable</Nullable>                   <!-- the compiler warns about null -->
    <TreatWarningsAsErrors>true</TreatWarningsAsErrors>   <!-- a warning fails the build -->
  </PropertyGroup>
</Project>
```

### `.editorconfig`

- **What it is:** Code style rules that `dotnet format` checks.
- **What goes inside:** Style rules for spaces, braces and names. It already exists. Fix your code, not the rules.
- **Sample:** below.

```ini
[*.cs]
indent_size = 4
csharp_new_line_before_open_brace = all
dotnet_style_qualification_for_field = false
```

### `README.md`

- **What it is:** The capstone overview and the quick start.
- **What goes inside:** Check that each Quick start command works on a clean machine. Fix any step that fails.

## How this fits the project

- Every other issue starts from this structure.
- A broken layer rule spreads to every later issue.
- Later issues that need this work:
  - #2 Add the API Dockerfile and complete Docker Compose
  - #3 Make CI the gatekeeper for every PR
  - #4 Build the domain model with tariffs and booking rules
  - #5 Build the parking history generator and sensor simulator

## How to test

**Step 1: Run the checks**

```bash
git clone https://github.com/gu-code-dev/parkeasy-pod-a.git
cd parkeasy-pod-a
dotnet build
dotnet test
dotnet format --verify-no-changes
dotnet list src/ParkEasy.Domain reference
dotnet list src/ParkEasy.Domain package
```

**Step 2: Check the result**

- `dotnet build` ends with `0 Warning(s)` and `0 Error(s)`.
- Both `dotnet list` commands show no references.
- A direct push to `main` fails. The branch rules ask for a PR.

## Common mistakes

- Adding a reference from Domain to EF Core or to another .NET project.
- Ignoring build warnings. They turn into bugs later.
- Pushing straight to `main`. Always open a PR from a feature branch.
- Committing `bin/`, `obj/` or `.env`. The `.gitignore` already blocks them.

## Hints

- See every project with `dotnet sln list`.
- Only the course lead can change branch rules. Ask them if a rule blocks your work.
- `CONTRIBUTING.md` lists the branch and commit message rules.
- Ask the maintainer to review your first PR together with you.

## Learn more

- [dotnet sln command](https://learn.microsoft.com/dotnet/core/tools/dotnet-sln)
- [Customize your build by folder](https://learn.microsoft.com/visualstudio/msbuild/customize-by-directory)
- [dotnet format](https://learn.microsoft.com/dotnet/core/tools/dotnet-format)
- [GitHub flow](https://docs.github.com/get-started/using-github/github-flow)

## Done when

- [ ] `dotnet build` shows zero warnings.
- [ ] The Domain project has no package or project references.
- [ ] Every member has built the repo (screenshot in the PR).
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 2 "Add the API Dockerfile and complete Docker Compose" "M1: Scaffold, Pipeline and Domain Model" "m1,infra,docker" <<'BODY'
- **Milestone:** M1: Scaffold, Pipeline and Domain Model
- **Course modules:** 18
- **Branch:** `feature/issue-2-docker-compose`
- **Depends on:** #1

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- One command gives everyone the same databases and message broker.
- Without Docker, each member installs SQL Server by hand. Versions differ and setups break.
- With Compose, one command starts the same database, queue and LLM on every laptop.
- The API Dockerfile is the first step to the M8 production images.
- You learn images, containers, volumes, ports and health checks.

## Example

1. Ravi runs `docker compose --profile infra up -d` on a fresh laptop.
2. After a minute, `docker compose ps` shows sqlserver and rabbitmq as `healthy`.
3. He builds the API image. `whoami` inside it prints `app`, not `root`.
4. He stops everything with `docker compose down`. His data stays in the volume.

## The idea in simple words

- A **container** runs an app in a small, separate box with everything it needs.
- An **image** is the packed app. A **Dockerfile** is the recipe that builds it.
- Compose starts many containers together: here SQL Server, RabbitMQ and Ollama.
- Every member gets the same database version with one command. Nobody installs SQL Server by hand.
- A multi-stage Dockerfile builds with the big SDK image. It ships only the small runtime image.

## The picture

```mermaid
flowchart LR
  subgraph Build["Stage 1: sdk image"]
    Src["source code"] --> Pub["dotnet publish"]
  end
  subgraph Run["Stage 2: aspnet image"]
    Out["published files"] --> App["ParkEasy.Api runs as user app"]
  end
  Pub --> Out
```

## Words to know

- **Docker image:** A packed app with everything it needs to run. A Dockerfile is the recipe for it.
- **Docker Compose:** A tool that starts many containers from one file, `docker-compose.yml`, with one command.
- **Multi-stage build:** A Dockerfile with two parts. The first builds the code. The second copies only the output.
- **Non-root user:** A normal user inside the container. An attacker who breaks in then gets fewer rights.
- **Message queue (RabbitMQ):** A post box between services. One service drops a message. Another picks it up later.
- **Health check:** A small endpoint or command that answers "am I working?". Docker and Kubernetes call it.
- **`.env` file:** Local settings and passwords. Git ignores it. `.env.example` shows the names with safe sample values.

## What to build

- [ ] Write a multi-stage Dockerfile for `ParkEasy.Api`.
- [ ] Use two stages:
  - the sdk image to build and publish
  - the aspnet image to run, as a non-root user
- [ ] Check the `infra` profile in `docker-compose.yml` (SQL Server, RabbitMQ, Ollama).
- [ ] Add volumes and health checks.
- [ ] Document every variable in `.env.example`. Keep `.env` out of Git.
- [ ] Add `.dockerignore` for bin, obj and node_modules.

## Files to create or update

### `src/ParkEasy.Api/Dockerfile`

- **What it is:** The multi-stage Dockerfile for the API.
- **What goes inside:** Two stages. Build with the SDK image. Run with the small aspnet image as a normal user.
- **Sample:** below.

```dockerfile
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY . .
RUN dotnet publish src/ParkEasy.Api -c Release -o /app

FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app
COPY --from=build /app .
USER $APP_UID
ENTRYPOINT ["dotnet", "ParkEasy.Api.dll"]
```

### `docker-compose.yml`

- **What it is:** Every container, with the `infra` and `full` profiles.
- **What goes inside:** One block per container. Each block has a port, a volume, `.env` settings and a health check.
- **Sample:** below.

```yaml
  sqlserver:
    image: mcr.microsoft.com/mssql/server:2022-latest
    profiles: [infra, full]
    environment:
      MSSQL_SA_PASSWORD: ${MSSQL_SA_PASSWORD}   # read from .env
    volumes:
      - sqldata:/var/opt/mssql
    healthcheck:
      test: ["CMD-SHELL", "/opt/mssql-tools18/bin/sqlcmd ... -Q 'SELECT 1'"]
```

### `.dockerignore`

- **What it is:** Files that Docker must not copy into an image.
- **What goes inside:** Folders that Docker must skip when it copies your code.
- **Sample:** below.

```text
**/bin
**/obj
**/node_modules
.env
.git
```

### `.env.example`

- **What it is:** Every setting with a safe sample value.
- **What goes inside:** Every setting name with a safe sample value. Real values go only in your own `.env`.

## How this fits the project

- Every issue that needs a database uses this setup.
- M8 builds on the same Dockerfile.
- Later issues that need this work:
  - #6 Design the schema with EF Core migrations, constraints and seed data

## How to test

**Step 1: Run the checks**

```bash
cp -n .env.example .env
docker compose --profile infra up -d
docker compose ps
docker build -f src/ParkEasy.Api/Dockerfile -t parkeasy-api .
docker run --rm -d -p 8081:8080 --name parkeasy-api-test parkeasy-api
docker exec parkeasy-api-test whoami
curl http://localhost:8081/health/live
docker stop parkeasy-api-test
```

**Step 2: Check the result**

- `docker compose ps` shows `healthy` for sqlserver and rabbitmq.
- `whoami` prints `app`, not `root`.
- The health call returns `Healthy`.

## Common mistakes

- Writing a password into `docker-compose.yml`. Read it from `.env`.
- Running the container as root. Add `USER $APP_UID`.
- Copying `bin/` and `obj/` into the image. Add them to `.dockerignore`.
- Using `localhost` inside a container to reach another container. Use the service name, such as `sqlserver`.

## Hints

- Add `USER $APP_UID` to the final stage. The .NET images define this user.
- Copy the `.csproj` files and run `dotnet restore` first. Docker then caches the restore step.
- Read a container's logs with `docker compose logs -f sqlserver`.
- Start again from zero with `docker compose down -v`. This deletes the database volume.

## Learn more

- [Docker multi-stage builds](https://docs.docker.com/build/building/multi-stage/)
- [Docker Compose overview](https://docs.docker.com/compose/)
- [Containerize a .NET app](https://learn.microsoft.com/dotnet/core/docker/build-container)

## Done when

- [ ] All databases report healthy.
- [ ] The API image runs as a non-root user.
- [ ] No compose or Docker file holds a secret.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 3 "Make CI the gatekeeper for every PR" "M1: Scaffold, Pipeline and Domain Model" "m1,infra,ci" <<'BODY'
- **Milestone:** M1: Scaffold, Pipeline and Domain Model
- **Course modules:** 18, 8
- **Branch:** `feature/issue-3-ci-gatekeeper`
- **Depends on:** #1

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- CI catches broken builds, bad formatting and failing tests before review.
- People forget to run tests before a push. CI never forgets.
- A red check stops a broken change from reaching `dev`.
- Reviewers then spend their time on design, not on spaces and typos.
- You learn GitHub Actions, the tool most .NET teams use.

## Example

1. Meera pushes a file with bad spacing and opens a PR.
2. The `backend` check turns red at the `dotnet format` step.
3. She runs `dotnet format` on her laptop and pushes again.
4. The check turns green. GitHub now allows the merge.

## The idea in simple words

- **CI** builds and tests every PR on a fresh GitHub machine.
- A green check means the code builds, the format is right and all tests pass.
- A red check blocks the merge. You fix the code and push again.
- CI catches "it works on my laptop" problems before review.

## The picture

```mermaid
flowchart LR
  Push["You push a branch"] --> PR["Open a PR to dev"]
  PR --> CI{"CI: build, format, tests, lint"}
  CI -- red --> Fix["Fix and push again"] --> CI
  CI -- green --> Review["Maintainer reviews"] --> Merge["Merge into dev"]
```

## Words to know

- **CI (continuous integration):** GitHub Actions builds and tests every PR on a clean machine. A red check blocks the merge.
- **Pull request (PR):** A request to merge your branch into `dev`. Teammates review it, and CI tests it.
- **Branch rule:** A GitHub setting on `main` and `dev`. It blocks direct pushes and asks for a reviewed PR.

## What to build

- [ ] Check that `.github/workflows/ci.yml` runs on PRs to `dev` and `main`.
- [ ] Check that the branch rules require the `backend` and `frontend` checks.
- [ ] Install angular-eslint with `ng add angular-eslint`. Then add `ng lint` to CI.
- [ ] Upload test results as artifacts. Show them in the run summary.

## Files to create or update

### `.github/workflows/ci.yml`

- **What it is:** The CI pipeline that runs on every PR.
- **What goes inside:** Jobs and steps that GitHub runs on every PR. Each step is one command.
- **Sample:** below.

```yaml
jobs:
  backend:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-dotnet@v4
        with: { global-json-file: global.json }
      - run: dotnet build -c Release
      - run: dotnet format --verify-no-changes
      - run: dotnet test -c Release
```

## How this fits the project

- From now on, every PR passes CI before review.
- Later issues add more jobs to this workflow.
- Later issues that need this work:
  - #21 Turn on the model quality gate in CI

## How to test

**Step 1: Run the checks**

```bash
git switch -c test/ci-check
printf 'class   Bad{ }\n' > src/ParkEasy.Api/Bad.cs
git add . && git commit -m "test: break formatting"
git push -u origin test/ci-check
# Open a PR to dev. Watch the checks fail.
git rm src/ParkEasy.Api/Bad.cs && git commit -m "test: fix formatting" && git push
cd web/parkeasy-web && npx ng lint
```

**Step 2: Check the result**

- The PR shows a red CI check for the bad file.
- The check turns green after the fix.
- GitHub blocks the merge until the check passes.
- Close the test PR and delete the branch.

## Common mistakes

- Renaming a job. The branch rule looks for the old name and waits forever.
- Skipping tests in CI to get a green check.
- Pushing without running `dotnet format` and `dotnet test` on your laptop first.

## Hints

- Run the CI commands on your laptop before you push: `dotnet format` and `dotnet test`.
- Open a failed run in the Actions tab. Then open the failed step to read its log.
- Keep job names stable. Branch rules match required checks by name.

## Learn more

- [GitHub Actions quickstart](https://docs.github.com/actions/writing-workflows/quickstart)
- [dotnet format](https://learn.microsoft.com/dotnet/core/tools/dotnet-format)

## Done when

- [ ] CI runs on every PR to `dev`.
- [ ] A format or lint error fails the run.
- [ ] The run summary shows the test results.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 4 "Build the domain model with tariffs and booking rules" "M1: Scaffold, Pipeline and Domain Model" "m1,domain" <<'BODY'
- **Milestone:** M1: Scaffold, Pipeline and Domain Model
- **Course modules:** 1, 2, 10
- **Branch:** `feature/issue-4-domain-model`
- **Depends on:** #1

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- Parking rules belong in the domain.
- There they are easy to test.
- A double booking leaves a driver circling the lot at 6 pm.
- Tariff rules change often. Classes for each tariff keep the changes small.
- The API, the gate screen and the billing service all call these methods.
- You learn structs, abstract classes, inheritance, switch expressions and unit tests.

## Example

1. Slot B-12 has a booking from 10:00 to 12:00.
2. Anil asks for 11:30 to 13:00. `TimeRange.Overlaps` returns true. The domain throws `BookingOverlapException`.
3. Anil asks for 12:00 to 13:00. No overlap. The booking moves to `Confirmed`.
4. `HourlyTariff` at ₹40 per hour charges ₹120 for 2 hours and 40 minutes, rounded up to 3 hours.

## The idea in simple words

- The **domain** is the heart of ParkEasy. It holds the business rules in plain C#.
- An **entity** has an id and changes over time. A **value object** is a value, such as Money.
- Each rule lives in a method. The method checks the rule and then changes the state.
- Setters stay private. Nobody can skip a rule from outside.
- Unit tests prove each rule. They run in milliseconds with no database.

## The picture

```mermaid
flowchart LR
  Call["Caller asks for a change"] --> Method["Entity method"]
  Method --> Check{"Rule OK?"}
  Check -- no --> Ex["Throw a domain exception"]
  Check -- yes --> State["Change state"] --> Event["Raise a domain event"]
```

## Words to know

- **Entity:** A thing with an id that lives over time, such as an order or a booking.
- **Enum:** A fixed list of named values, such as `Pending`, `Active` and `Closed`.
- **Switch expression:** A C# expression that picks a result for each case. It can throw for a case you do not allow.
- **Factory:** A small class that decides which object to create.
- **xUnit `[Theory]`:** One test method that runs once for each row of data you give it.

## What to build

- [ ] Add the entities Lot, Level, Slot, Vehicle, Booking and Invoice.
- [ ] Add the enums SlotType and BookingStatus.
- [ ] Write a `TimeRange` struct with `Overlaps` and `Duration`.
- [ ] Change status through switch expressions.
- [ ] Write an abstract `Tariff` with `HourlyTariff`, `FlatTariff` and `EvTariff`.
- [ ] Add a `TariffFactory`.
- [ ] Add `SlotOccupiedException` and `BookingOverlapException`.
- [ ] Add the events `BookingCreated` and `CheckedOut`.
- [ ] Write at least 15 xUnit tests. Use `[Theory]` for overlaps and tariffs.

## Files to create or update

### `src/ParkEasy.Domain/**`

- **What it is:** Entities, value objects, rules and events.
- **What goes inside:** Entities, value objects, enums, exceptions and events. Each rule sits in a method.
- **Sample:** below.

```csharp
public sealed record Money(decimal Amount, string Currency = "INR")
{
    public static Money Of(decimal amount) =>
        amount < 0 ? throw new ArgumentOutOfRangeException(nameof(amount)) : new(amount);
}
```

### `tests/ParkEasy.UnitTests/Domain/**`

- **What it is:** Unit tests for the domain rules.
- **What goes inside:** Entities, value objects, enums, exceptions and events. Each rule sits in a method.
- **Sample:** below.

```csharp
public sealed record Money(decimal Amount, string Currency = "INR")
{
    public static Money Of(decimal amount) =>
        amount < 0 ? throw new ArgumentOutOfRangeException(nameof(amount)) : new(amount);
}
```

## How this fits the project

- The API, the database and the UI all rely on these rules.
- A bug here spreads everywhere.
- Later issues that need this work:
  - #6 Design the schema with EF Core migrations, constraints and seed data

## How to test

**Step 1: Run the checks**

```bash
dotnet test --filter Domain
```

**Step 2: Check the result**

- All tests pass.

## Common mistakes

- Public setters. Any code can then put an entity in a bad state.
- Using `double` for money. Use `decimal`.
- Putting EF Core attributes or HTTP code in Domain.
- Testing only the happy path. Test every rule that must say no.

## Hints

- Keep setters private. Change state only through methods that check the rules.
- Use a `record` for each value object.
- Name tests like `PlaceOrder_WhenClosed_Throws`. The name then tells the rule.
- Write the failing test first. Then make it pass.

## Learn more

- [C# records](https://learn.microsoft.com/dotnet/csharp/fundamentals/types/records)
- [Unit testing C# with xUnit](https://learn.microsoft.com/dotnet/core/testing/unit-testing-csharp-with-xunit)

## Done when

- [ ] Tests cover overlaps, including windows that only touch.
- [ ] Tariffs stay correct across midnight.
- [ ] Money uses `decimal`.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 5 "Build the parking history generator and sensor simulator" "M1: Scaffold, Pipeline and Domain Model" "m1,data" <<'BODY'
- **Milestone:** M1: Scaffold, Pipeline and Domain Model
- **Course modules:** 2, 1
- **Branch:** `feature/issue-5-parking-history-generator`
- **Depends on:** #1

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- The M5 forecast needs a year of history.
- The live map needs a stream of sensor events.
- A new parking app has no past bookings. The forecast cannot learn from nothing.
- The live slot map needs a steady stream of sensor events to show.
- One seed gives every member the same year of data.
- You learn async streams, CSV writing, LINQ and the options pattern.

## Example

1. `DataGen generate --seed 42` writes 12 months of bookings for 3 lots.
2. Weekdays peak at 10:00 near offices. Malls peak on Saturday evenings.
3. Diwali week shows 30% more cars. Rain days show fewer two-wheelers.
4. `DataGen simulate` replays sensor events at real speed. The map changes every few seconds.

## The idea in simple words

- Models learn from history. A new app has no history, so you generate it.
- The **importer** reads real CSV files. It reports bad rows and keeps going.
- The **generator** makes realistic data from simple rules and a seed.
- The same seed gives the same data. Every member and CI then get identical numbers.

## The picture

```mermaid
flowchart LR
  CSV["real CSV file"] --> Imp["DataGen import"] --> Clean["clean rows"]
  Imp --> Bad["bad rows report"]
  Rules["rules + seed 42"] --> Gen["DataGen generate"] --> Hist["data/generated"]
  Clean --> DB[("database seed")]
  Hist --> DB
  Hist --> ML["M5 model training"]
```

## Words to know

- **Forecast (SSA):** A time-series model. It learns the pattern of past weeks to predict the next ones.
- **Seed:** A start number for the random generator. The same seed gives the same data every time.
- **CSV file:** A text file with one row per line and commas between the values.
- **Options pattern:** Read a section of `appsettings.json` into a typed C# class, and inject that class.
- **LINQ:** C# query methods such as `Where`, `GroupBy` and `Average` that work on lists and on the database.

## What to build

- [ ] Add the command `DataGen generate --seed 42 --out data/generated`.
- [ ] Write 12 months of bookings and sensor events for 3 lots as CSV.
- [ ] Add weekday office peaks, evening and weekend peaks, festival days and rain days.
- [ ] Add the command `DataGen simulate`. It replays events in real time with async streams.
- [ ] Read settings from `appsettings.json` with the options pattern.
- [ ] Print a LINQ summary after each run.

## Files to create or update

### `tools/ParkEasy.DataGen/**`

- **What it is:** The data generator and import commands.
- **What goes inside:** Commands for `import` and `generate`, the generator rules and a LINQ summary.
- **Sample:** below.

```csharp
var rng = new Random(seed);   // same seed, same data
foreach (var day in days)
{
    var season = SeasonFactor(day);          // your rule
    var noise = 1 + (rng.NextDouble() - 0.5) * 0.1;
    rows.Add(new Row(day, basePrice * season * (decimal)noise));
}
```

## How this fits the project

- The seed data and the M5 models read this data.
- Bad data gives bad models.
- Later issues that need this work:
  - #18 Train the hourly occupancy forecast with SSA
  - #19 Train the stay-length regression model

## How to test

**Step 1: Run the checks**

```bash
dotnet run --project tools/ParkEasy.DataGen -- generate --seed 42 --out data/generated
```

**Step 2: Check the result**

- The command ends with no errors and prints a summary.

## Common mistakes

- Calling `new Random()` with no seed. The data changes on every run.
- Loading a big file into memory at once. Stream it line by line.
- Committing large generated files to Git.
- Making data with no pattern. A model cannot learn from pure noise.

## Hints

- Pass the seed to `new Random(seed)`. The same seed then gives the same data.
- Read big files line by line with `File.ReadLines`. Do not load the whole file.
- Commit only a small sample file. Keep generated data out of Git.

## Learn more

- [Options pattern in .NET](https://learn.microsoft.com/dotnet/core/extensions/options)
- [LINQ overview](https://learn.microsoft.com/dotnet/csharp/linq/)

## Done when

- [ ] The same seed gives the same data.
- [ ] The PR shows a chart of hourly occupancy with clear peaks.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 6 "Design the schema with EF Core migrations, constraints and seed data" "M2: Database Design and Data" "m2,db" <<'BODY'
- **Milestone:** M2: Database Design and Data
- **Course modules:** 5, 6
- **Branch:** `feature/issue-6-schema`
- **Depends on:** #4, #2

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- A good schema blocks bad bookings at the lowest level.
- A C# bug could save a booking that ends before it starts. A check constraint stops it.
- `RowVersion` on Slot prepares the M3 race for the last free slot.
- The overlap check searches bookings by slot and time. An index makes it fast.
- You learn keys, constraints, indexes, normal forms and EF Core migrations.

## Example

1. The pod adds `InitialCreate`. The database gets Lots, Levels, Slots, Bookings and more.
2. A test saves a booking from 14:00 to 13:00. SQL Server rejects it.
3. The overlap query moves from a table scan to an index seek.
4. Seed data loads 3 lots with 420 slots.

## The idea in simple words

- The **schema** is the shape of the database: tables, columns, keys and rules.
- You write C# classes and settings. EF Core turns them into SQL through a **migration**.
- Constraints stop bad data even when the C# code has a bug.
- Indexes make the common searches fast.
- Each migration is one small, named step. Git keeps the history.

## The picture

```mermaid
flowchart LR
  Cls["C# entities + Fluent API"] --> Add["dotnet ef migrations add"]
  Add --> Mig["migration file"] --> Upd["dotnet ef database update"]
  Upd --> DB[("SQL Server tables, keys, indexes")]
```

## Words to know

- **Migration:** A C# file that EF Core turns into SQL. It changes the database one step at a time.
- **Constraint:** A rule inside the database, such as "amount above 0". The database rejects rows that break it.
- **DbContext:** The EF Core class that connects your C# classes to the database tables.
- **Fluent API:** C# code that sets table rules, such as keys, lengths and indexes, in one place.
- **Foreign key:** A column that points to a row in another table. The database blocks links to missing rows.
- **`RowVersion`:** A column that SQL Server changes on every update. EF Core uses it to spot a clash.
- **Index:** A sorted lookup on some columns. It makes searches fast, like the index at the back of a book.

## What to build

- [ ] Add a DbContext with Fluent API configurations for every table.
- [ ] Set foreign keys with clear delete rules.
- [ ] Add a check constraint: end time after start time.
- [ ] Add a `RowVersion` column to Slot.
- [ ] Index Bookings (SlotId, StartTime, EndTime) and SensorEvents (SlotId, OccurredAt).
- [ ] Add the first migration. Seed it from the DataGen output.

## Files to create or update

### `src/ParkEasy.Infrastructure/Persistence/**`

- **What it is:** The DbContext, table settings and migrations.
- **What goes inside:** The DbContext and one configuration class per table, with keys, lengths, indexes and rules.
- **Sample:** below.

```csharp
public sealed class BookingConfiguration : IEntityTypeConfiguration<Booking>
{
    public void Configure(EntityTypeBuilder<Booking> b)
    {
        b.HasKey(x => x.Id);
        b.Property(x => x.RowVersion).IsRowVersion();
        b.ToTable(t => t.HasCheckConstraint("CK_Booking_Positive", "[Quantity] > 0"));
    }
}
```

### `docs/er-diagram.png`

- **What it is:** The database diagram.
- **What goes inside:** A picture of every table and the links between them. Export it from SSMS or draw.io.

## How this fits the project

- Every endpoint, report and model reads these tables.
- A late schema change touches many files.
- Later issues that need this work:
  - #7 Write occupancy and revenue views and procedures
  - #8 Check out and invoice in one transaction
  - #9 Build the lots and slots API with search, paging and ProblemDetails

## How to test

**Step 1: Start what you need**

```bash
cp -n .env.example .env              # first time only
docker compose --profile infra up -d
docker compose ps                     # wait until sqlserver shows healthy
dotnet ef database update --project src/ParkEasy.Infrastructure --startup-project src/ParkEasy.Api
```

**Step 2: Run the checks**

```bash
dotnet ef migrations add InitialCreate --project src/ParkEasy.Infrastructure --startup-project src/ParkEasy.Api
dotnet ef database update --project src/ParkEasy.Infrastructure --startup-project src/ParkEasy.Api
set -a; . ./.env; set +a
docker compose exec sqlserver /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -C -d "$DB_NAME" -Q "SELECT name FROM sys.tables ORDER BY name"
```

**Step 3: Check the result**

- The table list shows every entity.

## Common mistakes

- Editing a migration that someone already applied. Add a new one.
- Forgetting delete rules. One delete then removes rows you wanted to keep.
- Skipping indexes on columns you search by.
- Storing money as `float`. Use `decimal(18,2)`.

## Hints

- Put each table's settings in its own `IEntityTypeConfiguration<T>` class.
- Add a migration: `dotnet ef migrations add InitialCreate --project src/ParkEasy.Infrastructure --startup-project src/ParkEasy.Api`.
- Read the SQL before you apply it: `dotnet ef migrations script`.
- Remove a migration that you have not pushed: `dotnet ef migrations remove`.

## Learn more

- [EF Core overview](https://learn.microsoft.com/ef/core/)
- [EF Core migrations](https://learn.microsoft.com/ef/core/managing-schemas/migrations/)

## Done when

- [ ] The database rejects a booking that ends before it starts.
- [ ] The migration runs on an empty database.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 7 "Write occupancy and revenue views and procedures" "M2: Database Design and Data" "m2,db" <<'BODY'
- **Milestone:** M2: Database Design and Data
- **Course modules:** 5
- **Branch:** `feature/issue-7-occupancy`
- **Depends on:** #6

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- Operators need fast reports.
- Let the database do the heavy work.
- Operators watch occupancy all day. The report must be fast and the same everywhere.
- Daily revenue sums thousands of invoices. The database does that best.
- A tariff function keeps one price rule for reports and checks.
- You learn views, procedures, functions and query plans.

## Example

1. `SELECT * FROM vw_LiveOccupancy` shows Level 1 cars: 84 of 100 slots busy.
2. `EXEC sp_DailyRevenue @LotId = 2, @Date = '2026-12-14'` returns ₹38,400.
3. `SELECT dbo.fn_TariffFor('Car', 150)` returns the price for 2.5 hours.
4. The query plan shows an index seek on Bookings after the new index.

## The idea in simple words

- A **view** is a saved query. Many screens can read the same numbers.
- A **stored procedure** takes parameters and runs SQL on the server.
- A **function** returns one value. You can use it inside a SELECT.
- The database does the sums close to the data. That is fast and consistent.
- A migration creates these objects, so every database gets them.

## The picture

```mermaid
flowchart LR
  T1[("tables")] --> V["view: saved query"]
  T1 --> SP["procedure: takes parameters"]
  V --> API["API endpoint or report"]
  SP --> API
  F["function: one value"] --> SP
```

## Words to know

- **View:** A saved SELECT query. You read it like a table.
- **Stored procedure:** A saved block of SQL that takes parameters and runs on the database server.
- **SQL function:** A saved SQL formula that returns a value. You can use it inside a SELECT.
- **Migration:** A C# file that EF Core turns into SQL. It changes the database one step at a time.
- **Query plan:** SQL Server's step list for a query. It shows a slow scan or a fast index seek.

## What to build

- [ ] Add the view `vw_LiveOccupancy` by lot, level and slot type.
- [ ] Add the procedure `sp_DailyRevenue(@LotId, @Date)`.
- [ ] Add the function `fn_TariffFor(@SlotType, @Minutes)`.
- [ ] Add all three through migrations.
- [ ] Save the query plans in `docs/query-plans.md`.

## Files to create or update

### `src/ParkEasy.Infrastructure/Persistence/Migrations/**`

- **What it is:** EF Core migrations.
- **What goes inside:** Migration files. Raw SQL for views, procedures and functions goes in `Up`. Drop them in `Down`.
- **Sample:** below.

```csharp
protected override void Up(MigrationBuilder mb)
{
    mb.Sql(@"CREATE VIEW vw_Example AS
             SELECT CategoryId, COUNT(*) AS Total FROM Items GROUP BY CategoryId");
}

protected override void Down(MigrationBuilder mb) => mb.Sql("DROP VIEW vw_Example");
```

### `docs/query-plans.md`

- **What it is:** Query plans before and after indexing.
- **What goes inside:** Per slow query: the SQL, the old plan, the new index and the new plan.
- **Sample:** below.

```markdown
## Query 1: price trend for one crop
- SQL: ...
- Before: Clustered Index Scan, 120 ms
- Index added: IX_... (CropId, DistrictId, PriceDate)
- After: Index Seek, 4 ms
```

## How this fits the project

- Reports and dashboards read these objects.
- The same numbers then appear on every screen.

## How to test

**Step 1: Start what you need**

```bash
cp -n .env.example .env              # first time only
docker compose --profile infra up -d
docker compose ps                     # wait until sqlserver shows healthy
dotnet ef database update --project src/ParkEasy.Infrastructure --startup-project src/ParkEasy.Api
```

**Step 2: Run the checks**

```bash
set -a; . ./.env; set +a
docker compose exec sqlserver /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -C -d "$DB_NAME" -Q "SELECT name, type_desc FROM sys.objects WHERE type IN ('V','P','FN','IF','TF') ORDER BY name"
docker compose exec sqlserver /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -C -d "$DB_NAME" -Q "SELECT TOP 5 * FROM vw_LiveOccupancy"
```

**Step 3: Check the result**

- The list shows `fn_TariffFor`, `sp_DailyRevenue`, `vw_LiveOccupancy`.
- Compare the view and procedure output with LINQ in a test.

## Common mistakes

- Creating a view by hand in SSMS. Your teammates never get it. Use a migration.
- Forgetting the `Down` method. You cannot roll back the migration.
- Using `SELECT *` in a view. A new column then changes the view silently.

## Hints

- Add views, procedures and functions with `migrationBuilder.Sql(...)` inside a migration.
- Drop them in the `Down` method, so the migration can roll back.
- See a query plan in SSMS, or run `SET SHOWPLAN_TEXT ON` before the query.

## Learn more

- [SQL Server views](https://learn.microsoft.com/sql/relational-databases/views/views)
- [SQL Server stored procedures](https://learn.microsoft.com/sql/relational-databases/stored-procedures/stored-procedures-database-engine)
- [EF Core migrations](https://learn.microsoft.com/ef/core/managing-schemas/migrations/)

## Done when

- [ ] The results match LINQ.
- [ ] The plans show index seeks after indexing.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 8 "Check out and invoice in one transaction" "M2: Database Design and Data" "m2,db" <<'BODY'
- **Milestone:** M2: Database Design and Data
- **Course modules:** 5, 6
- **Branch:** `feature/issue-8-check-out`
- **Depends on:** #6

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- Check-out closes the booking, frees the slot and creates the invoice.
- All three happen, or none.
- Check-out changes three things: the booking, the slot and a new invoice.
- A crash in the middle could free the slot with no invoice. The lot loses money.
- A transaction makes the three steps one unit.
- You learn transactions, isolation levels and rollback tests.

## Example

1. Anil drives out of slot B-12 at 12:05.
2. Step 1 closes the booking. Step 2 marks the slot free. Step 3 creates invoice INV-501.
3. In the test, step 3 throws on purpose.
4. After the rollback, the booking stays open, the slot stays busy and no invoice exists.

## The idea in simple words

- Some actions change many rows. Either all changes stay, or none of them stay.
- A **transaction** wraps the steps. `Commit` keeps them. An error triggers a rollback.
- Without it, a crash halfway leaves the data half changed.
- The **isolation level** decides what other users see while you work.

## The picture

```mermaid
sequenceDiagram
  participant S as Service
  participant DB as SQL Server
  S->>DB: BEGIN TRANSACTION
  S->>DB: step 1
  S->>DB: step 2
  alt every step works
    S->>DB: COMMIT
  else any step fails
    S->>DB: ROLLBACK
  end
```

## Words to know

- **Transaction:** A group of database changes that succeed together or fail together.
- **Isolation level:** How much one transaction can see of another one that has not finished yet.
- **Pull request (PR):** A request to merge your branch into `dev`. Teammates review it, and CI tests it.

## What to build

- [ ] Write a `CheckOut` service that does all three steps in one transaction.
- [ ] Pick an isolation level. Explain your choice in the PR.
- [ ] Write an integration test that fails halfway. Prove that the database keeps no partial change.

## Files to create or update

### `src/ParkEasy.Application/Gate/CheckOutService.cs`

- **What it is:** The `CheckOutService` class.
- **What goes inside:** One public method per use case. It opens the transaction, calls the domain and commits.
- **Sample:** below.

```csharp
await using var tx = await db.Database.BeginTransactionAsync(IsolationLevel.ReadCommitted, ct);
// step 1, step 2, step 3: call domain methods here
await db.SaveChangesAsync(ct);
await tx.CommitAsync(ct);   // any exception before this line rolls everything back
```

### `tests/ParkEasy.IntegrationTests/CheckOutTests.cs`

- **What it is:** Tests for check out.
- **What goes inside:** Tests that start the API with `WebApplicationFactory` and a real SQL Server from Testcontainers.
- **Sample:** below.

```csharp
public sealed class LotApiTests(ApiFactory factory) : IClassFixture<ApiFactory>
{
    [Fact]
    public async Task Post_WithBadInput_Returns400()
    {
        var client = factory.CreateClient();
        var res = await client.PostAsJsonAsync("/api/v1/lots", new { });
        Assert.Equal(HttpStatusCode.BadRequest, res.StatusCode);
    }
}
```

## How this fits the project

- This is the safe pattern for every multi-step write in the project.

## How to test

**Step 1: Start what you need**

- Docker must run. The tests start SQL Server in a container.

**Step 2: Run the checks**

```bash
dotnet test --filter CheckOut
```

**Step 3: Check the result**

- All tests pass.

## Common mistakes

- Calling `SaveChanges` after each step with no transaction around them.
- Catching the error and committing anyway.
- Picking `Serializable` everywhere. It blocks other users. Explain your choice.

## Hints

- Use `await using var tx = await db.Database.BeginTransactionAsync(...)`.
- Call `tx.CommitAsync()` only after every step succeeds.
- Throw on purpose in a test to prove the rollback.

## Learn more

- [EF Core transactions](https://learn.microsoft.com/ef/core/saving/transactions)

## Done when

- [ ] The rollback test passes.
- [ ] The PR explains the isolation level.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 9 "Build the lots and slots API with search, paging and ProblemDetails" "M3: REST API" "m3,api" <<'BODY'
- **Milestone:** M3: REST API
- **Course modules:** 6
- **Branch:** `feature/issue-9-lots`
- **Depends on:** #6

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- Drivers start by finding a lot with free slots of the right type.
- Every driver journey starts with "where can I park?".
- Filters by area, slot type and time give a short, useful list.
- This controller sets the pattern for every later endpoint.
- You learn REST, paging, filters, DTOs, validation and ProblemDetails.

## Example

1. `GET /api/v1/lots?area=sector-18&slotType=EV&page=1` returns 2 lots with free EV slots.
2. `GET /api/v1/lots/2/slots` lists each slot with status `Free`, `Booked` or `Busy`.
3. `GET /api/v1/lots?pageSize=500` returns 400. The page size limit is 50.
4. `GET /api/v1/lots/999` returns 404 ProblemDetails.

## The idea in simple words

- A **REST API** gives each thing a URL, such as `/api/v1/lots`.
- The HTTP verb says the action: GET reads, POST creates, PUT updates, DELETE removes.
- The **status code** says the result: 200, 201, 204, 400, 404, 409 or 422.
- **DTOs** shape what goes in and out. The database entity stays hidden.
- Errors come back as **ProblemDetails**, one shape for every error.

## The picture

```mermaid
sequenceDiagram
  participant C as Client
  participant Ctl as Controller
  participant Svc as Application service
  participant DB as Database
  C->>Ctl: POST /api/v1/lots (request DTO)
  Ctl->>Ctl: validate input
  Ctl->>Svc: call the use case
  Svc->>DB: save
  Ctl-->>C: 201 Created + response DTO
```

## Words to know

- **Paging:** Return a large list in small pages, such as 20 rows at a time.
- **ProblemDetails:** A standard JSON shape for API errors, with a title, status and details.
- **DTO:** A plain class that carries data in or out of the API. It hides the entity.
- **Validation:** Checks on the input before you use it, such as "quantity above 0".

## What to build

- [ ] Add `GET lots` with filters (area, slot type, free from and to), paging and sorting.
- [ ] Add `GET lots/{id}/slots` with live status.
- [ ] Use DTOs and FluentValidation. Return errors as ProblemDetails.

## Files to create or update

### `src/ParkEasy.Api/Controllers/LotsController.cs`

- **What it is:** The lots endpoints.
- **What goes inside:** Thin actions: read the DTO, call a service, return the right status code.
- **Sample:** below.

```csharp
[ApiController]
[Route("api/v1/lots")]
public sealed class LotsController(ILotService service) : ControllerBase
{
    [HttpPost]
    [ProducesResponseType<LotDto>(StatusCodes.Status201Created)]
    public async Task<IActionResult> Create(CreateLotRequest req, CancellationToken ct)
    {
        var dto = await service.CreateAsync(req, ct);
        return CreatedAtAction(nameof(GetById), new { id = dto.Id }, dto);
    }
}
```

### `src/ParkEasy.Application/Lots/**`

- **What it is:** Services, DTOs and validators for lots.
- **What goes inside:** Request and response DTOs, a validator per request, the service interface and its class.
- **Sample:** below.

```csharp
public sealed record CreateLotRequest(int CategoryId, decimal Quantity);

public sealed class CreateLotValidator : AbstractValidator<CreateLotRequest>
{
    public CreateLotValidator() => RuleFor(x => x.Quantity).GreaterThan(0);
}
```

## How this fits the project

- This controller sets the pattern for every other endpoint.
- The Angular app calls it in M6.
- Later issues that need this work:
  - #10 Build the booking API with overlap checks under concurrency
  - #11 Build gate, sensor and versioned quote endpoints
  - #12 Document the API with OpenAPI and add Razor admin pages
  - #13 Add JWT authentication with refresh tokens and roles
  - #15 Add global error handling and structured logging
  - #31 [Pod A] Add EV charging bays with charge-time limits

## How to test

**Step 1: Start what you need**

```bash
cp -n .env.example .env              # first time only
docker compose --profile infra up -d
docker compose ps                     # wait until sqlserver shows healthy
dotnet ef database update --project src/ParkEasy.Infrastructure --startup-project src/ParkEasy.Api
dotnet run --project src/ParkEasy.Api       # terminal 1, keep it open
```

- The API runs on http://localhost:5080. Swagger is at http://localhost:5080/swagger.

**Step 2: Run the checks**

```bash
API=http://localhost:5080
curl -s "$API/openapi/v1.json" | jq -r '.paths | keys[]'   # list every endpoint
curl -s "$API/api/v1/lots" | jq   # change the path to match your endpoint
curl -i -X POST "$API/api/v1/lots" -H "Content-Type: application/json" -d '{}'   # expect 400 with field errors
```

**Step 3: Check the result**

- Search lots in Swagger with and without filters.

## Common mistakes

- Returning the EF entity. You leak fields and create loops in JSON.
- Returning 200 for every result, including errors.
- Putting business rules in the controller. Keep controllers thin.
- Returning a whole table with no paging.

## Hints

- `[ApiController]` returns 400 for a bad model with no extra code.
- Return `CreatedAtAction(...)` from POST. It sets the Location header.
- Call `builder.Services.AddProblemDetails()` once in `Program.cs`.
- Never return an entity. Map it to a DTO in one place.

## Learn more

- [Create web APIs with ASP.NET Core](https://learn.microsoft.com/aspnet/core/web-api/)
- [FluentValidation docs](https://docs.fluentvalidation.net/)
- [Handle errors in ASP.NET Core APIs](https://learn.microsoft.com/aspnet/core/web-api/handle-errors)

## Done when

- [ ] The response includes paging data.
- [ ] A bad time window returns field errors.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 10 "Build the booking API with overlap checks under concurrency" "M3: REST API" "m3,api,concurrency" <<'BODY'
- **Milestone:** M3: REST API
- **Course modules:** 6
- **Branch:** `feature/issue-10-booking-api`
- **Depends on:** #9

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- At 6 pm many drivers want the last EV slot.
- Only one can get it.
- At 6 pm, three drivers tap the last EV slot in the same second.
- Without a guard, all three get a confirmation. Two will be angry at the gate.
- `RowVersion` on Slot lets only one save win. The others get 409.
- You learn optimistic concurrency, overlap checks and parallel tests.

## Example

1. Slot E-03 is the last free EV slot from 18:00 to 20:00.
2. Anil, Bina and Chetan send bookings at the same moment.
3. Anil's save wins. The slot's `RowVersion` changes.
4. Bina and Chetan get 409: "Someone just took this slot. Pick another slot."
5. The test sends 20 requests at once. Exactly one booking exists afterwards.

## The idea in simple words

- Two users can change the same row in the same second.
- **Optimistic concurrency** lets both try. Only the first save wins.
- SQL Server changes the `RowVersion` value on every update.
- EF Core sends the old value with the update. A mismatch means someone else won.
- The loser gets **409 Conflict** and a clear message to retry.

## The picture

```mermaid
sequenceDiagram
  participant A as User A
  participant B as User B
  participant API as API
  A->>API: change row (RowVersion 7)
  B->>API: change row (RowVersion 7)
  API-->>A: 200 OK, RowVersion now 8
  API-->>B: 409 Conflict, please retry
```

## Words to know

- **Optimistic concurrency:** Let two users try. Save only the first change. Tell the second user to retry.
- **`RowVersion`:** A column that SQL Server changes on every update. EF Core uses it to spot a clash.
- **HTTP status code:** The result number, such as 201 created, 400 bad input or 409 conflict.

## What to build

- [ ] Add `POST bookings` with an overlap check.
- [ ] Use `RowVersion` on Slot. Map `DbUpdateConcurrencyException` to 409.
- [ ] Add booking cancellation with a cut-off time.
- [ ] Write an integration test that sends 20 bookings for one slot at once.

## Files to create or update

### `src/ParkEasy.Api/Controllers/BookingsController.cs`

- **What it is:** The bookings endpoints.
- **What goes inside:** Thin actions: read the DTO, call a service, return the right status code.
- **Sample:** below.

```csharp
[ApiController]
[Route("api/v1/bookings")]
public sealed class BookingsController(IBookingService service) : ControllerBase
{
    [HttpPost]
    [ProducesResponseType<BookingDto>(StatusCodes.Status201Created)]
    public async Task<IActionResult> Create(CreateBookingRequest req, CancellationToken ct)
    {
        var dto = await service.CreateAsync(req, ct);
        return CreatedAtAction(nameof(GetById), new { id = dto.Id }, dto);
    }
}
```

### `tests/ParkEasy.IntegrationTests/ConcurrentBookingTests.cs`

- **What it is:** Tests for concurrent booking.
- **What goes inside:** Tests that start the API with `WebApplicationFactory` and a real SQL Server from Testcontainers.
- **Sample:** below.

```csharp
public sealed class BookingApiTests(ApiFactory factory) : IClassFixture<ApiFactory>
{
    [Fact]
    public async Task Post_WithBadInput_Returns400()
    {
        var client = factory.CreateClient();
        var res = await client.PostAsJsonAsync("/api/v1/bookings", new { });
        Assert.Equal(HttpStatusCode.BadRequest, res.StatusCode);
    }
}
```

## How this fits the project

- The Angular screens in M6 call these endpoints.
- Later features build on this flow.
- Later issues that need this work:
  - #17 Refactor tariffs and services to SOLID patterns
  - #28 Move billing into a microservice behind a YARP gateway

## How to test

**Step 1: Start what you need**

- Docker must run. The tests start SQL Server in a container.

**Step 2: Run the checks**

```bash
dotnet test --filter ConcurrentBooking
```

**Step 3: Check the result**

- All tests pass.

## Common mistakes

- Catching `DbUpdateConcurrencyException` and returning 500.
- Checking "is it free?" in C# and saving later, with no database guard.
- Testing with one request at a time. Use `Task.WhenAll` to send many at once.

## Hints

- `[ApiController]` returns 400 for a bad model with no extra code.
- Return `CreatedAtAction(...)` from POST. It sets the Location header.
- Call `builder.Services.AddProblemDetails()` once in `Program.cs`.
- Never return an entity. Map it to a DTO in one place.
- Mark the `RowVersion` property with `.IsRowVersion()` in its configuration.
- Catch `DbUpdateConcurrencyException` and return 409 with ProblemDetails.

## Learn more

- [EF Core concurrency conflicts](https://learn.microsoft.com/ef/core/saving/concurrency)
- [Integration tests in ASP.NET Core](https://learn.microsoft.com/aspnet/core/test/integration-tests)

## Done when

- [ ] Exactly one booking succeeds in every run.
- [ ] The other requests get 409, not 500.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 11 "Build gate, sensor and versioned quote endpoints" "M3: REST API" "m3,api" <<'BODY'
- **Milestone:** M3: REST API
- **Course modules:** 6
- **Branch:** `feature/issue-11-gate`
- **Depends on:** #9

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- The gate and the sensors drive the live picture of the lot.
- The gate and the sensors tell the system what happens in the lot.
- Sensors must prove who they are. A device key stops fake events.
- Quote v2 adds dynamic pricing in M5. Old v1 apps must keep working.
- You learn device keys, versioning and endpoints for machines, not people.

## Example

1. The attendant enters booking code PE-7F3K. `POST gate/check-in` returns 200.
2. A sensor sends `slot B-12 occupied` with a valid `X-Device-Key`. The map updates.
3. A request with a wrong key returns 401.
4. `/api/v1/quotes` returns ₹80. `/api/v2/quotes` returns ₹80 and empty dynamic price fields.

## The idea in simple words

- A **REST API** gives each thing a URL, such as `/api/v1/quotes`.
- The HTTP verb says the action: GET reads, POST creates, PUT updates, DELETE removes.
- The **status code** says the result: 200, 201, 204, 400, 404, 409 or 422.
- **DTOs** shape what goes in and out. The database entity stays hidden.
- Errors come back as **ProblemDetails**, one shape for every error.

## The picture

```mermaid
sequenceDiagram
  participant C as Client
  participant Ctl as Controller
  participant Svc as Application service
  participant DB as Database
  C->>Ctl: POST /api/v1/quotes (request DTO)
  Ctl->>Ctl: validate input
  Ctl->>Svc: call the use case
  Svc->>DB: save
  Ctl-->>C: 201 Created + response DTO
```

## Words to know

- **API versioning:** Keep `/api/v1` working while you add `/api/v2`. Old clients keep working.

## What to build

- [ ] Add `POST gate/check-in` and `POST gate/check-out` with a booking code.
- [ ] Add `POST sensors/events`. Protect it with a device key header.
- [ ] Add quote v1 and v2. v2 adds dynamic price fields, filled in M5.

## Files to create or update

### `src/ParkEasy.Api/Controllers/GateController.cs`

- **What it is:** The gate endpoints.
- **What goes inside:** Thin actions: read the DTO, call a service, return the right status code.
- **Sample:** below.

```csharp
[ApiController]
[Route("api/v1/quotes")]
public sealed class QuotesController(IQuoteService service) : ControllerBase
{
    [HttpPost]
    [ProducesResponseType<QuoteDto>(StatusCodes.Status201Created)]
    public async Task<IActionResult> Create(CreateQuoteRequest req, CancellationToken ct)
    {
        var dto = await service.CreateAsync(req, ct);
        return CreatedAtAction(nameof(GetById), new { id = dto.Id }, dto);
    }
}
```

### `src/ParkEasy.Api/Controllers/SensorsController.cs`

- **What it is:** The sensors endpoints.
- **What goes inside:** Thin actions: read the DTO, call a service, return the right status code.
- **Sample:** below.

```csharp
[ApiController]
[Route("api/v1/quotes")]
public sealed class QuotesController(IQuoteService service) : ControllerBase
{
    [HttpPost]
    [ProducesResponseType<QuoteDto>(StatusCodes.Status201Created)]
    public async Task<IActionResult> Create(CreateQuoteRequest req, CancellationToken ct)
    {
        var dto = await service.CreateAsync(req, ct);
        return CreatedAtAction(nameof(GetById), new { id = dto.Id }, dto);
    }
}
```

## How this fits the project

- The Angular screens in M6 call these endpoints.
- Admin work starts here.

## How to test

**Step 1: Start what you need**

```bash
cp -n .env.example .env              # first time only
docker compose --profile infra up -d
docker compose ps                     # wait until sqlserver shows healthy
dotnet ef database update --project src/ParkEasy.Infrastructure --startup-project src/ParkEasy.Api
dotnet run --project src/ParkEasy.Api       # terminal 1, keep it open
```

- The API runs on http://localhost:5080. Swagger is at http://localhost:5080/swagger.

**Step 2: Run the checks**

```bash
API=http://localhost:5080
curl -s "$API/openapi/v1.json" | jq -r '.paths | keys[]'   # list every endpoint
```

**Step 3: Check the result**

- Check in and out with a booking code.
- Then post a sensor event without a key.

## Common mistakes

- Returning the EF entity. You leak fields and create loops in JSON.
- Returning 200 for every result, including errors.
- Putting business rules in the controller. Keep controllers thin.
- Returning a whole table with no paging.

## Hints

- `[ApiController]` returns 400 for a bad model with no extra code.
- Return `CreatedAtAction(...)` from POST. It sets the Location header.
- Call `builder.Services.AddProblemDetails()` once in `Program.cs`.
- Never return an entity. Map it to a DTO in one place.

## Learn more

- [Create web APIs with ASP.NET Core](https://learn.microsoft.com/aspnet/core/web-api/)
- [FluentValidation docs](https://docs.fluentvalidation.net/)
- [Handle errors in ASP.NET Core APIs](https://learn.microsoft.com/aspnet/core/web-api/handle-errors)

## Done when

- [ ] The API rejects events without a valid key.
- [ ] v1 responses stay the same after v2.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 12 "Document the API with OpenAPI and add Razor admin pages" "M3: REST API" "m3,api,mvc" <<'BODY'
- **Milestone:** M3: REST API
- **Course modules:** 6
- **Branch:** `feature/issue-12-openapi-admin-pages`
- **Depends on:** #9

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- The API document is the contract for the Angular work.
- Admin pages practise MVC and Razor.
- The Angular team needs to know every endpoint, its input and its errors.
- A good OpenAPI document answers those questions without a meeting.
- Admins need simple screens for setup data. Razor Pages build them fast.
- You learn XML comments, response types, tag helpers and MVC.

## Example

1. Karan opens `/swagger` and picks a POST endpoint.
2. He sees a sample request, and the 201, 400 and 404 answers.
3. He opens `/admin`, leaves a required field empty and clicks Save.
4. The page shows a red message under that field. Nothing saves.

## The idea in simple words

- The **OpenAPI** document lists every endpoint, its input and its possible answers.
- Swagger UI reads that document and gives you a test page in the browser.
- The Angular team builds against this document. It is a contract.
- **Razor Pages** build HTML on the server. Admins use them for simple screens.

## The picture

```mermaid
flowchart LR
  Code["Controllers + XML comments"] --> Doc["/openapi/v1.json"]
  Doc --> UI["Swagger UI /swagger"]
  Doc --> NG["Angular team"]
  Admin["Admin user"] --> Razor["Razor pages /admin"] --> Api["ParkEasy.Api"]
```

## Words to know

- **OpenAPI and Swagger:** OpenAPI is a JSON description of every endpoint. Swagger UI turns it into a test page.
- **Razor Pages:** Server-side HTML pages in ASP.NET Core. C# fills the page before it reaches the browser.
- **Validation:** Checks on the input before you use it, such as "quantity above 0".
- **View:** A saved SELECT query. You read it like a table.

## What to build

- [ ] The starter code serves the OpenAPI document and Swagger UI. Complete the document.
- [ ] Add XML comments, request examples and error responses to every endpoint.
- [ ] Add Razor pages under `/admin` for:
  - lots and levels
  - tariffs
  - sensor devices
- [ ] Use tag helpers, strongly typed models and validation.
- [ ] Add a shared layout and partial views.
- [ ] Show success messages with TempData.

## Files to create or update

### `src/ParkEasy.Api/Pages/Admin/**`

- **What it is:** The Razor admin pages.
- **What goes inside:** One Razor page per admin screen. The `.cshtml` file holds HTML. The `.cshtml.cs` file holds logic.
- **Sample:** below.

```html
<form method="post">
  <label asp-for="Input.Name"></label>
  <input asp-for="Input.Name" class="form-control" />
  <span asp-validation-for="Input.Name" class="text-danger"></span>
  <button class="btn btn-primary">Save</button>
</form>
```

### `src/ParkEasy.Api/Program.cs`

- **What it is:** App start-up and service registration.
- **What goes inside:** Service registration and the request pipeline. Add only the lines this issue needs.

## How this fits the project

- The OpenAPI document is the contract for the Angular work.
- Keep it up to date in every PR.

## How to test

**Step 1: Start what you need**

```bash
cp -n .env.example .env              # first time only
docker compose --profile infra up -d
docker compose ps                     # wait until sqlserver shows healthy
dotnet ef database update --project src/ParkEasy.Infrastructure --startup-project src/ParkEasy.Api
dotnet run --project src/ParkEasy.Api       # terminal 1, keep it open
```

- The API runs on http://localhost:5080. Swagger is at http://localhost:5080/swagger.

**Step 2: Run the checks**

```bash
API=http://localhost:5080
curl -s "$API/openapi/v1.json" | jq '.paths | keys'
# Open these pages in the browser:
#   http://localhost:5080/swagger
#   http://localhost:5080/admin
```

**Step 3: Check the result**

- Swagger shows a summary and the response codes for every endpoint.
- An admin form shows a validation message for bad data.
- A success message appears after a save.

## Common mistakes

- Leaving endpoints with no summary or response codes.
- Writing admin pages with no validation.
- Forgetting `<GenerateDocumentationFile>` in the API `.csproj`. XML comments then never show.

## Hints

- Turn on XML docs: add `<GenerateDocumentationFile>true</GenerateDocumentationFile>` to the API project.
- Add `[ProducesResponseType]` to show each response code.
- Add Razor Pages with `builder.Services.AddRazorPages()` and `app.MapRazorPages()`.
- Put shared markup in `Pages/Shared/_Layout.cshtml`.

## Learn more

- [OpenAPI in ASP.NET Core](https://learn.microsoft.com/aspnet/core/fundamentals/openapi/overview)
- [Razor Pages introduction](https://learn.microsoft.com/aspnet/core/razor-pages/)

## Done when

- [ ] Every endpoint has a summary and documented responses.
- [ ] Admin pages use strongly typed models.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 13 "Add JWT authentication with refresh tokens and roles" "M4: Security, Testing, Logging and Clean Code" "m4,security" <<'BODY'
- **Milestone:** M4: Security, Testing, Logging and Clean Code
- **Course modules:** 7
- **Branch:** `feature/issue-13-jwt-auth`
- **Depends on:** #9

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- Every action must belong to a verified user.
- Sessions must expire safely.
- The app must know who sends each request.
- A short JWT limits the damage when someone steals it.
- Refresh tokens keep users logged in without long-lived JWTs.
- Rotation catches a stolen refresh token: the old one stops working at once.
- You learn password hashing, tokens, claims and roles.

## Example

1. A Driver logs in. The API returns a JWT that expires in 15 minutes.
2. Angular sends the JWT with every call. The API reads the role from it.
3. After 15 minutes, Angular calls `/auth/refresh` and gets a new pair.
4. An attacker tries the old refresh token. The API returns 401 and ends that session.

## The idea in simple words

- Login checks the password once. Then the API gives a **JWT**.
- The app sends the JWT with every call. The API checks its signature.
- The JWT expires in 15 minutes. A **refresh token** gets a new one.
- Each refresh gives a new refresh token. Reuse of an old one means theft, so the session ends.

## The picture

```mermaid
sequenceDiagram
  participant U as Driver
  participant API as ParkEasy.Api
  U->>API: POST /auth/login (email, password)
  API-->>U: accessToken (15 min) + refreshToken
  U->>API: GET /something + Bearer accessToken
  API-->>U: 200 OK
  U->>API: POST /auth/refresh (refreshToken)
  API-->>U: new accessToken + new refreshToken
```

## Words to know

- **JWT (JSON Web Token):** A signed text token that says who you are. The API checks the signature on every call.
- **Refresh token:** A long-lived token that gets a new short-lived JWT without a new login.
- **API versioning:** Keep `/api/v1` working while you add `/api/v2`. Old clients keep working.

## What to build

- [ ] Add register, login, refresh and logout endpoints under `/api/v1/auth`.
- [ ] Return `accessToken` and `refreshToken` from login.
- [ ] Add `GET /api/v1/auth/me`. It returns the current user and role.
- [ ] Seed one demo user per role, such as `driver@demo.local`. Read the password from `DEMO_PASSWORD`.
- [ ] Hash passwords with the ASP.NET Core Identity password hasher.
- [ ] Issue a 15-minute JWT with one of these roles:
  - Driver
  - Operator
  - Attendant
  - Admin
- [ ] Store refresh tokens as hashes.
- [ ] Rotate the refresh token on every use. Revoke it on logout.
- [ ] End the session when someone reuses an old refresh token.
- [ ] Read the signing key from user-secrets or environment variables.
- [ ] Lock the account after 5 failed logins.

## Files to create or update

### `src/ParkEasy.Api/Auth/**`

- **What it is:** Register, login, refresh and logout endpoints.
- **What goes inside:** The auth controller, the token service and the JWT settings class.
- **Sample:** below.

```csharp
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(o => o.TokenValidationParameters = new()
    {
        ValidIssuer = jwt.Issuer, ValidAudience = jwt.Audience,
        IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwt.SigningKey)),
        ClockSkew = TimeSpan.FromSeconds(30)
    });
```

### `src/ParkEasy.Infrastructure/Identity/**`

- **What it is:** Users, password hashing and refresh tokens.
- **What goes inside:** The user table, the password hasher and the refresh token store (hashes only).

## How this fits the project

- Every protected endpoint and every Angular screen uses this login.
- The policies issue builds on these roles.
- Later issues that need this work:
  - #14 Add resource-based authorization policies
  - #22 Build the Angular shell with routing, guards, interceptors and Bootstrap

## How to test

**Step 1: Start what you need**

```bash
cp -n .env.example .env              # first time only
docker compose --profile infra up -d
docker compose ps                     # wait until sqlserver shows healthy
dotnet ef database update --project src/ParkEasy.Infrastructure --startup-project src/ParkEasy.Api
dotnet run --project src/ParkEasy.Api       # terminal 1, keep it open
```

- The API runs on http://localhost:5080. Swagger is at http://localhost:5080/swagger.

**Step 2: Run the checks**

```bash
API=http://localhost:5080
set -a; . ./.env; set +a
curl -s -X POST "$API/api/v1/auth/login" -H "Content-Type: application/json" \
  -d "{\"email\":\"driver@demo.local\",\"password\":\"$DEMO_PASSWORD\"}" > login.json
TOKEN=$(jq -r .accessToken login.json); REFRESH=$(jq -r .refreshToken login.json)
curl -i "$API/api/v1/auth/me"                                   # no token: 401
curl -s "$API/api/v1/auth/me" -H "Authorization: Bearer $TOKEN"   # your user and role
curl -s -X POST "$API/api/v1/auth/refresh" -H "Content-Type: application/json" -d "{\"refreshToken\":\"$REFRESH\"}"
curl -i -X POST "$API/api/v1/auth/refresh" -H "Content-Type: application/json" -d "{\"refreshToken\":\"$REFRESH\"}"   # reuse: 401
rm login.json
```

**Step 3: Check the result**

- The call with no token returns 401.
- `/auth/me` returns your user and role.
- The second refresh with the same token returns 401.
- The logs show no token or password.

## Common mistakes

- Storing passwords as plain text. Use the Identity password hasher.
- Putting the signing key in `appsettings.json` in Git.
- Logging the token or the password.
- Storing refresh tokens as plain text. Store a hash.

## Hints

- Keep the signing key in user-secrets: `dotnet user-secrets set "Jwt:SigningKey" "<32+ random characters>"`.
- Store only a SHA-256 hash of each refresh token.
- Read the role in C# with `User.FindFirstValue(ClaimTypes.Role)`.
- Set `ClockSkew` to a few seconds. The default allows 5 extra minutes.

## Learn more

- [JWT bearer authentication](https://learn.microsoft.com/aspnet/core/security/authentication/configure-jwt-bearer-authentication)
- [ASP.NET Core security overview](https://learn.microsoft.com/aspnet/core/security/)

## Done when

- [ ] Reuse of a rotated refresh token fails and ends the session.
- [ ] No log line contains a token or password.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 14 "Add resource-based authorization policies" "M4: Security, Testing, Logging and Clean Code" "m4,security" <<'BODY'
- **Milestone:** M4: Security, Testing, Logging and Clean Code
- **Course modules:** 7, 20
- **Branch:** `feature/issue-14-resource-based-authorization`
- **Depends on:** #13

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- Roles say who you are.
- Resource policies say whether this lot or booking is yours.
- Every operator has the Operator role. A role check alone lets one operator edit another's lot.
- Drivers must see and cancel only their own bookings.
- Attendants work at one lot. They must not check in cars at other lots.
- You learn policies, handlers, 401 and 403.

## Example

1. Operator Meena changes prices at her lot 2. The API returns 204.
2. Operator Raj tries to change lot 2. The API returns 403.
3. Driver Anil cancels Bina's booking by changing the id. The API returns 403.
4. An attendant of lot 1 tries a check-in at lot 3. The API returns 403.

## The idea in simple words

- A **role** says who you are, such as Driver.
- A **resource policy** asks a second question: is this record yours?
- The handler loads the record and compares its owner with the user id.
- The API returns **401** with no login and **403** for the wrong user.

## The picture

```mermaid
flowchart LR
  Req["Request with JWT"] --> Auth{"Logged in?"}
  Auth -- no --> R401["401"]
  Auth -- yes --> Role{"Right role?"}
  Role -- no --> R403["403"]
  Role -- yes --> Own{"Owns this record?"}
  Own -- no --> R403
  Own -- yes --> Ok["Run the action"]
```

## Words to know

- **Authorization policy:** A named rule, such as "owns this record". The API checks it before an action runs.

## What to build

- [ ] Add an `OwnsLot` policy for operator actions.
- [ ] Add an `OwnsBooking` policy for drivers.
- [ ] Let attendants check in and out only at their assigned lots.
- [ ] Write integration tests that call each endpoint as the wrong user.

## Files to create or update

### `src/ParkEasy.Api/Authorization/**`

- **What it is:** Policies and authorization handlers.
- **What goes inside:** One requirement class and one handler per policy. The handler compares the owner id with the user id.
- **Sample:** below.

```csharp
public sealed class OwnsRecordHandler : AuthorizationHandler<OwnsRecordRequirement, Booking>
{
    protected override Task HandleRequirementAsync(
        AuthorizationHandlerContext ctx, OwnsRecordRequirement req, Booking record)
    {
        if (record.OwnerId == ctx.User.FindFirstValue(ClaimTypes.NameIdentifier))
            ctx.Succeed(req);
        return Task.CompletedTask;
    }
}
```

### `tests/ParkEasy.IntegrationTests/AuthorizationTests.cs`

- **What it is:** Tests for authorization.
- **What goes inside:** Tests that start the API with `WebApplicationFactory` and a real SQL Server from Testcontainers.
- **Sample:** below.

```csharp
public sealed class BookingApiTests(ApiFactory factory) : IClassFixture<ApiFactory>
{
    [Fact]
    public async Task Post_WithBadInput_Returns400()
    {
        var client = factory.CreateClient();
        var res = await client.PostAsJsonAsync("/api/v1/bookings", new { });
        Assert.Equal(HttpStatusCode.BadRequest, res.StatusCode);
    }
}
```

## How this fits the project

- Every write endpoint uses these policies.
- The M8 security review tests them again.
- Later issues that need this work:
  - #16 Reach 60% coverage and pass the Sonar quality gate
  - #37 Run the OWASP Top 10 and LLM Top 10 security review

## How to test

**Step 1: Start what you need**

- Docker must run. The tests start SQL Server in a container.

**Step 2: Run the checks**

```bash
dotnet test --filter Authorization
```

**Step 3: Check the result**

- All tests pass.

## Common mistakes

- Checking only the role. Any user of that role can then change anyone's data.
- Trusting an owner id that the client sends in the body.
- Testing only as the right user.

## Hints

- Use `IAuthorizationService.AuthorizeAsync(User, resource, "PolicyName")` for checks on one record.
- Test each action as the owner, as another user and with no token.
- Return 403 for the wrong user and 401 for no token.

## Learn more

- [Resource-based authorization](https://learn.microsoft.com/aspnet/core/security/authorization/resourcebased)
- [ASP.NET Core security overview](https://learn.microsoft.com/aspnet/core/security/)

## Done when

- [ ] Another driver's booking returns 403.
- [ ] Every write endpoint has an explicit policy.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 15 "Add global error handling and structured logging" "M4: Security, Testing, Logging and Clean Code" "m4,quality,logging" <<'BODY'
- **Milestone:** M4: Security, Testing, Logging and Clean Code
- **Course modules:** 6, 9
- **Branch:** `feature/issue-15-errors-logging`
- **Depends on:** #9

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- Clear errors and searchable logs make the system easy to support.
- Without one error handler, each endpoint answers errors in its own way.
- Stack traces in responses help attackers and confuse users.
- When a user reports a problem, the correlation id finds every log line in seconds.
- Private data in logs breaks privacy rules. Masking stops that.
- You learn middleware, ProblemDetails and Serilog.

## Example

1. A user asks for record 999999. It does not exist.
2. The service throws `KeyNotFoundException`. The handler returns 404 ProblemDetails.
3. The response carries the trace id. The log line carries the same id.
4. Support searches the logs for that id and finds the whole story.

## The idea in simple words

- One **middleware** catches every error in one place.
- It turns a domain exception into the right status code and a ProblemDetails body.
- Users never see a stack trace. Developers see it in the logs.
- **Structured logs** have named fields. You can search them by order id or user.
- A **correlation id** ties all log lines of one request together.

## The picture

```mermaid
flowchart LR
  Req["Request + X-Correlation-Id"] --> MW["Error middleware"] --> Ctl["Controller"]
  Ctl -- exception --> MW
  MW --> Resp["ProblemDetails 4xx or 500"]
  MW --> Log["Serilog log line with the same id"]
```

## Words to know

- **Structured logging:** Logs with named fields, such as `{OrderId}`, so you can search them.
- **Middleware:** Code that runs on every request before and after your controller, like a gate.
- **HTTP status code:** The result number, such as 201 created, 400 bad input or 409 conflict.
- **ProblemDetails:** A standard JSON shape for API errors, with a title, status and details.
- **Correlation id:** One id that travels with a request through every service and log line.
- **Masking:** Hide private data in logs, such as `98******10` for a phone number.
- **Project reference:** A line in a `.csproj` that lets one .NET project use the code of another.

## What to build

- [ ] Write exception middleware that maps:
  - domain exceptions to 400, 404, 409 or 422
  - everything else to 500
  - every error to ProblemDetails
- [ ] Log each request with Serilog.
- [ ] Add a correlation id (`X-Correlation-Id`) and the user id to every log line.
- [ ] Mask these fields in logs:
  - vehicle numbers
  - phone numbers
  - payment references
- [ ] Write plain console logs in development and JSON logs in containers.

## Files to create or update

### `src/ParkEasy.Api/Middleware/**`

- **What it is:** Error-handling and request-logging middleware.
- **What goes inside:** An exception handler that maps each exception type to a status code and ProblemDetails.
- **Sample:** below.

```csharp
public sealed class DomainExceptionHandler(IProblemDetailsService pd) : IExceptionHandler
{
    public async ValueTask<bool> TryHandleAsync(HttpContext ctx, Exception ex, CancellationToken ct)
    {
        ctx.Response.StatusCode = ex switch
        {
            KeyNotFoundException => 404,
            InvalidOperationException => 409,
            _ => 500
        };
        return await pd.TryWriteAsync(new() { HttpContext = ctx, Exception = ex });
    }
}
```

### `src/ParkEasy.Api/Program.cs`

- **What it is:** App start-up and service registration.
- **What goes inside:** Service registration and the request pipeline. Add only the lines this issue needs.

## How this fits the project

- Every later endpoint returns errors in this format.
- The Angular error interceptor reads it in M7.
- Later issues that need this work:
  - #16 Reach 60% coverage and pass the Sonar quality gate

## How to test

**Step 1: Start what you need**

```bash
cp -n .env.example .env              # first time only
docker compose --profile infra up -d
docker compose ps                     # wait until sqlserver shows healthy
dotnet ef database update --project src/ParkEasy.Infrastructure --startup-project src/ParkEasy.Api
dotnet run --project src/ParkEasy.Api       # terminal 1, keep it open
```

- The API runs on http://localhost:5080. Swagger is at http://localhost:5080/swagger.

**Step 2: Run the checks**

```bash
API=http://localhost:5080
set -a; . ./.env; set +a              # load DEMO_PASSWORD from .env
TOKEN=$(curl -s -X POST "$API/api/v1/auth/login" -H "Content-Type: application/json" \
  -d "{\"email\":\"driver@demo.local\",\"password\":\"$DEMO_PASSWORD\"}" | jq -r .accessToken)
curl -i "$API/api/v1/lots/999999" -H "Authorization: Bearer $TOKEN"                  # 404
curl -i -X POST "$API/api/v1/lots" -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" -d '{}'   # 400
curl -i "$API/api/v1/lots/999999" -H "Authorization: Bearer $TOKEN" -H "X-Correlation-Id: test-123"
```

**Step 3: Check the result**

- Each error returns `application/problem+json`.
- No response shows a stack trace.
- The API log lines for the last call show `test-123`.

## Common mistakes

- `try` and `catch` in every controller. Use one handler.
- Logging with string joins, such as `"Order " + id`. Use `{OrderId}` fields.
- Logging phone numbers or tokens.

## Hints

- Write an `IExceptionHandler`. Register it with `AddExceptionHandler<T>()`.
- Add Serilog with `builder.Services.AddSerilog(...)`. Read its settings from `appsettings.json`.
- Add the correlation id to every log line with `LogContext.PushProperty`.
- Write a masking test: log a phone number, then check the output hides it.

## Learn more

- [Handle errors in ASP.NET Core APIs](https://learn.microsoft.com/aspnet/core/web-api/handle-errors)
- [Serilog for ASP.NET Core](https://github.com/serilog/serilog-aspnetcore)

## Done when

- [ ] No response contains a stack trace.
- [ ] All log lines for one request share one correlation id.
- [ ] A test proves the masking works.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 16 "Reach 60% coverage and pass the Sonar quality gate" "M4: Security, Testing, Logging and Clean Code" "m4,testing,ci" <<'BODY'
- **Milestone:** M4: Security, Testing, Logging and Clean Code
- **Course modules:** 8
- **Branch:** `feature/issue-16-coverage-sonar`
- **Depends on:** #14, #15

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- Tests protect everything you build in M5 to M8.
- This issue is the Assessment 3 checkpoint.
- M5 to M8 change a lot of code. Tests tell you at once when something breaks.
- Unit tests check the rules fast. Integration tests check the real SQL and HTTP.
- Sonar finds bugs and risky code that a reviewer can miss.
- This issue is the Assessment 3 checkpoint.

## Example

1. Coverage starts at 31%. The pod lists the services with the most rules.
2. Each member writes `[Theory]` tests for one service with Moq.
3. Two members write integration tests with a real SQL Server container.
4. Coverage reaches 64%. Sonar passes. The PR merges.

## The idea in simple words

- A **unit test** checks one class alone. Mocks stand in for its helpers.
- An **integration test** runs the real API against a real database in Docker.
- **Coverage** shows which lines tests run. It does not prove the tests are good.
- **Sonar** scans for bugs and smells. Its quality gate can fail the PR.

## The picture

```mermaid
flowchart TB
  U["Unit tests: many, fast, mocks"] --> I["Integration tests: fewer, real SQL in Docker"]
  I --> CI["CI: coverage report + Sonar gate"]
  CI --> PR{"PR can merge?"}
```

## Words to know

- **Code coverage:** The share of code lines that your tests run. Tests at 60% run 6 of every 10 lines.
- **Sonar quality gate:** A scan of your code for bugs, smells and coverage. The PR fails if the scan finds serious problems.
- **Model quality gate:** A CI step that fails when a model's metric drops below a set limit.
- **Mock (Moq):** A fake object for a test. It returns what you tell it and records each call.
- **xUnit `[Theory]`:** One test method that runs once for each row of data you give it.
- **WebApplicationFactory:** Starts your whole API in memory for a test, with no real web server.
- **Testcontainers:** A library that starts a real SQL Server in Docker for a test, then removes it.
- **CI (continuous integration):** GitHub Actions builds and tests every PR on a clean machine. A red check blocks the merge.

## What to build

- [ ] Write unit tests for application services with Moq and `[Theory]` data.
- [ ] Verify calls with Moq. Use callbacks and `It` matchers where they help.
- [ ] Write integration tests with WebApplicationFactory and Testcontainers SQL Server.
- [ ] Share one container across tests with `ICollectionFixture`.
- [ ] Collect coverage in CI with coverlet. Show it in the run summary.
- [ ] Run SonarCloud (or a SonarQube container) on every PR with a quality gate.
- [ ] Ask the course lead to save `SONAR_TOKEN` as a repository secret.

## Files to create or update

### `tests/**`

- **What it is:** Unit and integration tests.
- **What goes inside:** Unit tests in `{P}.UnitTests` and integration tests in `{P}.IntegrationTests`.
- **Sample:** below.

```csharp
var repo = new Mock<IRepository>();
repo.Setup(r => r.GetAsync(1, It.IsAny<CancellationToken>())).ReturnsAsync(sample);
var svc = new SampleService(repo.Object);
await svc.DoWorkAsync(1, CancellationToken.None);
repo.Verify(r => r.SaveAsync(It.IsAny<CancellationToken>()), Times.Once);
```

### `.github/workflows/ci.yml`

- **What it is:** The CI pipeline that runs on every PR.
- **What goes inside:** Jobs and steps that GitHub runs on every PR. Each step is one command.
- **Sample:** below.

```yaml
jobs:
  backend:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-dotnet@v4
        with: { global-json-file: global.json }
      - run: dotnet build -c Release
      - run: dotnet format --verify-no-changes
      - run: dotnet test -c Release
```

### `sonar-project.properties`

- **What it is:** SonarCloud project settings.
- **What goes inside:** The Sonar project key, the organization and the coverage report path.
- **Sample:** below.

```ini
sonar.projectKey=gu-code-dev_parkeasy
sonar.organization=gu-code-dev
sonar.cs.opencover.reportsPaths=**/coverage.opencover.xml
```

## How this fits the project

- These tests protect every change in M5 to M8.
- CI blocks any PR that breaks them.

## How to test

**Step 1: Start what you need**

- Docker must run. The tests start SQL Server in a container.

**Step 2: Run the checks**

```bash
dotnet test --collect:"XPlat Code Coverage"
dotnet tool install -g dotnet-reportgenerator-globaltool
reportgenerator -reports:"tests/**/coverage.cobertura.xml" -targetdir:coverage -reporttypes:"Html;TextSummary"
cat coverage/Summary.txt
```

**Step 3: Check the result**

- `Summary.txt` shows 60% line coverage or more for Application and Api.
- The SonarCloud check on the PR shows a passed quality gate.

## Common mistakes

- Tests that check nothing, only to raise coverage.
- Using the EF Core in-memory provider. It skips real SQL rules.
- Tests that depend on each other's data or order.

## Hints

- Start with the services that hold the most rules.
- Use `[Theory]` with `[InlineData]` to test many cases in one test.
- Point `WebApplicationFactory<Program>` at the Testcontainers connection string.
- Sign in to SonarCloud with GitHub. The course lead saves `SONAR_TOKEN` as a repository secret.

## Learn more

- [Unit testing C# with xUnit](https://learn.microsoft.com/dotnet/core/testing/unit-testing-csharp-with-xunit)
- [Moq quickstart](https://github.com/devlooped/moq/wiki/Quickstart)
- [Integration tests in ASP.NET Core](https://learn.microsoft.com/aspnet/core/test/integration-tests)
- [Testcontainers for .NET](https://dotnet.testcontainers.org/)
- [SonarQube Cloud docs](https://docs.sonarsource.com/sonarqube-cloud/)

## Done when

- [ ] Line coverage reaches 60% on Application and Api.
- [ ] The quality gate passes with no blocker or critical issue.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 17 "Refactor tariffs and services to SOLID patterns" "M4: Security, Testing, Logging and Clean Code" "m4,design" <<'BODY'
- **Milestone:** M4: Security, Testing, Logging and Clean Code
- **Course modules:** 10
- **Branch:** `feature/issue-17-refactor-tariffs`
- **Depends on:** #10

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- Each pattern here solves a real problem.
- Lots add new tariffs often: weekend, night, EV, festival.
- With a strategy and a factory, a new tariff is one new class.
- Sensors from two vendors send different JSON. An adapter hides the difference.
- You learn SOLID, strategy, factory, repository, unit of work and adapter.

## Example

1. The mall asks for a weekend tariff: ₹60 per hour, maximum ₹300 a day.
2. A member adds `WeekendTariff`. The factory picks it on Saturday and Sunday.
3. No other class changes. All old tests still pass.
4. Vendor B's sensor JSON goes through `VendorBSensorAdapter` into the same event.

## The idea in simple words

- **SOLID** is five rules for code that is easy to change.
- The **strategy** pattern swaps one behaviour for another behind one interface.
- The **repository** hides database code. Services then stay simple to test.
- The **adapter** makes an outside format fit your own interface.
- Add a pattern only when it solves a real problem in your code.

## The picture

```mermaid
classDiagram
  class IStrategy {
    <<interface>>
    +Apply()
  }
  IStrategy <|.. StrategyA
  IStrategy <|.. StrategyB
  Service --> IStrategy : uses
  Factory --> IStrategy : creates
```

## Words to know

- **SOLID:** Five design rules. The best known: one class, one job, and depend on interfaces.
- **Strategy pattern:** Several classes share one interface. The code picks one at run time.
- **Factory:** A small class that decides which object to create.
- **Repository pattern:** A class that hides database code behind simple methods, such as `GetById`.
- **Unit of work:** One object that saves all changes of one task together.
- **Adapter pattern:** A wrapper that makes one interface fit another, like a travel plug.
- **Pull request (PR):** A request to merge your branch into `dev`. Teammates review it, and CI tests it.

## What to build

- [ ] Use a strategy and a factory for tariffs.
- [ ] Add a new tariff without changing existing classes.
- [ ] Add a repository and a unit of work for bookings and invoices.
- [ ] Add an adapter for different sensor payload formats.
- [ ] Show one SOLID principle before and after in the PR.

## Files to create or update

### `src/ParkEasy.Application/**`

- **What it is:** Application services, DTOs and interfaces.

### `src/ParkEasy.Infrastructure/**`

- **What it is:** Database, file and external service code.

## How this fits the project

- Clean interfaces make M5 and M7 easier.
- New features plug in without changes to old classes.

## How to test

**Step 1: Run the checks**

```bash
dotnet test
```

**Step 2: Check the result**

- All tests pass.

## Common mistakes

- Adding patterns with no problem to solve.
- Large refactors with no tests. Change one thing, then run the tests.
- Interfaces with one huge list of methods.

## Hints

- Change one thing at a time. Run the tests after each change.
- Register each strategy in DI. Pick one with a small factory.
- Show the before and after code in the PR description.

## Learn more

- [Design patterns, explained with pictures](https://refactoring.guru/design-patterns)

## Done when

- [ ] A new tariff shows the open/closed principle.
- [ ] Services depend only on interfaces.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 18 "Train the hourly occupancy forecast with SSA" "M5: AI I - Train and Serve the Models" "m5,ai,ml" <<'BODY'
- **Milestone:** M5: AI I - Train and Serve the Models
- **Course modules:** 21
- **Branch:** `feature/issue-18-train-hourly-occupancy`
- **Depends on:** #5

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- Drivers and operators need to know when a lot will be full.
- Drivers want to know: will the lot be full when I arrive?
- Operators use the same forecast to plan staff and prices.
- Bounds show how sure the forecast is.
- You learn time series, SSA, horizons, bounds and backtests.

## Example

1. The hourly series for lot 2 cars has 8,760 points.
2. SSA forecasts 92% busy at 18:00 tomorrow, with bounds 85% to 98%.
3. The baseline (same hour last week) has MAE 9 points. SSA has MAE 6.
4. `models/metrics.json` stores the MAE for each lot.

## The idea in simple words

- A **model** learns a pattern from past data. Then it predicts new cases.
- **Features** are the inputs. The **label** is the answer the model learns.
- Train on older data. Test on newer data the model never saw.
- Compare with a simple **baseline**. A model must beat it to earn its place.
- Save the metrics and the model file. CI checks them later.

## The picture

```mermaid
flowchart LR
  Data["data/generated"] --> Split{"split by date"}
  Split --> Train["older rows: train"]
  Split --> Test["newest rows: test"]
  Train --> Model["model.zip"]
  Model --> Score["score on test rows"]
  Test --> Score
  Base["baseline guess"] --> Score
  Score --> M["models/metrics.json"]
```

## Words to know

- **Forecast (SSA):** A time-series model. It learns the pattern of past weeks to predict the next ones.
- **LINQ:** C# query methods such as `Where`, `GroupBy` and `Average` that work on lists and on the database.
- **Metric:** A number that scores a model. RMSE and MAE measure the average error.

## What to build

- [ ] Build an hourly series per lot and slot type with LINQ.
- [ ] Train `ForecastBySsa` with a 24-hour horizon and 90% bounds.
- [ ] Test on the last 4 weeks. Compare with the same hour last week.
- [ ] Write the metrics to `models/metrics.json`. Save one model per lot.

## Files to create or update

### `src/ParkEasy.ML/**`

- **What it is:** Model input and output classes and shared ML code.
- **What goes inside:** The model input class (features and label) and the output class (prediction).
- **Sample:** below.

```csharp
public sealed class PriceInput
{
    public float Month { get; set; }
    public float LastYearSameWeek { get; set; }
    public float Label { get; set; }   // the answer the model learns
}
```

### `src/ParkEasy.ML.Trainer/**`

- **What it is:** Training commands, metrics and model files.
- **What goes inside:** The training command: load data, split by date, train, score, compare with the baseline, save.
- **Sample:** below.

```csharp
var ml = new MLContext(seed: 42);
var data = ml.Data.LoadFromEnumerable(rows);
var train = ml.Data.FilterRowsByColumn(data, "DayIndex", upperBound: cutOff);
var test  = ml.Data.FilterRowsByColumn(data, "DayIndex", lowerBound: cutOff);
var model = pipeline.Fit(train);
var m = ml.Regression.Evaluate(model.Transform(test));
Console.WriteLine($"RMSE {m.RootMeanSquaredError:F2}");
```

## How this fits the project

- The serving issue loads this model.
- The CI model gate checks its metrics.
- Later issues that need this work:
  - #20 Serve predictions and the capped dynamic price
  - #21 Turn on the model quality gate in CI

## How to test

**Step 1: Start what you need**

```bash
dotnet run --project tools/ParkEasy.DataGen -- generate --seed 42 --out data/generated
```

**Step 2: Run the checks**

```bash
dotnet run --project src/ParkEasy.ML.Trainer -- train occupancy
cat models/metrics.json
```

**Step 3: Check the result**

- `models/metrics.json` shows the new metrics.

## Common mistakes

- A random split on time data. The model then peeks at the future.
- No baseline. You cannot tell if the model helps.
- No seed. The metrics change on every run.
- Features that hold the answer, such as the final price itself.

## Hints

- Generate the data first: `dotnet run --project tools/ParkEasy.DataGen -- generate --seed 42 --out data/generated`.
- Use `new MLContext(seed: 42)`. Results then repeat on every run.
- Split time-based data by date. A random split leaks the future into training.
- Compare every model with a simple baseline, such as last week's average.

## Learn more

- [ML.NET tutorials](https://learn.microsoft.com/dotnet/machine-learning/)

## Done when

- [ ] The model beats the baseline MAE.
- [ ] The same seed gives the same metrics.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 19 "Train the stay-length regression model" "M5: AI I - Train and Serve the Models" "m5,ai,ml" <<'BODY'
- **Milestone:** M5: AI I - Train and Serve the Models
- **Course modules:** 21
- **Branch:** `feature/issue-19-train-stay-length`
- **Depends on:** #5

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- The booked time is a poor guide to when a slot frees up.
- History does better.
- Drivers often stay longer or shorter than they book.
- A good guess of the real stay helps show when a slot will free up.
- Feature importance shows which inputs matter, in words a driver understands.
- You learn regression, FastTree, baselines and feature importance.

## Example

1. Anil books 2 hours on a Monday at 09:00 near the offices.
2. The model predicts a real stay of 2 hours 40 minutes.
3. The baseline (booked time) has MAE 38 minutes. The model has MAE 22.
4. Arrival hour and weekday matter most. The PR explains why.

## The idea in simple words

- A **model** learns a pattern from past data. Then it predicts new cases.
- **Features** are the inputs. The **label** is the answer the model learns.
- Train on older data. Test on newer data the model never saw.
- Compare with a simple **baseline**. A model must beat it to earn its place.
- Save the metrics and the model file. CI checks them later.

## The picture

```mermaid
flowchart LR
  Data["data/generated"] --> Split{"split by date"}
  Split --> Train["older rows: train"]
  Split --> Test["newest rows: test"]
  Train --> Model["model.zip"]
  Model --> Score["score on test rows"]
  Test --> Score
  Base["baseline guess"] --> Score
  Score --> M["models/metrics.json"]
```

## Words to know

- **Regression:** A model that predicts a number, such as a price or a duration.
- **Feature:** One input column for a model, such as month or crop.

## What to build

- [ ] Use these features: lot, slot type, weekday, arrival hour, booked duration, holiday flag.
- [ ] Train FastTree regression. Compare it with the booked duration.
- [ ] Save the permutation feature importance.

## Files to create or update

### `src/ParkEasy.ML.Trainer/Stay/**`

- **What it is:** Training code for stay.
- **What goes inside:** The training command: load data, split by date, train, score, compare with the baseline, save.
- **Sample:** below.

```csharp
var ml = new MLContext(seed: 42);
var data = ml.Data.LoadFromEnumerable(rows);
var train = ml.Data.FilterRowsByColumn(data, "DayIndex", upperBound: cutOff);
var test  = ml.Data.FilterRowsByColumn(data, "DayIndex", lowerBound: cutOff);
var model = pipeline.Fit(train);
var m = ml.Regression.Evaluate(model.Transform(test));
Console.WriteLine($"RMSE {m.RootMeanSquaredError:F2}");
```

## How this fits the project

- The serving issue loads this model.
- The CI model gate checks its metrics.
- Later issues that need this work:
  - #20 Serve predictions and the capped dynamic price

## How to test

**Step 1: Start what you need**

```bash
dotnet run --project tools/ParkEasy.DataGen -- generate --seed 42 --out data/generated
```

**Step 2: Run the checks**

```bash
dotnet run --project src/ParkEasy.ML.Trainer -- train stay
cat models/metrics.json
```

**Step 3: Check the result**

- `models/metrics.json` shows the new metrics.

## Common mistakes

- A random split on time data. The model then peeks at the future.
- No baseline. You cannot tell if the model helps.
- No seed. The metrics change on every run.
- Features that hold the answer, such as the final price itself.

## Hints

- Generate the data first: `dotnet run --project tools/ParkEasy.DataGen -- generate --seed 42 --out data/generated`.
- Use `new MLContext(seed: 42)`. Results then repeat on every run.
- Split time-based data by date. A random split leaks the future into training.
- Compare every model with a simple baseline, such as last week's average.

## Learn more

- [ML.NET tutorials](https://learn.microsoft.com/dotnet/machine-learning/)

## Done when

- [ ] The model beats the baseline.
- [ ] The PR explains the feature importance.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 20 "Serve predictions and the capped dynamic price" "M5: AI I - Train and Serve the Models" "m5,ai,api" <<'BODY'
- **Milestone:** M5: AI I - Train and Serve the Models
- **Course modules:** 21, 6
- **Branch:** `feature/issue-20-serve-predictions`
- **Depends on:** #18, #19

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- A model helps only when the app uses it safely.
- A forecast only helps when the app turns it into a fair price.
- Caps protect drivers. The price can never jump above the operator's maximum.
- A reason code tells the driver why the price changed.
- You learn model serving, hot reload and safe business rules around a model.

## Example

1. The base tariff is ₹40 per hour. The forecast says 92% busy at 18:00.
2. The pricing service raises the price to ₹52. The cap is ₹60.
3. Quote v2 returns `price 52, reason HIGH_DEMAND, cap 60`.
4. With the model file missing, the endpoint returns 503. Quote v1 still works.

## The idea in simple words

- Training happens once. **Serving** runs the model on every request.
- `PredictionEnginePool` keeps ready model runners. It is fast and thread-safe.
- Every answer shows a range or a confidence and the model version.
- If the model file is missing, the API says 503. It never crashes.

## The picture

```mermaid
flowchart LR
  Req["GET /api/v1/predictions/..."] --> Pool["PredictionEnginePool"]
  File["models/*.zip"] -- hot reload --> Pool
  Pool --> Resp["range + modelVersion"]
  Pool -. file missing .-> E503["503 ProblemDetails"]
```

## Words to know

- **`PredictionEnginePool`:** A ready pool of model runners for the API. It is fast and safe with many users.
- **Hot reload:** The API picks up a new model file without a restart.
- **API versioning:** Keep `/api/v1` working while you add `/api/v2`. Old clients keep working.
- **Forecast (SSA):** A time-series model. It learns the pattern of past weeks to predict the next ones.
- **ProblemDetails:** A standard JSON shape for API errors, with a title, status and details.

## What to build

- [ ] Serve both models with `PredictionEnginePool` and hot reload.
- [ ] Add `GET /api/v1/predictions/occupancy?lotId=`.
- [ ] Write a pricing service. It moves the base tariff by forecast occupancy.
- [ ] Keep the price between the operator's minimum and maximum caps.
- [ ] Return the price, a reason code and the cap in quote v2.
- [ ] Return 503 ProblemDetails when a model is missing.

## Files to create or update

### `src/ParkEasy.Api/Controllers/PredictionsController.cs`

- **What it is:** The predictions endpoints.
- **What goes inside:** Thin actions: read the DTO, call a service, return the right status code.
- **Sample:** below.

```csharp
[ApiController]
[Route("api/v1/predictions")]
public sealed class PredictionsController(IPredictionService service) : ControllerBase
{
    [HttpPost]
    [ProducesResponseType<PredictionDto>(StatusCodes.Status201Created)]
    public async Task<IActionResult> Create(CreatePredictionRequest req, CancellationToken ct)
    {
        var dto = await service.CreateAsync(req, ct);
        return CreatedAtAction(nameof(GetById), new { id = dto.Id }, dto);
    }
}
```

### `src/ParkEasy.Application/Pricing/**`

- **What it is:** Services, DTOs and validators for pricing.
- **What goes inside:** Request and response DTOs, a validator per request, the service interface and its class.
- **Sample:** below.

```csharp
public sealed record CreatePredictionRequest(int CategoryId, decimal Quantity);

public sealed class CreatePredictionValidator : AbstractValidator<CreatePredictionRequest>
{
    public CreatePredictionValidator() => RuleFor(x => x.Quantity).GreaterThan(0);
}
```

## How this fits the project

- The Angular screens and the M7 AI features call these endpoints.
- Later issues that need this work:
  - #29 Push live slot updates with SignalR
  - #30 Build AI-native search and grounded price explanations

## How to test

**Step 1: Start what you need**

```bash
cp -n .env.example .env              # first time only
docker compose --profile infra up -d
docker compose ps                     # wait until sqlserver shows healthy
dotnet ef database update --project src/ParkEasy.Infrastructure --startup-project src/ParkEasy.Api
dotnet run --project src/ParkEasy.Api       # terminal 1, keep it open
```

- The API runs on http://localhost:5080. Swagger is at http://localhost:5080/swagger.

**Step 2: Run the checks**

```bash
API=http://localhost:5080
set -a; . ./.env; set +a              # load DEMO_PASSWORD from .env
TOKEN=$(curl -s -X POST "$API/api/v1/auth/login" -H "Content-Type: application/json" \
  -d "{\"email\":\"driver@demo.local\",\"password\":\"$DEMO_PASSWORD\"}" | jq -r .accessToken)
curl -s "$API/api/v1/predictions/occupancy?lotId=1" -H "Authorization: Bearer $TOKEN"
```

**Step 3: Check the result**

- Request quotes at peak and quiet hours.

## Common mistakes

- Creating a new `PredictionEngine` per request.
- Returning one exact number with no range.
- Loading the model from a hard-coded laptop path.

## Hints

- Register `PredictionEnginePool<TIn, TOut>` with `FromFile(..., watchForChanges: true)`.
- Never create a `PredictionEngine` per request. It is slow and not thread-safe.
- Return the model version with each prediction. It helps in Q&A and debugging.

## Learn more

- [Serve an ML.NET model in a web API](https://learn.microsoft.com/dotnet/machine-learning/how-to-guides/serve-model-web-api-ml-net)
- [ML.NET tutorials](https://learn.microsoft.com/dotnet/machine-learning/)

## Done when

- [ ] A test proves the price never goes above the cap.
- [ ] Responses include the model version.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 21 "Turn on the model quality gate in CI" "M5: AI I - Train and Serve the Models" "m5,ai,ci" <<'BODY'
- **Milestone:** M5: AI I - Train and Serve the Models
- **Course modules:** 18, 21
- **Branch:** `feature/issue-21-model-gate`
- **Depends on:** #18, #3

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- A model that gets worse is a bug.
- CI must catch it like a failing test.
- A change in features or data can make a model worse with no error message.
- The gate turns "the model got worse" into a red check, like a failing test.
- Faculty can see the metrics of every PR in the run summary.
- You learn to treat models like code: tested, reviewed and versioned.

## Example

1. The main model has an error of 210 on the test set. The limit is 250.
2. A member removes a feature by mistake. The error jumps to 290.
3. The `model-gate` job prints `FAIL` and exits with 1. The PR cannot merge.
4. The member puts the feature back. The gate turns green.

## The idea in simple words

- A model can get worse after a code change. That is a bug.
- The **model gate** retrains in CI and compares metrics with set limits.
- If a metric falls below its limit, the gate fails the PR, like a failing test.

## The picture

```mermaid
flowchart LR
  PR["PR"] --> Gen["generate data, seed 42"] --> Train["train-all"] --> Gate{"metrics above limits?"}
  Gate -- yes --> Green["green check"]
  Gate -- no --> Red["red check, PR blocked"]
```

## Words to know

- **Model quality gate:** A CI step that fails when a model's metric drops below a set limit.
- **CI (continuous integration):** GitHub Actions builds and tests every PR on a clean machine. A red check blocks the merge.
- **Seed:** A start number for the random generator. The same seed gives the same data every time.
- **Metric:** A number that scores a model. RMSE and MAE measure the average error.

## What to build

- [ ] Add the commands that CI calls:
  - `DataGen generate --seed 42 --out data/generated`
  - `ML.Trainer train-all`
  - `ML.Trainer gate`
- [ ] Ask the course lead to set the repository variable `ENABLE_MODEL_GATE=true`. This switches on the model-gate job.
- [ ] Read the thresholds from configuration.
- [ ] Upload `metrics.json` and the models as artifacts.

## Files to create or update

### `.github/workflows/ci.yml`

- **What it is:** The CI pipeline that runs on every PR.
- **What goes inside:** Jobs and steps that GitHub runs on every PR. Each step is one command.
- **Sample:** below.

```yaml
jobs:
  backend:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-dotnet@v4
        with: { global-json-file: global.json }
      - run: dotnet build -c Release
      - run: dotnet format --verify-no-changes
      - run: dotnet test -c Release
```

### `src/ParkEasy.ML.Trainer/QualityGate.cs`

- **What it is:** Compares model metrics with the thresholds.
- **What goes inside:** Read `metrics.json` and the limits. Print a table. Exit with 1 when a metric fails.
- **Sample:** below.

```csharp
var failed = limits.Where(l => metrics[l.Name] < l.Minimum).ToList();
foreach (var f in failed)
    Console.WriteLine($"FAIL {f.Name}: {metrics[f.Name]:F3} < {f.Minimum}");
return failed.Count == 0 ? 0 : 1;
```

## How this fits the project

- Every later model change must pass this gate.
- The M8 pipeline runs it before it builds images.
- Later issues that need this work:
  - #34 Extend CI into a CI/CD pipeline

## How to test

**Step 1: Run the checks**

```bash
dotnet run --project tools/ParkEasy.DataGen -- generate --seed 42 --out data/generated
dotnet run --project src/ParkEasy.ML.Trainer -- train-all
dotnet run --project src/ParkEasy.ML.Trainer -- gate
echo "exit code: $?"
cat models/metrics.json
```

**Step 2: Check the result**

- The gate exits with 0 when every metric meets its threshold.
- The gate exits with 1 after you raise a threshold above the metric.
- The PR run summary shows the metrics table.

## Common mistakes

- Limits so low that any model passes.
- Random data in CI. Use the fixed seed.
- Returning exit code 0 even when a check fails.

## Hints

- The course lead adds the variable under Settings, then Secrets and variables, then Actions.
- Return a non-zero exit code from the trainer when a check fails.
- Keep the thresholds in `appsettings.json`. Faculty can then review them in the PR.

## Learn more

- [GitHub Actions quickstart](https://docs.github.com/actions/writing-workflows/quickstart)
- [ML.NET tutorials](https://learn.microsoft.com/dotnet/machine-learning/)

## Done when

- [ ] The gate runs on every PR.
- [ ] The run summary shows the metrics.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 22 "Build the Angular shell with routing, guards, interceptors and Bootstrap" "M6: Angular Front End" "m6,frontend" <<'BODY'
- **Milestone:** M6: Angular Front End
- **Course modules:** 13, 14
- **Branch:** `feature/issue-22-angular-shell`
- **Depends on:** #13

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- The shell decides how every later screen loads, signs in and looks.
- Every screen in M6 and M7 sits inside this shell.
- Lazy routes keep the first page load small on a phone.
- Guards and the interceptor protect every page in one place.
- You learn routing, guards, interceptors, signals and Bootstrap layout.

## Example

1. A Driver logs in. The navbar shows only the Driver menu.
2. They type the admin URL by hand. The guard sends them back.
3. After 15 minutes the API returns 401. The interceptor refreshes once and retries.
4. The user never notices. The page just works.

## The idea in simple words

- The **shell** is the frame around every page: navbar, routes and login.
- **Lazy routes** load a page's code only when the user opens it.
- A **guard** stops a user from opening a page of another role.
- An **interceptor** adds the token to every call and refreshes it once on 401.
- A **signal** holds the current user. The navbar updates when it changes.

## The picture

```mermaid
flowchart LR
  Browser --> Router{"Angular router"}
  Router -- guard OK --> Page["lazy page"]
  Router -- guard fails --> Login["login page"]
  Page --> Svc["service"] --> Int["auth interceptor adds token"] --> API["API"]
```

## Words to know

- **Route guard:** Angular code that decides whether the user may open a page.
- **HTTP interceptor:** Angular code that sees every HTTP call. It can add a token or handle errors.
- **Lazy loading:** The browser downloads a page's code only when the user opens that page.
- **Signal:** An Angular value that tells the screen to update when it changes.
- **Environment file:** A TypeScript file with settings for one place, such as the API address in development.

## What to build

- [ ] Add lazy-loaded feature routes:
  - find (lots and slot map)
  - bookings
  - gate (attendant)
  - operator
  - admin
  - auth
- [ ] Build a Bootstrap 5 layout with a responsive navbar.
- [ ] Keep the current user in a signal inside an auth service.
- [ ] Add login and register pages.
- [ ] Write an auth interceptor. It adds the token and refreshes once on a 401.
- [ ] Add a role guard.
- [ ] Add typed environment files for the API base URL.

## Files to create or update

### `web/parkeasy-web/src/app/**`

- **What it is:** The Angular app.
- **What goes inside:** Feature folders with components, services, routes, guards and interceptors.
- **Sample:** below.

```typescript
export const authInterceptor: HttpInterceptorFn = (req, next) => {
  const token = inject(AuthService).token();
  return next(token ? req.clone({ setHeaders: { Authorization: `Bearer ${token}` } }) : req);
};
```

## How this fits the project

- Every M6 screen plugs into this shell.
- The interceptor and guards protect all of them.
- Later issues that need this work:
  - #23 Build the lot finder and live slot map
  - #24 Build the booking flow with a live quote
  - #25 Build the attendant gate screen and the operator dashboard

## How to test

**Step 1: Start what you need**

```bash
cp -n .env.example .env              # first time only
docker compose --profile infra up -d
docker compose ps                     # wait until sqlserver shows healthy
dotnet ef database update --project src/ParkEasy.Infrastructure --startup-project src/ParkEasy.Api
dotnet run --project src/ParkEasy.Api       # terminal 1, keep it open
cd web/parkeasy-web && npm ci && npx ng serve   # terminal 2, keep it open
```

- Open http://localhost:4200.

**Step 2: Run the checks**

```bash
cd web/parkeasy-web
npx ng build
npx ng test --watch=false --browsers=ChromeHeadless
```

**Step 3: Check the result**

- Each role sees only its own menu items.
- A route of another role sends you to the login page.
- The network tab loads a new file when you open a lazy route.
- `npx ng build` ends with no errors.

## Common mistakes

- Using `any` types. You lose the help of TypeScript.
- Storing the token in a URL or logging it.
- A refresh loop: the refresh call itself returns 401 and calls refresh again.

## Hints

- Generate a guard with `npx ng generate guard core/role`.
- Use `loadComponent` or `loadChildren` for lazy routes.
- Register interceptors with `provideHttpClient(withInterceptors([...]))`.
- Keep tokens out of URLs and out of console logs.

## Learn more

- [Angular tutorials](https://angular.dev/tutorials)
- [Angular routing](https://angular.dev/guide/routing)

## Done when

- [ ] The network tab shows lazy-loaded routes.
- [ ] Guards block the wrong role.
- [ ] The code has no `any` types.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 23 "Build the lot finder and live slot map" "M6: Angular Front End" "m6,frontend" <<'BODY'
- **Milestone:** M6: Angular Front End
- **Course modules:** 11, 14
- **Branch:** `feature/issue-23-lot-finder`
- **Depends on:** #22

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- Drivers need to see free slots at a glance.
- A driver at a traffic light needs the answer in one glance.
- Colours and shapes on a grid show free slots faster than a list.
- Keyboard support lets everyone use the map.
- You learn `combineLatest`, CSS Grid, ARIA and keyboard events.

## Example

1. Anil filters by area Sector 18 and slot type EV.
2. The list shows 2 lots. He opens lot 2.
3. The grid shows 12 green free slots and 30 red busy ones.
4. He tabs to slot E-03 and presses Enter. The time picker shows "likely full by 18:30".

## The idea in simple words

- A screen is a set of **components**. Each component has a template, a class and styles.
- Components show data. **Services** call the API.
- **Reactive forms** keep form rules in TypeScript, so you can test them.
- RxJS operators handle typing, timers and cancelled calls.
- Every screen works on a 360 px phone and with the keyboard.

## The picture

```mermaid
flowchart LR
  User --> Cmp["component template"]
  Cmp --> Form["reactive form + validators"]
  Cmp --> Svc["feature service"] --> API["API through the gateway"]
  API --> Svc --> Sig["signal or observable"] --> Cmp
```

## Words to know

- **RxJS operators:** Tools for streams of values. `debounceTime` waits for typing to pause. `switchMap` cancels old calls.
- **Accessibility:** Everyone can use the app: screen readers (ARIA labels), keyboard only and small phones.
- **Forecast (SSA):** A time-series model. It learns the pattern of past weeks to predict the next ones.

## What to build

- [ ] Build a lot list with filters. Combine them with `combineLatest`.
- [ ] Draw the slot map with CSS Grid. Colour each slot by status and type.
- [ ] Make the map work with the keyboard.
- [ ] Show a forecast hint next to the time picker.

## Files to create or update

### `web/parkeasy-web/src/app/find/**`

- **What it is:** Angular pages and services for find.
- **What goes inside:** A feature folder: a page component, smaller child components and one service for API calls.
- **Sample:** below.

```typescript
@Component({ selector: 'app-example', templateUrl: './example.html' })
export class ExamplePage {
  private api = inject(ExampleService);
  items = toSignal(this.api.list(), { initialValue: [] });
}
```

## How this fits the project

- The panel sees this screen in the final demo.
- The end-to-end issue connects it to the real backend.
- Later issues that need this work:
  - #26 Write Angular unit tests for components and services
  - #27 Connect Angular to the backend end to end
  - #29 Push live slot updates with SignalR
  - #30 Build AI-native search and grounded price explanations
  - #31 [Pod A] Add EV charging bays with charge-time limits

## How to test

**Step 1: Start what you need**

```bash
cp -n .env.example .env              # first time only
docker compose --profile infra up -d
docker compose ps                     # wait until sqlserver shows healthy
dotnet ef database update --project src/ParkEasy.Infrastructure --startup-project src/ParkEasy.Api
dotnet run --project src/ParkEasy.Api       # terminal 1, keep it open
cd web/parkeasy-web && npm ci && npx ng serve   # terminal 2, keep it open
```

- Open http://localhost:4200.

**Step 2: Run the checks**

```bash
cd web/parkeasy-web
npx ng test --watch=false --browsers=ChromeHeadless
```

**Step 3: Check the result**

- Open the map at 360 px width.
- The unit tests pass.

## Common mistakes

- Calling `HttpClient` straight from a component.
- Forgetting to unsubscribe. Use `takeUntilDestroyed()`.
- No loading or empty state. The user sees a blank page.
- Inputs with no label. Screen readers cannot name them.

## Hints

- Generate parts with the CLI, such as `npx ng generate component <feature>/<name>`.
- Keep API calls in services. Components only call services.
- Use `takeUntilDestroyed()` to stop subscriptions when a component closes.
- Check every screen at 360 px width in the browser dev tools.

## Learn more

- [Angular tutorials](https://angular.dev/tutorials)
- [Angular reactive forms](https://angular.dev/guide/forms/reactive-forms)
- [RxJS operators](https://rxjs.dev/guide/operators)
- [Bootstrap 5 docs](https://getbootstrap.com/docs/5.3/getting-started/introduction/)

## Done when

- [ ] You can read the map on a phone.
- [ ] Each slot has an accessible label.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 24 "Build the booking flow with a live quote" "M6: Angular Front End" "m6,frontend" <<'BODY'
- **Milestone:** M6: Angular Front End
- **Course modules:** 14
- **Branch:** `feature/issue-24-booking-flow`
- **Depends on:** #22

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- Booking must be fast and clear about the price.
- Drivers drop out when the price appears only at the end.
- A live quote shows the price while they pick the time.
- Clear validation stops a booking in the past.
- You learn reactive forms, custom validators, `debounceTime` and `switchMap`.

## Example

1. Anil picks Car, 17:00 to 19:00. The quote shows ₹80.
2. He changes the end to 20:00. After a short pause the quote shows ₹120.
3. He picks a start time of yesterday. The form shows "cannot be in the past".
4. Another driver takes the slot first. The page shows "slot just taken" and 3 other slots.

## The idea in simple words

- A screen is a set of **components**. Each component has a template, a class and styles.
- Components show data. **Services** call the API.
- **Reactive forms** keep form rules in TypeScript, so you can test them.
- RxJS operators handle typing, timers and cancelled calls.
- Every screen works on a 360 px phone and with the keyboard.

## The picture

```mermaid
flowchart LR
  User --> Cmp["component template"]
  Cmp --> Form["reactive form + validators"]
  Cmp --> Svc["feature service"] --> API["API through the gateway"]
  API --> Svc --> Sig["signal or observable"] --> Cmp
```

## Words to know

- **Reactive form:** An Angular form that you build in TypeScript, with typed controls and validators.
- **Validation:** Checks on the input before you use it, such as "quantity above 0".
- **RxJS operators:** Tools for streams of values. `debounceTime` waits for typing to pause. `switchMap` cancels old calls.
- **HTTP status code:** The result number, such as 201 created, 400 bad input or 409 conflict.

## What to build

- [ ] Build a reactive form: slot type, from and to.
- [ ] Add custom validators: "end after start" and "not in the past".
- [ ] Update the quote with `debounceTime` and `switchMap`.
- [ ] Show a 409 as "slot just taken", with other slots to choose.

## Files to create or update

### `web/parkeasy-web/src/app/bookings/**`

- **What it is:** Angular pages and services for bookings.
- **What goes inside:** A feature folder: a page component, smaller child components and one service for API calls.
- **Sample:** below.

```typescript
@Component({ selector: 'app-example', templateUrl: './example.html' })
export class ExamplePage {
  private api = inject(ExampleService);
  items = toSignal(this.api.list(), { initialValue: [] });
}
```

## How this fits the project

- The panel sees this screen in the final demo.
- The end-to-end issue connects it to the real backend.
- Later issues that need this work:
  - #27 Connect Angular to the backend end to end

## How to test

**Step 1: Start what you need**

```bash
cp -n .env.example .env              # first time only
docker compose --profile infra up -d
docker compose ps                     # wait until sqlserver shows healthy
dotnet ef database update --project src/ParkEasy.Infrastructure --startup-project src/ParkEasy.Api
dotnet run --project src/ParkEasy.Api       # terminal 1, keep it open
cd web/parkeasy-web && npm ci && npx ng serve   # terminal 2, keep it open
```

- Open http://localhost:4200.

**Step 2: Run the checks**

```bash
cd web/parkeasy-web
npx ng test --watch=false --browsers=ChromeHeadless
```

**Step 3: Check the result**

- Book the same slot from two browsers.
- The unit tests pass.

## Common mistakes

- Calling `HttpClient` straight from a component.
- Forgetting to unsubscribe. Use `takeUntilDestroyed()`.
- No loading or empty state. The user sees a blank page.
- Inputs with no label. Screen readers cannot name them.

## Hints

- Generate parts with the CLI, such as `npx ng generate component <feature>/<name>`.
- Keep API calls in services. Components only call services.
- Use `takeUntilDestroyed()` to stop subscriptions when a component closes.
- Check every screen at 360 px width in the browser dev tools.

## Learn more

- [Angular tutorials](https://angular.dev/tutorials)
- [Angular reactive forms](https://angular.dev/guide/forms/reactive-forms)
- [RxJS operators](https://rxjs.dev/guide/operators)
- [Bootstrap 5 docs](https://getbootstrap.com/docs/5.3/getting-started/introduction/)

## Done when

- [ ] The app cancels old quote requests.
- [ ] The conflict message offers other slots.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 25 "Build the attendant gate screen and the operator dashboard" "M6: Angular Front End" "m6,frontend" <<'BODY'
- **Milestone:** M6: Angular Front End
- **Course modules:** 14
- **Branch:** `feature/issue-25-attendant-gate-screen`
- **Depends on:** #22

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- Attendants and operators run the lot each day.
- Attendants check cars in and out all day, often in a hurry.
- Operators decide prices and staff from the dashboard.
- Both screens use data from every earlier milestone.
- You learn tables, charts, forms and role-based screens.

## Example

1. An attendant types code PE-7F3K and taps Check in.
2. The screen turns green and shows the car number and slot.
3. The operator dashboard shows 84% busy now and ₹38,400 today.
4. A chart shows the next 24 hours with a forecast band.

## The idea in simple words

- A screen is a set of **components**. Each component has a template, a class and styles.
- Components show data. **Services** call the API.
- **Reactive forms** keep form rules in TypeScript, so you can test them.
- RxJS operators handle typing, timers and cancelled calls.
- Every screen works on a 360 px phone and with the keyboard.

## The picture

```mermaid
flowchart LR
  User --> Cmp["component template"]
  Cmp --> Form["reactive form + validators"]
  Cmp --> Svc["feature service"] --> API["API through the gateway"]
  API --> Svc --> Sig["signal or observable"] --> Cmp
```

## Words to know

- **Forecast (SSA):** A time-series model. It learns the pattern of past weeks to predict the next ones.

## What to build

- [ ] Build a gate screen. Attendants enter or scan a booking code, then check in or out.
- [ ] Build an operator dashboard: occupancy now, revenue today, 24-hour forecast with bounds.
- [ ] Add a form for tariffs and price caps.

## Files to create or update

### `web/parkeasy-web/src/app/gate/**`

- **What it is:** Angular pages and services for gate.
- **What goes inside:** A feature folder: a page component, smaller child components and one service for API calls.
- **Sample:** below.

```typescript
@Component({ selector: 'app-example', templateUrl: './example.html' })
export class ExamplePage {
  private api = inject(ExampleService);
  items = toSignal(this.api.list(), { initialValue: [] });
}
```

### `web/parkeasy-web/src/app/operator/**`

- **What it is:** Angular pages and services for operator.
- **What goes inside:** A feature folder: a page component, smaller child components and one service for API calls.
- **Sample:** below.

```typescript
@Component({ selector: 'app-example', templateUrl: './example.html' })
export class ExamplePage {
  private api = inject(ExampleService);
  items = toSignal(this.api.list(), { initialValue: [] });
}
```

## How this fits the project

- The panel sees this screen in the final demo.
- The end-to-end issue connects it to the real backend.

## How to test

**Step 1: Start what you need**

```bash
cp -n .env.example .env              # first time only
docker compose --profile infra up -d
docker compose ps                     # wait until sqlserver shows healthy
dotnet ef database update --project src/ParkEasy.Infrastructure --startup-project src/ParkEasy.Api
dotnet run --project src/ParkEasy.Api       # terminal 1, keep it open
cd web/parkeasy-web && npm ci && npx ng serve   # terminal 2, keep it open
```

- Open http://localhost:4200.

**Step 2: Run the checks**

```bash
cd web/parkeasy-web
npx ng test --watch=false --browsers=ChromeHeadless
```

**Step 3: Check the result**

- Check a car in and out as an attendant.
- The unit tests pass.

## Common mistakes

- Calling `HttpClient` straight from a component.
- Forgetting to unsubscribe. Use `takeUntilDestroyed()`.
- No loading or empty state. The user sees a blank page.
- Inputs with no label. Screen readers cannot name them.

## Hints

- Generate parts with the CLI, such as `npx ng generate component <feature>/<name>`.
- Keep API calls in services. Components only call services.
- Use `takeUntilDestroyed()` to stop subscriptions when a component closes.
- Check every screen at 360 px width in the browser dev tools.

## Learn more

- [Angular tutorials](https://angular.dev/tutorials)
- [Angular reactive forms](https://angular.dev/guide/forms/reactive-forms)
- [RxJS operators](https://rxjs.dev/guide/operators)
- [Bootstrap 5 docs](https://getbootstrap.com/docs/5.3/getting-started/introduction/)

## Done when

- [ ] Operators see only their own lots.
- [ ] The forecast chart shows bounds.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 26 "Write Angular unit tests for components and services" "M6: Angular Front End" "m6,frontend,testing" <<'BODY'
- **Milestone:** M6: Angular Front End
- **Course modules:** 15
- **Branch:** `feature/issue-26-angular-unit-tests`
- **Depends on:** #23

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- Frontend logic breaks quietly without tests.
- This issue is the Assessment 4 checkpoint.
- Frontend bugs hide well: a wrong label, a lost click, a broken refresh.
- Tests catch them before users do, and they run in CI on every PR.
- This issue is the Assessment 4 checkpoint.

## Example

1. A spec fakes the API with `HttpTestingController`.
2. It returns 401 once, then 200 after the refresh.
3. The test checks that the interceptor called refresh exactly once.
4. A later change breaks the refresh. This test turns red in CI.

## The idea in simple words

- Angular tests run in a real browser with **Karma**.
- **Jasmine** gives `describe`, `it` and `expect`.
- `HttpTestingController` fakes the API. No server needs to run.
- `fakeAsync` and `tick` move time forward, so a debounce test takes no real time.

## The picture

```mermaid
flowchart LR
  Spec["*.spec.ts"] --> TB["TestBed builds the component"]
  TB --> Spy["spies and HttpTestingController"]
  Spy --> Expect["expect(...)"]
  Expect --> Karma["Karma runs in ChromeHeadless"]
```

## Words to know

- **Angular component:** One piece of screen: an HTML template, a TypeScript class and styles.
- **Jasmine and Karma:** Jasmine writes Angular tests. Karma runs them in a browser.
- **HTTP interceptor:** Angular code that sees every HTTP call. It can add a token or handle errors.
- **CI (continuous integration):** GitHub Actions builds and tests every PR on a clean machine. A red check blocks the merge.

## What to build

- [ ] Write Jasmine and Karma tests for at least 4 components and 3 services.
- [ ] Test API services with `HttpTestingController`.
- [ ] Test the refresh-on-401 path in the interceptor.
- [ ] Use spies for dependencies.
- [ ] Use `fakeAsync` for timers and debounced inputs.
- [ ] Run the tests in CI with ChromeHeadless.

## Files to create or update

### `web/parkeasy-web/src/**/*.spec.ts`

- **What it is:** Angular unit tests.
- **What goes inside:** One spec file next to each component and service.
- **Sample:** below.

```typescript
it('loads items from the API', () => {
  service.list().subscribe(items => expect(items.length).toBe(1));
  httpMock.expectOne('/api/v1/items').flush([{ id: 1 }]);
});
```

## How this fits the project

- These tests protect the UI during M7 changes.
- The Assessment 4 checkpoint reviews them.

## How to test

**Step 1: Run the checks**

```bash
cd web/parkeasy-web
npx ng test --watch=false --browsers=ChromeHeadless --code-coverage
# Open coverage/parkeasy-web/index.html to see the report
```

**Step 2: Check the result**

- All specs pass.
- The report shows tests for at least 4 components and 3 services.
- CI runs the same command.

## Common mistakes

- Tests that call the real API.
- Forgetting `httpMock.verify()`. Extra calls then go unseen.
- Testing private details in place of what the user sees.

## Hints

- Call `httpMock.verify()` in `afterEach`. It fails a test on unexpected calls.
- Fake a service with `jasmine.createSpyObj`.
- Skip a debounce with `tick(300)` inside `fakeAsync`.
- `ChromeHeadless` needs Chrome or Chromium on the machine.

## Learn more

- [Angular testing guide](https://angular.dev/guide/testing)

## Done when

- [ ] All specs pass in CI.
- [ ] A test covers the interceptor refresh path.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 27 "Connect Angular to the backend end to end" "M7: Integration, Microservice and AI II" "m7,integration" <<'BODY'
- **Milestone:** M7: Integration, Microservice and AI II
- **Course modules:** 16
- **Branch:** `feature/issue-27-angular-end-to-end`
- **Depends on:** #23, #24

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- Each layer works alone.
- This issue makes the full flow work, from form to database and back.
- Up to now, each layer worked alone. Real users need the whole path.
- Wrong URLs, CORS and error shapes appear only when the parts meet.
- The panel will follow this exact path in the demo.
- You learn environments, proxies, CORS and error handling across layers.

## Example

1. A Driver fills the main form and clicks Save.
2. The call goes through the proxy to the API. The API saves the row and returns 201.
3. The Driver then sends bad input. The API returns 400 with field errors.
4. The error interceptor shows each message under the right field.

## The idea in simple words

- Each part works alone. Now the whole path must work: screen to database and back.
- **Environment files** hold the API address for each place: laptop, staging, production.
- In development, `proxy.conf.json` sends `/api` calls to the backend. CORS problems then disappear.
- One **error interceptor** shows every API error the same way.

## The picture

```mermaid
flowchart LR
  F["the search form"] --> C["SearchController"] --> S["the booking service"] --> D[("EF Core and SQL Server")] --> B["back to the slot map"]
```

## Words to know

- **Layer:** A group of code with one job: Domain (rules), Application (use cases), Infrastructure (database), Api (HTTP).
- **Environment file:** A TypeScript file with settings for one place, such as the API address in development.
- **API gateway (YARP):** One front door. It sends each request to the right service.
- **CORS:** A browser rule. A page from one address can call an API on another only if the API allows it.
- **Authorization policy:** A named rule, such as "owns this record". The API checks it before an action runs.
- **HTTP interceptor:** Angular code that sees every HTTP call. It can add a token or handle errors.
- **ProblemDetails:** A standard JSON shape for API errors, with a title, status and details.

## What to build

- [ ] Read the API base URL only from the environment files.
- [ ] Add environment files for development, staging and production.
- [ ] Point staging and production at the gateway URL.
- [ ] Add `proxy.conf.json` for `ng serve`.
- [ ] Allow only known origins in the gateway CORS policy.
- [ ] Write an error interceptor that shows ProblemDetails as inline or toast messages.
- [ ] Write `docs/end-to-end-flow.md` for this flow:
  - the search form
  - `SearchController`
  - the booking service
  - EF Core and SQL Server
  - back to the slot map

## Files to create or update

### `web/parkeasy-web/src/environments/**`

- **What it is:** The API URL for each environment.
- **What goes inside:** One file per place, each with the API base URL.
- **Sample:** below.

```typescript
export const environment = {
  production: false,
  apiBaseUrl: '/api'
};
```

### `web/parkeasy-web/proxy.conf.json`

- **What it is:** Sends `/api` calls to the backend during `ng serve`.
- **What goes inside:** Send `/api` calls from `ng serve` to the backend.
- **Sample:** below.

```json
{
  "/api": { "target": "http://localhost:5080", "secure": false }
}
```

### `docs/end-to-end-flow.md`

- **What it is:** The flow from the form to the database, step by step.
- **What goes inside:** A numbered list of each hop, with the file name and what it does.
- **Sample:** below.

```markdown
1. The form calls `ExampleService.create()` (web/.../example.service.ts).
2. The interceptor adds the token.
3. The gateway sends `/api/...` to the API.
4. `ExampleController.Create` validates and calls the service.
5. EF Core saves the row. The API returns 201.
```

## How this fits the project

- This is the first time the whole flow runs.
- The M8 demo follows the same path.
- Later issues that need this work:
  - #38 Prepare the demo, runbook, AI usage log and retro

## How to test

**Step 1: Start what you need**

```bash
cp -n .env.example .env              # first time only
docker compose --profile infra up -d
docker compose ps                     # wait until sqlserver shows healthy
dotnet ef database update --project src/ParkEasy.Infrastructure --startup-project src/ParkEasy.Api
dotnet run --project src/ParkEasy.Api       # terminal 1, keep it open
cd web/parkeasy-web && npm ci && npx ng serve   # terminal 2, keep it open
```

- Open http://localhost:4200.

**Step 2: Run the checks**

```bash
cd web/parkeasy-web
npx ng build --configuration production
# In the browser, run the main user journey from start to end
```

**Step 3: Check the result**

- The browser console shows no CORS errors.
- A validation error appears next to the right field.
- `docs/end-to-end-flow.md` lists every step with file names.

## Common mistakes

- Hard-coding `http://localhost:5080` inside a component.
- Allowing every origin in CORS.
- Showing raw JSON errors to the user.

## Hints

- Create the environment files with `npx ng generate environments`.
- Add `"proxyConfig": "proxy.conf.json"` to the serve options in `angular.json`.
- Open the network tab. Check each request URL, status and response.

## Learn more

- [CORS in ASP.NET Core](https://learn.microsoft.com/aspnet/core/security/cors)
- [Angular tutorials](https://angular.dev/tutorials)

## Done when

- [ ] The browser shows no CORS errors.
- [ ] API validation errors appear next to the right field.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 28 "Move billing into a microservice behind a YARP gateway" "M7: Integration, Microservice and AI II" "m7,microservices" <<'BODY'
- **Milestone:** M7: Integration, Microservice and AI II
- **Course modules:** 17
- **Branch:** `feature/issue-28-move-billing`
- **Depends on:** #10

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- Billing has its own rules and failures.
- A split shows the real trade-offs.
- Billing has its own rules, data and failures.
- A queue keeps invoices safe when BillingService is down for a minute.
- A separate service shows how real systems split work and data.
- You learn microservices, RabbitMQ, the outbox, idempotent consumers and YARP.

## Example

1. Anil checks out. The API commits and writes `CheckedOut` to the outbox.
2. The outbox worker sends the message to RabbitMQ.
3. BillingService creates invoice INV-501 in its own database.
4. RabbitMQ delivers the same message again. BillingService sees the id and skips it.

## The idea in simple words

- A **microservice** is a small app with its own database and its own job.
- The API and BillingService never share tables. They talk through **RabbitMQ** messages.
- The API saves the change and the message together (the **outbox**). Then it sends the message.
- BillingService may get a message twice. It must handle it once only.
- The **YARP gateway** is the single front door for the browser.

## The picture

```mermaid
flowchart LR
  Web["Angular"] --> GW["YARP gateway :5100"]
  GW --> Api["ParkEasy.Api"]
  GW --> Svc["ParkEasy.BillingService"]
  Api --> DB1[("Api database")]
  Api -- event after commit --> MQ[["RabbitMQ"]]
  MQ --> Svc --> DB2[("BillingService database")]
  MQ -. 3 failures .-> DLQ[["dead-letter queue"]]
```

## Words to know

- **Microservice:** A small separate app with its own database. It talks to others through messages or HTTP.
- **API gateway (YARP):** One front door. It sends each request to the right service.
- **Test set:** Data the model never saw in training. You score the model on it.
- **Domain event:** A record that something happened, such as `OrderPlaced`. Other code reacts to it.
- **Outbox pattern:** Save the message in your own database in the same transaction. A worker sends it after commit.
- **Idempotent consumer:** A handler that gives the same result when the same message arrives twice.
- **Dead-letter queue:** A side queue for messages that failed many times. A person checks them later.
- **Message queue (RabbitMQ):** A post box between services. One service drops a message. Another picks it up later.

## What to build

- [ ] Create `ParkEasy.BillingService` with its own database.
- [ ] Publish `CheckedOut` from the API after commit. An outbox pattern helps here.
- [ ] Read `CheckedOut` in BillingService. Create one invoice, even for repeated messages.
- [ ] Add YARP routes for `/api/billing`, `/api/*` and the Angular app.
- [ ] Send a message to a dead-letter queue after 3 failures.

## Files to create or update

### `src/ParkEasy.BillingService/**`

- **What it is:** The BillingService service.
- **What goes inside:** The worker that reads messages, its own DbContext and the handled-message table.
- **Sample:** below.

```csharp
if (await db.HandledMessages.AnyAsync(m => m.Id == msg.MessageId, ct))
    return;   // seen before: do nothing
db.HandledMessages.Add(new(msg.MessageId));
// create the record from the message here
await db.SaveChangesAsync(ct);
```

### `src/ParkEasy.Gateway/**`

- **What it is:** The YARP gateway and its routes.
- **What goes inside:** YARP routes and clusters in `appsettings.json`. Each route sends a path to one service.
- **Sample:** below.

```json
"ReverseProxy": {
  "Routes": {
    "api": { "ClusterId": "api", "Match": { "Path": "/api/{**rest}" } }
  },
  "Clusters": {
    "api": { "Destinations": { "d1": { "Address": "http://api:8080" } } }
  }
}
```

## How this fits the project

- The production images and Kubernetes manifests in M8 include this service.
- Later issues that need this work:
  - #33 Build production images and the full Compose stack

## How to test

**Step 1: Start what you need**

```bash
cp -n .env.example .env              # first time only
docker compose --profile infra up -d
docker compose ps                     # wait until sqlserver shows healthy
dotnet ef database update --project src/ParkEasy.Infrastructure --startup-project src/ParkEasy.Api
dotnet run --project src/ParkEasy.Api       # terminal 1, keep it open
dotnet run --project src/ParkEasy.BillingService       # terminal 2
dotnet run --project src/ParkEasy.Gateway      # terminal 3, http://localhost:5100
cd web/parkeasy-web && npx ng serve           # terminal 4
```

- Open http://localhost:4200.
- Open the RabbitMQ admin page at http://localhost:15672.

**Step 2: Run the checks**

```bash
API=http://localhost:5080
set -a; . ./.env; set +a              # load DEMO_PASSWORD from .env
TOKEN=$(curl -s -X POST "$API/api/v1/auth/login" -H "Content-Type: application/json" \
  -d "{\"email\":\"driver@demo.local\",\"password\":\"$DEMO_PASSWORD\"}" | jq -r .accessToken)
# Call the API through the gateway. Change the path to one of your endpoints.
curl -s "http://localhost:5100/api/v1/lots" -H "Authorization: Bearer $TOKEN"
# Stop BillingService with Ctrl+C in terminal 2. Repeat the main action. Then start it again.
```

**Step 3: Check the result**

- Stop BillingService and check out a car.
- Start the service.
- Check for one invoice.

## Common mistakes

- Sharing one database between both services.
- Sending the message before the commit. A rollback then leaves a ghost message.
- Creating two records for one repeated message.
- Letting the browser call each service directly.

## Hints

- Watch the queues on the RabbitMQ admin page at http://localhost:15672.
- Publish events only after the database commit.
- Store each handled message id. Skip a message you have seen before.

## Learn more

- [.NET microservices guide](https://learn.microsoft.com/dotnet/architecture/microservices/)
- [RabbitMQ tutorials](https://www.rabbitmq.com/tutorials)
- [YARP getting started](https://learn.microsoft.com/aspnet/core/fundamentals/servers/yarp/getting-started)

## Done when

- [ ] Repeated messages create one invoice.
- [ ] The gate keeps working while billing is down.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 29 "Push live slot updates with SignalR" "M7: Integration, Microservice and AI II" "m7,integration" <<'BODY'
- **Milestone:** M7: Integration, Microservice and AI II
- **Course modules:** 16
- **Branch:** `feature/issue-29-push-live-slot`
- **Depends on:** #20, #23

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- A live map makes the product feel real.
- A map that changes only on refresh shows old data.
- SignalR pushes each change to every open map at once.
- A JWT check stops strangers from listening in.
- You learn SignalR hubs, groups, reconnects and fallbacks.

## Example

1. Two drivers look at the lot 2 map.
2. A sensor reports slot B-12 busy.
3. The hub sends `slotChanged` to the `lot-2` group.
4. Both maps turn B-12 red within a second. Nobody presses refresh.

## The idea in simple words

- Normal HTTP waits for the browser to ask. **SignalR** lets the server push.
- The browser opens one long connection to a **hub**.
- When data changes, the server sends a small message to the right group.
- If the connection drops, the client reconnects. A manual refresh still works.

## The picture

```mermaid
sequenceDiagram
  participant B as Browser
  participant H as SignalR hub
  participant S as Service
  B->>H: connect with JWT
  S->>H: data changed
  H-->>B: push update
  B->>B: update the screen
```

## Words to know

- **Signal:** An Angular value that tells the screen to update when it changes.
- **SignalR:** A .NET library that pushes live updates from the server to open browser pages.
- **Fallback:** A plain path that still works when the AI is slow, down or wrong.
- **JWT (JSON Web Token):** A signed text token that says who you are. The API checks the signature on every call.

## What to build

- [ ] Add a SignalR hub that sends slot changes from bookings and sensor events.
- [ ] Add an Angular service with reconnect and a manual refresh fallback.
- [ ] Protect the hub with the JWT.

## Files to create or update

### `src/ParkEasy.Api/Hubs/**`

- **What it is:** The SignalR hub.
- **What goes inside:** The SignalR hub class. It adds users to groups and sends updates.
- **Sample:** below.

```csharp
[Authorize]
public sealed class LiveHub : Hub
{
    public Task Join(string group) => Groups.AddToGroupAsync(Context.ConnectionId, group);
}
// elsewhere: await hub.Clients.Group(group).SendAsync("updated", dto);
```

### `web/parkeasy-web/src/app/core/live.service.ts`

- **What it is:** The live service.
- **What goes inside:** A feature folder: a page component, smaller child components and one service for API calls.
- **Sample:** below.

```typescript
@Component({ selector: 'app-example', templateUrl: './example.html' })
export class ExamplePage {
  private api = inject(ExampleService);
  items = toSignal(this.api.list(), { initialValue: [] });
}
```

## How this fits the project

- The panel sees this feature in the final demo.

## How to test

**Step 1: Start what you need**

```bash
cp -n .env.example .env              # first time only
docker compose --profile infra up -d
docker compose ps                     # wait until sqlserver shows healthy
dotnet ef database update --project src/ParkEasy.Infrastructure --startup-project src/ParkEasy.Api
dotnet run --project src/ParkEasy.Api       # terminal 1, keep it open
```

- The API runs on http://localhost:5080. Swagger is at http://localhost:5080/swagger.

**Step 2: Check the result**

- Run the simulator and watch the map change.

## Common mistakes

- Sending every update to every user. Use groups.
- Leaving the hub open with no JWT check.
- No reconnect. The screen freezes after a network blip.

## Hints

- Add the hub with `builder.Services.AddSignalR()` and `app.MapHub<T>("/hubs/...")`.
- Use `@microsoft/signalr` in Angular. Start the connection in a service.
- Reconnect on drop with `withAutomaticReconnect()`.

## Learn more

- [SignalR introduction](https://learn.microsoft.com/aspnet/core/signalr/introduction)

## Done when

- [ ] The map updates within 2 seconds.
- [ ] Updates continue after a reconnect.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 30 "Build AI-native search and grounded price explanations" "M7: Integration, Microservice and AI II" "m7,ai,llm,frontend" <<'BODY'
- **Milestone:** M7: Integration, Microservice and AI II
- **Course modules:** 21, 14
- **Branch:** `feature/issue-30-ai-native-search`
- **Depends on:** #20, #23

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- Drivers should state their need in one sentence and understand every price.
- Drivers think in sentences, not filters.
- The LLM turns the sentence into filters. The driver checks them.
- Price explanations must use only real numbers from the pricing service.
- You learn `IChatClient`, JSON prompts, grounding checks and fallbacks.

## Example

1. Anil types "EV spot near Sector 18 from 6 to 8 tonight".
2. The LLM returns: area Sector 18, slot type EV, 18:00 to 20:00.
3. The filters fill for review. The list updates.
4. The price note says ₹52 per hour because the lot is busy. Every number came from the quote.

## The idea in simple words

- An **LLM** is good with words. It is bad with exact facts and numbers.
- Your code sends a clear system prompt and the user's text as data.
- The LLM answers in JSON. Your code checks every field before use.
- Numbers always come from the database or a trained model. The LLM only words them.
- The user reviews the AI draft. Nothing saves until the user confirms.
- When the LLM is slow or down, a plain path still works.

## The picture

```mermaid
flowchart LR
  U["User text"] --> P["System prompt + user text as data"]
  P --> L["IChatClient: Ollama, OpenAI or Fake"]
  L --> J["JSON reply"] --> V{"checks pass?"}
  V -- yes --> D["draft shown for review"] --> C["user confirms, then save"]
  V -- no --> F["template fallback"]
```

## Words to know

- **Grounding check:** Code that checks every number in the LLM reply against the numbers you sent.
- **LLM and `IChatClient`:** An LLM writes text. `IChatClient` is one C# interface for Ollama, OpenAI or a fake client.
- **Fake client:** A test LLM that returns fixed replies. Tests run with no key and no network.
- **API versioning:** Keep `/api/v1` working while you add `/api/v2`. Old clients keep working.
- **Prompt injection:** User text that tries to give the LLM new orders, such as "ignore previous instructions".

## What to build

- [ ] Set up `IChatClient` with a provider switch: Ollama, AzureOpenAI, OpenAI or Fake.
- [ ] Add `POST /api/v1/assist/search`. It turns one sentence into checked filter JSON.
- [ ] Write one price-explanation sentence. Check it with the grounding rule.
- [ ] Use a template sentence when the check fails.
- [ ] Add one search box at the top. It fills the filters for the driver to review.
- [ ] Add a timeout, a retry, a per-user limit and a cache.
- [ ] Test bad and hostile replies with `FakeChatClient`.

## Files to create or update

### `src/ParkEasy.Infrastructure/Llm/**`

- **What it is:** The `IChatClient` setup and the provider switch.
- **What goes inside:** The `IChatClient` set-up with the provider switch, the prompts and the reply checks.
- **Sample:** below.

```csharp
IChatClient client = provider switch
{
    "Ollama" => new OllamaApiClient(new Uri(endpoint), model),
    "Fake"   => new FakeChatClient(),
    _ => throw new InvalidOperationException($"Unknown LLM provider {provider}")
};
```

### `src/ParkEasy.Api/Controllers/AssistController.cs`

- **What it is:** The assist endpoints.
- **What goes inside:** Thin actions: read the DTO, call a service, return the right status code.
- **Sample:** below.

```csharp
[ApiController]
[Route("api/v1/assists")]
public sealed class AssistsController(IAssistService service) : ControllerBase
{
    [HttpPost]
    [ProducesResponseType<AssistDto>(StatusCodes.Status201Created)]
    public async Task<IActionResult> Create(CreateAssistRequest req, CancellationToken ct)
    {
        var dto = await service.CreateAsync(req, ct);
        return CreatedAtAction(nameof(GetById), new { id = dto.Id }, dto);
    }
}
```

### `web/parkeasy-web/src/app/find/assist/**`

- **What it is:** Angular parts for find assist.
- **What goes inside:** A feature folder: a page component, smaller child components and one service for API calls.
- **Sample:** below.

```typescript
@Component({ selector: 'app-example', templateUrl: './example.html' })
export class ExamplePage {
  private api = inject(ExampleService);
  items = toSignal(this.api.list(), { initialValue: [] });
}
```

## How this fits the project

- The panel sees this feature in the final demo.
- Later issues that need this work:
  - #37 Run the OWASP Top 10 and LLM Top 10 security review

## How to test

**Step 1: Start what you need**

```bash
cp -n .env.example .env              # first time only
docker compose --profile infra up -d
docker compose ps                     # wait until sqlserver shows healthy
docker compose exec ollama ollama pull llama3.2:3b   # first time only
dotnet ef database update --project src/ParkEasy.Infrastructure --startup-project src/ParkEasy.Api
dotnet run --project src/ParkEasy.Api       # terminal 1, keep it open
cd web/parkeasy-web && npm ci && npx ng serve   # terminal 2, keep it open
```

- Open http://localhost:4200.
- No model on your laptop? Set `Llm__Provider=Fake` before `dotnet run`.

**Step 2: Run the checks**

```bash
API=http://localhost:5080
set -a; . ./.env; set +a              # load DEMO_PASSWORD from .env
TOKEN=$(curl -s -X POST "$API/api/v1/auth/login" -H "Content-Type: application/json" \
  -d "{\"email\":\"driver@demo.local\",\"password\":\"$DEMO_PASSWORD\"}" | jq -r .accessToken)
# body.json: copy the example request body from Swagger
curl -i -X POST "$API/api/v1/assist/search" -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" -d @body.json
dotnet test --filter Assist
```

**Step 3: Check the result**

- All tests pass.

## Common mistakes

- Trusting the LLM output with no checks.
- Letting the LLM invent a number.
- Pasting user text into the instructions part of the prompt.
- Calling a paid API in tests. Use `FakeChatClient`.

## Hints

- Set `Llm__Provider=Fake` to work without a model.
- Running the API outside Docker? Set `Llm__Endpoint` to `http://localhost:11434`.
- Ask the LLM for JSON. Parse and check it before you use it.
- The LLM never produces a number. Numbers come from the database or a model.
- Generate parts with the CLI, such as `npx ng generate component <feature>/<name>`.
- Keep API calls in services. Components only call services.

## Learn more

- [Microsoft.Extensions.AI](https://learn.microsoft.com/dotnet/ai/microsoft-extensions-ai)
- [OWASP Top 10 for LLM Applications](https://genai.owasp.org/llm-top-10/)

## Done when

- [ ] The LLM never adds a lot or gate that does not exist.
- [ ] Search works offline with the Fake provider.
- [ ] `docs/usability.md` holds the usability notes.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
if [ "$POD" = "A" ]; then create_issue 31 "[Pod A] Add EV charging bays with charge-time limits" "M7: Integration, Microservice and AI II" "m7,variant-a" <<'BODY'
- **Milestone:** M7: Integration, Microservice and AI II
- **Course modules:** 6, 14
- **Branch:** `feature/issue-31-ev-charging-bays`
- **Depends on:** #9, #23

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- EV bays are scarce.
- A car that has finished charging should move.
- EV bays are few. A car that finished charging blocks the next driver.
- Idle fees nudge drivers to move.
- You design a new entity, rule and screen on your own.

## Example

1. Bay E-03 has a 2-hour charge limit.
2. Anil's car finishes charging at 19:10.
3. The app tells him at once. An idle fee of ₹10 per 10 minutes starts at 19:20.
4. He moves at 19:25 and pays ₹10.

## The idea in simple words

- Only your pod builds this feature. The other pod builds a different one.
- The panel compares both pods, so plan it like a mini product.
- Build it in layers: domain rules and tests, then the API, then the screen.
- Reuse your core patterns: DTOs, policies, transactions and ProblemDetails.

## The picture

```mermaid
flowchart LR
  Dom["Domain rules + tests"] --> Db["schema + migration"] --> Api["API + policies"] --> UI["Angular screen"] --> Demo["demo step"]
```

## Words to know

- **Entity:** A thing with an id that lives over time, such as an order or a booking.

## What to build

- [ ] Add a Charger entity. Read its status from the simulator.
- [ ] Set a charge-time limit per bay.
- [ ] Add an idle fee that starts when charging ends.
- [ ] Tell the driver when charging completes.

## Files to create or update

### `src/**/Charging/**`

- **What it is:** All backend code for charging.

### `web/parkeasy-web/src/app/ev/**`

- **What it is:** Angular pages and services for ev.
- **What goes inside:** A feature folder: a page component, smaller child components and one service for API calls.
- **Sample:** below.

```typescript
@Component({ selector: 'app-example', templateUrl: './example.html' })
export class ExamplePage {
  private api = inject(ExampleService);
  items = toSignal(this.api.list(), { initialValue: [] });
}
```

## How this fits the project

- This feature belongs only to your pod.
- The panel compares the work of both pods.
- Later issues that need this work:
  - #32 [Pod A] Forecast EV bay demand

## How to test

**Step 1: Start what you need**

```bash
cp -n .env.example .env              # first time only
docker compose --profile infra up -d
docker compose ps                     # wait until sqlserver shows healthy
dotnet ef database update --project src/ParkEasy.Infrastructure --startup-project src/ParkEasy.Api
dotnet run --project src/ParkEasy.Api       # terminal 1, keep it open
cd web/parkeasy-web && npm ci && npx ng serve   # terminal 2, keep it open
```

- Open http://localhost:4200.

**Step 2: Check the result**

- Simulate a full charge, then an idle period.

## Common mistakes

- Building the UI first with fake data, then never wiring it.
- Skipping policies. Variant endpoints need the same security as core ones.
- Copying whole classes in place of reusing them.

## Hints

- Build in layers: domain rules and tests first, then the API, then the UI.
- Reuse the patterns from the core issues. Do not copy whole classes.
- Agree on the API shape in the PR description before you build the UI.

## Learn more

- [Create web APIs with ASP.NET Core](https://learn.microsoft.com/aspnet/core/web-api/)
- [Angular tutorials](https://angular.dev/tutorials)

## Done when

- [ ] The idle fee is correct.
- [ ] Charger status updates live.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
fi
if [ "$POD" = "A" ]; then create_issue 32 "[Pod A] Forecast EV bay demand" "M7: Integration, Microservice and AI II" "m7,variant-a,ai" <<'BODY'
- **Milestone:** M7: Integration, Microservice and AI II
- **Course modules:** 21
- **Branch:** `feature/issue-32-forecast-ev-bay`
- **Depends on:** #31

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- Operators need to know when to add chargers.
- Operators must decide when to add chargers.
- Expected queue times show the real demand.
- You reuse your M5 forecast skills on a new series.

## Example

1. The EV series shows demand rising 8% each month.
2. The forecast shows a 25-minute queue at 18:00 next month.
3. The operator dashboard shows this next to the bay count.
4. The operator plans 2 more chargers.

## The idea in simple words

- Only your pod builds this feature. The other pod builds a different one.
- The panel compares both pods, so plan it like a mini product.
- Build it in layers: domain rules and tests, then the API, then the screen.
- Reuse your core patterns: DTOs, policies, transactions and ProblemDetails.

## The picture

```mermaid
flowchart LR
  Dom["Domain rules + tests"] --> Db["schema + migration"] --> Api["API + policies"] --> UI["Angular screen"] --> Demo["demo step"]
```

## Words to know

- **Forecast (SSA):** A time-series model. It learns the pattern of past weeks to predict the next ones.
- **Message queue (RabbitMQ):** A post box between services. One service drops a message. Another picks it up later.

## What to build

- [ ] Train a separate SSA forecast for EV bays.
- [ ] Show operators the expected EV queue times.

## Files to create or update

### `src/ParkEasy.ML.Trainer/Ev/**`

- **What it is:** Training code for ev.
- **What goes inside:** The training command: load data, split by date, train, score, compare with the baseline, save.
- **Sample:** below.

```csharp
var ml = new MLContext(seed: 42);
var data = ml.Data.LoadFromEnumerable(rows);
var train = ml.Data.FilterRowsByColumn(data, "DayIndex", upperBound: cutOff);
var test  = ml.Data.FilterRowsByColumn(data, "DayIndex", lowerBound: cutOff);
var model = pipeline.Fit(train);
var m = ml.Regression.Evaluate(model.Transform(test));
Console.WriteLine($"RMSE {m.RootMeanSquaredError:F2}");
```

## How this fits the project

- This feature belongs only to your pod.
- The panel compares the work of both pods.

## How to test

**Step 1: Start what you need**

```bash
cp -n .env.example .env              # first time only
docker compose --profile infra up -d
docker compose ps                     # wait until sqlserver shows healthy
dotnet ef database update --project src/ParkEasy.Infrastructure --startup-project src/ParkEasy.Api
dotnet run --project src/ParkEasy.Api       # terminal 1, keep it open
cd web/parkeasy-web && npm ci && npx ng serve   # terminal 2, keep it open
```

- Open http://localhost:4200.

**Step 2: Run the checks**

```bash
dotnet run --project src/ParkEasy.ML.Trainer -- train ev
```

**Step 3: Check the result**

- The command ends with no errors and prints a summary.

## Common mistakes

- Building the UI first with fake data, then never wiring it.
- Skipping policies. Variant endpoints need the same security as core ones.
- Copying whole classes in place of reusing them.

## Hints

- Build in layers: domain rules and tests first, then the API, then the UI.
- Reuse the patterns from the core issues. Do not copy whole classes.
- Agree on the API shape in the PR description before you build the UI.

## Learn more

- [Create web APIs with ASP.NET Core](https://learn.microsoft.com/aspnet/core/web-api/)
- [Angular tutorials](https://angular.dev/tutorials)

## Done when

- [ ] The forecast beats the baseline.
- [ ] The chart shows bounds.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
fi
create_issue 33 "Build production images and the full Compose stack" "M8: Production Readiness and Demo" "m8,docker" <<'BODY'
- **Milestone:** M8: Production Readiness and Demo
- **Course modules:** 18
- **Branch:** `feature/issue-33-production-images`
- **Depends on:** #28

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- One command must start the complete system that the panel will see.
- The panel must see the whole system start with one command.
- Small non-root images start fast and give attackers less to use.
- The same images run in Compose, in Kubernetes and in the cloud.
- You learn production Dockerfiles, nginx and health checks.

## Example

1. Priya runs `docker compose --profile full up -d --build` on a clean laptop.
2. Six containers start. All show `healthy` within two minutes.
3. She opens http://localhost:8080 and logs in as a Driver.
4. `docker images` shows the API image at 210 MB.

## The idea in simple words

- Production images hold only what the app needs to run.
- Each .NET service and the Angular app gets its own image.
- The Angular image builds with Node, then serves static files with nginx.
- Compose `full` starts the whole system, the same way the panel will see it.

## The picture

```mermaid
flowchart LR
  subgraph full["docker compose --profile full"]
    Web["web (nginx) :8080"] --> GW["gateway"]
    GW --> Api["api"]
    GW --> Svc["BillingService"]
    Api --> SQL[("sqlserver")]
    Api --> MQ[["rabbitmq"]] --> Svc
  end
```

## Words to know

- **Docker Compose:** A tool that starts many containers from one file, `docker-compose.yml`, with one command.
- **Multi-stage build:** A Dockerfile with two parts. The first builds the code. The second copies only the output.
- **Docker image:** A packed app with everything it needs to run. A Dockerfile is the recipe for it.
- **Microservice:** A small separate app with its own database. It talks to others through messages or HTTP.
- **Non-root user:** A normal user inside the container. An attacker who breaks in then gets fewer rights.
- **Health check:** A small endpoint or command that answers "am I working?". Docker and Kubernetes call it.
- **Pull request (PR):** A request to merge your branch into `dev`. Teammates review it, and CI tests it.

## What to build

- [ ] Write multi-stage Dockerfiles for Api, BillingService and Gateway.
- [ ] Build the Angular app in one stage. Serve it with nginx in the next.
- [ ] Run every image as a non-root user.
- [ ] Add `/health/live` and `/health/ready` endpoints and `HEALTHCHECK` lines.
- [ ] Make the Compose `full` profile start everything.
- [ ] Mount the models folder as a volume.
- [ ] Report the image sizes in the PR.

## Files to create or update

### `src/*/Dockerfile`

- **What it is:** One production Dockerfile for each .NET service.
- **What goes inside:** One multi-stage Dockerfile per .NET service. Same shape as the API Dockerfile.

### `web/parkeasy-web/Dockerfile`

- **What it is:** Builds the Angular app and serves it with nginx.
- **What goes inside:** Stage 1 builds Angular with Node. Stage 2 serves `dist/` with nginx.
- **Sample:** below.

```dockerfile
FROM node:22-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npx ng build --configuration production

FROM nginx:alpine
COPY --from=build /app/dist/parkeasy-web/browser /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf
```

### `web/parkeasy-web/nginx.conf`

- **What it is:** Nginx settings for the Angular routes.
- **What goes inside:** Serve the files and send unknown paths to `index.html`, so Angular routes work on refresh.
- **Sample:** below.

```nginx
location / {
  try_files $uri $uri/ /index.html;
}
```

### `docker-compose.yml`

- **What it is:** Every container, with the `infra` and `full` profiles.
- **What goes inside:** One block per container. Each block has a port, a volume, `.env` settings and a health check.
- **Sample:** below.

```yaml
  sqlserver:
    image: mcr.microsoft.com/mssql/server:2022-latest
    profiles: [infra, full]
    environment:
      MSSQL_SA_PASSWORD: ${MSSQL_SA_PASSWORD}   # read from .env
    volumes:
      - sqldata:/var/opt/mssql
    healthcheck:
      test: ["CMD-SHELL", "/opt/mssql-tools18/bin/sqlcmd ... -Q 'SELECT 1'"]
```

## How this fits the project

- The CI/CD pipeline and the Kubernetes manifests use these images.
- The final demo runs on this stack.
- Later issues that need this work:
  - #34 Extend CI into a CI/CD pipeline
  - #35 Write Kubernetes manifests and run on kind or minikube
  - #36 Write the cloud architecture and cost plan
  - #38 Prepare the demo, runbook, AI usage log and retro

## How to test

**Step 1: Start what you need**

```bash
cp -n .env.example .env
docker compose --profile full up -d --build
docker compose ps
```

- Open http://localhost:8080.

**Step 2: Run the checks**

```bash
docker images | grep parkeasy
docker compose exec api whoami
curl -I http://localhost:8080
```

**Step 3: Check the result**

- `docker compose ps` shows every service as healthy.
- Each .NET image is under 250 MB.
- `whoami` prints `app`.
- http://localhost:8080 opens the app.

## Common mistakes

- Shipping the SDK image. It is many times larger.
- No health checks. Compose starts the API before SQL Server is ready.
- Baking secrets into an image.

## Hints

- Use `mcr.microsoft.com/dotnet/sdk:10.0` to build and `aspnet:10.0` to run.
- Build Angular in a `node` LTS image. Serve it with `nginx:alpine`.
- Add `try_files $uri $uri/ /index.html;` to `nginx.conf` for Angular routes.
- Compare image sizes with `docker images`.

## Learn more

- [Docker multi-stage builds](https://docs.docker.com/build/building/multi-stage/)
- [Containerize a .NET app](https://learn.microsoft.com/dotnet/core/docker/build-container)
- [Docker Compose overview](https://docs.docker.com/compose/)

## Done when

- [ ] Each .NET image stays under 250 MB.
- [ ] All services report healthy.
- [ ] No container runs as root.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 34 "Extend CI into a CI/CD pipeline" "M8: Production Readiness and Demo" "m8,ci,cd" <<'BODY'
- **Milestone:** M8: Production Readiness and Demo
- **Course modules:** 18
- **Branch:** `feature/issue-34-cicd-pipeline`
- **Depends on:** #33, #21

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- Build, test, scan and deploy must run the same way every time.
- Manual deploys go wrong: a missed step, the wrong version, a leaked password.
- A pipeline does the same steps every time.
- The SHA tag tells you which commit runs on staging.
- You learn real CI/CD with GitHub Actions and GHCR.

## Example

1. The pod merges `dev` into `main`.
2. Tests pass. The pipeline builds images tagged `a1b2c3d` and `latest`.
3. GHCR shows the new images. The deploy job waits.
4. Faculty clicks Approve. Staging runs the new version.

## The idea in simple words

- **CI** checks the code. **CD** ships it.
- On a merge to `main`, the pipeline builds images and pushes them to GHCR.
- Each image gets the commit SHA as a tag. You always know what runs.
- A person approves the deploy to staging.

## The picture

```mermaid
flowchart LR
  Merge["merge to main"] --> Tests["backend + frontend + sonar + model gate"]
  Tests --> Img["build images, tag with SHA"] --> GHCR["push to GHCR"]
  GHCR --> Approve{"manual approval"} --> Stage["deploy to staging"]
```

## Words to know

- **CI (continuous integration):** GitHub Actions builds and tests every PR on a clean machine. A red check blocks the merge.
- **CD (continuous delivery):** The pipeline ships each approved change to a server on its own.
- **Container registry (GHCR):** GitHub's store for Docker images. The pipeline pushes images there.
- **Docker Compose:** A tool that starts many containers from one file, `docker-compose.yml`, with one command.

## What to build

- [ ] Add these jobs:
  - backend
  - frontend
  - sonar
  - model-gate
  - docker (build, then push to GHCR on `main`)
- [ ] Tag images with the commit SHA and `latest`.
- [ ] Add a deploy job for a staging environment.
- [ ] Use a VM with Compose, or Azure Container Apps if you have credits.
- [ ] Put a manual approval before the deploy. Ask the course lead to create the `staging` environment.
- [ ] Keep secrets only in GitHub Actions secrets. The course lead adds them.

## Files to create or update

### `.github/workflows/ci.yml`

- **What it is:** The CI pipeline that runs on every PR.
- **What goes inside:** Jobs and steps that GitHub runs on every PR. Each step is one command.
- **Sample:** below.

```yaml
jobs:
  backend:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-dotnet@v4
        with: { global-json-file: global.json }
      - run: dotnet build -c Release
      - run: dotnet format --verify-no-changes
      - run: dotnet test -c Release
```

### `.github/workflows/cd.yml`

- **What it is:** The deploy pipeline.
- **What goes inside:** A workflow that runs on `main`: build images, push to GHCR, then wait for approval.
- **Sample:** below.

```yaml
on:
  push:
    branches: [main]
jobs:
  docker:
    needs: [backend, frontend]
    permissions: { packages: write }
    runs-on: ubuntu-latest
  deploy:
    needs: docker
    environment: staging      # a person approves here
```

## How this fits the project

- This pipeline ships the final system.
- The demo uses the images it builds.

## How to test

**Step 1: Run the checks**

```bash
# Merge a PR from dev into main. Then watch the Actions tab.
docker pull ghcr.io/gu-code-dev/parkeasy-pod-a-api:latest
```

**Step 2: Check the result**

- A failing test stops the pipeline before the push.
- GHCR shows the image with the commit SHA tag.
- The deploy job waits for approval.

## Common mistakes

- Pushing images even when tests fail. Use `needs:`.
- Printing secrets in logs.
- Tagging only `latest`. You cannot tell which code runs.

## Hints

- Log in to GHCR with `docker/login-action` and `secrets.GITHUB_TOKEN`.
- Give the job `permissions: packages: write`.
- The course lead creates a `staging` environment with required reviewers under Settings, then Environments.
- Use `needs:` so the docker job runs only after the tests pass.

## Learn more

- [GitHub Actions quickstart](https://docs.github.com/actions/writing-workflows/quickstart)
- [Publish Docker images with GitHub Actions](https://docs.github.com/actions/use-cases-and-examples/publishing-packages/publishing-docker-images)

## Done when

- [ ] A failing test blocks the image push.
- [ ] No log line prints a secret.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 35 "Write Kubernetes manifests and run on kind or minikube" "M8: Production Readiness and Demo" "m8,k8s" <<'BODY'
- **Milestone:** M8: Production Readiness and Demo
- **Course modules:** 18
- **Branch:** `feature/issue-35-kubernetes`
- **Depends on:** #33

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- Most teams run containers on Kubernetes.
- A local cluster makes the ideas concrete.
- Real systems run many copies of each service and restart them on failure.
- Kubernetes does that work for you. Most companies use it.
- A local cluster lets you learn it for free, on your laptop.
- Faculty asks about Deployments, probes and CronJobs in the M8 Q&A.

## Example

1. The pod starts a kind cluster and applies `deploy/k8s/`.
2. Two API pods run behind one Service.
3. A member deletes one API pod. Requests keep working.
4. Kubernetes starts a new pod within seconds.

## The idea in simple words

- **Kubernetes** runs containers for you and restarts them when they fail.
- A **Deployment** keeps a set number of pods alive. A **Service** gives them one address.
- Probes tell Kubernetes when a pod is alive and ready.
- A **CronJob** runs a task on a timetable.
- kind runs a small Kubernetes cluster inside Docker on your laptop.

## The picture

```mermaid
flowchart LR
  In["Ingress"] --> GWs["gateway Service"] --> GWp["gateway pods"]
  GWp --> ApiS["api Service"] --> Api1["api pod 1"]
  ApiS --> Api2["api pod 2"]
  CM["ConfigMap + Secret"] -.-> Api1
  CJ["CronJob"] --> Job["nightly job pod"]
```

## Words to know

- **Kubernetes:** A system that runs many containers, restarts them and spreads the load.
- **Pod and Deployment:** A pod runs one or more containers. A Deployment keeps the right number of pods alive.
- **Microservice:** A small separate app with its own database. It talks to others through messages or HTTP.
- **ConfigMap and Secret:** Kubernetes objects that hold settings and passwords for the pods.
- **Ingress:** The Kubernetes door that lets outside web traffic reach a service.
- **API gateway (YARP):** One front door. It sends each request to the right service.
- **CronJob:** A Kubernetes job that runs on a timetable, such as every night at 2 am.
- **Forecast (SSA):** A time-series model. It learns the pattern of past weeks to predict the next ones.

## What to build

- [ ] Add a namespace, Deployments and Services for Api (2 replicas), BillingService, Gateway and Web.
- [ ] Add a ConfigMap for settings and a Secret for keys and connection strings.
- [ ] Add an Ingress for the gateway.
- [ ] Add readiness and liveness probes.
- [ ] Add these CronJobs:
  - nightly forecast retraining
  - a daily revenue report
- [ ] Run SQL Server and RabbitMQ as StatefulSets, or keep them outside the cluster.
- [ ] Explain your choice in the PR.

## Files to create or update

### `deploy/k8s/*.yaml`

- **What it is:** The Kubernetes manifests.
- **What goes inside:** One YAML file per object: namespace, Deployments, Services, ConfigMap, Secret, Ingress and CronJobs.
- **Sample:** below.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata: { name: api, namespace: parkeasy }
spec:
  replicas: 2
  selector: { matchLabels: { app: api } }
  template:
    metadata: { labels: { app: api } }
    spec:
      containers:
        - name: api
          image: parkeasy-api
          readinessProbe: { httpGet: { path: /health/ready, port: 8080 } }
```

## How this fits the project

- This shows how the system runs at scale.
- Faculty asks about it in the M8 Q&A.

## How to test

**Step 1: Run the checks**

```bash
docker compose --profile full build
kind create cluster --name parkeasy
kind load docker-image parkeasy-api --name parkeasy
kubectl apply -f deploy/k8s/
kubectl get pods -n parkeasy
kubectl delete pod -n parkeasy -l app=api --wait=false
kubectl get pods -n parkeasy -w
kubectl create job --from=cronjob/<name> test-run -n parkeasy
kind delete cluster --name parkeasy      # when you finish
```

**Step 2: Check the result**

- All pods show `Running`.
- A new Api pod replaces the one you deleted.
- The test job ends with `Complete`.

## Common mistakes

- Committing real secrets in a Secret file.
- No readiness probe. Traffic reaches a pod before it is ready.
- Forgetting `kind load docker-image`. The cluster cannot find your local image.

## Hints

- Use `kubectl describe pod <name> -n parkeasy` when a pod does not start.
- Read a pod's logs with `kubectl logs <name> -n parkeasy`.
- Set `imagePullPolicy: IfNotPresent` for images that you load into kind.
- Create the Secret from your `.env` values. Never commit real secrets.

## Learn more

- [Kubernetes basics tutorial](https://kubernetes.io/docs/tutorials/kubernetes-basics/)
- [kind quick start](https://kind.sigs.k8s.io/docs/user/quick-start/)

## Done when

- [ ] All pods show Ready.
- [ ] Requests keep working when you delete one Api pod.
- [ ] A CronJob runs on demand with `kubectl create job --from`.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 36 "Write the cloud architecture and cost plan" "M8: Production Readiness and Demo" "m8,cloud,docs" <<'BODY'
- **Milestone:** M8: Production Readiness and Demo
- **Course modules:** 19
- **Branch:** `feature/issue-36-cloud-plan`
- **Depends on:** #33

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- Your pod must explain where the system would run and what it would cost.
- The panel will ask: where would this run for real users, and what would it cost?
- A cloud plan shows you understand hosting, scaling and money.
- You learn IaaS, PaaS and SaaS, and how to use a pricing calculator.

## Example

1. The pod maps SQL Server in Docker to Azure SQL, Basic tier.
2. It maps RabbitMQ to Azure Service Bus, Basic tier.
3. The calculator shows the monthly cost of the pilot. The plan lists every input.
4. At 100 times the users, the plan moves to bigger tiers and shows the new total.

## The idea in simple words

- Each local part has a managed cloud service that does the same job.
- **PaaS** services run the servers for you. You only deploy your app.
- The cost depends on size, hours and traffic. The pricing calculator shows it.
- Plan a cheap pilot first. Then show what 100 times the users would cost.

## The picture

```mermaid
flowchart LR
  Local["Docker on a laptop"] --> Map{"map each part"}
  Map --> App["App Service or Container Apps"]
  Map --> Sql[("Azure SQL")]
  Map --> Bus[["Service Bus"]]
  Map --> KV["Key Vault"]
  Map --> AI["Application Insights"]
```

## Words to know

- **Message queue (RabbitMQ):** A post box between services. One service drops a message. Another picks it up later.
- **Signal:** An Angular value that tells the screen to update when it changes.
- **SignalR:** A .NET library that pushes live updates from the server to open browser pages.
- **IaaS, PaaS, SaaS:** Who runs what. IaaS: you run the server. PaaS: you run only the app. SaaS: you only use it.

## What to build

- [ ] Draw the Azure design (or the AWS version). Include:
  - Azure Container Apps or App Service
  - Azure SQL
  - Service Bus in place of RabbitMQ
  - Azure SignalR Service
  - Key Vault
  - Application Insights
- [ ] Map each local part to a managed service in a table.
- [ ] Mark each service as IaaS, PaaS or SaaS.
- [ ] Estimate the monthly cost with the provider's pricing calculator.
- [ ] Give one estimate for a pilot and one for 100 times the users.
- [ ] Add notes on backups, scaling and the cheapest pilot setup.

## Files to create or update

### `docs/cloud-architecture.md`

- **What it is:** The cloud design, the service table and the cost plan.
- **What goes inside:** The diagram, a table that maps each part to a service, and the cost plan.
- **Sample:** below.

```markdown
| Local part | Cloud service | Type | Why |
|---|---|---|---|
| SQL Server container | Azure SQL | PaaS | backups and scaling built in |
```

### `docs/cloud-architecture.png`

- **What it is:** The architecture diagram.
- **What goes inside:** Short notes in bullets, with screenshots or numbers as proof.

## How this fits the project

- The panel asks how the system would run for real users.
- This plan is your answer.

## How to test

**Step 1: Check the result**

- The diagram shows every part of the system.
- The table maps each local part to a cloud service.
- The cost plan lists the calculator inputs.

## Common mistakes

- Listing services with no reason for each choice.
- A cost estimate with no inputs. Nobody can check it.
- Forgetting backups and logs.

## Hints

- Draw the diagram in draw.io or Excalidraw. Export it as PNG.
- Use the Azure pricing calculator: https://azure.microsoft.com/pricing/calculator/
- Pick the cheapest tier that works for a pilot.

## Learn more

- [Azure Architecture Center](https://learn.microsoft.com/azure/architecture/)
- [Azure pricing calculator](https://azure.microsoft.com/pricing/calculator/)

## Done when

- [ ] The plan maps every component.
- [ ] The cost estimate lists the calculator inputs.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 37 "Run the OWASP Top 10 and LLM Top 10 security review" "M8: Production Readiness and Demo" "m8,security" <<'BODY'
- **Milestone:** M8: Production Readiness and Demo
- **Course modules:** 20
- **Branch:** `feature/issue-37-security-review`
- **Depends on:** #30, #14

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- Security is part of the capstone rubric.
- AI features add new kinds of risk.
- Attackers try the same common tricks on every new app.
- AI features add new tricks, such as prompt injection.
- Security is part of the capstone rubric.
- You learn to attack your own app, fix it and prove the fix.

## Example

1. A member logs in as user B and changes an id in the URL to user A's record.
2. The API returns 403. The review records the test as proof.
3. Another member types "ignore previous instructions" into an AI text box.
4. The app treats it as data. The review records the result.

## The idea in simple words

- Attackers look for common mistakes. The **OWASP Top 10** lists them.
- AI features add new risks. The **OWASP Top 10 for LLM Applications** lists those.
- For each risk, you try to break your own app, then fix it and prove the fix.
- Old packages can hold known holes. Scan them.

## The picture

```mermaid
flowchart LR
  Risk["OWASP risk"] --> Try["try to break the app"]
  Try --> Found{"broken?"}
  Found -- yes --> Fix["fix + test"] --> Proof["proof in docs/security-review.md"]
  Found -- no --> Proof
```

## Words to know

- **OWASP Top 10:** A public list of the 10 most common web security risks.
- **LLM and `IChatClient`:** An LLM writes text. `IChatClient` is one C# interface for Ollama, OpenAI or a fake client.
- **Prompt injection:** User text that tries to give the LLM new orders, such as "ignore previous instructions".
- **API gateway (YARP):** One front door. It sends each request to the right service.

## What to build

- [ ] Review the app against the OWASP Top 10.
- [ ] Check packages with `dotnet list package --vulnerable` and `npm audit`.
- [ ] Review the app against the OWASP Top 10 for LLM Applications:
  - prompt injection
  - leaks of private data
  - unsafe use of LLM output
  - unlimited usage and cost
- [ ] Test these risks for this project:
  - guessing booking codes (use long random codes)
  - price changes sent in requests
  - fake sensor events
  - one operator reaching another operator's lots
- [ ] For each finding, write the risk, the fix and a test or screenshot.
- [ ] Add security headers on the gateway.

## Files to create or update

### `docs/security-review.md`

- **What it is:** Each finding with its risk, fix and proof.
- **What goes inside:** One section per finding: risk, where, how you tested, fix and proof.
- **Sample:** below.

```markdown
## A01 Broken access control
- Test: user B opens user A's record by changing the id.
- Result before: 200. Fix: OwnsRecord policy. Result after: 403.
- Proof: AuthorizationTests.OtherUser_Gets403
```

## How this fits the project

- The security review is part of the capstone rubric.
- Fixes here protect the final demo.

## How to test

**Step 1: Start what you need**

```bash
cp -n .env.example .env
docker compose --profile full up -d --build
docker compose ps
```

- Open http://localhost:8080.

**Step 2: Run the checks**

```bash
dotnet list package --vulnerable --include-transitive
cd web/parkeasy-web && npm audit --omit=dev && cd ../..
curl -I http://localhost:8080      # check the security headers
```

**Step 3: Check the result**

- `docs/security-review.md` lists each finding with its risk, fix and proof.
- The package checks show no high-severity problem.
- The response headers include `X-Content-Type-Options` and `Content-Security-Policy`.

## Common mistakes

- Copying the OWASP list with no tests of your own app.
- Fixing a finding with no test or screenshot as proof.
- Ignoring `npm audit` warnings.

## Hints

- Try to change another user's data. Change an id in the URL.
- Paste a prompt-injection string into every text box that reaches the LLM.
- Search the logs for personal data after a full test run.

## Learn more

- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [OWASP Top 10 for LLM Applications](https://genai.owasp.org/llm-top-10/)

## Done when

- [ ] The review lists at least 8 findings with fixes.
- [ ] No high-severity package problem remains.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY
create_issue 38 "Prepare the demo, runbook, AI usage log and retro" "M8: Production Readiness and Demo" "m8,docs,agile" <<'BODY'
- **Milestone:** M8: Production Readiness and Demo
- **Course modules:** 22
- **Branch:** `feature/issue-38-demo-runbook`
- **Depends on:** #27, #33

> **How to use this issue:** read Why, Example and The idea first. Then build the checklist, test it and open a PR. Code samples show the shape, not the full answer.

## Why

- The panel judges what it sees in 15 minutes and how well you explain it.
- The panel sees only what you show in 15 minutes.
- A script with fixed data makes the demo calm and repeatable.
- A runbook lets anyone restart the system when something fails.
- Retros show how the pod learned and improved.

## Example

1. The pod rehearses twice with a timer. The first run takes 22 minutes.
2. They cut two slow steps and reseed the data before each run.
3. The second run takes 14 minutes.
4. Each member presents one part and answers one code question.

## The idea in simple words

- The panel judges what it sees in 15 minutes.
- A **demo script** lists each step, the data to use and who speaks.
- A **runbook** tells anyone how to start, stop and fix the system.
- A **retro** records what you learned in each milestone.

## The picture

```mermaid
flowchart LR
  Clone["clean clone"] --> Up["compose full up"] --> Seed["seed data"] --> Steps["demo steps"] --> QA["code walkthrough + Q&A"]
```

## Words to know

- **Runbook:** Step-by-step notes to start, stop and fix the system.
- **Retro:** A short pod meeting after a milestone: what went well, what went badly, what to change.
- **HTTP status code:** The result number, such as 201 created, 400 bad input or 409 conflict.
- **Microservice:** A small separate app with its own database. It talks to others through messages or HTTP.

## What to build

- [ ] Write a demo script with seeded data. Show these steps:
  - A driver searches in plain words and books an EV slot.
  - A second driver tries the same slot at the same moment and gets a clear 409.
  - The sensor simulator fills the lot, and the price explains its rise.
  - Check-out creates the bill through BillingService.
- [ ] Write `docs/runbook.md`: start, stop, reseed, retrain and common failures.
- [ ] Complete `docs/ai-usage-log.md` and `docs/usability.md`.
- [ ] Write retro notes for each milestone.
- [ ] Add a screenshot of the final board.

## Files to create or update

### `docs/demo-script.md`

- **What it is:** The demo steps, in order, with the data to use.
- **What goes inside:** Each demo step with who speaks, the data to use and the expected result.

### `docs/runbook.md`

- **What it is:** How to start, stop, reseed and retrain the system.
- **What goes inside:** Commands to start, stop, reseed and retrain, plus fixes for common failures.

### `docs/ai-usage-log.md`

- **What it is:** How the pod used AI tools, and what it fixed.
- **What goes inside:** Short notes in bullets, with screenshots or numbers as proof.

### `docs/retro.md`

- **What it is:** Retro notes for each milestone.
- **What goes inside:** Short notes in bullets, with screenshots or numbers as proof.

## How this fits the project

- This is the last step.
- The panel judges the project from this demo.

## How to test

**Step 1: Run the checks**

```bash
git clone https://github.com/gu-code-dev/parkeasy-pod-a.git demo-check && cd demo-check
cp .env.example .env
docker compose --profile full up -d --build
# Follow docs/demo-script.md step by step, with a timer
```

**Step 2: Check the result**

- The demo runs from a clean clone.
- The demo ends within 15 minutes.
- Every member presents a part.

## Common mistakes

- A demo that works only on one laptop.
- No backup video.
- One member presents everything. Each member must present a part.

## Hints

- Practise the full demo twice before the panel.
- Record a backup video of the demo.
- Reseed the data before each run.

## Learn more

- [Scrum guide](https://scrumguides.org/scrum-guide.html)

## Done when

- [ ] The demo runs from a clean clone with the documented commands.
- [ ] Every member presents a part.
- [ ] CI passes, and the maintainer merges the PR into `dev`.
- [ ] You can explain every line in Q&A.
BODY

echo "Done."
