#!/usr/bin/env python3
"""CI'ın birleştirici kararı: dal korumasının beklediği "ci" denetimi yeşil mi olmalı.

Kural:
- Her iş "success" ise geçer.
- "skipped" yalnız şu durumda başarı sayılır: PR yalnız belge değiştiriyor (DOCS_ONLY tam
  olarak "true") ya da aynı ağaç daha önce tam ve yeşil sınandı (TREE_TESTED tam olarak "true",
  ci-tree-tested.py) VE iş, atlanmasına hiçbir zaman izin verilmeyenlerden değil.
- "failure", "cancelled" ve tanınmayan her sonuç hiçbir koşulda başarı sayılmaz.
- Atlanamayan işler (argümanlar) eksikse ya da girdi okunamıyorsa düşer.

Kullanım: NEEDS='<toJSON(needs)>' DOCS_ONLY=<true|false> TREE_TESTED=<true|false>
python3 ci-gate.py <atlanamayan iş>...
Çıkış kodu: 0 geçti, 1 düştü.
"""

import json
import os
import sys


def evaluate(needs, docs_only, never_skipped, tree_tested=""):
    """Düşme nedenlerinin listesi; boşsa geçti.

    needs: {iş kimliği: {"result": ...}} (GitHub'ın `needs` bağlamı), docs_only ve tree_tested: dizgi.
    """
    if not isinstance(needs, dict) or not needs:
        return ["iş sonuçları okunamadı ya da boş"]
    problems = []
    for job in sorted(never_skipped):
        if job not in needs:
            problems.append(f"{job}: beklenen iş sonuçlarda yok")
    skip_allowed = docs_only == "true" or tree_tested == "true"
    for job in sorted(needs):
        entry = needs[job]
        result = entry.get("result") if isinstance(entry, dict) else None
        if result == "success":
            continue
        if result == "skipped" and skip_allowed and job not in never_skipped:
            continue
        problems.append(f"{job}: {result}")
    return problems


def main(argv, environ):
    never_skipped = set(argv[1:])
    docs_only = environ.get("DOCS_ONLY", "")
    tree_tested = environ.get("TREE_TESTED", "")
    try:
        needs = json.loads(environ.get("NEEDS", ""))
    except ValueError:
        needs = None
    if isinstance(needs, dict):
        for job in sorted(needs):
            entry = needs[job]
            print(f"{job}: {entry.get('result') if isinstance(entry, dict) else entry}")
    print(f"Yalnız belge: {docs_only!r}; ağaç sınandı: {tree_tested!r}; atlanamayan işler: {sorted(never_skipped)}")
    if not never_skipped:
        print("Atlanamayan iş listesi boş; karar verilemez.")
        return 1
    problems = evaluate(needs, docs_only, never_skipped, tree_tested)
    if problems:
        print("Başarısız, iptal edilmiş ya da izinsiz atlanmış iş var:")
        for problem in problems:
            print("  " + problem)
        return 1
    print("Tüm işler başarılı (belge PR'ında ya da sınanmış ağaçta atlananlar dahil).")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv, os.environ))
