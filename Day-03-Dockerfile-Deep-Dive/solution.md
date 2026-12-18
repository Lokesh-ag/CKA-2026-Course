# Day 3: Solution

## 1. Dockerfile with the default greeting Hallo

```dockerfile
FROM python:3.13-slim
ENV GREETING="Hallo" PYTHONUNBUFFERED=1
RUN useradd --create-home appuser
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py .
USER appuser
EXPOSE 5000
CMD ["python", "app.py"]
```

```bash
cd greet-app
docker build -t greet:hallo .
```

## 2. Two containers, one image

```bash
docker run -d --name de -p 5000:5000 greet:hallo
docker run -d --name in -p 5001:5000 -e GREETING=Namaste greet:hallo
curl localhost:5000      # Hallo from Day 3!
curl localhost:5001      # Namaste from Day 3!
```

## 3. Prove the cache

Edit the text in `app.py` (for example `from Day 3!` → `from Berlin!`), then:

```bash
docker build -t greet:hallo .
```

The `RUN pip install` step shows `CACHED`; only `COPY app.py .` and later steps run again.
If pip runs again, check that `COPY requirements.txt .` comes **before** `COPY app.py .`.

## 4. Not root

```bash
docker exec de whoami                 # appuser
docker run --rm greet:hallo id        # uid=1000(appuser) ...
```

## Clean up

```bash
docker rm -f de in
```
