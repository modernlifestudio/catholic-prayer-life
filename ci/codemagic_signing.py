#!/usr/bin/env python3
"""Configure and verify manual signing for the four Prayer Life App Store targets."""
import datetime
import hashlib
import json
import os
import plistlib
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

TEAM = "S9T6GF59C6"
BUNDLE = "com.modernlife.catholicPrayer"
# SHA-256 of the existing Apple Distribution certificate G928MYN9NG.
CERT_SHA256 = "6c2926bdf7d1597f3fa93a0dc9d0805b46596c491bceab11511be3596bb11659"
TARGETS = {
    "Runner": (BUNDLE, "GHA Prayer Life AppStore GameCenter", "52784911-b410-4ecf-992c-fbe3d9246090", ""),
    "PrayerLifeWidget": (BUNDLE + ".widget", "GHA Prayer Life Widget AppStore", "54108a00-e6c3-4a79-9207-6ad2aab715e2", "PlugIns/PrayerLifeWidget.appex"),
    "PrayerLifeWatch": (BUNDLE + ".watchkitapp", "GHA Prayer Life Watch AppStore", "e671fa94-ff41-40ed-aab3-b2fe32df3596", "Watch/PrayerLifeWatch.app"),
    "PrayerLifeComplications": (BUNDLE + ".watchkitapp.complications", "GHA Prayer Life Watch Complications AppStore", "23690102-8668-445a-bb30-e50e26888659", "Watch/PrayerLifeWatch.app/PlugIns/PrayerLifeComplications.appex"),
}

def decode(data):
    start = data.find(b"<?xml")
    end = data.find(b"</plist>", start)
    if start < 0 or end < 0:
        raise SystemExit("Could not decode provisioning profile")
    return plistlib.loads(data[start:end + 8])

def check_profile(data, target):
    bundle, name, uuid, _ = TARGETS[target]
    p = decode(data)
    assert p.get("UUID", "").lower() == uuid, f"{target}: unexpected profile UUID"
    assert p["Name"] == name, f"{target}: unexpected profile name"
    assert p["TeamIdentifier"] == [TEAM], f"{target}: unexpected team"
    assert p["Entitlements"]["application-identifier"] == f"{TEAM}.{bundle}", f"{target}: unexpected bundle"
    assert not p["Entitlements"].get("get-task-allow", False), f"{target}: not a distribution profile"
    assert "ProvisionedDevices" not in p and not p.get("ProvisionsAllDevices", False), f"{target}: not an App Store profile"
    assert p["ExpirationDate"] > datetime.datetime.now(datetime.timezone.utc).replace(tzinfo=None), f"{target}: profile expired"
    certs = [hashlib.sha256(c).hexdigest() for c in p.get("DeveloperCertificates", [])]
    assert CERT_SHA256 in certs, f"{target}: profile does not include certificate G928MYN9NG"
    e = p["Entitlements"]
    if target == "Runner":
        assert e.get("com.apple.developer.ubiquity-kvstore-identifier") in (f"{TEAM}.*", f"{TEAM}.{bundle}"), "iCloud key-value storage missing"
    return p

def configure():
    home = Path.home()
    dirs = [
        home / "Library/MobileDevice/Provisioning Profiles",
        home / "Library/Developer/Xcode/UserData/Provisioning Profiles",
    ]
    candidates = [f for d in dirs if d.is_dir() for f in d.glob("*.mobileprovision")]
    candidates += [Path(v) for k, v in os.environ.items() if k.startswith("CM_PROVISIONING_PROFILE") and v and Path(v).is_file()]
    found = {}
    for f in candidates:
        try:
            uuid = decode(f.read_bytes()).get("UUID", "").lower()
        except Exception:
            continue
        for target, (_, _, expected, _) in TARGETS.items():
            if uuid == expected:
                check_profile(f.read_bytes(), target)
                found[target] = f
    missing = [TARGETS[t][1] for t in TARGETS if t not in found]
    if missing:
        raise SystemExit("Missing Codemagic provisioning profiles: " + ", ".join(missing))
    for target, f in found.items():
        uuid = TARGETS[target][2]
        for d in dirs:
            d.mkdir(parents=True, exist_ok=True)
            dest = d / (uuid + ".mobileprovision")
            if f.resolve() != dest.resolve():
                shutil.copyfile(f, dest)
        print(f"{target}: profile {TARGETS[target][1]} installed")
    shutil.copyfile("ios/ExportOptions.plist", home / "export_options.plist")

def plist_value(path, key):
    r = subprocess.run(["/usr/libexec/PlistBuddy", "-c", "Print :" + key, str(path)], capture_output=True, text=True)
    if r.returncode:
        raise SystemExit(f"Missing {key} in {Path(path).name}")
    return r.stdout.strip()

def verify(check):
    check = Path(check)
    app = check / "Payload/Runner.app"
    subprocess.run(["codesign", "--verify", "--deep", "--strict", str(app)], check=True)
    for target, (bundle, _, _, rel) in TARGETS.items():
        b = app / rel if rel else app
        info_path = b / "Info.plist"
        info = plistlib.loads(info_path.read_bytes())
        assert info.get("CFBundleIdentifier") == bundle, f"{target}: wrong bundle identifier"
        assert info.get("CFBundleShortVersionString") == "1.7.0", f"{target}: wrong version"
        assert str(info.get("CFBundleVersion")) == "34", f"{target}: wrong build number"
        check_profile((b / "embedded.mobileprovision").read_bytes(), target)

        ent = subprocess.run(["codesign", "-d", "--entitlements", "-", "--xml", str(b)], capture_output=True, check=True).stdout
        ep = check / (target + "-entitlements.plist")
        ep.write_bytes(ent)
        e = plistlib.loads(ent)
        assert plist_value(ep, "application-identifier") == f"{TEAM}.{bundle}"
        assert plist_value(ep, "com.apple.developer.team-identifier") == TEAM
        assert e.get("get-task-allow", False) is False, f"{target}: debuggable build"

        with tempfile.TemporaryDirectory() as tmp:
            prefix = Path(tmp) / "cert"
            subprocess.run(["codesign", "-d", "--extract-certificates=" + str(prefix), str(b)], check=True, capture_output=True)
            leaf = Path(str(prefix) + "0").read_bytes()
            assert hashlib.sha256(leaf).hexdigest() == CERT_SHA256, f"{target}: signed with an unexpected certificate"

        if target == "Runner":
            assert plist_value(info_path, "ITSAppUsesNonExemptEncryption") == "false"
            assert plist_value(ep, "com.apple.developer.ubiquity-kvstore-identifier") == f"{TEAM}.{BUNDLE}"
            assert e.get("keychain-access-groups") == [f"{TEAM}.{BUNDLE}", f"{TEAM}.{BUNDLE}.shared"]
            schemes = [s for u in info.get("CFBundleURLTypes", []) for s in u.get("CFBundleURLSchemes", [])]
            assert "catholicprayerlife" in schemes, "catholicprayerlife URL scheme missing"
            assert (b / "Frameworks/App.framework/flutter_assets").is_dir()
            assert (b / "Assets.car").is_file()
        elif target == "PrayerLifeWidget":
            assert e.get("keychain-access-groups") == [f"{TEAM}.{BUNDLE}.shared"]
        elif target == "PrayerLifeWatch":
            assert info.get("WKCompanionAppBundleIdentifier") == BUNDLE
        print(f"Verified {bundle} 1.7.0 (34)")
    print("Signed IPA verified")

if __name__ == "__main__":
    if sys.argv[1:] == ["configure"]:
        configure()
    elif len(sys.argv) == 3 and sys.argv[1] == "verify":
        verify(sys.argv[2])
    else:
        raise SystemExit("Usage: codemagic_signing.py configure | verify EXTRACTED_IPA")
