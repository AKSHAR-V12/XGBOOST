#!/bin/bash
set -euo pipefail

# Build and deploy to Google Cloud Run.
# Usage: ./deploy_gcp.sh PROJECT_ID SERVICE_NAME REGION

PROJECT_ID=${1:-}
SERVICE_NAME=${2:-gym-muscle-growth}
REGION=${3:-us-central1}

if [ -z "$PROJECT_ID" ]; then
  echo "Usage: $0 PROJECT_ID [SERVICE_NAME] [REGION]"
  exit 1
fi

IMAGE=gcr.io/${PROJECT_ID}/${SERVICE_NAME}:latest

echo "Building Docker image ${IMAGE}..."
docker build -t "$IMAGE" .

echo "Pushing to Google Container Registry..."
docker push "$IMAGE"

echo "Deploying to Cloud Run..."
gcloud run deploy "$SERVICE_NAME" \
  --image "$IMAGE" \
  --platform managed \
  --region "$REGION" \
  --allow-unauthenticated \
  --memory=1Gi \
  --timeout=300s \
  --port=8000
