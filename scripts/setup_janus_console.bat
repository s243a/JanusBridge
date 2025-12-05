@echo off
:: JanusBridge Development Console
set "PATH=C:\Program Files\swipl\bin;%PATH%"
set SWIPLT=utf8
call C:\WPy64-31050\scripts\env_for_icons.bat

:: Navigate to project root
cd /d "%~dp0\.."
set "JANUS_ROOT=%CD%"

echo JanusBridge Development Environment
echo Project Root: %JANUS_ROOT%
set "JANUS_SRC=%JANUS_ROOT%\src"
set "JANUS_CORE=%JANUS_SRC%\core"
set "JANUS_EXAMPLES=%JANUS_SRC%\examples"
set "JANUS_TUTORIALS=%JANUS_SRC%\tutorials"

echo Project Root: %JANUS_ROOT%
echo Core Library: %JANUS_CORE%
echo Examples: %JANUS_EXAMPLES%
echo Tutorials: %JANUS_TUTORIALS%
echo.

:: Start ConEmu with both Python and Prolog ready
"C:\Program Files\ConEmu\ConEmu64.exe" cmd "cmd.exe /k swipl.exe -l scripts\init.pl"

:: Check for ConEMU and use appropriate console
if exist "C:\Program Files\ConEmu\ConEmu64.exe" (
    echo Starting ConEMU console...
    "C:\Program Files\ConEmu\ConEmu64.exe" cmd "cmd.exe /k swipl.exe -l scripts\init.pl"
    
) else (
    echo ConEMU not found, using standard console...
    echo Loading JanusBridge environment...
    cmd.exe /k "swipl.exe -l scripts\init.pl"
)
