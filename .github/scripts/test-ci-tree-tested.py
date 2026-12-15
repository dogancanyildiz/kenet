#!/usr/bin/env python3
"""ci-tree-tested.py: yalnız bu deponun süresi dolmamış işareti "sınandı" der; her hata "sınanmadı" der."""

import importlib.util
from pathlib import Path
import unittest

SCRIPT = Path(__file__).resolve().parent / "ci-tree-tested.py"
spec = importlib.util.spec_from_file_location("ci_tree_tested", SCRIPT)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

REPO_ID = 1401745684
TREE = "0123456789abcdef0123456789abcdef01234567"


def artifact(expired=False, repository_id=REPO_ID, head_repository_id=REPO_ID):
    return {"name": f"ci-tree-{TREE}", "expired": expired,
            "workflow_run": {"repository_id": repository_id, "head_repository_id": head_repository_id}}


def environ(**overrides):
    values = {"TREE": TREE, "REPOSITORY": "sahip/depo", "REPOSITORY_ID": str(REPO_ID), "GH_TOKEN": "x"}
    values.update(overrides)
    return values


class TrustedTests(unittest.TestCase):
    def test_own_unexpired_marker_counts(self):
        self.assertTrue(module.trusted([artifact()], REPO_ID))
        self.assertTrue(module.trusted([artifact(expired=True), artifact()], REPO_ID))

    def test_fork_expired_or_foreign_markers_do_not_count(self):
        for item in [artifact(expired=True), artifact(expired=None), artifact(head_repository_id=7),
                     artifact(repository_id=7), {"expired": False}, {"expired": False, "workflow_run": None},
                     "ci-tree", None]:
            with self.subTest(item=item):
                self.assertFalse(module.trusted([item], REPO_ID))

    def test_empty_or_unreadable_lists_do_not_count(self):
        for artifacts in [[], None, {}, "x"]:
            self.assertFalse(module.trusted(artifacts, REPO_ID))
        self.assertFalse(module.trusted([artifact()], str(REPO_ID)))


class DecideTests(unittest.TestCase):
    def test_marker_found(self):
        seen = []

        def fetcher(repository, tree, token):
            seen.append((repository, tree))
            return [artifact()]
        self.assertTrue(module.decide(environ(), fetcher))
        self.assertEqual(seen, [("sahip/depo", TREE)])

    def test_bad_input_never_reaches_the_api(self):
        def fetcher(*_):
            raise AssertionError("istek atılmamalı")
        for bad in [environ(TREE=""), environ(TREE=TREE.upper()), environ(TREE=TREE[:-1]),
                    environ(TREE=TREE + "&name=x"), environ(REPOSITORY=""), environ(REPOSITORY="a/b?c")]:
            with self.subTest(bad=bad):
                self.assertFalse(module.decide(bad, fetcher))

    def test_errors_mean_not_tested(self):
        def failing(*_):
            raise OSError("ağ yok")
        self.assertFalse(module.decide(environ(), failing))
        self.assertFalse(module.decide(environ(REPOSITORY_ID=""), lambda *_: [artifact()]))
        self.assertFalse(module.decide(environ(), lambda *_: None))


if __name__ == "__main__":
    unittest.main()
