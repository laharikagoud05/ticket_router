FROM python:3.11-slim

WORKDIR /app

ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1

COPY requirements-serve.txt .

RUN pip install --no-cache-dir -r requirements-serve.txt

RUN pip install --no-cache-dir \
    torch --index-url https://download.pytorch.org/whl/cpu

COPY app/ ./app/
COPY src/ ./src/

COPY ticketrouter-model-v1.zip /tmp/model.zip

RUN apt-get update && apt-get install -y unzip \
    && mkdir -p models \
    && unzip /tmp/model.zip -d models \
    && rm /tmp/model.zip \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

CMD ["sh", "-c", "uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8000}"]
