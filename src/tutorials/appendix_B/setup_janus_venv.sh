#!/bin/bash
# setup_janus_venv.sh - Production virtual environment setup for JanusBridge

echo "Setting up JanusBridge virtual environment..."

# Create virtual environment
python3 -m venv janus_production_venv

# Activate virtual environment
source janus_production_venv/bin/activate  # Unix
# janus_production_venv\Scripts\activate  # Windows

# Upgrade pip
python -m pip install --upgrade pip

# Install requirements
pip install -r janus_requirements.txt

echo "Virtual environment setup complete!"
echo "To use: source janus_production_venv/bin/activate"
