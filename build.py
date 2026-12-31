#!/usr/bin/env python3
"""Build Sensus Telemetry for Volvo SPA Sensus (IHU 3.0 / 3.1 / 3.2).

Usage:
  python3 build.py          -> build/pkg/ (ready for tools/repo-tool.py add)
  python3 build.py repo     -> build/pkg/ + update packages/ & spappstore.json
  python3 build.py clean    -> remove build/
"""
import glob
import json
import os
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
IHU_DIR = os.path.join(HERE, "ihu")
SDK = os.path.join(IHU_DIR, "openihu")
OUT = os.path.join(HERE, "build")
PKG = os.path.join(OUT, "pkg")
CONF_PATH = os.path.join(HERE, "app.conf")

sys.path.insert(0, IHU_DIR)
import manifest  # noqa: E402
import toolchain  # noqa: E402


def compile_files(cc, flags, srcs, objdir):
    os.makedirs(objdir, exist_ok=True)
    objs = []
    for src in srcs:
        obj = os.path.join(objdir, os.path.splitext(os.path.basename(src))[0] + ".o")
        cmd = cc + flags + ["-c", "-o", obj, src]
        r = subprocess.run(cmd, capture_output=True, text=True)
        if r.stderr.strip():
            print(r.stderr.strip())
        if r.returncode != 0:
            sys.exit("FAILED compiling %s (code %d)" % (src, r.returncode))
        objs.append(obj)
    return objs


def build():
    conf = manifest.read_conf(CONF_PATH)
    exe_name = conf["ViewProcess"]
    version = conf["VersionName"]
    print("Building %s v%s (%s)..." % (conf["ApplicationName"], version, exe_name))

    tc = toolchain.Ihu(SDK, OUT)
    view_dir = os.path.join(HERE, "view")
    tc.imports("coredll", [
        os.path.join(SDK, "spec", "coredll.spec"),
        os.path.join(view_dir, "coredll_more.spec"),
    ])
    tc.cxx_imports("qt", os.path.join(view_dir, "qt.imports"))

    flags = tc.cflags + [
        "-Wall",
        "-Wextra",
        "-I" + os.path.join(IHU_DIR, "libc"),
        "-I" + view_dir,
        '-DAPP_NAME="%s"' % conf["ApplicationName"],
        '-DAPP_VERSION="%s"' % version,
    ]

    objdir = os.path.join(OUT, "obj")
    shutil.rmtree(objdir, ignore_errors=True)
    c_srcs = sorted(glob.glob(os.path.join(view_dir, "*.c")))
    cxx_srcs = sorted(glob.glob(os.path.join(view_dir, "*.cpp")))

    objs = compile_files(tc.cc, flags, c_srcs, objdir)
    objs += compile_files(tc.cxx, flags + tc.cxxflags, cxx_srcs, objdir)

    exe_path = tc.link(exe_name, objs, ["coredll", "qt"])
    print("Linked:", exe_path)

    # Assemble package folder
    shutil.rmtree(PKG, ignore_errors=True)
    os.makedirs(PKG, exist_ok=True)
    shutil.copy2(exe_path, os.path.join(PKG, exe_name))
    manifest.write_manifest(conf, os.path.join(PKG, "ManifestFile.ini"))

    # Copy QML UI and assets
    shutil.copytree(os.path.join(HERE, "qml"), os.path.join(PKG, "qml"))

    # Copy required icons
    for ic in ("icon.png", "tile_icon.png", "app_pane.png", "mini.png"):
        src = os.path.join(HERE, "art", ic)
        if os.path.isfile(src):
            shutil.copy2(src, os.path.join(PKG, ic))

    # Write Homebrew store metadata
    store_meta = {
        "name": "Sensus Telemetry",
        "version": version,
        "summary": "Volvo Sensus telemetry dashboard with live car signals, GPS, trip computer and demo mode.",
        "author": "shemege",
        "ihu": ["3.0", "3.1", "3.2"],
    }
    with open(os.path.join(PKG, "store.json"), "w") as f:
        json.dump(store_meta, f, indent=2)
        f.write("\n")

    print("Package ready in:", PKG)


def update_repo():
    tool = os.path.join(HERE, "tools", "repo-tool.py")
    if not os.path.isfile(os.path.join(HERE, "spappstore.json")):
        subprocess.check_call([sys.executable, tool, "init", HERE, "--name", "Sensus Telemetry"])
    subprocess.check_call([sys.executable, tool, "add", HERE, PKG])
    subprocess.check_call([sys.executable, tool, "check", HERE])


if __name__ == "__main__":
    arg = sys.argv[1] if len(sys.argv) > 1 else ""
    if arg == "clean":
        shutil.rmtree(OUT, ignore_errors=True)
        print("Cleaned build/")
    elif arg == "repo":
        build()
        update_repo()
    else:
        build()
