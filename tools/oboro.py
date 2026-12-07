"""Add, list and remove Oboro extensions. / Oboro の拡張を入れる・一覧する・外す。

    python tools/oboro.py list
    python tools/oboro.py add https://github.com/someone/oboro_weather
    python tools/oboro.py add https://github.com/someone/oboro_weather@v0.2.0
    python tools/oboro.py add ./my/oboro_weather      a folder on your PC / 手元のフォルダ
    python tools/oboro.py remove oboro_weather
    python tools/oboro.py check ./my/oboro_weather    for extension authors / 拡張を作る人向け

Installed extensions go to `packages/`. Use them with `mojo run -I src -I packages ...`.
入れた拡張は `packages/` に入ります。`mojo run -I src -I packages ...` で使えます。

An extension is someone else's code, and it runs on your PC when you use it.
This tool only copies it and never runs it, but please add only ones you trust.
拡張は他の人が書いたコードで、使うとあなたの PC で動きます。このツールはコピーする
だけで実行はしませんが、信頼できるものだけを入れてください。

How to make one: docs/extensions.md / 作り方：docs/extensions.ja.md
"""

import datetime
import io
import json
import os
import re
import shutil
import subprocess
import sys
import tarfile
import tempfile
import tomllib
import urllib.error
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OFFICIAL = ROOT / "src"
PACKAGES = ROOT / "packages"
RECORD = ".installed.json"  # where it came from, kept next to the extension
MAX_DOWNLOAD = 50 * 1024 * 1024

NAME = re.compile(r"^oboro_[a-z0-9_]+$")
CONTAINERS = {
    "ai": "docker compose run --rm ai ...",
    "screen": "docker compose run --rm screen ...",
}
GITHUB = re.compile(
    r"^(?:https://github\.com/)?(?P<owner>[\w.-]+)/(?P<repo>[\w.-]+?)(?:\.git)?/?(?:@(?P<ref>[\w./-]+))?$"
)


class Problem(Exception):
    """Something the user can fix. Printed without a stack trace."""


# ---- oboro.toml ----


def read_manifest(folder):
    """Read and check `oboro.toml` in `folder`. Returns it as a dict."""
    file = folder / "oboro.toml"
    if not file.is_file():
        raise Problem(f"{folder}: no oboro.toml here. Is this an Oboro extension?")
    try:
        manifest = tomllib.loads(file.read_text(encoding="utf-8"))
    except (tomllib.TOMLDecodeError, UnicodeDecodeError) as error:
        raise Problem(f"{file}: cannot read it ({error})")

    problems = []
    for key in ("name", "version", "description", "license", "mojo"):
        if not isinstance(manifest.get(key), str) or not manifest[key].strip():
            problems.append(f'"{key}" is missing (it must be text)')
    authors = manifest.get("authors")
    if not isinstance(authors, list) or not authors or not all(isinstance(a, str) for a in authors):
        problems.append('"authors" must be a list of names, like ["Your Name"]')
    needs = manifest.get("needs", [])
    if not isinstance(needs, list):
        problems.append('"needs" must be a list, like ["screen"]')
    else:
        for need in needs:
            if need not in CONTAINERS:
                problems.append(f'"needs": unknown "{need}". Choose from {sorted(CONTAINERS)}')
    name = manifest.get("name")
    if isinstance(name, str) and not NAME.match(name):
        problems.append(f'"name" must look like "oboro_something" (small letters, numbers, _), not "{name}"')
    if problems:
        raise Problem(f"{file}:\n  - " + "\n  - ".join(problems))
    manifest.setdefault("needs", [])
    return manifest


def package_folder(folder, manifest):
    """In a repository, the code lives in a folder with the extension's name."""
    for place in (folder / manifest["name"], folder):
        if (place / "__init__.mojo").is_file() and place.name == manifest["name"]:
            return place
    raise Problem(
        f"{folder}: the code must be in a folder named {manifest['name']}/ "
        f"with an __init__.mojo inside"
    )


# ---- Getting the files ----


def mojo_version():
    try:
        answer = subprocess.run(["mojo", "--version"], capture_output=True, text=True, timeout=60)
        found = re.search(r"(\d+)\.(\d+)", answer.stdout)
        return f"{found.group(1)}.{found.group(2)}" if found else None
    except (OSError, subprocess.SubprocessError):
        return None


def fetch(url, accept=None, limit=MAX_DOWNLOAD):
    request = urllib.request.Request(url, headers={"User-Agent": "oboro-engine-tools"})
    if accept:
        request.add_header("Accept", accept)
    try:
        with urllib.request.urlopen(request, timeout=60) as answer:
            data = answer.read(limit + 1)
    except urllib.error.HTTPError as error:
        if error.code in (404, 422):
            raise Problem(f"not found on GitHub. Is the address or version right? ({url})")
        raise Problem(f"{url}: GitHub answered {error.code}. Please try again later.")
    except urllib.error.URLError as error:
        raise Problem(f"{url}: cannot connect ({error.reason})")
    if len(data) > limit:
        raise Problem(f"{url}: too big (over {limit // 1024 // 1024} MB)")
    return data


def download(owner, repo, ref, into):
    """Download one exact commit from GitHub into `into`. Returns the commit."""
    ref = ref or "HEAD"
    commit = fetch(
        f"https://api.github.com/repos/{owner}/{repo}/commits/{ref}",
        accept="application/vnd.github.sha",
        limit=100,
    ).decode().strip()
    if not re.fullmatch(r"[0-9a-f]{40}", commit):
        raise Problem(f"{owner}/{repo}@{ref}: could not find this version")
    data = fetch(f"https://codeload.github.com/{owner}/{repo}/tar.gz/{commit}")
    try:
        with tarfile.open(fileobj=io.BytesIO(data)) as archive:
            archive.extractall(into, filter="data")  # refuses files that escape the folder
    except tarfile.TarError as error:
        raise Problem(f"{owner}/{repo}: refused a broken or unsafe download ({error})")
    folders = [p for p in into.iterdir() if p.is_dir()]
    if len(folders) != 1:
        raise Problem(f"{owner}/{repo}: unexpected download")
    return folders[0], commit


# ---- Commands ----


def installed():
    """name -> (folder, where it came from)"""
    found = {}
    if PACKAGES.is_dir():
        for folder in sorted(PACKAGES.iterdir()):
            record = folder / RECORD
            if folder.is_dir() and record.is_file():
                found[folder.name] = (folder, json.loads(record.read_text(encoding="utf-8")))
    return found


def official():
    return {p.parent.name: p.parent for p in sorted(OFFICIAL.glob("*/oboro.toml"))}


def add(source):
    with tempfile.TemporaryDirectory() as temp:
        github = None if Path(source).exists() else GITHUB.match(source)
        if github:
            folder, commit = download(github["owner"], github["repo"], github["ref"], Path(temp))
            origin = {"source": f"https://github.com/{github['owner']}/{github['repo']}", "commit": commit}
        elif Path(source).is_dir():
            folder = Path(source).resolve()
            origin = {"source": str(folder), "commit": None}
        else:
            raise Problem(f"{source}: not a folder, and not a GitHub address like https://github.com/someone/oboro_weather")

        manifest = read_manifest(folder)
        code = package_folder(folder, manifest)
        name = manifest["name"]
        if name in official():
            raise Problem(f"{name} is already part of Oboro. No need to add it.")
        if name in installed():
            raise Problem(f"{name} is already added. To change it: python tools/oboro.py remove {name}, then add it again.")

        target = PACKAGES / name
        PACKAGES.mkdir(exist_ok=True)
        shutil.copytree(code, target, ignore=shutil.ignore_patterns(".git", RECORD))
        for extra in ["oboro.toml", *[p.name for p in folder.glob("LICENSE*")], "README.md"]:
            if (folder / extra).is_file() and not (target / extra).exists():
                shutil.copy2(folder / extra, target / extra)
        origin["version"] = manifest["version"]
        origin["added"] = datetime.date.today().isoformat()
        (target / RECORD).write_text(json.dumps(origin, indent=2) + "\n", encoding="utf-8")

    print(f"Added {name} {manifest['version']} — {manifest['description']}")
    print(f"  Code: packages/{name}/  (please have a look / 中身を確認してください)")
    if origin["commit"]:
        print(f"  From: {origin['source']} (commit {origin['commit'][:12]})")
    warn_about(manifest)
    print(f"\nUse it / 使い方:  from {name} import ...   and   mojo run -I src -I packages your_game.mojo")


def warn_about(manifest):
    here = os.environ.get("OBORO_CONTAINER")
    for need in manifest["needs"]:
        if here and here != need:
            print(f"  Needs the {need} container / {need} コンテナが必要です: {CONTAINERS[need]}")
    ours = mojo_version()
    if ours and not (manifest["mojo"] + ".").startswith(ours + "."):
        print(f"  ⚠ Made for Mojo {manifest['mojo']}, you have Mojo {ours}. It may not work.")
        print(f"    Mojo {manifest['mojo']} 向けです（いまは Mojo {ours}）。動かないかもしれません。")


def remove(name):
    if name in official():
        raise Problem(f"{name} is part of Oboro and cannot be removed.")
    if name not in installed():
        raise Problem(f"{name} is not added. See: python tools/oboro.py list")
    shutil.rmtree(PACKAGES / name)
    print(f"Removed {name}")


def show_list():
    print("Official / 公式:")
    for name, folder in official().items():
        manifest = read_manifest(folder)
        needs = f"  (needs: {', '.join(manifest['needs'])})" if manifest["needs"] else ""
        print(f"  {name} {manifest['version']} — {manifest['description']}{needs}")
    print("\nAdded / 追加したもの:")
    added = installed()
    if not added:
        print("  (none yet / まだありません)")
    for name, (folder, origin) in added.items():
        where = origin["source"] + (f" @ {origin['commit'][:12]}" if origin.get("commit") else "")
        print(f"  {name} {origin.get('version', '?')} — {where}")


def check(path):
    folder = Path(path)
    manifest = read_manifest(folder)
    package_folder(folder, manifest)
    print(f"OK: {manifest['name']} {manifest['version']} looks like a good Oboro extension.")
    warn_about(manifest)


def main(args):
    commands = {"add": add, "remove": remove, "check": check}
    try:
        if args == ["list"]:
            show_list()
        elif len(args) == 2 and args[0] in commands:
            commands[args[0]](args[1])
        else:
            print(__doc__)
            return 2
    except Problem as problem:
        print(f"Error / エラー: {problem}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
