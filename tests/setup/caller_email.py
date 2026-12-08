#!/usr/bin/env python3
"""Print the caller email as JSON when the userinfo API cannot.

Prefers a service account recorded in the credentials file. For user
Application Default Credentials, which do not store an email, uses the active
gcloud account.
"""

from __future__ import annotations

import json
import os
import re
import subprocess
import urllib.parse
from pathlib import Path


def credentials_email(path: Path) -> str | None:
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        return None

    client_email = data.get("client_email")
    if isinstance(client_email, str) and client_email.strip():
        return client_email.strip()

    impersonation_url = data.get("service_account_impersonation_url")
    if isinstance(impersonation_url, str):
        match = re.search(r"serviceAccounts/([^/:]+)", impersonation_url)
        if match:
            email = urllib.parse.unquote(match.group(1)).strip()
            if email:
                return email
    return None


def gcloud_account() -> str | None:
    try:
        completed = subprocess.run(
            [
                "gcloud",
                "auth",
                "list",
                "--filter=status:ACTIVE",
                "--format=value(account)",
            ],
            check=False,
            capture_output=True,
            text=True,
        )
    except OSError:
        return None

    for line in completed.stdout.splitlines():
        account = line.strip()
        if account:
            return account
    return None


def main() -> None:
    candidates: list[Path] = []
    credentials_path = os.environ.get("GOOGLE_APPLICATION_CREDENTIALS")
    if credentials_path:
        candidates.append(Path(credentials_path))
    candidates.append(
        Path.home() / ".config" / "gcloud" / "application_default_credentials.json"
    )

    email = ""
    for path in candidates:
        found = credentials_email(path)
        if found:
            email = found
            break
    if not email:
        email = gcloud_account() or ""

    print(json.dumps({"email": email}))


if __name__ == "__main__":
    main()
