@echo off
rem Opens Voli in your browser. Close this window to stop it.
cd /d "%~dp0web"
where node >nul 2>nul || (echo Node.js is needed: https://nodejs.org & pause & exit /b 1)
if not exist node_modules call npm install
if not exist dist\index.html call npm run build
call npx vite preview --port 5200 --open
