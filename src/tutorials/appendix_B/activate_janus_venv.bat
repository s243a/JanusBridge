@echo off
REM activate_janus_venv.bat - Windows activation helper

echo Activating JanusBridge virtual environment...

if exist "janus_production_venv\Scripts\activate.bat" (
    call janus_production_venv\Scripts\activate.bat
    echo Virtual environment activated!
    echo Python path: %PYTHON%
    echo To deactivate: deactivate
) else (
    echo Error: Virtual environment not found!
    echo Run setup_janus_venv.bat first
)
