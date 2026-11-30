import base64
import json
import os
import subprocess
import sys
import urllib.parse
import urllib.request


def main():
    sql = base64.b64decode(os.environ["SQL_BASE64"], validate=True).decode("utf-8")
    endpoint = os.environ["IDENTITY_ENDPOINT"]
    query = urllib.parse.urlencode({
        "api-version": "2019-08-01",
        "resource": "https://ossrdbms-aad.database.windows.net",
        "client_id": os.environ["AZURE_CLIENT_ID"],
    })
    request = urllib.request.Request(
        endpoint + ("&" if "?" in endpoint else "?") + query,
        headers={"X-IDENTITY-HEADER": os.environ["IDENTITY_HEADER"]},
    )
    with urllib.request.urlopen(request, timeout=30) as response:
        token = json.load(response)["access_token"]
    environment = dict(os.environ)
    environment.update({
        "PGPASSWORD": token,
        "PGPORT": "5432",
        "PGSSLMODE": "verify-full",
        "PGSSLROOTCERT": "/etc/ssl/certs/ca-certificates.crt",
        "PGCONNECT_TIMEOUT": "20",
    })
    for name in ("IDENTITY_HEADER", "SQL_BASE64"):
        environment.pop(name, None)
    result = subprocess.run(
        ["psql", "--no-psqlrc", "--set", "ON_ERROR_STOP=1"],
        input=sql,
        text=True,
        env=environment,
        timeout=240,
        check=False,
    )
    environment["PGPASSWORD"] = ""
    return result.returncode


if __name__ == "__main__":
    sys.exit(main())
