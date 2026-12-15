#!/usr/bin/env python3
"""ci-tree-tested.py: yalnız bu deponun ci.yml koşusunun süresi dolmamış işareti "sınandı" der;
her hata "sınanmadı" der."""

import importlib.util
from pathlib import Path
import unittest

SCRIPT = Path(__file__).resolve().parent / "ci-tree-tested.py"
spec = importlib.util.spec_from_file_location("ci_tree_tested", SCRIPT)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

REPO_ID = 1401745684
TREE = "0123456789abcdef0123456789abcdef01234567"


CI = ".github/workflows/ci.yml"


def artifact(expired=False, repository_id=REPO_ID, head_repository_id=REPO_ID, run_id=11):
    return {"name": f"ci-tree-{TREE}", "expired": expired,
            "workflow_run": {"id": run_id, "repository_id": repository_id, "head_repository_id": head_repository_id}}


def ci_run(run_id):
    return CI


def environ(**overrides):
    values = {"TREE": TREE, "REPOSITORY": "sahip/depo", "REPOSITORY_ID": str(REPO_ID), "GH_TOKEN": "x"}
    values.update(overrides)
    return values


class TrustedTests(unittest.TestCase):
    def test_own_unexpired_ci_marker_counts(self):
        self.assertTrue(module.trusted([artifact()], REPO_ID, ci_run))
        self.assertTrue(module.trusted([artifact(expired=True), artifact()], REPO_ID, ci_run))

    def test_fork_expired_or_foreign_markers_do_not_count(self):
        for item in [artifact(expired=True), artifact(expired=None), artifact(head_repository_id=7),
                     artifact(repository_id=7), artifact(run_id=None), artifact(run_id="11"),
                     {"expired": False}, {"expired": False, "workflow_run": None}, "ci-tree", None]:
            with self.subTest(item=item):
                self.assertFalse(module.trusted([item], REPO_ID, ci_run))

    def test_marker_from_another_workflow_does_not_count(self):
        paths = {11: ".github/workflows/record-snapshots.yml", 12: CI}
        for path in [".github/workflows/record-snapshots.yml", "ci.yml", None, ""]:
            with self.subTest(path=path):
                self.assertFalse(module.trusted([artifact()], REPO_ID, lambda _: path))
        # Başka iş akışının işareti öndeyse ci.yml işareti yine sayılır; her aday koşu sırayla sorulur.
        asked = []

        def run_path(run_id):
            asked.append(run_id)
            return paths[run_id]
        self.assertTrue(module.trusted([artifact(run_id=11), artifact(run_id=12)], REPO_ID, run_path))
        self.assertEqual(asked, [11, 12])

    def test_empty_or_unreadable_lists_do_not_count(self):
        for artifacts in [[], None, {}, "x"]:
            self.assertFalse(module.trusted(artifacts, REPO_ID, ci_run))
        self.assertFalse(module.trusted([artifact()], str(REPO_ID), ci_run))


class DecideTests(unittest.TestCase):
    def test_marker_found(self):
        seen = []

        def fetcher(repository, tree, token):
            seen.append((repository, tree))
            return [artifact()]
        runs = []

        def run_fetcher(repository, run_id, token):
            runs.append((repository, run_id))
            return CI
        self.assertTrue(module.decide(environ(), fetcher, run_fetcher))
        self.assertEqual(seen, [("sahip/depo", TREE)])
        self.assertEqual(runs, [("sahip/depo", 11)])

    def test_bad_input_never_reaches_the_api(self):
        def fetcher(*_):
            raise AssertionError("istek atılmamalı")
        for bad in [environ(TREE=""), environ(TREE=TREE.upper()), environ(TREE=TREE[:-1]),
                    environ(TREE=TREE + "&name=x"), environ(REPOSITORY=""), environ(REPOSITORY="a/b?c")]:
            with self.subTest(bad=bad):
                self.assertFalse(module.decide(bad, fetcher, fetcher))

    def test_errors_mean_not_tested(self):
        def failing(*_):
            raise OSError("ağ yok")
        found = lambda *_: [artifact()]  # noqa: E731
        self.assertFalse(module.decide(environ(), failing, lambda *_: CI))
        self.assertFalse(module.decide(environ(), found, failing))
        self.assertFalse(module.decide(environ(REPOSITORY_ID=""), found, lambda *_: CI))
        self.assertFalse(module.decide(environ(), lambda *_: None, lambda *_: CI))


if __name__ == "__main__":
    unittest.main()
