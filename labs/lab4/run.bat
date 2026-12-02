@echo off
rem =====================================================
rem  Lab4 : String search (B800 attribute display)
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

"%HUB%\tools\dosbox-x\dosbox-x.exe" -conf "%DRV%:\tools\dosbox-x\dosbox-x.conf" -c "mount c %DRV%:\labs\lab4" -c "mount d %DRV%:\tools\masm" -c "c:" -c "d:\masm search;" -c "d:\link search;" -c "cls" -c "search"

subst %DRV%: /d >nul 2>&1
endlocal
