# Dockerfile
FROM python:3.12-slim

WORKDIR /app

# Install system deps required for some Python packages
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    git \
    && rm -rf /var/lib/apt/lists/*

# Copy dependency list and install
COPY requirements.txt /app/requirements.txt
RUN pip install --no-cache-dir -r /app/requirements.txt

# Copy application code and model artifacts (place model files in project root)
COPY . /app

EXPOSE 8000

# Start the app with Uvicorn
CMD ["uvicorn", "app_combined_intelligence_prod:app", "--host", "0.0.0.0", "--port", "8000", "--workers", "1", "--loop", "asyncio"]

