import requests, json, os, yaml
from bs4 import BeautifulSoup

def load_config():
    path = os.getenv("CONFIG_PATH", "/config/confluence.yaml")
    with open(path, "r") as f:
        return yaml.safe_load(f)

def normalize(title, content):
    return {
        "id": title.replace(" ", "_")[:40],
        "title": title,
        "content": content,
        "source": "confluence",
        "tags": [],
        "timestamp": ""
    }

def fetch_pages(cfg):
    base = cfg["base_url"]
    r = requests.get(base, timeout=30)
    soup = BeautifulSoup(r.text, "html.parser")

    for header in soup.find_all(["h1","h2","h3"]):
        yield normalize(header.get_text(), header.get_text())

if __name__ == "__main__":
    cfg = load_config()
    for doc in fetch_pages(cfg):
        print(json.dumps(doc))
