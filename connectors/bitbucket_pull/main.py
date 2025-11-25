import requests, json, yaml, os

def load_config():
    path = os.getenv("CONFIG_PATH", "/config/bitbucket.yaml")
    with open(path, "r") as f:
        return yaml.safe_load(f)

def normalize(repo):
    return {
        "id": repo.get("full_name"),
        "title": repo.get("name"),
        "content": repo.get("description") or "",
        "source": "bitbucket",
        "tags": [],
        "timestamp": repo.get("updated_on", "")
    }

def fetch_repos(cfg):
    org = cfg["crawl"]["org"]
    url = f"https://api.bitbucket.org/2.0/repositories/{org}?pagelen={cfg['crawl']['limit']}"
    r = requests.get(url, timeout=30)
    r.raise_for_status()
    return r.json().get("values", [])

if __name__ == "__main__":
    cfg = load_config()
    repos = fetch_repos(cfg)
    for repo in repos:
        print(json.dumps(normalize(repo)))
