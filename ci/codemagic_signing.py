#!/usr/bin/env python3
"""Configure and verify manual signing for the five Prayer Life App Store targets.

Uses profiles installed by Codemagic Code signing identities when present, and
falls back to downloading any missing active profile (such as the Game Center
Runner profile) from App Store Connect via the workflow's HKC ASC Key
integration (read-only GET /v1/profiles). Never creates or modifies profiles.
"""
import base64
import datetime
import hashlib
import json
import os
import plistlib
import re
import shutil
import subprocess
import sys
import tempfile
import time
import urllib.parse
import urllib.request
from pathlib import Path

TEAM = "S9T6GF59C6"
BUNDLE = "com.modernlife.catholicPrayer"
# SHA-256 of the existing Apple Distribution certificate G928MYN9NG.
CERT_SHA256 = "6c2926bdf7d1597f3fa93a0dc9d0805b46596c491bceab11511be3596bb11659"
TARGETS = {
    "Runner": (BUNDLE, "GHA Prayer Life AppStore GameCenter", "52784911-b410-4ecf-992c-fbe3d9246090", ""),
    "PrayerLifeStickers": (BUNDLE + ".Stickers", "GHA Prayer Life Stickers AppStore", "7886eaee-b54f-4d88-a67f-6524190dc627", "PlugIns/PrayerLifeStickers.appex"),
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
        assert e.get("com.apple.developer.game-center") is True, "Game Center entitlement missing from profile"
    return p


def _b64url(b):
    return base64.urlsafe_b64encode(b).rstrip(b"=").decode()


def _normalize_private_key(raw):
    """Return clean UTF-8 PEM bytes from raw PEM, literal \n, single-line PEM,
    base64-wrapped PEM, or header-less base64 DER."""
    key = raw.strip()
    if len(key) >= 2 and key[0] == key[-1] and key[0] in ("'", '"'):
        key = key[1:-1].strip()
    key = key.replace("\r\n", "\n").replace("\r", "\n")
    if "\\n" in key:
        key = key.replace("\\n", "\n")

    if "-----BEGIN " not in key:
        compact = re.sub(r"\s+", "", key)
        try:
            decoded = base64.b64decode(compact, validate=True)
        except Exception as exc:
            raise SystemExit(
                f"APP_STORE_CONNECT_PRIVATE_KEY is neither PEM nor valid base64 ({type(exc).__name__})"
            )
        if b"-----BEGIN " in decoded:
            key = decoded.decode("utf-8", errors="strict").replace("\r\n", "\n").replace("\r", "\n")
        elif decoded.startswith(b"\x30"):
            b64 = base64.b64encode(decoded).decode("ascii")
            lines = [b64[i:i + 64] for i in range(0, len(b64), 64)]
            return (
                "-----BEGIN PRIVATE KEY-----\n"
                + "\n".join(lines)
                + "\n-----END PRIVATE KEY-----\n"
            ).encode("ascii")
        else:
            raise SystemExit(
                "APP_STORE_CONNECT_PRIVATE_KEY decoded from base64 is not a valid PEM or DER private key"
            )

    m = re.search(r"-----BEGIN ([A-Z0-9 ]+)-----(.*?)-----END \1-----", key, re.S)
    if not m:
        raise SystemExit("APP_STORE_CONNECT_PRIVATE_KEY has malformed PEM headers")
    label = m.group(1).strip()
    body = re.sub(r"\s+", "", m.group(2))
    try:
        der = base64.b64decode(body, validate=True)
    except Exception as exc:
        raise SystemExit(
            f"APP_STORE_CONNECT_PRIVATE_KEY PEM body is not valid base64 ({type(exc).__name__})"
        )
    b64 = base64.b64encode(der).decode("ascii")
    lines = [b64[i:i + 64] for i in range(0, len(b64), 64)]
    return (
        f"-----BEGIN {label}-----\n"
        + "\n".join(lines)
        + f"\n-----END {label}-----\n"
    ).encode("ascii")


def _der_to_raw_es256(der):
    if len(der) < 8 or der[0] != 0x30:
        raise SystemExit("Unexpected ECDSA signature format from openssl")
    i = 2 if der[1] < 0x80 else 2 + (der[1] & 0x7F)
    if der[i] != 0x02:
        raise SystemExit("Unexpected ECDSA R integer marker from openssl")
    lr = der[i + 1]
    r = der[i + 2:i + 2 + lr]
    j = i + 2 + lr
    if der[j] != 0x02:
        raise SystemExit("Unexpected ECDSA S integer marker from openssl")
    ls = der[j + 1]
    s = der[j + 2:j + 2 + ls]
    return r.lstrip(b"\x00").rjust(32, b"\x00") + s.lstrip(b"\x00").rjust(32, b"\x00")


def _sign_es256(pem_bytes, signing_input, force_openssl=False):
    if not force_openssl:
        try:
            from cryptography.hazmat.primitives import hashes, serialization
            from cryptography.hazmat.primitives.asymmetric import ec
            from cryptography.hazmat.primitives.asymmetric.utils import decode_dss_signature

            priv = serialization.load_pem_private_key(pem_bytes, password=None)
            der = priv.sign(signing_input, ec.ECDSA(hashes.SHA256()))
            r, s = decode_dss_signature(der)
            return r.to_bytes(32, "big") + s.to_bytes(32, "big")
        except ImportError:
            pass

    with tempfile.NamedTemporaryFile("wb", suffix=".p8") as kf:
        kf.write(pem_bytes)
        kf.flush()
        proc = subprocess.run(
            ["openssl", "dgst", "-sha256", "-sign", kf.name],
            input=signing_input,
            capture_output=True,
        )
    if proc.returncode != 0:
        err = proc.stderr.decode("utf-8", errors="replace").strip()
        if err:
            print(f"openssl stderr:\n{err}", file=sys.stderr)
        raise SystemExit(f"openssl ES256 signing failed with exit code {proc.returncode}")
    return _der_to_raw_es256(proc.stdout)


def _resolve_key_ref(key):
    """Codemagic/CLI-style references: @file:/path, @env:NAME, or a path to a .p8 file."""
    k = key.strip()
    for _ in range(3):
        if k.startswith("@file:"):
            k = Path(os.path.expanduser(k[6:].strip())).read_text().strip()
        elif k.startswith("@env:"):
            k = os.environ.get(k[5:].strip(), "").strip()
        elif "\n" not in k and len(k) < 4096 and k.endswith(".p8") and Path(os.path.expanduser(k)).is_file():
            k = Path(os.path.expanduser(k)).read_text().strip()
        else:
            break
    return k


def _asc_token():
    key = _resolve_key_ref(os.environ.get("APP_STORE_CONNECT_PRIVATE_KEY", ""))
    kid = os.environ.get("APP_STORE_CONNECT_KEY_IDENTIFIER", "")
    iss = os.environ.get("APP_STORE_CONNECT_ISSUER_ID", "")
    if not (key and kid and iss):
        raise SystemExit("App Store Connect API credentials missing: the workflow needs integrations.app_store_connect")
    pem_bytes = _normalize_private_key(key)
    now = int(time.time())
    head = _b64url(json.dumps({"alg": "ES256", "kid": kid, "typ": "JWT"}).encode())
    body = _b64url(json.dumps({"iss": iss, "iat": now, "exp": now + 600, "aud": "appstoreconnect-v1"}).encode())
    signing_input = f"{head}.{body}".encode()
    raw = _sign_es256(pem_bytes, signing_input)
    return f"{head}.{body}.{_b64url(raw)}"


def _asc_get(path, token):
    req = urllib.request.Request(
        "https://api.appstoreconnect.apple.com" + path,
        headers={"Authorization": "Bearer " + token},
    )
    with urllib.request.urlopen(req, timeout=60) as resp:
        return json.loads(resp.read())


def _download_profile_asc(target, token):
    _, name, uuid, _ = TARGETS[target]
    q = urllib.parse.urlencode({"filter[name]": name, "limit": "50"})
    data = _asc_get("/v1/profiles?" + q, token).get("data", [])
    matches = [p for p in data if p["attributes"].get("uuid", "").lower() == uuid]
    if len(matches) != 1:
        raise SystemExit(f"Expected profile {name} ({uuid}) not found in App Store Connect")
    a = matches[0]["attributes"]
    if a.get("profileState") != "ACTIVE":
        raise SystemExit(f"Profile {name} is {a.get('profileState')}")
    return base64.b64decode(a["profileContent"])


def _scan_installed(dirs):
    candidates = [f for d in dirs if d.is_dir() for f in d.glob("*.mobileprovision")]
    candidates += [Path(v) for k, v in os.environ.items() if k.startswith("CM_PROVISIONING_PROFILE") and v and Path(v).is_file()]
    found = {}
    for f in candidates:
        try:
            raw = f.read_bytes()
            uuid = decode(raw).get("UUID", "").lower()
        except Exception:
            continue
        for target, (_, _, expected, _) in TARGETS.items():
            if uuid == expected:
                check_profile(raw, target)
                found[target] = (raw, "Codemagic code signing identities")
    return found


def configure():
    home = Path.home()
    dirs = [
        home / "Library/MobileDevice/Provisioning Profiles",
        home / "Library/Developer/Xcode/UserData/Provisioning Profiles",
    ]
    found = _scan_installed(dirs)
    missing_targets = [t for t in TARGETS if t not in found]

    if missing_targets:
        token = None
        try:
            token = _asc_token()
        except SystemExit as exc:
            print(f"Note: direct App Store Connect API unavailable ({exc}); trying app-store-connect CLI fallback")

        if token is not None:
            for target in list(missing_targets):
                raw = _download_profile_asc(target, token)
                check_profile(raw, target)
                found[target] = (raw, "App Store Connect API")
            missing_targets = [t for t in TARGETS if t not in found]

        if missing_targets and shutil.which("app-store-connect"):
            for target in list(missing_targets):
                bundle = TARGETS[target][0]
                proc = subprocess.run(
                    ["app-store-connect", "fetch-signing-files", bundle, "--type", "IOS_APP_STORE"],
                    capture_output=True,
                    text=True,
                )
                if proc.returncode != 0:
                    print(f"Note: app-store-connect fetch-signing-files {bundle} exited {proc.returncode}: {(proc.stderr or '').strip()}")
            rescanned = _scan_installed(dirs)
            for target in list(missing_targets):
                if target in rescanned:
                    found[target] = (rescanned[target][0], "app-store-connect CLI")
            missing_targets = [t for t in TARGETS if t not in found]

    if missing_targets:
        missing_names = [TARGETS[t][1] for t in missing_targets]
        raise SystemExit("Missing Codemagic provisioning profiles: " + ", ".join(missing_names))

    for target, (raw, source) in found.items():
        uuid = TARGETS[target][2]
        for d in dirs:
            d.mkdir(parents=True, exist_ok=True)
            dest = d / (uuid + ".mobileprovision")
            dest.write_bytes(raw)
        print(f"{target}: profile {TARGETS[target][1]} installed ({source})")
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
        assert info.get("CFBundleShortVersionString") == "1.7.1", f"{target}: wrong version"
        assert str(info.get("CFBundleVersion")) == "36", f"{target}: wrong build number"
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
            assert e.get("com.apple.developer.game-center") is True, "Game Center entitlement missing from signed app"
            assert e.get("keychain-access-groups") == [f"{TEAM}.{BUNDLE}", f"{TEAM}.{BUNDLE}.shared"]
            schemes = [s for u in info.get("CFBundleURLTypes", []) for s in u.get("CFBundleURLSchemes", [])]
            assert "catholicprayerlife" in schemes, "catholicprayerlife URL scheme missing"
            assert (b / "Frameworks/App.framework/flutter_assets").is_dir()
            assert (b / "Assets.car").is_file()
        elif target == "PrayerLifeStickers":
            assert info.get("NSExtension", {}).get("NSExtensionPointIdentifier") == "com.apple.message-payload-provider", "Sticker extension point missing"
            assert info.get("CFBundleDisplayName") == "Prayer Life Stickers", "Wrong sticker extension display name"
        elif target == "PrayerLifeWidget":
            assert e.get("keychain-access-groups") == [f"{TEAM}.{BUNDLE}.shared"]
        elif target == "PrayerLifeWatch":
            assert info.get("WKCompanionAppBundleIdentifier") == BUNDLE
        print(f"Verified {bundle} 1.7.1 (36)")
    print("Signed IPA verified")


if __name__ == "__main__":
    if sys.argv[1:] == ["configure"]:
        configure()
    elif len(sys.argv) == 3 and sys.argv[1] == "verify":
        verify(sys.argv[2])
    else:
        raise SystemExit("Usage: codemagic_signing.py configure | verify EXTRACTED_IPA")
