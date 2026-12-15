# Build plan

Status as of 14 Dec 2026: repo scaffolded. **Paused until after the ST447 exam (6 Jan 2027).**
Budget: ~6–8 h/week. Each task is sized for one worktree / one agent and touches one module, so tasks can run in parallel without conflicts.

Legend: **[P]** = can run in parallel with the other [P] tasks in the same phase.

## Phase 0: before January (done or decide-only)

- [x] Repo scaffold: uv, src layout, ruff/mypy/pytest, Dockerfile, compose, Makefile, health endpoint
- [x] Name decided: **Sconni** (package renamed)
- [x] GitHub repo: https://github.com/valternunez/sconni (public)
- [x] Pick public datasets (see "Datasets" below)
- [ ] Add CI (GitHub Actions: lint, mypy, test, docker build) once the repo exists

## Phase 1: January 2027 (data → baseline → backtest)

Goal by end of January: `make backtest` prints seasonal-naive WAPE on at least one real public dataset and the synthetic café.

### 1.1 Canonical schema (do first, everything depends on it)
`src/sconni/ingest/schema.py`
- One canonical table: `transactions(txn_id, ts, item, category, qty, unit_price)` + `site` metadata (timezone, lat/lon).
- Validation (pandera or plain checks) and a `to_hourly(transactions) -> hourly(ts_hour, n_transactions, revenue, by-category counts)` aggregator.
- Decision to make here: **pandas vs polars**. Default: pandas (SHAP/LightGBM ecosystem), DuckDB for heavy SQL.
- Tests: aggregation correctness, timezone/DST handling (UK clocks change!), empty hours filled with zero.

### 1.2 Dataset adapters [P]
`src/sconni/ingest/kaggle_bakery.py`, `src/sconni/ingest/maven_coffee.py`
- Download script (Kaggle CLI / manual with instructions; data stays in `data/raw/`, gitignored).
- Map to the canonical schema; document quirks (e.g. what counts as a "transaction" in each dataset).
- Tests use tiny hand-written fixture files, never the real data.

### 1.3 Synthetic café generator [P]
`src/sconni/synth/`
- Parameters in YAML: opening hours, base hourly profile, weekday multipliers, annual seasonality, rain/temperature effect, bank-holiday effect, category mix, noise (negative binomial).
- Output in the canonical schema, so it goes through the same pipeline.
- Ground truth effects are known, so later we can test that SHAP recovers them. Label all results "synthetic".

### 1.4 External data [P]
`src/sconni/ingest/weather.py`, `src/sconni/ingest/holidays.py`
- Open-Meteo historical (archive API) with on-disk cache; note forecast-as-known caveat (historical forecast API if feasible).
- gov.uk bank holidays JSON; for non-UK datasets use the `holidays` package (state the reason for the dependency).

### 1.5 Seasonal-naive baseline
`src/sconni/models/baseline.py`
- `predict(hourly, origin, horizon)`: same hour, same weekday, last week. Quantiles from empirical residuals of the baseline, so even the baseline returns P10/P50/P90 (rule 3).

### 1.6 Backtest harness + metrics
`src/sconni/evaluation/`
- Rolling-origin splitter (train up to origin, forecast next 1–7 days, slide by a week). No random splits.
- Metrics: WAPE, pinball loss per quantile, interval coverage (P10–P90 should cover ~80%).
- Model interface (`fit`, `predict_quantiles`) so LightGBM drops in during February.
- `make backtest` writes `reports/backtest_<dataset>_<date>.md`.

Suggested order: 1.1 → (1.2, 1.3, 1.4 in parallel) → 1.5 → 1.6.

## Phase 2: February 2027
LightGBM quantile models + feature module, SHAP → plain English, staffing + newsvendor prep, forecast API endpoints. Decide frontend weight.

## Phase 3: March 2027
Agent with allowlisted tools, eval suite (30–50 questions, in CI), thin dashboard.

## Phase 4: April 2027
Deploy (Railway/Fly.io), README results + architecture diagram, write-up, approach pilot cafés.

## Datasets (researched 14 Dec 2026; re-verify columns/licences on download)

Never commit raw files: ship download scripts + instructions.

| Role | Dataset | Why | Caveats |
|---|---|---|---|
| **Primary** | [French bakery sales](https://www.kaggle.com/datasets/matthieugimbert/french-bakery-daily-sales) | Real, per-ticket timestamps, Jan 2021–Sep 2022 (21 months), ~136k tickets, 1 site | Licence "© Original Authors" → don't redistribute; city unknown → weather proxy needed |
| Dev / pipeline | [Maven Coffee Shop Sales](https://mavenanalytics.io/data-playground/coffee-shop-sales) | Café items, HH:MM:SS, 3 NYC stores, ~149k rows | **Fictional**; only 6 months (no annual cycle); licence partly verified |
| UK secondary | [The Bread Basket, Edinburgh](https://www.kaggle.com/datasets/akashdeepkuila/bakery) | Only real UK café data found; CC0 (per uploader); hourly | ~5 months, ~9k transactions |
| Real secondary | [Coffee Sales (vending), ihelon](https://www.kaggle.com/datasets/ihelon/coffee-sales) | Real, CC0, timestamped, ~1 year | Vending machine → low hourly volume; location unverified |
| Optional | [Pizza Place Sales (Maven)](https://mavenanalytics.io/data-playground/pizza-place-sales) | Full year, hourly, clean | Fictional |
| Daily reference only | [Stuttgart restaurant (Mendeley, CC BY 4.0)](https://data.mendeley.com/datasets/7s3ys9ntnz/1), Recruit Restaurant Visitor Forecasting | Real, weather included / multi-site | Daily only; Recruit licence forbids redistribution |

Rejected: synthetic Kaggle sets (UK Bakery 1.06M, Chaska, "dirty" cafe), IBM coffee sample (1 month), UCI Online Retail (not food).

## Open decisions
- ~~Name~~ → Sconni
- pandas vs polars (1.1)
- Frontend weight (Feb)
- Pilot café
