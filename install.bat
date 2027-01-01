@echo off
setlocal DisableDelayedExpansion
cd /d "%~dp0"
if not exist JurassicArchitect.exe (echo ERROR: put these files next to JurassicArchitect.exe & pause & exit /b 1)
if not exist ja_mod.gd (echo ERROR: ja_mod.gd not found & pause & exit /b 1)
if exist override.cfg (
  findstr /c:"JaMod=" override.cfg >nul || (echo ERROR: another override.cfg already exists, nothing changed & pause & exit /b 1)
)
chcp 65001 >nul
set "D=%~dp0"
set "D=%D:\=/%"
>override.cfg echo [autoload]
>>override.cfg echo JaMod="*%D%ja_mod.gd"
echo OK. Mod installed. Start the game, press F2.
pause
