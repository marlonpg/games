"""The Elite: the same model, bigger. bash tools/boss.sh snuffer_elite"""
import os
BIG = 1.5
exec(compile(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "snuffer.py"), encoding="utf8").read(), "snuffer.py", "exec"))
