@echo off
cd /d "%~dp0"
if exist override.cfg findstr /c:"JaMod=" override.cfg >nul && del override.cfg
echo OK. Mod disabled. Run install.bat to enable it again.
pause
