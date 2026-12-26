#!/usr/bin/env bash
set -euo pipefail
campaign_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
campaign_run="$(mktemp -d /tmp/aarpg-campaign-tests-XXXXXX)"
export XDG_DATA_HOME="$campaign_run/data"
export XDG_CONFIG_HOME="$campaign_run/config"
export XDG_CACHE_HOME="$campaign_run/cache"
for campaign_test in campaign_smoke campaign_routes; do
  timeout 90 godot --headless --path "$campaign_root" \
    --scene "res://tests/$campaign_test.tscn" --fixed-fps 144 \
    --log-file "$campaign_run/$campaign_test.log" \
    > "$campaign_run/$campaign_test.stdout.log" 2>&1
  python3 - "$campaign_run/$campaign_test.stdout.log" <<'PY'
import json
import re
import sys
from pathlib import Path
log = Path(sys.argv[1]).read_text()
match = re.search(r'CAMPAIGN_(?:SMOKE|ROUTES): (\{[^\n]+\})', log)
assert match, log
result = json.loads(match[1])
assert not result['failures'], result
errors = [line for line in log.splitlines() if 'SCRIPT ERROR:' in line or (line.startswith('ERROR:') and 'resources still in use at exit' not in line)]
assert not errors, '\n'.join(errors)
print(Path(sys.argv[1]).name, result)
PY
done
printf 'Logs: %s\n' "$campaign_run"
