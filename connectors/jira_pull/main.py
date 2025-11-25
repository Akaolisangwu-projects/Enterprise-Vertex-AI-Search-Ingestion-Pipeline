import requests, json, os, yaml, sys

def load_config():
    path = os.getenv("CONFIG_PATH", "/config/jira.yaml")
    with open(path, "r") as f:
        return yaml.safe_load(f)

def normalize(issue):
    return {
        "id": issue.get("key"),
        "title": issue["fields"].get("summary", ""),
        "content": issue["fields"].get("description", ""),
        "source": "jira",
        "tags": issue["fields"].get("labels", []),
        "timestamp": issue["fields"].get("updated", "")
    }

def fetch_jira(cfg):
    url = f"{cfg['base_url']}/rest/api/2/search?maxResults={cfg['crawl']['limit']}"
    r = requests.get(url, timeout=30)
    r.raise_for_status()
    return r.json().get("issues", [])

if __name__ == "__main__":
    cfg = load_config()
    issues = fetch_jira(cfg)

    for item in issues:
        print(json.dumps(normalize(item)))
