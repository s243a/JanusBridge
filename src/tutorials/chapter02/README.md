# Chapter 2: Environment Setup and Configuration

## Overview

Chapter 2 demonstrates the **JanusBridge philosophy** of **Prolog-first environment detection** combined with sophisticated Python integration patterns. This chapter builds the foundation for robust, portable Python-Prolog integration that works across different machines and deployment scenarios.

## Key Concepts Covered

### 1. Prolog-First Detection
- Use Prolog's logical reasoning for environment discovery
- Leverage environment variables before guessing paths
- Apply pattern matching to system introspection

### 2. Dynamic Predicates as Data Structures
- Transform Prolog predicates into runtime-modifiable data stores
- Cache expensive detection operations
- Use compound terms (`env(Type, Path)`) as structured data

### 3. Configuration-Driven Setup
- Separate environment discovery from environment policy
- Use JSON configuration files for reproducible setups
- Enable language-agnostic configuration management

### 4. Hybrid Integration Patterns
- Combine Prolog logic with Python introspection
- Two-stage detection: Prolog discovers, Python validates
- Smart environment selection with priority systems

### 5. Virtual Environment Management
- Programmatic creation of isolated Python environments
- Package installation and management from Prolog
- Integration of virtual environments with detection patterns

## Files Structure

```
chapter02/
├── chapter02_tutorial.pl           # Complete tutorial with all patterns
├── chapter02_exercises.md          # Progressive exercises (15 exercises)
├── environment_detector.py         # Python environment introspection
├── README.md                       # This file
└── Generated during tutorial:
    ├── chapter02_config.json       # Sample configuration file
    └── Environment cache files     # Dynamic predicate storage
```

## Tutorial Structure

The tutorial is organized into progressive sections:

### Section 2.A: Static Environment Patterns
- **Example 2.1**: Basic hardcoded environment setup
- **Example 2.2**: Modular environment configuration  
- **Example 2.3**: Conditional setup based on context

### Section 2.B: Prolog-Side Environment Detection
- **Example 2.4**: WinPython detection via environment variables
- **Example 2.5**: Multi-environment detection (WinPython, Conda, virtualenv)

### Section 2.C: Dynamic Predicates and Caching
- **Example 2.6**: Environment path patterns using dynamic predicates
- **Example 2.7**: Dynamic detection with caching
- **Example 2.8**: Using cached environments

### Section 2.D: Configuration File Approach
- **Example 2.9**: Loading environment configuration from JSON
- **Example 2.10**: Using configured environments with priorities

### Section 2.E: Hybrid Prolog-Python Validation
- **Example 2.11**: Prolog detection + Python validation
- Integration testing with actual Python imports

### Section 2.F: Smart Selection and Setup
- **Example 2.12**: Smart environment selection with fallbacks
- **Example 2.13**: Comprehensive environment reporting

### Section 2.G: Virtual Environment Management
- **Example 2.14**: Creating project virtual environments programmatically
- **Example 2.15**: Installing packages in virtual environments
- **Example 2.16**: Testing virtual environment integration
- **Example 2.17**: Virtual environment cleanup

## Getting Started

### Quick Start
```prolog
?- go2.                    % Navigate to Chapter 2
?- test_all_ch2.           % Run complete tutorial
```

### Step-by-Step Learning
```prolog
?- test_basic_ch2.         % Basic environment patterns
?- test_detection_ch2.     % Environment detection
?- test_config_ch2.        % Configuration files
?- test_hybrid_ch2.        % Hybrid detection
?- test_venv_ch2.          % Virtual environment management
```

### Individual Examples
```prolog
?- basic_winpython_setup.              % Example 2.1
?- detect_winpython_environment.       % Example 2.4
?- detect_and_cache_environments.      % Example 2.7
?- load_environment_config_demo.       % Example 2.9
?- smart_environment_setup.            % Example 2.12
?- create_project_venv.                % Example 2.14
?- test_venv_integration.              % Example 2.16
```

### Quick Validation
```prolog
?- validate_environment_setup.         % Test basic Python access
?- generate_environment_report.        % Full diagnostic report
```

## Key Patterns Demonstrated

### 1. Prolog Pattern Matching for Environment Discovery
```prolog
% Pattern definition
environment_path_pattern(winpython, 'WINPYDIR', '/Lib/site-packages').

% Pattern application
check_environment(Type, Path) :-
    environment_path_pattern(Type, EnvVar, PathSuffix),
    getenv(EnvVar, BaseDir),
    atom_concat(BaseDir, PathSuffix, Path),
    exists_directory(Path).
```

### 2. Dynamic Predicates for Runtime Data Storage
```prolog
% Declaration
:- dynamic detected_environment_cache/3.

% Storage
assertz(detected_environment_cache(Type, Path, Timestamp)).

% Retrieval
findall(env(Type, Path), detected_environment_cache(Type, Path, _), Environments).
```

### 3. Configuration File Integration
```prolog
% JSON configuration loading
load_environment_config(ConfigFile) :-
    py_call(importlib:import_module('json'), JSON),
    open(ConfigFile, read, Stream),
    py_call(JSON:load(Stream), Config),
    process_config_environments(Config.environments).
```

### 4. Smart Environment Selection
```prolog
% Priority-based selection
select_best_environment(Environments, BestEnv) :-
    (   member(env(virtualenv, Path), Environments)  % Highest priority
    ->  BestEnv = env(virtualenv, Path)
    ;   member(env(conda, Path), Environments)       % Medium priority
    ->  BestEnv = env(conda, Path)
    ;   member(env(winpython, Path), Environments)   % Lower priority
    ->  BestEnv = env(winpython, Path)
    ;   Environments = [BestEnv|_]                   % Fallback
    ).
```

## Environment Types Supported

### WinPython
- Portable Python distribution with scientific packages
- Detection via `WINPYDIRBASE` and `WINPYDIR` environment variables
- Self-contained package management

### Conda/Miniconda
- Environment-based package management  
- Detection via `CONDA_PREFIX` environment variable
- Multiple Python version support

### Virtual Environments
- Project-specific package isolation
- Detection via `VIRTUAL_ENV` environment variable  
- Lightweight and portable

### System Python
- System-wide Python installation
- Fallback option using `site.getsitepackages()`
- Compatible with most setups

## Advanced Features

### Dynamic Predicate Caching
- Expensive environment detection runs once
- Results cached with timestamps
- Cut operators prevent re-detection

### Configuration File Management
- JSON-based environment specification
- Priority-based environment selection
- Language-agnostic configuration approach

### Hybrid Detection Architecture
- Prolog logic for environment discovery
- Python introspection for validation
- Two-stage process: detect then validate

### Comprehensive Reporting
- Full environment diagnostic reports
- Library directory inspection
- Timestamp tracking for cache management

## Troubleshooting

### Common Issues

**Issue**: No environments detected
```prolog
?- detect_all_environment_types.
% Shows which environment variables are set
```

**Issue**: Configuration file not found
```prolog  
?- load_environment_config_demo.
% Generates sample configuration first
```

**Issue**: Python validation fails
```prolog
?- validate_environment_setup.
% Tests basic Python accessibility
```

**Issue**: Path conflicts
```prolog
?- py_lib_dirs(Dirs), length(Dirs, Count).
% Shows all configured paths
```

### Diagnostic Commands

```prolog
?- generate_environment_report.        % Full system report
?- detected_environment_cache(T,P,_).  % Show cached environments  
?- configured_environment(T,N,P,_,_,_). % Show configured environments
?- py_lib_dirs(Dirs).                  % Show current Python paths
```

## Integration with Other Chapters

### Building on Chapter 1
- Extends basic Janus integration with environment management
- Ensures `dict_wrapper` and core modules are accessible
- Provides foundation for advanced patterns

### Preparing for Chapter 3
- Reliable environment setup enables `wrapped_exec` patterns
- Dynamic predicates prepare for namespace management
- Configuration patterns support complex code generation

## Exercises Summary

The chapter includes **20 progressive exercises**:

- **Exercises 2.1-2.3**: Basic setup patterns
- **Exercises 2.4-2.6**: Environment detection
- **Exercises 2.7-2.9**: Dynamic predicates and caching  
- **Exercises 2.10-2.12**: Configuration files
- **Exercises 2.13-2.15**: Hybrid detection and customization
- **Exercises 2.16-2.20**: Virtual environment management and integration

Each exercise builds understanding through hands-on practice with immediate feedback.

## Philosophy and Design Principles

### Prolog-First Approach
- Use Prolog's logical reasoning strengths
- Environment introspection through pattern matching
- Fallback to Python only for detailed validation

### Configuration Over Convention
- Explicit environment specification
- Reproducible setup across machines
- Language-agnostic configuration management

### Progressive Complexity
- Start with simple hardcoded setups
- Build to sophisticated dynamic configuration
- Each pattern builds on previous concepts

### Production-Ready Patterns
- Handle multiple environment types gracefully
- Comprehensive error handling and reporting
- Suitable for real deployment scenarios

---

*Chapter 2 establishes the environment management foundation that makes advanced JanusBridge patterns possible. Master these concepts for robust, portable Python-Prolog integration.*