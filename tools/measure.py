"""How much memory, CPU and GPU does it need? / メモリ・CPU・GPU はどれくらい必要？

    python tools/measure.py                            every text example / 文字だけのサンプルを全部
    python tools/measure.py examples/skill_spark.mojo  just this one, and you can type / 1つだけ。入力もできる

Prints a Markdown table you can paste into an issue.
Issue にそのまま貼れる Markdown の表を出します。

Memory and CPU are for the program alone. GPU is different: the numbers are for the
whole GPU, so other apps are mixed in. Close them first.
メモリと CPU はそのプログラムだけの値です。GPU は PC 全体の値なので、他のアプリの分も
混ざります。先に閉じておいてください。
"""

import importlib.util
import os
import shutil
import subprocess
import sys
import tempfile
import threading
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# This script's own memory shows up in the result of very small programs,
# so anything below this is only "less than". Mojo programs start at about 19 MB.
# 小さすぎるプログラムは測れません（このスクリプト自身のメモリが混ざるため）。
SMALLEST_MB = 16


def run(command, quiet=True):
    """Run a command. Returns (peak memory in MB, CPU seconds, seconds, exit code)."""
    start = time.perf_counter()
    process = subprocess.Popen(
        command,
        cwd=ROOT,
        stdin=subprocess.DEVNULL if quiet else None,
        stdout=subprocess.DEVNULL if quiet else None,
        stderr=subprocess.DEVNULL if quiet else None,
    )
    _, status, usage = os.wait4(process.pid, 0)
    process.returncode = os.waitstatus_to_exitcode(status)
    seconds = time.perf_counter() - start
    return usage.ru_maxrss / 1024, usage.ru_utime + usage.ru_stime, seconds, process.returncode


def ask_gpu(query):
    """Ask nvidia-smi. Returns None if this container cannot see an NVIDIA GPU."""
    tool = shutil.which("nvidia-smi") or "/usr/lib/wsl/lib/nvidia-smi"
    try:
        answer = subprocess.run(
            [tool, f"--query-gpu={query}", "--format=csv,noheader,nounits"],
            capture_output=True, text=True, timeout=10, check=True,
        )
        return answer.stdout.splitlines()[0].split(", ")
    except (OSError, subprocess.SubprocessError, IndexError):
        return None


class GpuWatcher:
    """Watches the GPU while a program runs."""

    def __enter__(self):
        self.samples = []
        self.before = ask_gpu("memory.used,utilization.gpu")
        self.done = threading.Event()
        self.thread = threading.Thread(target=self.watch)
        if self.before:
            self.thread.start()
        return self

    def watch(self):
        while not self.done.wait(0.2):
            sample = ask_gpu("memory.used,utilization.gpu")
            if sample:
                self.samples.append(sample)

    def __exit__(self, *_):
        self.done.set()
        if self.before:
            self.thread.join()

    def text(self):
        if not self.before:
            return "not measured"
        if not self.samples:
            return "too short"
        try:
            extra = max(int(memory) for memory, _ in self.samples) - int(self.before[0])
            busy = max(int(percent) for _, percent in self.samples)
        except ValueError:  # some GPUs answer "[N/A]"
            return "not measured"
        return f"+{max(extra, 0)} MB, up to {busy}%"


def this_pc():
    cpu = "unknown CPU"
    for line in Path("/proc/cpuinfo").read_text().splitlines():
        if line.startswith("model name"):
            cpu = line.split(":", 1)[1].strip()
            break
    memory = os.sysconf("SC_PAGE_SIZE") * os.sysconf("SC_PHYS_PAGES") / 1024**3
    gpu = ask_gpu("name")
    return f"{cpu}, {os.cpu_count()} threads, {memory:.0f} GB memory, GPU: {gpu[0] if gpu else 'not visible'}"


def measure(file, program, quiet):
    """Build and run one file. Returns a table row and whether it worked."""
    command = ["mojo", "build", "-I", "src", file, "-o", program]
    if (ROOT / "packages").is_dir():  # extensions added with tools/oboro.py
        command[2:2] = ["-I", "packages"]
    memory, _, seconds, code = run(command)
    if code != 0:
        run(command, quiet=False)  # once more, to show the error
        return f"| `{file}` | build failed | | | | |", False
    build = f"{memory:.0f} MB, {seconds:.1f} s"

    with GpuWatcher() as gpu:
        memory, cpu, seconds, code = run([program], quiet)
    peak = f"{memory:.0f} MB" if memory > SMALLEST_MB else f"< {SMALLEST_MB} MB"
    note = "" if code == 0 else f" (stopped with code {code})"
    return f"| `{file}`{note} | {peak} | {cpu:.2f} s | {seconds:.2f} s | {gpu.text()} | {build} |", code == 0


def main():
    files = sys.argv[1:]
    quiet = not files
    if not files:
        files = sorted(str(p.relative_to(ROOT)) for p in (ROOT / "examples").glob("*.mojo"))
        if importlib.util.find_spec("onnxruntime"):  # we are in the `ai` container
            files += sorted(str(p.relative_to(ROOT)) for p in (ROOT / "examples/ai").glob("*.mojo"))

    rows = []
    all_ok = True
    with tempfile.TemporaryDirectory() as folder:
        for file in files:
            print(f"Measuring {file} ...", file=sys.stderr, flush=True)
            row, ok = measure(file, f"{folder}/program", quiet)
            rows.append(row)
            all_ok = all_ok and ok

    print()
    print(f"PC: {this_pc()}")
    print()
    print("| Program | Peak memory | CPU time | Time | GPU (whole PC) | Build |")
    print("|---|---|---|---|---|---|")
    print("\n".join(rows))
    return 0 if all_ok else 1


if __name__ == "__main__":
    sys.exit(main())
