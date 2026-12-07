"""Download Raylib and put it in /usr/local/lib. Used by the Dockerfile.
Raylib をダウンロードして /usr/local/lib に入れる。Dockerfile から使う。"""

import hashlib
import io
import platform
import tarfile
import urllib.request
from pathlib import Path

VERSION = "6.2"
# When upgrading, copy the new sha256 values from the GitHub release page.
BUILDS = {
    "x86_64": ("amd64", "586bbc32f3596d439382b1c5dbc6c1c573eb7e1d00fe92be7d4deb116883720d"),
    "aarch64": ("arm64", "281f3456c9e11c090442f5c1ca923c2c272c8fe53e6693fcd22f07c52f76da5a"),
}

arch, expected = BUILDS[platform.machine()]
name = f"raylib-{VERSION}_linux_{arch}"
url = f"https://github.com/raysan5/raylib/releases/download/{VERSION}/{name}.tar.gz"
data = urllib.request.urlopen(url, timeout=60).read()
if hashlib.sha256(data).hexdigest() != expected:
    raise SystemExit(f"{url}: the file is not the one we expected (wrong sha256)")

with tarfile.open(fileobj=io.BytesIO(data)) as tar:
    library = tar.extractfile(f"{name}/lib/libraylib.so.{VERSION}.0").read()
    license_text = tar.extractfile(f"{name}/LICENSE").read()
Path(f"/usr/local/lib/libraylib.so.{VERSION}.0").write_bytes(library)
folder = Path("/usr/local/share/doc/raylib")
folder.mkdir(parents=True, exist_ok=True)
(folder / "LICENSE").write_bytes(license_text)
