"""Synchronize both recipes with one immutable, fully published AI Tweaker release."""

import hashlib
import io
import json
import os
from pathlib import Path
import re
import tarfile
from urllib.request import Request, urlopen

from wheels import lock, runtime_pins

ROOT = Path(__file__).resolve().parents[1]
CASK = ROOT / "Casks/ai-tweaker.rb"
FORMULA = ROOT / "Formula/ai-tweaker-mcp.rb"
PROJECT = "korolevevgo-hub/AI-Tweaker"
BASE = "https://github.com/" + PROJECT
VERSION = r"(?:0|[1-9]\d*)\.(?:0|[1-9]\d*)\.(?:0|[1-9]\d*)"


def get(url, limit, headers=None):
    with urlopen(Request(url, headers=headers or {}), timeout=90) as response:
        payload = response.read(limit + 1)
    if len(payload) > limit:
        raise ValueError(f"Oversized download from {url}")
    return payload


def api(endpoint):
    headers = {"Accept": "application/vnd.github+json"}
    if token := os.getenv("GH_TOKEN"):
        headers["Authorization"] = "Bearer " + token
    return json.loads(get(f"https://api.github.com/repos/{PROJECT}/{endpoint}", 2_000_000, headers))


def version(recipe):
    match = re.search(r'^  version "(' + VERSION + ')"$', recipe, re.M)
    if not match:
        raise ValueError("Missing or invalid package version")
    return match[1]


def numbers(value):
    return tuple(map(int, value.split(".")))


def stable(release):
    name = release["tag_name"]
    if (not re.fullmatch("v" + VERSION, name) or not release["published_at"]
            or release["immutable"] is not True or release["draft"] is not False
            or release["prerelease"] is not False):
        raise ValueError("Expected an immutable published vX.Y.Z release")
    return name[1:]


def asset(release, name, limit):
    matches = [item for item in release["assets"] if item["name"] == name]
    if len(matches) != 1:
        raise ValueError(f"Missing or duplicate asset {name}")
    item = matches[0]
    url = f"{BASE}/releases/download/{release['tag_name']}/{name}"
    if item["state"] != "uploaded" or item["browser_download_url"] != url:
        raise ValueError(f"Unexpected asset metadata for {name}")
    content = get(url, limit)
    if (not content or len(content) != item["size"] or
            item["digest"] != "sha256:" + hashlib.sha256(content).hexdigest()):
        raise ValueError(f"Integrity check failed for {name}")
    return content


def dmg(release, arch):
    name = f"ai-tweaker-macos-{arch}.dmg"
    sidecar = asset(release, name + ".sha256", 512)
    checksum = hashlib.sha256(asset(release, name, 512 * 1024**2)).hexdigest()
    if sidecar.decode("ascii").strip() != f"{checksum}  {name}":
        raise ValueError(f"Checksum mismatch for {name}")
    return checksum


def replace(text, pattern, replacement):
    if len(re.findall(pattern, text, re.M)) != 1:
        raise ValueError(f"Recipe format changed: {pattern}")
    return re.sub(pattern, lambda _: replacement, text, flags=re.M)


def desktop(recipe, release, target):
    arm, intel = (dmg(release, arch) for arch in ("arm64", "x86_64"))
    recipe = replace(recipe, r'^  version ".+"$', f'  version "{target}"')
    return replace(recipe, r'^  sha256 arm: +".+",\n +intel: ".+"$',
                   f'  sha256 arm:   "{arm}",\n         intel: "{intel}"')


def server(recipe, sha):
    if not re.fullmatch("[0-9a-f]{40}", sha):
        raise ValueError("Invalid source revision")
    url = f"{BASE}/archive/{sha}.tar.gz"
    data = get(url, 64 * 1024**2)
    digest = hashlib.sha256(data).hexdigest()
    # Read a few data files from the exact release, without checking out or running it.
    with tarfile.open(fileobj=io.BytesIO(data), mode="r:gz") as archive:
        def read(name):
            item = archive.getmember(f"AI-Tweaker-{sha}/extensions/{name}")
            if not item.isfile() or item.size > 256 * 1024:
                raise ValueError(f"Unexpected archive entry {name}")
            return archive.extractfile(item).read().decode("utf-8")

        target = json.loads(read("extension.json"))["version"]
        code = read("ai_tweaker_mcp.py")
        pins = runtime_pins(read("requirements.txt"))
    if (not re.fullmatch(VERSION, target) or f'VERSION = "{target}"' not in code
            or "command = sys.executable" not in code or 'args = [] if getattr(sys, "frozen"' not in code):
        raise ValueError("MCP version or launcher contract changed")
    old = version(recipe)
    if numbers(target) < numbers(old):
        raise ValueError("Refusing to downgrade the MCP server")
    revision = re.search(r"^  revision (\d+)$", recipe, re.M)
    bump = 1 + (int(revision[1]) if revision else 0)
    header = f'  url "{url}"\n  version "{target}"\n  sha256 "{digest}"\n  license "MIT"'
    if old == target:
        header += f"\n  revision {bump}"
    recipe = replace(recipe, r'^  url ".+"\n  version ".+"\n  sha256 ".+"\n  license "MIT"(?:\n  revision \d+)?$', header)
    if "  # Runtime: " + " ".join(pins) not in recipe.splitlines():
        recipe = replace(recipe, r"^  # Begin locked wheels\n[\s\S]*?^  # End locked wheels$",
                         "  # Begin locked wheels\n" + lock(pins) + "\n  # End locked wheels")
    return recipe


def main():
    release = api("releases/latest")
    target = stable(release)
    current = version(CASK.read_text())
    if numbers(target) < numbers(current):
        raise ValueError("Refusing to downgrade the desktop app")
    if target == current:
        print(f"Already tracking v{current}.")
        return
    # target_commitish can say 'main' even when the immutable tag is much older.
    sha = api(f"commits/v{target}")["sha"]
    cask = desktop(CASK.read_text(), release, target)
    formula = server(FORMULA.read_text(), sha)
    CASK.write_text(cask)
    FORMULA.write_text(formula)
    print(f"Desktop {target}, MCP {version(formula)} from {sha}.")


if __name__ == "__main__":
    main()
