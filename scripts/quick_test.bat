@echo off
:: Comprehensive JanusBridge environment test
setlocal EnableDelayedExpansion

echo JanusBridge Environment Validation
echo ===================================

set "TESTS_PASSED=0"
set "TESTS_TOTAL=0"

call :run_test "SWI-Prolog Available" "swipl.exe --version >nul 2>&1"
call :run_test "Python Available" "python --version >nul 2>&1"  
call :run_test "WinPython Environment" "python -c \"import sys; print('WinPython OK')\" >nul 2>&1"
call :run_test "JanusBridge Init Script" "swipl.exe -l scripts\init.pl -g \"setup_janus_environment, halt.\" -t halt >nul 2>&1"
call :run_test "DictWrapper Import" "swipl.exe -l scripts\init.pl -g \"py_call(importlib:import_module('dict_wrapper'), _), halt.\" -t halt >nul 2>&1"
call :run_test "Core Integration Test" "swipl.exe -l scripts\init.pl -g \"py_call(importlib:import_module('dict_wrapper'), DW), py_call(DW:'DictWrapper'(test=42), Dict), py_call(Dict:get('test'), 42), halt.\" -t halt >nul 2>&1"

echo.
echo ===================================
echo Test Results: !TESTS_PASSED!/!TESTS_TOTAL! passed

if !TESTS_PASSED! equ !TESTS_TOTAL! (
    echo ✓ JanusBridge environment is ready for development!
    echo ✓ All integration components working correctly!
    exit /b 0
) else (
    echo ✗ Some tests failed. Please check your setup:
    echo   - Verify SWI-Prolog installation
    echo   - Check WinPython environment
    echo   - Ensure scripts\init.pl exists
    echo   - Verify dict_wrapper.py in src\core\
    exit /b 1
)

:run_test
set /a TESTS_TOTAL+=1
echo Testing: %~1...
%~2
if !ERRORLEVEL! equ 0 (
    echo   ✓ PASS
    set /a TESTS_PASSED+=1
) else (
    echo   ✗ FAIL
)
goto :eof
