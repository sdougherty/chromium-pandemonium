# Dockerfile for Chrome Controller API
FROM python:3.11-slim

# Set working directory
WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements first for better caching
COPY requirements.txt .

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY chrome_api.py .

# Expose API port
EXPOSE 5000

# Set environment variables
ENV FLASK_APP=chrome_api.py
ENV PYTHONUNBUFFERED=1

# Run the Flask application
CMD ["python", "chrome_api.py"]
