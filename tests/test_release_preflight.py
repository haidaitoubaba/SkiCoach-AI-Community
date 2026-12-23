import unittest
from unittest.mock import patch

from scripts import release_preflight as gate


class ReleaseChecks(unittest.TestCase):
    def setUp(self):
        self.sha = "a" * 40
        self.paths = {
            "": dict(private=False, default_branch="main", full_name=gate.REPO),
            "/branches/main": dict(commit=dict(sha=self.sha)),
            "/branches/main/protection": dict(
                required_status_checks=dict(strict=True, checks=[
                    dict(app_id=15368, context=x) for x in
                    ("quality / Required quality gate", "source-package-test / package")]),
                required_pull_request_reviews={}, enforce_admins=dict(enabled=True),
                allow_force_pushes=dict(enabled=False), allow_deletions=dict(enabled=False)),
            "/immutable-releases": dict(enabled=True),
            "/rulesets?per_page=100": [dict(target="tag", enforcement="active", id=3)],
            "/rulesets/3": dict(conditions=dict(ref_name=dict(include=["refs/tags/v*"], exclude=[])),
                                bypass_actors=[], rules=[dict(type="deletion"), dict(type="update")]),
            "/environments?per_page=100": dict(environments=[
                dict(name="community-release", deployment_branch_policy=dict(custom_branch_policies=True))]),
            "/environments/community-release/deployment-branch-policies":
                dict(total_count=1, branch_policies=[dict(type="branch", name="main")]),
        }

    def test_valid_and_stale(self):
        with patch.object(gate, "read", side_effect=self.paths.__getitem__):
            self.assertEqual(gate.gaps("v2.0.0", self.sha), [])
            self.assertIn("current main SHA", gate.gaps("v2.0.0", "b" * 40))

    def test_missing_protections(self):
        self.paths["/immutable-releases"] = dict(enabled=False)
        self.paths["/rulesets?per_page=100"] = []
        self.paths["/environments?per_page=100"] = dict(environments=[])
        with patch.object(gate, "read", side_effect=self.paths.__getitem__):
            self.assertEqual(len(gate.gaps("v2.0.0", self.sha)), 3)

    def test_version_must_be_exact(self):
        for label in ["latest", "v2", "v2.0.0-rc1", "v2.0.0\n", "v02.0.0"]:
            with self.assertRaises(ValueError):
                gate.gaps(label, self.sha)
