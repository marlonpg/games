"""The Elite: the same model, bigger. bash tools/boss.sh graft_elite"""
import os
BIG = 1.85
exec(compile(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "graft.py"), encoding="utf8").read(), "graft.py", "exec"))
