import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

SCRIPT = Path(__file__).resolve().parents[1] / "evaluation/m0/run.py"


class EvaluationTest(unittest.TestCase):
    def run_action(self, action, directory, *, check=True):
        return subprocess.run(
            [sys.executable, str(SCRIPT), action, str(directory), "--seed", "19"],
            check=check,
            capture_output=True,
            text=True,
        )

    def test_blinded_workflow_and_incomplete_reviews(self):
        with tempfile.TemporaryDirectory() as temporary:
            directory = Path(temporary) / "run"
            self.run_action("prepare", directory)
            outputs = json.loads((directory / "outputs-template.json").read_text())
            self.assertEqual(len(outputs), 24)
            for row in outputs:
                row.update(text="নমুনা", impact="No affected passage.", settled_usd=0.01)
            (directory / "outputs.json").write_text(json.dumps(outputs))
            self.run_action("blind", directory)
            review = (directory / "review.json").read_text()
            self.assertIn("নমুনা", review)
            self.assertNotIn('"arm"', review)
            ratings = json.loads((directory / "ratings-template.json").read_text())
            for index, row in enumerate(ratings):
                row["reviewer"] = f"reader-{index % 2}"
                row["scores"] = dict.fromkeys(row["scores"], 4)
            ratings_file = directory / "ratings.json"
            ratings_file.write_text(json.dumps(ratings[:-1]))
            self.assertNotEqual(
                self.run_action("score", directory, check=False).returncode, 0
            )
            ratings_file.write_text(json.dumps(ratings))
            self.run_action("score", directory)
            summary = json.loads((directory / "summary.json").read_text())
            self.assertEqual(len(summary), 4)
            self.assertTrue(all(item["medians"]["voice"] == 4 for item in summary))
            self.assertTrue(
                all(abs(item["settled_usd"] - 0.06) < 1e-9 for item in summary)
            )


if __name__ == "__main__":
    unittest.main()
