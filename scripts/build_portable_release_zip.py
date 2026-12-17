"""
Build and clean-room verify the zero-dependency Windows x64 Portable Release bundle:
  releases/IPC_Core_Open_Benchmarks_v2.4_Win64_Portable.zip

Guarantees:
  1. All 8 C++17 benchmark executables are statically linked (/MT) with zero VC++ Redistributable DLL dependency.
  2. Offline 13-scenario HTML interactive sandbox (demo/index.html + Excel test kit + images/*.png) works with zero broken assets.
  3. Clean-room verification passes under:
     - Persona A: Portable ZIP on bare Windows (only C:/Windows/System32 in PATH: NO C++ compiler, NO Python).
     - Persona B: Source-only Download ZIP without bin/*.exe and without C++ compiler (auto-fallback to Python 15/15 checks).
"""

from __future__ import annotations

import hashlib
import os
import shutil
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")

REPO_ROOT = Path(__file__).resolve().parent.parent
BENCH_DIR = REPO_ROOT / "ipc-core-benchmark"
RELEASE_DIR = REPO_ROOT / "releases"
BUNDLE_NAME = "IPC_Core_Open_Benchmarks_v2.4_Win64_Portable"
ZIP_PATH = RELEASE_DIR / f"{BUNDLE_NAME}.zip"

SUITES = [
    "test_delivery_precision",
    "test_substitution_rules",
    "test_codp_positioning",
    "test_push_pull_router",
    "test_itp_iop_alignment",
    "test_two_stage_iop_network",
    "stress_benchmark_2m",
    "test_coupled_enterprise_chain",
]


def verify_static_crt_pe(exe_path: Path) -> None:
    raw = exe_path.read_bytes().upper()
    forbidden = [b"MSVCP140", b"VCRUNTIME140", b"UCRTBASED", b"MSVCP140D"]
    for dll in forbidden:
        if dll in raw:
            raise RuntimeError(f"{exe_path.name} dynamically references {dll.decode()}! Must link with /MT.")


def build_portable_zip() -> None:
    print("[1/4] Compiling all 8 C++17 benchmark suites with static /MT runtime...")
    res = subprocess.run(
        ["cmd", "/c", str(BENCH_DIR / "compile_and_run.bat")],
        cwd=str(BENCH_DIR),
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
    )
    if res.returncode != 0:
        print(res.stdout)
        print(res.stderr)
        raise SystemExit(res.returncode)

    for s in SUITES:
        exe = BENCH_DIR / "bin" / f"{s}.exe"
        if not exe.exists():
            raise FileNotFoundError(f"Missing compiled executable: {exe}")
        verify_static_crt_pe(exe)
    print("  -> Verified all 8 Win64 executables are statically linked (/MT, zero VC++ Redistributable DLL dependency).")

    RELEASE_DIR.mkdir(parents=True, exist_ok=True)
    if ZIP_PATH.exists():
        ZIP_PATH.unlink()

    print(f"[2/4] Packaging {ZIP_PATH} ...")
    with zipfile.ZipFile(ZIP_PATH, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
        root_prefix = f"{BUNDLE_NAME}/"

        # Precompiled Win64 executables
        for s in SUITES:
            exe = BENCH_DIR / "bin" / f"{s}.exe"
            zf.write(exe, f"{root_prefix}bin/{s}.exe")

        # Double-click launcher RUN_BENCHMARK.bat & RUN_DEMO.bat
        run_demo_content = (BENCH_DIR / "RUN_DEMO.bat").read_text(encoding="utf-8")
        zf.writestr(f"{root_prefix}RUN_BENCHMARK.bat", run_demo_content)
        zf.writestr(f"{root_prefix}RUN_DEMO.bat", run_demo_content)

        # Source, headers, benchmarks, Python independent verifier, build files & docs
        for rel_dir in ["include", "src", "benchmarks", "verifier", "docs"]:
            src_sub = BENCH_DIR / rel_dir
            for p in sorted(src_sub.rglob("*")):
                if p.is_file() and "__pycache__" not in p.parts and not p.name.endswith((".pyc", ".pyo")):
                    rel_p = p.relative_to(BENCH_DIR).as_posix()
                    zf.write(p, f"{root_prefix}{rel_p}")

        for fname in ["CMakeLists.txt", "compile_and_run.bat", "compile_and_run.sh", "run_demo.sh"]:
            zf.write(BENCH_DIR / fname, f"{root_prefix}{fname}")

        # Rewrite ../ relative links in portable root README.md so 100% of links resolve inside unpacked bundle
        portable_readme = (BENCH_DIR / "README.md").read_text(encoding="utf-8")
        portable_readme = (
            portable_readme.replace("(../LICENSE)", "(LICENSE)")
            .replace("(../RUN_DEMO.bat)", "(RUN_BENCHMARK.bat)")
            .replace("(../demo/", "(demo/")
            .replace(
                "(../docs/One_Plan_IPC_企业级白皮书_公开版.pdf)",
                "(https://gritmeng.github.io/Value-Chain-Physics/docs/One_Plan_IPC_%E4%BC%81%E4%B8%9A%E7%BA%A7%E7%99%BD%E7%9A%AE%E4%B9%A6_%E5%85%AC%E5%BC%80%E7%89%88.pdf)",
            )
        )
        zf.writestr(f"{root_prefix}README.md", portable_readme)

        # License + Offline 13-Scenario Browser Sandbox + Native-Formula Excel Test Kit + PNG assets
        zf.write(REPO_ROOT / "LICENSE", f"{root_prefix}LICENSE")
        zf.write(REPO_ROOT / "demo" / "index.html", f"{root_prefix}demo/index.html")
        xlsx_p = REPO_ROOT / "demo" / "IPC_十行数据早会验真试金题_带公式版.xlsx"
        if xlsx_p.exists():
            zf.write(xlsx_p, f"{root_prefix}demo/{xlsx_p.name}")
        for img_name in [
            "ipc_vs_apics_blueprint.png",
            "ipc_vs_apics_mobile.png",
            "ipc_v01_v14_showcase_grid.png",
            "ipc_control_tower_dual_engine_zero_diff.png",
        ]:
            img_p = REPO_ROOT / "images" / img_name
            if img_p.exists():
                zf.write(img_p, f"{root_prefix}images/{img_name}")

    sha256 = hashlib.sha256(ZIP_PATH.read_bytes()).hexdigest()
    size_mb = ZIP_PATH.stat().st_size / (1024 * 1024)
    print(f"  -> Built {ZIP_PATH.name} ({size_mb:.2f} MB | SHA-256: {sha256})")

    print("[3/4] Clean-Room Test A: Unpacking ZIP & running on bare Windows PATH (NO C++ compiler, NO Python)...")
    bare_env = os.environ.copy()
    bare_env["PATH"] = r"C:\Windows\System32;C:\Windows"
    bare_env["CI"] = "1"
    with tempfile.TemporaryDirectory(prefix="ipc_v23_portable_bare_") as tmp_dir:
        with zipfile.ZipFile(ZIP_PATH, "r") as zf:
            zf.extractall(tmp_dir)
        unpacked = Path(tmp_dir) / BUNDLE_NAME
        r_bare = subprocess.run(
            [r"C:\Windows\System32\cmd.exe", "/c", "RUN_BENCHMARK.bat", "--no-browser"],
            cwd=str(unpacked),
            env=bare_env,
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
        )
        if r_bare.returncode != 0 or "[PASS 8A]" not in r_bare.stdout or "[PASS 8B]" not in r_bare.stdout:
            print(r_bare.stdout)
            print(r_bare.stderr)
            raise RuntimeError("Bare-Windows Portable ZIP execution test failed!")
        assert (unpacked / "demo" / "index.html").exists()
        assert (unpacked / "images" / "ipc_vs_apics_blueprint.png").exists()

        # Verify ZERO broken relative links inside unpacked README.md and demo/index.html
        import re
        rm_txt = (unpacked / "README.md").read_text(encoding="utf-8")
        for m in re.finditer(r"\]\(([^)]+)\)", rm_txt):
            target = m.group(1).strip()
            if not target.startswith(("http://", "https://", "#", "mailto:")):
                resolved = (unpacked / target).resolve()
                if not resolved.exists() or not str(resolved).startswith(str(unpacked.resolve())):
                    raise RuntimeError(f"Broken or escaping link in portable README.md: {target}")
        demo_txt = (unpacked / "demo" / "index.html").read_text(encoding="utf-8")
        for m in re.finditer(r'(?:href|src)="([^"]+)"', demo_txt):
            target = m.group(1).strip()
            if not target.startswith(("http://", "https://", "#", "mailto:", "data:")):
                resolved = (unpacked / "demo" / target).resolve()
                if not resolved.exists() or not str(resolved).startswith(str(unpacked.resolve())):
                    raise RuntimeError(f"Broken or escaping link in portable demo/index.html: {target}")
    print("  -> [PASS] Persona A (Bare Windows without C++ compiler or Python) executed all 8 native x64 suites cleanly.")

    print("[4/4] Clean-Room Test B: Simulating GitHub Source 'Download ZIP' without bin/*.exe and without C++ compiler...")
    py_dir = str(Path(sys.executable).resolve().parent)
    nocomp_env = os.environ.copy()
    nocomp_env["PATH"] = f"{py_dir};C:\\Windows\\System32;C:\\Windows"
    nocomp_env["CI"] = "1"
    with tempfile.TemporaryDirectory(prefix="ipc_v23_src_zip_") as tmp_src:
        with zipfile.ZipFile(ZIP_PATH, "r") as zf:
            zf.extractall(tmp_src)
        unpacked_src = Path(tmp_src) / BUNDLE_NAME
        shutil.rmtree(unpacked_src / "bin")
        # Neutralize hardcoded vcvars detection inside compile_and_run.bat by testing in environment where compile_and_run fails if no compiler
        cbat = (unpacked_src / "compile_and_run.bat").read_text(encoding="utf-8")
        cbat_no_vs = cbat.replace("C:\\Program Files", "Z:\\NonExistent_VS_Path")
        (unpacked_src / "compile_and_run.bat").write_text(cbat_no_vs, encoding="utf-8")
        r_src = subprocess.run(
            [r"C:\Windows\System32\cmd.exe", "/c", "RUN_DEMO.bat", "--no-browser"],
            cwd=str(unpacked_src),
            env=nocomp_env,
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
        )
        if r_src.returncode != 0 or "[ALL 15/15 PASSED]" not in r_src.stdout:
            print(r_src.stdout)
            print(r_src.stderr)
            raise RuntimeError("Zero-compiler source Download-ZIP fallback test failed!")
    print("  -> [PASS] Persona B (Source Download-ZIP without C++ compiler) seamlessly ran [MODE B] 15/15 Python checks.")
    print("[ALL PORTABLE & DOWNLOAD-AND-EXECUTE CHECKS PASSED]")


if __name__ == "__main__":
    build_portable_zip()

