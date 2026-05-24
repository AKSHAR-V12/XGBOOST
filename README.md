# Gym Muscle Growth XGBoost Pipeline - Production Deployment

## Overview
Production-ready machine learning project for predicting muscle growth likelihood using an XGBoost classifier, SHAP explainability, and an optional FastAPI deployment service.

## Recommended Setup
This project is configured to use the local project virtual environment at:
- `.venv\Scripts\python.exe`

### 1. Create the clean `.venv`
```powershell
cd c:\Projects
python -m venv .venv
```

### 2. Activate the virtual environment
```powershell
cd c:\Projects
.\.venv\Scripts\Activate.ps1
```

### 3. Upgrade packaging tools
```powershell
python -m pip install --upgrade pip setuptools wheel
```

### 4. Install dependencies
```powershell
python -m pip install -r requirements.txt
```

## Run Training
Train the model using the local `.venv` environment:
```powershell
python gym.py
```

Or use the batch wrapper:
```powershell
.\run_gym.bat
```

## Start the API Server
After training, launch the production API service:
```powershell
python -m uvicorn app_combined_intelligence_prod:app --host 0.0.0.0 --port 8000 --reload
```

Or use the batch wrapper:
```powershell
.\run_api.bat
```

## Project Structure
```
.venv/                           # Project virtual environment
.vscode/                         # VS Code workspace config
app_combined_intelligence_prod.py # FastAPI deployment app
gym.py                           # Training pipeline
gym_dataset.csv                  # Local training dataset
requirements.txt                 # Pinned production dependencies
Dockerfile                       # Docker image build instructions
docker-compose.yml               # Compose orchestration with Redis
.dockerignore                    # Docker build exclusions
cloudbuild.yaml                  # Google Cloud Build manifest
deploy_gcp.sh                    # Google Cloud Run deployment helper
deploy_aws.sh                    # AWS ECR/ECS deployment helper
aws-ecs-task-definition.json     # AWS ECS task definition sample
README.md                        # This file
run_api.bat                      # Windows wrapper for API server
run_gym.bat                      # Windows wrapper for training pipeline
```

## Dependencies
The required production packages are pinned in `requirements.txt`.

Key packages:
- `numpy==2.4.6`
- `pandas==2.3.3`
- `scikit-learn==1.8.0`
- `xgboost==3.2.0`
- `matplotlib==3.10.9`
- `joblib==1.5.3`
- `shap==0.51.0`
- `mlflow==3.12.0`
- `fastapi==0.109.0`
- `uvicorn[standard]==0.23.2`
- `python-dotenv==1.0.0`
- `python-dateutil==2.9.2`
- `pytz==2024.3`

## Docker Deployment
Build the container:
```bash
docker build -t gym-xgboost .
```
Run the API:
```bash
docker run -p 8000:8000 gym-xgboost
```

Use Docker Compose:
```bash
docker-compose up
```

## Google Cloud Run Deployment
This repository includes the `cloudbuild.yaml` manifest and `deploy_gcp.sh` helper script.

From a shell with Google Cloud SDK installed:
```bash
./deploy_gcp.sh YOUR_GCP_PROJECT_ID [SERVICE_NAME] [REGION]
```

Or submit build manually:
```bash
gcloud builds submit --config cloudbuild.yaml .
```

## AWS ECR / ECS Deployment
Use `deploy_aws.sh` to build, push, and update an ECS service for Fargate.

From a shell with AWS CLI configured:
```bash
./deploy_aws.sh AWS_ACCOUNT_ID AWS_REGION [ECR_REPO_NAME] [CLUSTER_NAME] [SERVICE_NAME]
```

The script assumes an IAM execution role like `ecsTaskExecutionRole` exists in your account and that the AWS CLI user has permission to push to ECR and update ECS.

If you prefer manual ECS configuration, use `aws-ecs-task-definition.json` as a sample task definition.

## Notes
- The project is intentionally designed to use the local `.venv` only.
- Do not mix system Python or other interpreters when working here.
- The `requirements.txt` file is the single source of truth for dependency installation.

## Troubleshooting

### If imports fail after activation
- Confirm the active interpreter path in VS Code is `.venv\Scripts\python.exe`
- Confirm the terminal is using the activated environment
- Reinstall dependencies if needed:
  ```powershell
  python -m pip install --force-reinstall -r requirements.txt
  ```

### If Docker install fails
- Make sure `.dockerignore` excludes `.venv`
- Rebuild the image after changes:
  ```bash
docker-compose build --no-cache
  ```

## Final Recommendation
Use this repository with one clean `c:\Projects\.venv` environment.
Keep `requirements.txt` updated and run everything from that same `.venv` to maintain a stable production-style ML environment.
