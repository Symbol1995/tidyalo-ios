#!/usr/bin/env python3
"""Fail if a privacy manifest would trip ITMS-91064.

NSPrivacyTracking=true with a missing or empty NSPrivacyTrackingDomains
was rejected. This app keeps tracking false and omits the domains key.
"""

import plistlib
import sys
from pathlib import Path


def check(path: Path) -> int:
    data = plistlib.loads(path.read_bytes())
    tracking = data.get("NSPrivacyTracking")
    has_domains = "NSPrivacyTrackingDomains" in data
    domains = data.get("NSPrivacyTrackingDomains") or []
    print(f"{path}: tracking={tracking} domains_key={'present' if has_domains else 'absent'} domains={domains}")
    bad = 0
    if tracking is True and not domains:
        print(f"::error::NSPrivacyTracking is true but NSPrivacyTrackingDomains is missing or empty (ITMS-91064): {path}")
        bad = 1
    if tracking is not True and domains:
        print(f"::error::NSPrivacyTracking is false or missing but NSPrivacyTrackingDomains is not empty (ITMS-91064): {path}")
        bad = 1
    if tracking is not True and has_domains:
        print(f"::error::Remove NSPrivacyTrackingDomains while NSPrivacyTracking is false: {path}")
        bad = 1
    return bad


def main() -> None:
    paths = [Path(arg) for arg in sys.argv[1:]] or [Path("ios/Runner/PrivacyInfo.xcprivacy")]
    raise SystemExit(max(check(path) for path in paths))


if __name__ == "__main__":
    main()
