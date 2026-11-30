import base64
import importlib.util
import io
import json
import os
from pathlib import Path
import subprocess
import sys
import unittest
from unittest.mock import patch

script = Path(__file__).with_name("run_sql.py")
spec = importlib.util.spec_from_file_location("workshop_operator", script)
operator = importlib.util.module_from_spec(spec)
spec.loader.exec_module(operator)


class OperatorTests(unittest.TestCase):
    def test_identity_exchange_preserves_tls_and_sql_failure(self):
        environment = {
            "SQL_BASE64": base64.b64encode(b"SELECT 1;").decode(),
            "IDENTITY_ENDPOINT": "http://127.0.0.1/token",
            "IDENTITY_HEADER": "synthetic-header",
            "AZURE_CLIENT_ID": "synthetic-client",
            "PGHOST": "example.postgres.database.azure.com",
            "PGUSER": "workshop-operator",
            "PGDATABASE": "postgres",
        }
        observed = {}

        def capture_psql(args, **kwargs):
            observed.update(kwargs)
            observed["env"] = dict(kwargs["env"])
            return subprocess.CompletedProcess(args, 3)

        response = io.BytesIO(json.dumps({"access_token": "synthetic-token"}).encode())
        with patch.dict(os.environ, environment, clear=True), \
             patch.object(operator.urllib.request, "urlopen", return_value=response) as exchange, \
             patch.object(operator.subprocess, "run", side_effect=capture_psql):
            self.assertEqual(3, operator.main())
        request = exchange.call_args.args[0]
        self.assertIn("client_id=synthetic-client", request.full_url)
        self.assertEqual("synthetic-header", request.get_header("X-identity-header"))
        self.assertEqual("SELECT 1;", observed["input"])
        self.assertEqual("verify-full", observed["env"]["PGSSLMODE"])
        self.assertEqual("synthetic-token", observed["env"]["PGPASSWORD"])
        self.assertNotIn("IDENTITY_HEADER", observed["env"])
        self.assertNotIn("SQL_BASE64", observed["env"])

    def test_invalid_sql_encoding_stops_before_identity_request(self):
        with patch.dict(os.environ, {"SQL_BASE64": "%%%"}), \
             patch.object(operator.urllib.request, "urlopen") as exchange:
            with self.assertRaises(ValueError):
                operator.main()
        exchange.assert_not_called()

    def test_actual_entrypoint_rejects_bad_sql_without_import_errors(self):
        result = subprocess.run(
            [sys.executable, str(script)],
            env={**os.environ, "SQL_BASE64": "%%%"},
            text=True,
            capture_output=True,
            check=False,
        )
        self.assertNotEqual(0, result.returncode)
        self.assertIn("Only base64 data is allowed", result.stderr)
        self.assertNotIn("partially initialized module", result.stderr)


if __name__ == "__main__":
    unittest.main()
