# Sconni: AI Ops Copilot for Independent Cafés

> Name chosen 15 December 2026 (replacing the working name "Mise", which clashes with the popular `mise` dev tool). "Sconni" comes from the scone: short, British, and about the bake-and-prep decisions the product helps with.
> Revised 14 December 2026: corrected owner background, cut v1 scope, timeline moved to start after the ST447 exam.

## 1. One-line pitch

An AI copilot for single-site independent cafés that forecasts tomorrow's demand by the hour, turns it into staffing and prep suggestions, and explains every recommendation in plain English.

## 2. Why this project exists

- **Primary goal:** a portfolio centrepiece for 2027 job applications in data science, software engineering and AI engineering roles (London). The owner needs a Skilled Worker sponsored role after finishing his MSc in September 2027, so the project must demonstrate backend engineering, applied ML and LLM-agent competence in one artefact.
- **Secondary goal:** a genuinely useful tool that at least one real café uses.
- **Owner background (verified):** MSc Data Science at LSE (2026–2027); five years as a backend/distributed-systems engineer on high-traffic e-commerce at ZeBrands (2021–2026), including event-driven systems decoupling sales from ERP, payments, Python/FastAPI, PostgreSQL, Redis, RabbitMQ and LLM integration. **No hospitality or POS-platform experience** — domain knowledge must be earned through pilot-café interviews, not claimed.
- **Transferable advantage:** demand spikes, sales-flow reliability and decision systems under uncertainty from e-commerce, applied to a new domain.

## 3. Market and positioning

- Existing players: **Nory** (forecasting, scheduling, ordering, payroll for multi-site restaurant groups) and **Tenzo** (UK restaurant analytics and forecasting, multi-site dashboards).
- **Our niche:** the single-site independent café. The owner who does the rota on Sunday night and orders milk by gut feel, and for whom a multi-site platform is overkill.
- These companies are also plausible employers, so the project doubles as a job application. Do not claim their sponsor status without checking the Home Office register.

## 4. Users and core problems

- **Owner/manager:** "How busy will tomorrow be? How many staff do I need? How much do I prep?"
- **Pain today:** gut feel and spreadsheets, leading to overstaffing, understaffing, waste and sell-outs.
- **Unknowns to validate with a real owner before building the agent:** how they get sales data out of their till/POS, what a "cover" means to them (POS data gives transactions and items, not covers), and which decision actually costs them money.

## 5. MVP scope (v1)

1. **Tomorrow's forecast:** transactions by hour, as ranges (for example "38 to 52 transactions, 11:00–12:00"), using sales history, weather, day of week and holidays. Forecast total transactions first, then category share — hourly item-level series for one café are too sparse to forecast directly.
2. **Rota + prep suggestions:** converts the forecast into staffing ("3 FOH from 11:00 to 14:00") and prep quantities by category ("40 pastries, not 60"), with the £ trade-off shown.
3. **Ask-the-café chat:** natural-language questions ("Why was last Tuesday dead?") answered by an agent that calls allowlisted tools and cites evidence. No free-form SQL generation.
4. **Thin dashboard:** one page showing tomorrow's forecast ranges, rota and prep suggestions, and the reasons. Deliberately minimal; the forecast/decision/evaluation core is the portfolio piece.

### v1.5 (only after v1 ships)
- Morning brief by email or WhatsApp.
- What-if simulator: "What if we open at 8 instead of 9?" estimated impact in £, with causal caveats stated.

### Later ideas (not v1)
- Waste camera, menu engineering, multi-POS adapters (Square, Lightspeed, etc.).

### Out of scope
- Payroll, payments, ordering from suppliers, multi-site management.
- Any customer personal data.

## 6. Data

| Source | Use | Notes |
|---|---|---|
| Public café/bakery sales datasets (Kaggle, e.g. French bakery sales, Maven coffee shop sales) | Development and benchmarks | Start here; check licence and granularity |
| Synthetic data generator (built in-house) | Testing, demos, edge cases | Realistic seasonality, weather and holiday effects; never present synthetic results as real-world performance |
| Real café exports (pilot partner, TBD) | The real prize | Item sales by hour only, anonymised |
| Open-Meteo | Historical and forecast weather | Free; backtests must use forecast-as-known-at-the-time or state the leakage caveat |
| gov.uk bank holidays feed | Calendar features | Free |
| School terms, local events | Calendar features | Manual or scraped; only if a pilot café says they matter |

**Privacy:** only aggregated sales (item, quantity, timestamp, price). No customer names, card details or staff personal data.

## 7. Modelling approach

1. **Baseline:** seasonal naive, "same hour, same weekday last week." Every model must beat it.
2. **Main model:** LightGBM (gradient-boosted trees) with time, calendar, weather and lag features, forecasting total transactions by hour; category share modelled separately.
3. **Uncertainty:** quantile regression (P10 / P50 / P90) so forecasts are ranges, with interval-coverage checks.
4. **Explanations:** SHAP values translated into plain English ("rain: −15 transactions"), validated for sanity before showing to users.
5. **Decisions:**
   - Staffing: forecast transactions / transactions-per-staff-hour = staff needed per hour (configurable per café), respecting minimum staffing and shift-length constraints.
   - Prep: newsvendor model, choosing quantity by balancing cost of waste vs cost of selling out per category.
6. **Evaluation:**
   - Rolling-origin backtests (train on past, predict next week, slide forward). Never random splits.
   - WAPE vs baseline; pinball loss for quantiles; interval coverage.
   - Business metrics in £: simulated waste and labour cost vs the naive-baseline policy, labelled as simulation until a pilot measures real outcomes.

## 8. Agent design

**Golden rule: the LLM never invents numbers.** It only calls tools and explains what they return. If a tool cannot answer, the agent says so.

Tools (allowlisted, parameterised — no free-form SQL):
- `sales_summary`: aggregated sales for a date range / category
- `get_forecast`: forecast by hour with ranges
- `explain_forecast`: SHAP-based reasons in plain English
- `suggest_rota`: staffing plan from forecast
- `suggest_prep`: prep quantities from forecast

**Agent evals:** 30–50 test questions with known answers, tracked as an accuracy score in CI. Every new tool ships with at least 3 eval questions.

## 9. Tech stack

- **Backend:** Python, FastAPI
- **Data:** DuckDB for analysis; Postgres only when the app needs multi-café state
- **ML:** pandas/polars, LightGBM, scikit-learn, SHAP
- **Frontend:** thin dashboard (Next.js or lighter — decide in February, default to lighter)
- **Infra:** Docker, deployed on Railway or Fly.io
- **Open source:** core forecasting engine public on GitHub; demo café polished. Real café data never committed.

## 10. Timeline (~6–8 h/week, around LSE terms)

| When | Milestone |
|---|---|
| Dec 2026 – 6 Jan 2027 | **Nothing.** Other project, then ST447 study and exam (6 Jan). |
| Jan 2027 (after exam) | Data pipeline, synthetic generator, seasonal-naive baseline, backtest harness |
| Feb 2027 | LightGBM quantiles, SHAP explanations, rota and prep logic, API |
| Mar 2027 | Agent + evals, thin dashboard |
| Apr 2027 (Easter) | Live deployed demo (**showable v1**), approach pilot cafés, technical write-up |
| May–Jun 2027 | Exams: light maintenance only |
| Summer 2027 | Pilot if secured; what-if simulator; possible LSE capstone alignment |

## 11. What makes it portfolio-worthy

- Live demo a café owner could actually use
- Backtested results: "beats the naive baseline by X% WAPE", with calibrated ranges
- Honest uncertainty, not fake precision; synthetic vs real results clearly separated
- Savings expressed in £, labelled as simulated until measured
- Agent accuracy measured by evals
- One strong technical blog post with real numbers
- Ideally: "used by a real café"

## 12. Risks and mitigations

| Risk | Mitigation |
|---|---|
| No real café data | Public datasets + synthetic generator; approach several independents in April with a working demo, not a pitch |
| Small, noisy single-site data | Forecast totals, then category share; shrink toward category patterns; honest ranges |
| Owner has no hospitality background | Interview pilot owners; state the gap honestly; let the e-commerce demand-systems experience carry the story |
| Scope creep | WhatsApp brief and what-if are v1.5; dashboard stays thin; ship v1 in April even if imperfect |
| LLM hallucinating numbers | Allowlisted tools only + eval suite |
| Time pressure from MSc | Fixed weekly hours; December and exam periods paused by design |

## 13. Open decisions

- ~~Final name~~ → Sconni (decided 15 Dec 2026)
- Which real café to pilot with, and how their POS data is exported
- Frontend weight (Next.js vs lighter)
- Whether to make it the LSE capstone
- Open-source boundary if a pilot wants it as a product
