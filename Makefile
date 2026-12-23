PY ?= python
.PHONY: all install eda train experiments test examples mlops serve mlflow-ui clean-models
all: eda train experiments test examples mlops
install:
	$(PY) -m pip install -r requirements.txt
eda:            ## Milestone 1: EDA report, figures, data dictionary, split ids
	$(PY) -m realestate.eda
train:          ## Milestone 2: tune, select, evaluate, save model v1, log to MLflow (about 6 min on 1 CPU)
	$(PY) -m realestate.train
experiments:    ## extra experiments (full-feature reference, time split, leakage demo)
	$(PY) -m realestate.experiments
test:           ## Milestone 3: test report
	$(PY) scripts/run_tests_report.py
examples:       ## real request/response examples
	$(PY) scripts/capture_examples.py
mlops:          ## Milestone 4: monitoring + retraining + approval + rollback drill (sandbox)
	$(PY) scripts/mlops_simulation.py
serve:          ## API + web form on http://localhost:8000
	uvicorn realestate.api:app --host 0.0.0.0 --port 8000
mlflow-ui:
	mlflow ui --backend-store-uri sqlite:///mlflow.db
