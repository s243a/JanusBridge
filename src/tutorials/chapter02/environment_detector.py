"""
environment_detector.py - Python environment detection for JanusBridge

This module provides utilities to detect and configure different types of
Python environments (system, conda, virtualenv, WinPython).
"""

import os
import sys
from pathlib import Path
import json

def detect_python_environment():
    """Detect the current Python environment type and configuration."""
    env_info = {
        'type': 'unknown',
        'python_version': sys.version.split()[0],
        'executable': sys.executable,
        'site_packages': [],
        'is_virtual_env': False,
        'is_conda': False,
        'is_winpython': False,
        'prefix': sys.prefix,
        'base_prefix': getattr(sys, 'base_prefix', sys.prefix)
    }
    
    # Check for virtual environment
    if hasattr(sys, 'real_prefix') or (hasattr(sys, 'base_prefix') and sys.base_prefix != sys.prefix):
        env_info['type'] = 'virtualenv'
        env_info['is_virtual_env'] = True
    
    # Check for Conda
    if 'conda' in sys.executable.lower() or 'CONDA_PREFIX' in os.environ:
        env_info['type'] = 'conda'
        env_info['is_conda'] = True
        env_info['conda_prefix'] = os.environ.get('CONDA_PREFIX', '')
    
    # Check for WinPython
    if 'winpython' in sys.executable.lower() or 'WPy' in sys.executable:
        env_info['type'] = 'winpython'
        env_info['is_winpython'] = True
        # Extract WinPython version info
        exe_path = Path(sys.executable)
        env_info['winpython_root'] = str(exe_path.parent.parent)
    
    # Get site-packages directories
    try:
        import site
        env_info['site_packages'] = site.getsitepackages()
        if hasattr(site, 'getusersitepackages'):
            env_info['user_site_packages'] = site.getusersitepackages()
    except:
        env_info['site_packages'] = []
    
    return env_info

def get_recommended_paths():
    """Get recommended Python paths for JanusBridge integration."""
    env_info = detect_python_environment()
    paths = []
    
    if env_info['is_winpython']:
        # Add detected site-packages
        paths.extend(env_info['site_packages'])
        
    elif env_info['is_conda']:
        # Add conda environment paths
        paths.extend(env_info['site_packages'])
        
    elif env_info['is_virtual_env']:
        # Add virtual environment paths
        paths.extend(env_info['site_packages'])
        
    else:
        # System Python - be more careful about paths
        paths.extend(env_info['site_packages'])
    
    # Filter to existing paths
    return [p for p in paths if Path(p).exists()]

def generate_prolog_setup():
    """Generate Prolog setup code for current environment."""
    paths = get_recommended_paths()
    env_info = detect_python_environment()
    
    setup_code = "% Auto-generated environment setup\n"
    setup_code += f"% Environment: {env_info['type']}\n"
    setup_code += f"% Python: {env_info['python_version']}\n"
    setup_code += f"% Executable: {env_info['executable']}\n\n"
    
    setup_code += "setup_detected_environment :-\n"
    for i, path in enumerate(paths):
        # Use forward slashes for cross-platform compatibility
        normalized_path = path.replace('\\', '/')
        setup_code += f"    py_add_lib_dir('{normalized_path}'),\n"
    
    setup_code += f"    format('Environment configured: {env_info['type']} (~w paths)~n', [{len(paths)}]).\n"
    
    return setup_code

def save_environment_config(filename='environment_config.json'):
    """Save current environment configuration to file."""
    env_info = detect_python_environment()
    paths = get_recommended_paths()
    
    config = {
        'environment': env_info,
        'recommended_paths': paths,
        'prolog_setup': generate_prolog_setup()
    }
    
    with open(filename, 'w') as f:
        json.dump(config, f, indent=2)
    
    return filename

def load_environment_config(filename='environment_config.json'):
    """Load environment configuration from file."""
    try:
        with open(filename, 'r') as f:
            return json.load(f)
    except FileNotFoundError:
        return None

def print_environment_info():
    """Print detailed environment information."""
    env_info = detect_python_environment()
    paths = get_recommended_paths()
    
    print("=" * 50)
    print("PYTHON ENVIRONMENT DETECTION")
    print("=" * 50)
    print(f"Type: {env_info['type']}")
    print(f"Python Version: {env_info['python_version']}")
    print(f"Executable: {env_info['executable']}")
    print(f"Prefix: {env_info['prefix']}")
    
    if env_info['is_virtual_env']:
        print(f"Base Prefix: {env_info['base_prefix']}")
    
    if env_info['is_conda']:
        print(f"Conda Prefix: {env_info.get('conda_prefix', 'Not set')}")
    
    if env_info['is_winpython']:
        print(f"WinPython Root: {env_info.get('winpython_root', 'Unknown')}")
    
    print(f"\nSite Packages ({len(env_info['site_packages'])} found):")
    for path in env_info['site_packages']:
        exists = "✓" if Path(path).exists() else "✗"
        print(f"  {exists} {path}")
    
    print(f"\nRecommended Paths ({len(paths)} valid):")
    for path in paths:
        print(f"  ✓ {path}")
    
    print("\n" + "=" * 50)

def test_environment_access():
    """Test access to common packages in the detected environment."""
    test_packages = ['sys', 'os', 'json', 'pathlib']
    optional_packages = ['numpy', 'scipy', 'pandas', 'matplotlib']
    
    print("Testing package access...")
    
    # Test standard library
    for package in test_packages:
        try:
            __import__(package)
            print(f"  ✓ {package}")
        except ImportError:
            print(f"  ✗ {package} (standard library issue)")
    
    # Test optional packages
    for package in optional_packages:
        try:
            __import__(package)
            print(f"  ✓ {package}")
        except ImportError:
            print(f"  - {package} (not installed)")

if __name__ == "__main__":
    print_environment_info()
    print()
    test_environment_access()
    
    # Generate and save configuration
    config_file = save_environment_config()
    print(f"\nConfiguration saved to: {config_file}")
    
    print("\nGenerated Prolog setup code:")
    print(generate_prolog_setup())
