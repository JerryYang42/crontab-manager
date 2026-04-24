#!/usr/bin/env python3
"""
scripts/health_check.py

Ping local dev services and log their status.
Runs on macOS every 5 minutes (when enabled in crons.yaml).

Configure services to check in .env:
  HEALTH_CHECK_URLS=http://localhost:3000,http://localhost:8080
"""

import os
import sys
import urllib.request
import urllib.error
from datetime import datetime, timezone

# Load URLs from env or use defaults
raw_urls = os.environ.get("HEALTH_CHECK_URLS", "http://localhost:3000,http://localhost:8080")
urls = [u.strip() for u in raw_urls.split(",") if u.strip()]

TIMEOUT = int(os.environ.get("HEALTH_CHECK_TIMEOUT", "5"))

timestamp = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
all_ok = True

for url in urls:
    try:
        with urllib.request.urlopen(url, timeout=TIMEOUT) as resp:
            status = resp.status
            icon = "✅" if 200 <= status < 400 else "⚠️"
            print(f"[{timestamp}] {icon} {url} → {status}")
    except urllib.error.URLError as e:
        print(f"[{timestamp}] ❌ {url} → {e.reason}")
        all_ok = False
    except Exception as e:
        print(f"[{timestamp}] ❌ {url} → {e}")
        all_ok = False

sys.exit(0 if all_ok else 1)
