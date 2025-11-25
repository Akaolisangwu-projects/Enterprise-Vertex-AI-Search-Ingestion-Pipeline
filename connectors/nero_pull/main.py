import json, yaml, os

def load_config():
    path = os.getenv("CONFIG_PATH", "/config/nero.yaml")
    with open(path, "r") as f:
        return yaml.safe_load(f)

# Fake internal documents
DATA = [
    {"id": "INV-001", "title": "Store inventory sync", "body": "Improvements to SKU ingest pipeline"},
    {"id": "NRO-404", "title": "Cart search", "body": "AI cart suggestions for customers"}
]

def normalize(x):
    return {
        "id": x["id"],
        "title": x["title"],
        "content": x["body"],
        "source": "nero",
        "tags": ["internal"],
        "timestamp": ""
    }

if __name__ == "__main__":
    for doc in DATA:
        print(json.dumps(normalize(doc)))
