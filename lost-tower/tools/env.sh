# Finds Godot and Aseprite. Set GODOT or ASEPRITE first to use another copy.
if [ -z "$GODOT" ]; then
	GODOT=godot
	for f in "$(cygpath "$LOCALAPPDATA" 2> /dev/null)"/Microsoft/WinGet/Packages/GodotEngine*/Godot*console.exe; do [ -e "$f" ] && GODOT=$f; done
fi
export GODOT ASEPRITE=${ASEPRITE:-C:/dev/aseprite/build/bin/aseprite.exe}
command -v "$GODOT" > /dev/null || echo "Godot was not found: set GODOT=/path/to/godot_console.exe" >&2
