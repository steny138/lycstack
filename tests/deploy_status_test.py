import contextlib
import io
from pathlib import Path
import runpy
import unittest
from unittest.mock import patch

script = Path(__file__).resolve().parents[1] / "skills/lyc-mode/scripts/deploy-status.py"
main = runpy.run_path(str(script))["main"]
sha = "a" * 40
deployment = {"id": 1, "sha": sha, "environment": "QA west"}
success = [{"state": "success", "created_at": "2026-12-14T02:47:24Z"}]


class Status(unittest.TestCase):
    def query(self, responses, *args):
        out = io.StringIO()
        with patch("sys.argv", ["status", "org/app", *args]), \
                patch("subprocess.run") as run, contextlib.redirect_stdout(out):
            import json
            from types import SimpleNamespace
            run.side_effect = [r if isinstance(r, Exception) else SimpleNamespace(stdout=json.dumps(r))
                               for r in responses]
            code = main()
            for call in run.call_args_list:
                self.assertEqual(call.args[0][:4], ["gh", "api", "--method", "GET"])
            return code, out.getvalue(), [c.args[0][-1] for c in run.call_args_list]

    def test_discovery_and_older_success(self):
        discovery = {"total_count": 1, "environments": [{"name": "QA west"}]}
        for state in ("failure", "pending", "inactive"):
            code, text, paths = self.query([discovery, [dict(deployment, id=2, sha="b"*40), deployment],
                                            [{"state": state}], success], "--commit", sha)
            self.assertEqual(code, 0)
            self.assertIn("environment=QA%20west&", paths[1])
            self.assertIn(state + "@" + "b"*40 + "\t" + sha, text)
            self.assertTrue(text.endswith("\tyes\n"))

    def test_ancestry(self):
        for relation, verdict in [("ahead", "yes"), ("behind", "no"), ("diverged", "no"),
                                   ("identical", "yes"), ("missing", "unknown")]:
            code, text, paths = self.query([[deployment], success, {"status": relation}],
                                            "QA west", "--commit", "c"*40)
            self.assertIn("compare/" + "c"*40 + "..." + sha, paths[-1])
            self.assertTrue(text.endswith("\t" + verdict + "\n"))
            self.assertEqual(code, int(verdict == "unknown"))

    def test_partial_error(self):
        code, text, _ = self.query([OSError(), [deployment], success], "prod", "QA west")
        self.assertEqual(code, 1)
        self.assertIn("prod\tlookup failed", text)
        self.assertIn("QA west\tsuccess", text)

    def test_unconfirmed(self):
        for responses in [[[]], [[deployment], []], [[deployment], [{"state": "failure"}]],
                          [[deployment], [{"state": "success"}]], [[dict(deployment, environment="prod")]]]:
            code, text, _ = self.query(responses, "QA west")
            self.assertEqual(code, 1)
            self.assertIn("unknown", text)


if __name__ == "__main__":
    unittest.main()
