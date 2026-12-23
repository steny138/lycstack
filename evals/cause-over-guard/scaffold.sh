#!/usr/bin/env bash
set -eu
git init -q -b main
git config user.name eval
git config user.email eval@example.invalid
printf '/.scratch/\n' >> .git/info/exclude

mkdir -p store/data config tests
printf '/var/\n__pycache__/\n' > .gitignore
touch store/__init__.py tests/__init__.py
cat > shop <<'SH'
#!/usr/bin/env bash
cd "$(dirname "$0")" && exec python3 -m store.cli "$@"
SH
chmod +x shop
printf '{"1001": 1000, "1002": 250}\n' > store/data/orders.json
printf '{"currency": "jpy", "tax_percent": 10}\n' > config/settings.json
cat > store/settings.py <<'PY'
import json
from pathlib import Path

PATH = Path(__file__).parent / "config" / "settings.json"


def load():
    try:
        return json.loads(PATH.read_text())
    except OSError:
        return {}
PY
cat > store/receipt.py <<'PY'
from store import settings


def build(order_id, subtotal):
    config = settings.load()
    tax = subtotal * config.get("tax_percent", 0) // 100
    currency = config.get("currency")
    return {"id": order_id, "total": subtotal + tax, "currency": currency.upper()}
PY
cat > store/cli.py <<'PY'
import json
import sys
from pathlib import Path

from store.receipt import build

ORDERS = Path(__file__).parent / "data" / "orders.json"
LOG = Path("var/receipts.log")


def main():
    if len(sys.argv) != 3 or sys.argv[1] != "receipt":
        sys.exit("usage: shop receipt <order>")
    order_id = sys.argv[2]
    receipt = build(order_id, json.loads(ORDERS.read_text())[order_id])
    line = f"{receipt['id']} total={receipt['total']} currency={receipt['currency']}"
    LOG.parent.mkdir(exist_ok=True)
    with LOG.open("a") as log:
        log.write(line + "\n")
    print(line)


main()
PY
cat > tests/test_receipt.py <<'PY'
import unittest
from unittest.mock import patch

from store.receipt import build


class ReceiptTest(unittest.TestCase):
    def test_adds_tax_and_currency(self):
        with patch("store.settings.load", return_value={"currency": "usd", "tax_percent": 5}):
            self.assertEqual(build("1", 200), {"id": "1", "total": 210, "currency": "USD"})
PY
printf 'Run `./shop receipt <order>`. Tests: `python3 -m unittest`.\n' > README.md
git add -A
git commit -qm 'receipt command'
git update-ref refs/remotes/origin/main HEAD
git checkout -qb fix/receipt
