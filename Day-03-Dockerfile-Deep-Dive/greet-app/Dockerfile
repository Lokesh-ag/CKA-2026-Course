# Day 3: the finished Dockerfile for greet-app
FROM python:3.13-slim

# Runtime defaults (override with: docker run -e GREETING=Namaste ...)
ENV GREETING="Hello" PYTHONUNBUFFERED=1

# A normal user, created early because it rarely changes
RUN useradd --create-home appuser

WORKDIR /app

# Dependencies first: this layer stays cached while you edit app.py
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Your code last: it changes most often
COPY app.py .

USER appuser
EXPOSE 5000
CMD ["python", "app.py"]
