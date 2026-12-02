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

rem Pick a free drive letter (H-Z) so existing subst mappings are kept
set "DRV="
for %%D in (H I J K L M N O P Q R S T U V W X Y Z) do (
    if not defined DRV (
        if not exist %%D:\ (
            subst %%D: "%HUB%" >nul 2>&1
            if not errorlevel 1 set "DRV=%%D"
        )
    )
)
if not defined DRV (
    echo [ERROR] No free drive letter H-Z for subst.
    pause
    exit /b 1
)

rem Map the repo root to the free drive so DOSBox gets a pure-ASCII path
rem (works even if the repo lives in a path with spaces or Chinese chars)

"%HUB%\tools\dosbox-x\dosbox-x.exe" -conf "%DRV%:\tools\dosbox-x\dosbox-x.conf" -c "mount c %DRV%:\labs\lab1" -c "mount d %DRV%:\tools\masm" -c "c:" -c "type cmds.txt" -c "d:\debug"

subst %DRV%: /d >nul 2>&1
endlocal
