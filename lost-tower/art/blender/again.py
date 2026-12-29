"""A boss that gets up again: it is its first model, with other materials and more parts. Same moves, another sheet.
exec(first("abbot", [(old, new)...])) runs all of abbot.py but its last line. Then add shapes, and call run()."""
import os
def first(name, edits=()):
    s = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), name + ".py"), encoding="utf8").read(); s = s[:s.rindex("\nrun(F")]
    for a, b in [("Figure(\"captain_bare\" if BARE else \"captain\"", "Figure(\"captain_again\""), ('Figure("%s"' % name, 'Figure("%s_again"' % name), *edits]:
        s = s.replace(a, b)
    return compile(s, name + ".py", "exec")
