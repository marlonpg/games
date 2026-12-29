"""The Headless Captain without his head: it rolls over the floor, or stands on its pike. The model and the moves are in captain.py."""
import os
BARE = True
exec(compile(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "captain.py"), encoding="utf8").read(), "captain.py", "exec"))
