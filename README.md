# Real Estate Price Prediction System

AI Platforms - Project 4 (Alexandria National University). Estimates the market price of a house in **Ames, Iowa** (USD, areas in square feet) from location, area, rooms, property type, age and amenities, with a calibrated 90 % range.
It is an estimate from 2006-2010 historical sales - **not a formal valuation and not today's price**.

## Quick start
```bash
python -m venv .venv && source .venv/bin/activate      # Windows: .venv\Scripts\activate
pip install -r requirements.txt
make serve            # or: uvicorn realestate.api:app --port 8000
```
Open http://localhost:8000/ (web form) or http://localhost:8000/docs (Swagger). The trained model (`models/versions/v1`) is included; to rebuild everything from the data run `make all` (about 10 minutes on one CPU). Without `make` run the commands listed in the Makefile.

## Where is everything (milestones and submission list)
| Milestone / required item | Where |
|---|---|
| 1 Data: target definition, data dictionary, licence | `docs/DATA_DICTIONARY.md`, `docs/DATA_SOURCE_AND_LICENCE.md` |
| 1 EDA (missing values, duplicates, outliers, price distribution, location coverage), leakage-aware split | `reports/EDA_REPORT.md`, `reports/figures/`, `reports/split_ids.json` (`python -m realestate.eda`) |
| 1 Feature pipeline | `realestate/features.py`, `realestate/data.py` |
| 2 Baselines, candidates, tuning, final model | `realestate/models.py`, `realestate/train.py`, `reports/TUNING_REPORT.md`, `reports/model_comparison.csv` |
| 2 Residual analysis (price range, type, location) | `reports/RESIDUAL_ANALYSIS.md` |
| 2 Extra experiments (full-feature reference, time split, leakage demo) | `reports/EXPERIMENTS.md` |
| 3 Saved preprocessing + model pipeline | `models/versions/v1/pipeline.joblib` (one object) |
| 3 REST API and input schema | `realestate/api.py`, `realestate/schema.py`, `GET /schema`, `docs/API_GUIDE.md`, `docs/API_EXAMPLES.md` |
| 3 Estimation interface | `web/index.html` (served at `/`) |
| 3 Test report (missing, invalid, out-of-range inputs) | `tests/`, `docs/TEST_REPORT.md` |
| 4 Experiment tracking and registry | MLflow (`mlflow.db`, `make mlflow-ui`), `realestate/registry.py`, `docs/MLOPS_PLAN.md` |
| 4 Monitoring report | `realestate/monitor.py`, `reports/MONITORING_shift.md`, `reports/MONITORING_stable.md` |
| 4 Drift and retraining policy, approval, rollback | `docs/DRIFT_AND_RETRAINING_POLICY.md`, `realestate/retrain.py`, `reports/MLOPS_SIMULATION_LOG.txt` |
| 5 Final report, demo script, acceptance checklist | `reports/FINAL_REPORT.md`, `docs/DEMO_SCRIPT.md`, `docs/ACCEPTANCE_CHECKLIST.md` |
| Proposal | `docs/PROPOSAL.md` |
| Presentation slides | `presentation/Real_Estate_Price_Prediction.pptx` (source: `build_deck.js`) |

## Design in four lines
* One sklearn pipeline (feature engineering -> imputation/scaling/encoding -> model, trained on log price, returns USD) is the only thing saved and served, so training and inference cannot differ.
* Split first (train 65 / calibration 15 / test 20), tune with 5-fold CV inside train, touch the test set once.
* No price-derived features; neighbourhood price level is a cross-fitted target encoder fitted on training rows only.
* The price range is a split-conformal interval on the calibration set (a valid method), shown only because it is valid.

## Reproducibility
Seeds are fixed (42); dataset SHA-256, library versions and split parcel IDs are recorded. `pytest` runs 100+ checks (`make test`). MLflow absolute paths in `mlflow.db` refer to the machine that trained; re-run `make train` locally to regenerate the tracking records.

## Limits (read before using the numbers)
Ames only; 2006-2010 nominal USD; 83 % single-family homes; thin coverage in four neighbourhoods; interval coverage is on average, not guaranteed per segment; the system must not be used for real valuation or lending.
