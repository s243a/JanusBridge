You're absolutely right! Let me create the actual **Chapter 2** content for **JanusBridge**. Based on our established outline, Chapter 2 focuses on environment setup and custom Python environments.

## **docs/tutorial/Ch2_Environment_Setup.md**

```markdown
# JanusBridge: Advanced Python-Prolog Integration

## Chapter 2: Environment Setup and Configuration

### Introduction

While Chapter 1 demonstrated basic Janus integration, real-world projects require careful environment management. Different projects may need specific Python versions, custom packages, or isolated environments. **JanusBridge** provides sophisticated environment setup patterns that make complex integration projects maintainable and portable.

This chapter covers the essential `setup_winpython_env` pattern and explores how to configure custom Python environments for seamless Prolog integration.

### The Environment Challenge

Consider these common scenarios:
- **Data Science Projects**: Require NumPy, SciPy, Pandas with specific versions
- **Machine Learning**: Need TensorFlow or PyTorch with GPU support
- **Enterprise Integration**: Must use company-specific Python installations
- **Development vs Production**: Different environments with different packages

Traditional approaches force you to modify system Python or create complex activation scripts. **JanusBridge** provides elegant solutions for environment management.

### Core Environment Patterns

#### Pattern 1: Basic WinPython Setup

**Code Block 2.1: Basic WinPython Configuration**
```
setup_winpython_env :-
    % Add WinPython packages directory
    py_add_lib_dir('C:/WPy64-31050/python-3.10.5.amd64/lib/site-packages').
```

This pattern works for standard WinPython installations but isn't portable across machines.

#### Pattern 2: Modular Environment Setup

**Code Block 2.2: Modular Environment Configuration**
```
setup_python_project_dirs :-
    % Add core directory for dict_wrapper.py and other project utilities
    py_add_lib_dir('../core').

setup_winpython_env :-
    % Add WinPython packages directory
    py_add_lib_dir('C:/WPy64-31050/python-3.10.5.amd64/lib/site-packages').

setup_python_environment :-
    % Check if we're running from init.pl context
    (   current_prolog_flag(argv, Argv),
        member('-l', Argv),
        member(InitFile, Argv),
        atom_concat(_, 'init.pl', InitFile)
    ->  % Running via init.pl - project paths already set, just add WinPython
        setup_winpython_env
    ;   % Running standalone - add both project and WinPython paths
        setup_python_project_dirs,
        setup_winpython_env
    ).
```

This modular approach allows flexible environment configuration while avoiding duplication.

### Environment Detection and Auto-Configuration

#### Pattern 3: Automatic Environment Detection

**Code Block 2.3: Smart Environment Detection**
```
# environment_detector.py
import os
import sys
from pathlib import Path

def detect_python_environment():
    """Detect the current Python environment type and configuration."""
    env_info = {
        'type': 'unknown',
        'python_version': sys.version,
        'executable': sys.executable,
        'site_packages': [],
        'is_virtual_env': False,
        'is_conda': False,
        'is_winpython': False
    }
    
    # Check for virtual environment
    if hasattr(sys, 'real_prefix') or (hasattr(sys, 'base_prefix') and sys.base_prefix != sys.prefix):
        env_info['type'] = 'virtualenv'
        env_info['is_virtual_env'] = True
    
    # Check for Conda
    if 'conda' in sys.executable.lower() or 'CONDA_PREFIX' in os.environ:
        env_info['type'] = 'conda'
        env_info['is_conda'] = True
    
    # Check for WinPython
    if 'winpython' in sys.executable.lower() or 'WPy' in sys.executable:
        env_info['type'] = 'winpython'
        env_info['is_winpython'] = True
    
    # Get site-packages directories
    import site
    env_info['site_packages'] = site.getsitepackages()
    
    return env_info

def get_recommended_paths():
    """Get recommended Python paths for JanusBridge integration."""
    env_info = detect_python_environment()
    
    if env_info['is_winpython']:
        # Extract WinPython base and construct paths
        executable_path = Path(env_info['executable'])
        winpython_base = executable_path.parent.parent
        site_packages = winpython_base / 'python-3.10.5.amd64' / 'lib' / 'site-packages'
        return [str(site_packages)]
    
    elif env_info['is_conda']:
        return env_info['site_packages']
    
    elif env_info['is_virtual_env']:
        return env_info['site_packages']
    
    else:
        # System Python
        return env_info['site_packages']

def generate_prolog_setup():
    """Generate Prolog setup code for current environment."""
    paths = get_recommended_paths()
    env_info = detect_python_environment()
    
    setup_code = "% Auto-generated environment setup\n"
    setup_code += f"% Environment: {env_info['type']}\n"
    setup_code += f"% Python: {env_info['python_version'].split()}\n\n"
    
    setup_code += "setup_detected_environment :-\n"
    for path in paths:
        setup_code += f"    py_add_lib_dir('{path}'),\n"
    setup_code += "    writeln('Environment configured automatically').\n"
    
    return setup_code
```

### Project-Specific Environment Configuration

#### Pattern 4: Configuration Files

**Code Block 2.4: Environment Configuration File**
```
# config/environment.py
"""
Environment configuration for JanusBridge projects.
This file can be customized per-project.
"""

import os
from pathlib import Path

class EnvironmentConfig:
    """Configuration for Python environment setup."""
    
    def __init__(self, project_root=None):
        self.project_root = Path(project_root) if project_root else self._find_project_root()
        self.core_dir = self.project_root / 'src' / 'core'
        self.examples_dir = self.project_root / 'src' / 'examples'
        self.tutorials_dir = self.project_root / 'src' / 'tutorials'
        
    def _find_project_root(self):
        """Find project root by looking for key files."""
        current = Path.cwd()
        while current != current.parent:
            if (current / 'scripts' / 'init.pl').exists():
                return current
            current = current.parent
        return Path.cwd()
    
    def get_python_paths(self):
        """Get Python paths for this project."""
        paths = [str(self.core_dir)]
        
        # Add environment-specific paths
        if self._detect_winpython():
            paths.extend(self._get_winpython_paths())
        elif self._detect_conda():
            paths.extend(self._get_conda_paths())
        
        return paths
    
    def _detect_winpython(self):
        """Check if WinPython is available."""
        import sys
        return 'winpython' in sys.executable.lower() or 'WPy' in sys.executable
    
    def _detect_conda(self):
        """Check if Conda is available."""
        return 'CONDA_PREFIX' in os.environ
    
    def _get_winpython_paths(self):
        """Get WinPython-specific paths."""
        # This could be configured per-installation
        winpython_paths = [
            'C:/WPy64-31050/python-3.10.5.amd64/lib/site-packages',
            'C:/WPy64-31130/python-3.11.3.amd64/lib/site-packages'
        ]
        return [p for p in winpython_paths if Path(p).exists()]
    
    def _get_conda_paths(self):
        """Get Conda environment paths."""
        import site
        return site.getsitepackages()
    
    def generate_prolog_setup(self):
        """Generate Prolog setup code."""
        paths = self.get_python_paths()
        
        code = "% Project-specific environment setup\n"
        code += "setup_project_environment :-\n"
        for path in paths:
            code += f"    py_add_lib_dir('{path}'),\n"
        code += "    writeln('Project environment configured').\n"
        
        return code

# Singleton instance
_config = None

def get_environment_config():
    """Get or create environment configuration."""
    global _config
    if _config is None:
        _config = EnvironmentConfig()
    return _config
```

### Advanced Environment Patterns

#### Pattern 5: Conditional Environment Setup

**Code Block 2.5: Conditional Environment Loading**
```
% Advanced environment setup with fallbacks
setup_adaptive_environment :-
    % Try different environment configurations in order of preference
    (   setup_winpython_environment
    ->  writeln('WinPython environment configured')
    ;   setup_conda_environment  
    ->  writeln('Conda environment configured')
    ;   setup_system_environment
    ->  writeln('System Python environment configured')
    ;   writeln('Warning: No suitable Python environment found')
    ).

setup_winpython_environment :-
    % Check if WinPython directory exists
    WinPythonPath = 'C:/WPy64-31050/python-3.10.5.amd64/lib/site-packages',
    exists_directory(WinPythonPath),
    py_add_lib_dir(WinPythonPath).

setup_conda_environment :-
    % Check for Conda environment
    getenv('CONDA_PREFIX', CondaPrefix),
    atom_concat(CondaPrefix, '/lib/python3.10/site-packages', CondaPath),
    exists_directory(CondaPath),
    py_add_lib_dir(CondaPath).

setup_system_environment :-
    % Fallback to system Python
    py_call(site:getsitepackages(), SitePackages),
    member(SitePath, SitePackages),
    py_add_lib_dir(SitePath).
```

### Virtual Environment Integration

#### Pattern 6: Virtual Environment Activation

**Code Block 2.6: Virtual Environment Support**
```
# virtual_env_manager.py
"""
Virtual environment management for JanusBridge.
"""

import os
import sys
import subprocess
from pathlib import Path

class VirtualEnvManager:
    """Manage virtual environments for JanusBridge projects."""
    
    def __init__(self, project_root=None):
        self.project_root = Path(project_root) if project_root else Path.cwd()
        self.venv_dir = self.project_root / 'venv'
        
    def create_venv(self, python_version=None):
        """Create a new virtual environment."""
        if self.venv_dir.exists():
            print(f"Virtual environment already exists at {self.venv_dir}")
            return False
            
        python_cmd = python_version or sys.executable
        subprocess.run([python_cmd, '-m', 'venv', str(self.venv_dir)], check=True)
        print(f"Created virtual environment at {self.venv_dir}")
        return True
    
    def get_activation_script(self):
        """Get the activation script path."""
        if os.name == 'nt':  # Windows
            return self.venv_dir / 'Scripts' / 'activate.bat'
        else:  # Unix-like
            return self.venv_dir / 'bin' / 'activate'
    
    def get_python_executable(self):
        """Get the Python executable in the virtual environment."""
        if os.name == 'nt':  # Windows
            return self.venv_dir / 'Scripts' / 'python.exe'
        else:  # Unix-like
            return self.venv_dir / 'bin' / 'python'
    
    def get_site_packages(self):
        """Get the site-packages directory."""
        python_exe = self.get_python_executable()
        if not python_exe.exists():
            return None
            
        # Get site-packages path
        result = subprocess.run([
            str(python_exe), '-c', 
            'import site; print(site.getsitepackages())'
        ], capture_output=True, text=True)
        
        if result.returncode == 0:
            return Path(result.stdout.strip())
        return None
    
    def install_requirements(self, requirements_file=None):
        """Install requirements in the virtual environment."""
        if not requirements_file:
            requirements_file = self.project_root / 'requirements.txt'
            
        if not requirements_file.exists():
            print(f"Requirements file not found: {requirements_file}")
            return False
            
        python_exe = self.get_python_executable()
        subprocess.run([
            str(python_exe), '-m', 'pip', 'install', 
            '-r', str(requirements_file)
        ], check=True)
        return True
    
    def generate_prolog_setup(self):
        """Generate Prolog code to use this virtual environment."""
        site_packages = self.get_site_packages()
        if not site_packages:
            return "% Virtual environment not found or not configured\n"
            
        code = "% Virtual environment setup\n"
        code += f"setup_venv_environment :-\n"
        code += f"    py_add_lib_dir('{site_packages}'),\n"
        code += f"    writeln('Virtual environment activated: {self.venv_dir}').\n"
        
        return code

def setup_project_venv():
    """Set up virtual environment for current project."""
    manager = VirtualEnvManager()
    
    if not manager.venv_dir.exists():
        print("Creating virtual environment...")
        manager.create_venv()
        
        # Install basic requirements
        basic_requirements = ['numpy', 'scipy']
        python_exe = manager.get_python_executable()
        for req in basic_requirements:
            subprocess.run([str(python_exe), '-m', 'pip', 'install', req])
    
    print(manager.generate_prolog_setup())
    return manager
```

### What You'll Learn in This Chapter

This chapter provides practical patterns for:

1. **Environment Detection**: Automatically identify Python installation types
2. **Modular Configuration**: Separate project paths from system paths  
3. **Adaptive Setup**: Handle different environment types gracefully
4. **Virtual Environment Integration**: Work with isolated Python environments
5. **Configuration Management**: Project-specific environment files
6. **Development Workflow**: Seamless environment switching

### Prerequisites for Chapter 2

- Completed Chapter 1 exercises
- Understanding of Python installation types (system, virtual env, conda, WinPython)
- Basic knowledge of file paths and directory structures
- Access to a Python installation (any type)

### Getting Started

The Chapter 2 tutorial files are located in:
```
src/tutorials/chapter02/
├── environment_detector.py     # Environment detection utilities
├── environment_config.py       # Project configuration management  
├── virtual_env_manager.py      # Virtual environment support
├── chapter02_tutorial.pl       # Main tutorial file
└── README.md                   # Chapter-specific documentation
```

### What's Next

**Chapter 3** introduces `wrapped_exec` - dynamic Python code execution with namespace control. The environment patterns you learn here provide the foundation for more sophisticated code generation and execution patterns.

**Chapter 4** covers closure patterns and function extraction, building on the reliable environment setup you'll master in this chapter.

---

*Environment setup is the foundation of reliable integration. The patterns in this chapter ensure your JanusBridge projects work consistently across different machines and deployment scenarios.*

## Chapter 2 Exercises

### Exercise 2.1: Environment Detection
**Objective**: Understand your current Python environment configuration.

**Tasks**:
1. Navigate to Chapter 2: `?- go2.`
2. Run the environment detector: `?- detect_current_environment.`
3. **Observe**: Note your environment type (system/conda/winpython/virtualenv)
4. **Analysis**: What paths are detected? Are they correct for your installation?

### Exercise 2.2: Modular Environment Setup
**Objective**: Test the modular environment configuration patterns.

**Tasks**:
1. Test individual components:
   ```
   ?- setup_python_project_dirs.
   ?- setup_winpython_env.
   ?- setup_python_environment.
   ```
2. Check path configuration: `?- py_lib_dirs(Dirs), length(Dirs, Count), format('Configured ~w paths~n', [Count]).`
3. **Compare**: How does modular setup differ from monolithic configuration?

### Exercise 2.3: Adaptive Environment Configuration
**Objective**: Test the adaptive environment setup that handles different Python installations.

**Tasks**:
1. Run adaptive setup: `?- setup_adaptive_environment.`
2. Test with different configurations: `?- test_environment_compatibility.`
3. **Experiment**: Try deliberately breaking one configuration to see fallback behavior
4. **Analysis**: Which environment type was detected and configured?

### Exercise 2.4: Virtual Environment Integration
**Objective**: Create and configure a project-specific virtual environment.

**Tasks**:
1. Create project virtual environment: `?- create_project_venv.`
2. Test virtual environment integration: `?- test_venv_integration.`
3. Install additional packages: `?- install_venv_requirements.`
4. **Verify**: Ensure packages are available only in the virtual environment

### Exercise 2.5: Configuration File Management
**Objective**: Create and use project-specific environment configuration.

**Tasks**:
1. Generate configuration: `?- generate_environment_config.`
2. Load custom configuration: `?- load_project_config.`
3. Test configuration persistence: `?- test_config_persistence.`
4. **Customize**: Modify the configuration for your specific setup
```

