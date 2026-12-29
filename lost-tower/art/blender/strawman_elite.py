"""The Elite: the same model, bigger. bash tools/boss.sh strawman_elite"""
import os
BIG = 1.5
exec(compile(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "strawman.py"), encoding="utf8").read(), "strawman.py", "exec"))
