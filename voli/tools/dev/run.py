"""Runs Godot and stops at the first script error. python tools/dev/run.py <seconds> <godot args...>"""
import subprocess, sys, threading, glob, os
G = os.environ.get("GODOT") or glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine*\Godot*console.exe"))[0]
root = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
p = subprocess.Popen([G, "--path", root, *sys.argv[2:]], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf8", errors="replace")
late = [False]
def stop(why=None):
    late[0] = why or late[0]
    subprocess.run(["taskkill", "/T", "/F", "/PID", str(p.pid)], capture_output=True)
t = threading.Timer(float(sys.argv[1]), stop, ["TIMEOUT"]); t.start(); bad = 0; n = 0
NOISE = ("leak", "Leak", "BUG: Unref", "at: unref", "RID alloc", "PagedAlloc", "still in use", "at: clear", "at: cleanup", "Vulkan 1", "Godot Engine", "were leaked")
for line in p.stdout:
    if any(x in line for x in NOISE) or not line.strip(): continue
    n += 1
    if n < 60: print(line.rstrip()[:260])
    if "SCRIPT ERROR" in line or "SHADER ERROR" in line:
        bad += 1
        if bad == 1: threading.Timer(1.0, stop, ["SCRIPT ERROR"]).start()
t.cancel(); p.wait(); sys.stdout.reconfigure(line_buffering=True)
print("result:", late[0] or f"exit {p.returncode}"); os._exit(1 if late[0] or p.returncode else 0)
