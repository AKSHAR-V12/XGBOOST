#!/bin/bash
set -euo pipefail

# Deploy the image to AWS ECR and update ECS service.
# Usage: ./deploy_aws.sh AWS_ACCOUNT_ID AWS_REGION ECR_REPO_NAME CLUSTER_NAME SERVICE_NAME

AWS_ACCOUNT_ID=${1:-}
AWS_REGION=${2:-us-east-1}
ECR_REPO_NAME=${3:-gym-muscle-growth}
CLUSTER_NAME=${4:-gym-cluster}
SERVICE_NAME=${5:-gym-service}

if [ -z "$AWS_ACCOUNT_ID" ]; then
  echo "Usage: $0 AWS_ACCOUNT_ID [AWS_REGION] [ECR_REPO_NAME] [CLUSTER_NAME] [SERVICE_NAME]"
  exit 1
fi

IMAGE="$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$ECR_REPO_NAME:latest"

aws ecr get-login-password --region "$AWS_REGION" | docker login --username AWS --password-stdin "$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com"

if ! aws ecr describe-repositories --repository-names "$ECR_REPO_NAME" --region "$AWS_REGION" >/dev/null 2>&1; then
  aws ecr create-repository --repository-name "$ECR_REPO_NAME" --region "$AWS_REGION"
fi

docker build -t "$IMAGE" .
docker push "$IMAGE"

# Create a temporary JSON file for the task definition container settings.
cat > /tmp/gym-container-definitions.json <<EOF
[
  {
    "name": "gym-muscle-growth",
    "image": "$IMAGE",
    "portMappings": [
      {"containerPort": 8000, "protocol": "tcp"}
    ],
    "essential": true,
    "environment": [
      {"name": "USE_REDIS", "value": "false"},
      {"name": "REDIS_URL", "value": "redis://redis:6379/0"},
      {"name": "MODEL_PATH", "value": "muscle_growth_model.pkl"},
      {"name": "FEATURES_PATH", "value": "feature_names.json"}
    ],
    "logConfiguration": {
      "logDriver": "awslogs",
      "options": {
        "awslogs-group": "/ecs/gym-muscle-growth",
        "awslogs-region": "$AWS_REGION",
        "awslogs-stream-prefix": "ecs"
      }
    }
  }
]
EOF

# Register task definition and update service
TASK_DEF_ARN=$(aws ecs register-task-definition \
  --family gym-muscle-growth-task \
  --execution-role-arn arn:aws:iam::$AWS_ACCOUNT_ID:role/ecsTaskExecutionRole \
  --network-mode awsvpc \
  --requires-compatibilities FARGATE \
  --cpu 1024 \
  --memory 2048 \
  --container-definitions file:///tmp/gym-container-definitions.json \
  --region "$AWS_REGION" \
  --query "taskDefinition.taskDefinitionArn" --output text)

aws ecs update-service --cluster "$CLUSTER_NAME" --service "$SERVICE_NAME" --task-definition "$TASK_DEF_ARN" --region "$AWS_REGION"

echo "Deployed $IMAGE to ECS service $SERVICE_NAME on cluster $CLUSTER_NAME"
