import os
from flask import Flask

app = Flask(__name__)


@app.get("/")
def status():
    return {"app": "inventory-app", "language": "python", "env": os.getenv("APP_ENV", "dev")}


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
