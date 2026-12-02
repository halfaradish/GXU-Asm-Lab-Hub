@echo off
rem =====================================================
rem  asm-lab-hub : main menu
rem =====================================================
setlocal
cd /d "%~dp0"

if not exist "student.ini" (
    call "%~dp0setup.bat"
)

:menu
cls
set "SID="
set "SNAME="
for /f "tokens=2 delims==" %%a in ('findstr /b "id=" "%~dp0student.ini"') do set "SID=%%a"
for /f "tokens=2 delims==" %%a in ('findstr /b "name=" "%~dp0student.ini"') do set "SNAME=%%a"

echo ==================================================
echo    asm-lab-hub      [%SNAME% / %SID%]
echo ==================================================
echo.
echo    [1] Lab1  DEBUG practice
echo    [2] Lab2  9x9 multiplication table
echo    [3] Lab3  Read CMOS RAM date/time
echo    [4] Lab4  String search (highlight ^& blink)
echo    [5] Lab5  Menu selection (A-E)
echo    [6] Re-run setup (change student info)
echo    [0] Exit
echo.
choice /c 1234560 /n /m "Select: "
if errorlevel 7 exit /b 0
if errorlevel 6 (
    call "%~dp0setup.bat"
    goto menu
)
if errorlevel 5 (
    call "%~dp0labs\lab5\run.bat"
    goto menu
)
if errorlevel 4 (
    call "%~dp0labs\lab4\run.bat"
    goto menu
)
if errorlevel 3 (
    call "%~dp0labs\lab3\run.bat"
    goto menu
)
if errorlevel 2 (
    call "%~dp0labs\lab2\run.bat"
    goto menu
)
if errorlevel 1 (
    call "%~dp0labs\lab1\run.bat"
    goto menu
)
goto menu
