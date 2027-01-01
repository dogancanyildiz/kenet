#!/usr/bin/env python3
"""Bu ağaç bu depoda daha önce tam ve yeşil sınandı mı: CI "Değişen dosyalar" işi sorar.

Yeşil ve hiçbir işi atlanmamış CI koşusu `ci-tree-<ağaç>` adlı bir işaret artifact'ı bırakır.
Aynı ağaç yeniden gelirse (squash sonrası `dev` itmesi, `dev`'den `main`'e sürüm PR'ı) ağır işler
atlanır. Ağaç aynıysa kaynak, testler ve iş akışı da aynıdır.

Kural:
- Yalnız süresi dolmamış, bu deponun kendi dalından gelen ve `ci.yml` koşusunun bıraktığı işaret
  sayılır; çatal (fork) PR'ın ya da başka bir iş akışının bıraktığı işaret sayılmaz.
- Ağaç kimliği 40 haneli küçük onaltılık değilse, istek ya da yanıt okunamazsa sonuç "false" olur.

Kullanım: TREE=<ağaç> REPOSITORY=<sahip/depo> REPOSITORY_ID=<sayı> GH_TOKEN=<belirteç>
python3 ci-tree-tested.py; çıktının son satırı `tested=true` ya da `tested=false`.
"""

import json
import os
import re
import sys
import urllib.request

API = "https://api.github.com"
WORKFLOW = ".github/workflows/ci.yml"


def candidate_runs(artifacts, repository_id):
    """Bu depodan gelen, süresi dolmamış işaretlerin koşu kimlikleri."""
    if not isinstance(artifacts, list) or not isinstance(repository_id, int):
        return []
    runs = []
    for artifact in artifacts:
        if not isinstance(artifact, dict) or artifact.get("expired") is not False:
            continue
        run = artifact.get("workflow_run")
        if not isinstance(run, dict) or not isinstance(run.get("id"), int):
            continue
        if run.get("repository_id") == repository_id and run.get("head_repository_id") == repository_id:
            runs.append(run["id"])
    return runs


def trusted(artifacts, repository_id, run_path):
    """Adaylardan biri `ci.yml` koşusu mu; run_path(koşu kimliği) koşunun iş akışı yolunu verir."""
    return any(run_path(run_id) == WORKFLOW for run_id in candidate_runs(artifacts, repository_id))


def get(path, token):
    request = urllib.request.Request(f"{API}/{path}", headers={
        "Authorization": f"Bearer {token}",
        "Accept": "application/vnd.github+json",
    })
    with urllib.request.urlopen(request, timeout=30) as response:
        return json.load(response)


def fetch(repository, tree, token):
    return get(f"repos/{repository}/actions/artifacts?name=ci-tree-{tree}&per_page=100", token).get("artifacts")


def fetch_run_path(repository, run_id, token):
    return get(f"repos/{repository}/actions/runs/{run_id}", token).get("path")


def decide(environ, fetcher=fetch, run_fetcher=fetch_run_path):
    tree = environ.get("TREE", "")
    repository = environ.get("REPOSITORY", "")
    if not re.fullmatch(r"[0-9a-f]{40}", tree) or not re.fullmatch(r"[\w.-]+/[\w.-]+", repository):
        print("Ağaç ya da depo okunamadı.")
        return False
    try:
        token = environ.get("GH_TOKEN", "")
        repository_id = int(environ.get("REPOSITORY_ID", ""))
        artifacts = fetcher(repository, tree, token)
        return trusted(artifacts, repository_id, lambda run_id: run_fetcher(repository, run_id, token))
    except Exception as error:  # Her hata "sınanmadı" demektir: işler koşar.
        print(f"İşaret okunamadı: {error}")
        return False


def main(environ):
    tested = decide(environ)
    print(f"Ağaç {environ.get('TREE', '')!r}: {'daha önce sınandı' if tested else 'sınanmadı'}.")
    print(f"tested={'true' if tested else 'false'}")
    return 0


if __name__ == "__main__":
    sys.exit(main(os.environ))
