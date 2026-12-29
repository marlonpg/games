"""The Elite: the same model, bigger. bash tools/boss.sh clinker_elite"""
import os
BIG = 1.8
exec(compile(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "clinker.py"), encoding="utf8").read(), "clinker.py", "exec"))
