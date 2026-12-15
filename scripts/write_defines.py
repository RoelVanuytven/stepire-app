"""Schrijft defines.json voor `--dart-define-from-file` (test-APK en Shorebird-patch).

Een patch moet exact dezelfde waarden hebben als zijn release; daarom komen ze op één plaats.
Gebruik: python3 scripts/write_defines.py <buildnummer>
"""

import json
import os
import sys

build = sys.argv[1]
defines = {
    "API_BASE_URL": os.environ["API_BASE_URL"],
    "APP_BUILD": build,
}
for key in ("FIREBASE_API_KEY", "FIREBASE_APP_ID", "FIREBASE_SENDER_ID", "FIREBASE_PROJECT_ID"):
    value = os.environ.get(key, "")
    if value:
        defines[key] = value
with open("defines.json", "w") as handle:
    json.dump(defines, handle)
print("defines.json:", ", ".join(sorted(defines)))
