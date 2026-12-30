"""Generate Homebrew resources from pip reports. No upstream code is imported."""

import json
from pathlib import Path
import re
import subprocess
import sys
import tempfile


def runtime_pins(requirements):
    pins = {}
    for raw in requirements.splitlines():
        line = raw.partition("#")[0].strip()
        if not line:
            continue
        match = re.fullmatch(r"(mcp|tomlkit|pyinstaller)==(\d+\.\d+\.\d+)", line)
        if not match or match[1] in pins:
            raise ValueError(f"Review changes to the runtime requirements: {line!r}")
        pins[match[1]] = match[2]
    return [f"{name}=={pins[name]}" for name in ("mcp", "tomlkit")]


def resolve(pins, arch):
    if sys.version_info[:2] != (3, 14):
        raise RuntimeError("Refresh the dependency lock using Python 3.14")
    with tempfile.TemporaryDirectory() as tmp:
        report = Path(tmp) / "report.json"
        subprocess.run([
            sys.executable, "-I", "-m", "pip", "--isolated", "--disable-pip-version-check",
            "install", "--dry-run", "--ignore-installed", "--only-binary=:all:",
            "--platform", f"macosx_14_0_{arch}", "--report", str(report), *pins,
        ], check=True)
        return json.loads(report.read_bytes())["install"]


def packages(report):
    result = {}
    for item in report:
        name = re.sub(r"[-_.]+", "-", item["metadata"]["name"].lower())
        # Homebrew provides the maintained native stack, including its transitive deps.
        if name in {"cryptography", "cffi", "pycparser"}:
            continue
        data = item["download_info"]
        url, digest = data["url"], data["archive_info"]["hashes"]["sha256"]
        if (not re.fullmatch(r"[a-z0-9][a-z0-9-]*", name) or name in result
                or not re.fullmatch(r"https://files\.pythonhosted\.org/packages/[a-f0-9/]+/[A-Za-z0-9_.+-]+\.whl", url)
                or not re.fullmatch("[a-f0-9]{64}", digest)):
            raise ValueError("Invalid wheel metadata")
        result[name] = (url, digest)
    return result


def lock(pins):
    arm, intel = (packages(resolve(pins, arch)) for arch in ("arm64", "x86_64"))
    if arm.keys() != intel.keys() or not {"mcp", "tomlkit"}.issubset(arm):
        raise ValueError("Unexpected wheel set")
    lines = ["  # Runtime: " + " ".join(pins)]

    def resource(name, entry, pad):
        url, digest = entry
        lines.extend([f'{pad}resource "{name}" do', f'{pad}  url "{url}"',
                      f'{pad}  sha256 "{digest}"', f"{pad}end"])

    for name in sorted(arm):
        if arm[name] == intel[name]:
            lines.append("")
            resource(name, arm[name], "  ")
    for cpu, group in (("arm", arm), ("intel", intel)):
        lines.extend(["", f"  on_{cpu} do"])
        for name in sorted(group):
            if arm[name] != intel[name]:
                if lines[-1] == "    end":
                    lines.append("")
                resource(name, group[name], "    ")
        lines.append("  end")
    return "\n".join(lines)
