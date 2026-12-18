# Day 4: multi-stage build for Python

# stage 1: install dependencies into a virtual environment
FROM python:3.13-slim AS build
RUN python -m venv /venv
COPY requirements.txt .
RUN /venv/bin/pip install --no-cache-dir -r requirements.txt

# stage 2: copy only the venv and the app
FROM python:3.13-slim
RUN useradd --create-home appuser
COPY --from=build /venv /venv
ENV PATH="/venv/bin:$PATH" GREETING="Hello" PYTHONUNBUFFERED=1
WORKDIR /app
COPY app.py .
USER appuser
EXPOSE 5000
CMD ["python", "app.py"]
