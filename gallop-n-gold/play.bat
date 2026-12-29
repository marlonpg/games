@echo off
rem Starts the game with an installed Godot 4.8. Set GODOT to override the location.
if not defined GODOT for /f "delims=" %%G in ('dir /b /s "%LOCALAPPDATA%\Microsoft\WinGet\Packages\Godot_v4.8-stable_win64.exe" 2^>nul') do set "GODOT=%%G"
if not defined GODOT for /f "delims=" %%G in ('where godot 2^>nul') do set "GODOT=%%G"
if not defined GODOT echo Godot 4.8 was not found. Install it, or set GODOT to its path. & pause & exit /b 1
if not exist "%~dp0.godot\imported" "%GODOT%" --headless --path "%~dp0." --import
start "" "%GODOT%" --path "%~dp0."
