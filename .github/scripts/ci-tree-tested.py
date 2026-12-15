#!/usr/bin/env python3
"""Bu ağaç bu depoda daha önce tam ve yeşil sınandı mı: CI "Değişen dosyalar" işi sorar.

Yeşil ve hiçbir işi atlanmamış CI koşusu `ci-tree-<ağaç>` adlı bir işaret artifact'ı bırakır.
Aynı ağaç yeniden gelirse (squash sonrası `dev` itmesi, `dev`'den `main`'e sürüm PR'ı) ağır işler
atlanır. Ağaç aynıysa kaynak, testler ve iş akışı da aynıdır.

Kural:
- Yalnız süresi dolmamış ve bu deponun kendi dalından gelen koşunun işareti sayılır; çatal
  (fork) PR'ın bıraktığı işaret sayılmaz.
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


def trusted(artifacts, repository_id):
    """Listede bu depodan gelen, süresi dolmamış bir işaret var mı."""
    if not isinstance(artifacts, list) or not isinstance(repository_id, int):
        return False
    for artifact in artifacts:
        if not isinstance(artifact, dict) or artifact.get("expired") is not False:
            continue
        run = artifact.get("workflow_run")
        if not isinstance(run, dict):
            continue
        if run.get("repository_id") == repository_id and run.get("head_repository_id") == repository_id:
            return True
    return False


def fetch(repository, tree, token):
    url = f"{API}/repos/{repository}/actions/artifacts?name=ci-tree-{tree}&per_page=100"
    request = urllib.request.Request(url, headers={
        "Authorization": f"Bearer {token}",
        "Accept": "application/vnd.github+json",
    })
    with urllib.request.urlopen(request, timeout=30) as response:
        return json.load(response).get("artifacts")


def decide(environ, fetcher=fetch):
    tree = environ.get("TREE", "")
    repository = environ.get("REPOSITORY", "")
    if not re.fullmatch(r"[0-9a-f]{40}", tree) or not re.fullmatch(r"[\w.-]+/[\w.-]+", repository):
        print("Ağaç ya da depo okunamadı.")
        return False
    try:
        repository_id = int(environ.get("REPOSITORY_ID", ""))
        artifacts = fetcher(repository, tree, environ.get("GH_TOKEN", ""))
    except Exception as error:  # Her hata "sınanmadı" demektir: işler koşar.
        print(f"İşaret okunamadı: {error}")
        return False
    return trusted(artifacts, repository_id)


def main(environ):
    tested = decide(environ)
    print(f"Ağaç {environ.get('TREE', '')!r}: {'daha önce sınandı' if tested else 'sınanmadı'}.")
    print(f"tested={'true' if tested else 'false'}")
    return 0


if __name__ == "__main__":
    sys.exit(main(os.environ))
