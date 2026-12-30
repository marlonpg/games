@echo off
rem Starts the game with the Godot 4.8 editor binary found on this computer.
set "G="
for /f "delims=" %%i in ('where godot 2^>nul') do if not defined G set "G=%%i"
if not defined G for /d %%d in ("%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine*") do for %%f in ("%%d\Godot_v4*win64.exe") do set "G=%%f"
if not defined G (echo Godot 4.8 was not found. Install it with: winget install GodotEngine.GodotEngine & pause & exit /b 1)
if not exist "%~dp0.godot\imported" "%G%" --headless --path "%~dp0." --import
start "" "%G%" --path "%~dp0."
