@echo off
rem =====================================================
rem  Lab1 : DEBUG practice (interactive)
rem  Shows the generated command list, then opens DEBUG.
rem =====================================================
setlocal
for %%I in ("%~dp0..\..") do set "HUB=%%~fI"

if not exist "%HUB%\tools\masm\debug.exe" (
    echo [ERROR] tools\masm\DEBUG.EXE not found.
    echo Please put Masm.exe / link.exe / debug.exe into tools\masm first.
    pause
    exit /b 1
)

if not exist "%HUB%\labs\lab1\cmds.txt" (
    echo [WARN] cmds.txt not found - run setup.bat first to generate it with your student ID.
)

rem Map the repo root to H: so DOSBox gets a pure-ASCII path
subst H: /d >nul 2>&1
subst H: "%HUB%" >nul
if errorlevel 1 (
    echo [ERROR] Cannot map drive H: - is it already in use?
    pause
    exit /b 1
)

"%HUB%\tools\dosbox-x\dosbox-x.exe" -conf "H:\tools\dosbox-x\dosbox-x.conf" -c "mount c H:\labs\lab1" -c "mount d H:\tools\masm" -c "c:" -c "type cmds.txt" -c "d:\debug"

subst H: /d >nul 2>&1
endlocal
