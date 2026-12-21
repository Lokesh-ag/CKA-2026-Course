import os
from flask import Flask
from redis import Redis

app = Flask(__name__)
db = Redis(host=os.environ.get("REDIS_HOST", "redis"), port=6379)


@app.route("/")
def hello():
    n = db.incr("visits")
    return f"Visit number {n}\n"


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
