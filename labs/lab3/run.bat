@echo off
rem =====================================================
rem  Lab3 : Read CMOS RAM date/time
rem  C: = this lab folder, D: = tools\masm
rem =====================================================
setlocal
for %%I in ("%~dp0..\..") do set "HUB=%%~fI"

if not exist "%HUB%\tools\masm\masm.exe" (
    echo [ERROR] tools\masm\Masm.exe not found.
    echo Please put Masm.exe / link.exe / debug.exe into tools\masm first.
    pause
    exit /b 1
)

rem Map the repo root to H: so DOSBox gets a pure-ASCII path
subst H: /d >nul 2>&1
subst H: "%HUB%" >nul
if errorlevel 1 (
    echo [ERROR] Cannot map drive H: - is it already in use?
    pause
    exit /b 1
)

"%HUB%\tools\dosbox-x\dosbox-x.exe" -conf "H:\tools\dosbox-x\dosbox-x.conf" -c "mount c H:\labs\lab3" -c "mount d H:\tools\masm" -c "c:" -c "d:\masm cmos;" -c "d:\link cmos;" -c "cmos"

subst H: /d >nul 2>&1
endlocal
