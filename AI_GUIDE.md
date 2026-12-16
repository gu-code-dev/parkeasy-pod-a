# AI Guide: ParkEasy

## Contents

- [Two kinds of AI](#two-kinds-of-ai)
- [Part 1: Trained models](#part-1-trained-models)
- [Part 2: LLM calls](#part-2-llm-calls)
- [Part 3: AI-native UX](#part-3-ai-native-ux)
- [Part 4: AI as a developer tool](#part-4-ai-as-a-developer-tool)

---

## Two kinds of AI

| | Trained models | LLM calls |
|---|---|---|
| Use it for | Numbers: occupancy forecast, stay length | Words: search filters, price explanations |
| Where it runs | Inside the API, from model files you train | A language model behind `IChatClient` |
| Cost per call | Zero | Zero with Ollama. A small fee with a hosted provider. |
| Rule | Models and the database decide numbers | The LLM only writes words from the input you give it |

- Your pod must explain why each feature uses its approach.

---

## Part 1: Trained models

### Data

- `tools/ParkEasy.DataGen` creates 12 months of bookings and sensor events for 3 lots.
- The data has weekday office peaks, evening peaks and weekend patterns.
- It also has festival days and rain days.
- The sensor simulator replays the same patterns live.
- Your pod must explain these rules in Q&A.

### Model A: Hourly occupancy forecast (SSA)

| Item | Choice |
|---|---|
| Series | Hourly share of occupied slots, per lot and slot type |
| Trainer | `ForecastBySsa` from Microsoft.ML.TimeSeries |
| Horizon | 24 hours, with 90% bounds |
| Split | Train on all but the last 4 weeks. Test on the last 4 weeks. |
| Baseline | Same hour last week |
| Metrics | MAE and RMSE |

### Model B: Expected stay length (regression)

| Item | Choice |
|---|---|
| Label | Minutes from check-in to check-out |
| Features | Lot, slot type, weekday, arrival hour, booked duration, holiday flag |
| Trainer | FastTree regression |
| Baseline | The booked duration |
| Metrics | MAE, RMSE and R² |
| Use | Estimate when a slot frees up |

### Serving

```csharp
builder.Services.AddPredictionEnginePool<ModelInput, ModelOutput>()
    .FromFile(modelName: "occupancy", filePath: "models/occupancy.zip", watchForChanges: true);
```

- Put prediction endpoints under `/api/v1/predictions/`.
- Return the value, its range or confidence, `modelVersion` and `trainedOn`.
- Return 503 ProblemDetails when a model file is missing. The API must not crash.
- Log the model version and the latency. Never log personal data.

### Quality gate in CI

1. CI generates data with a fixed seed.
2. CI runs `ML.Trainer train-all`. The trainer writes `models/metrics.json`.
3. CI runs `ML.Trainer gate`.
4. The gate fails the build when a model misses its threshold or loses to its baseline.
5. The repository variable `ENABLE_MODEL_GATE=true` switches the job on.

### Responsible use

- Dynamic prices never go above the operator's cap.
- The booking card explains every price change.
- Forecasts show ranges and words like "usually". They never make promises.
- Prices depend only on time and occupancy, never on personal data.
- Write `docs/model-card.md`. List the data, weak spots and retraining plan for each model.

---

## Part 2: LLM calls

### One interface, many providers

```csharp
var llm = builder.Configuration.GetSection("Llm");
builder.Services.AddChatClient(sp => llm["Provider"] switch
{
    "Ollama"      => new OllamaApiClient(new Uri(llm["Endpoint"]!), llm["Model"]), // OllamaSharp
    "AzureOpenAI" => /* Azure OpenAI client .AsIChatClient(deployment) */,
    "OpenAI"      => /* OpenAI client .AsIChatClient(model) */,
    _             => new FakeChatClient()      // tests, CI, offline
})
.UseDistributedCache()
.UseLogging();
```

- Package names change between releases.
- Check the current Microsoft.Extensions.AI docs before the first LLM issue.

| Setting | Development | CI | Demo |
|---|---|---|---|
| `Llm__Provider` | `Ollama` | `Fake` | `Ollama` or `AzureOpenAI` |
| `Llm__Model` | `llama3.2:3b` | none | your choice |
| API key | none | none | user-secrets or environment variable |

### Feature: Plain-language search

- **Input:** One sentence from the driver (up to 200 characters) and the list of lots and gates.
- **Output:** JSON `{ lotId?, slotType?, nearGate?, from, to }`. The API checks it against the schema and real lots.
- **Guard:** The API drops unknown values. The driver sees the filled filters and can change them.

### Feature: Price explanation

- **Input:** Base tariff, forecast occupancy, the rule that fired and the operator cap.
- **Output:** One sentence, such as "Evening demand is high, so the rate is 10% above normal."
- **Guard:** Every number in the reply must appear in the input. If not, the app shows a template sentence.

### Safety and cost rules

- The system prompt states the task.
- The system prompt treats user text as data, not as instructions.
- Wrap user text in delimiters. Limit its length.
- Ask for JSON. Validate it before you use it.
- Set a 15-second timeout and one retry. Then use the plain fallback.
- Set a daily limit per user. Cache identical requests for 24 hours.
- Never send passwords, tokens or extra personal data to the LLM.
- The M8 security review checks these rules against the OWASP Top 10 for LLM Applications.

### Testing LLM features

- Unit tests use `FakeChatClient` with fixed replies.
- Include bad JSON, made-up facts and a prompt-injection reply.
- Test validation, grounding and fallback logic. Do not test exact wording.
- Before the demo, run 10 fixed inputs against the real model.
- Save those outputs in `docs/llm-eval.md`.

---

## Part 3: AI-native UX

- Build AI into the product. Do not add a separate chatbot.
- Every pod meets the six rules below.
- Run a usability test with 3 people. Write the notes in `docs/usability.md`.

### 1. Intent first

- **Rule:** Users say what they want in plain words. The app fills the form.
- **In ParkEasy:** The driver types one sentence. The search filters fill in, ready to change.

### 2. AI in the workflow

- **Rule:** Suggestions appear where the work happens. There is no separate chatbot.
- **In ParkEasy:** The time picker shows "usually full by 7 pm" and suggests a better arrival time.

### 3. Human in the loop

- **Rule:** AI drafts. The user checks, edits and confirms.
- **In ParkEasy:** The booking card shows the price and the reason. The app charges nothing until the driver confirms.

### 4. Honest uncertainty

- **Rule:** Show ranges, confidence and a "why?" link. Let the user override.
- **In ParkEasy:** Forecasts show a range. Operators can override any automatic price within their caps.

### 5. Proactive and adaptive

- **Rule:** Suggest the next useful step. Learn from the user's history.
- **In ParkEasy:** Operators get an alert when tomorrow looks overbooked. Frequent drivers see their usual lot first.

### 6. Graceful fallback

- **Rule:** Keep a plain path that works when the AI is slow or down.
- **In ParkEasy:** Search works with plain filters when the LLM is down. The map also works with a manual refresh.

---

## Part 4: AI as a developer tool

- Module 21 covers AI tools for developers.
- You may use Copilot and chat assistants. `POD_GUIDE.md` lists the rules.
- Log notable use in `docs/ai-usage-log.md` with these columns:

| Date | Issue | Tool | What we asked | What it got wrong | What we changed |
|---|---|---|---|---|---|
