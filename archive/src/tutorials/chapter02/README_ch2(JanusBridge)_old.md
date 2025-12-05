# Chapter 2: Environment Setup and Configuration

This chapter demonstrates advanced environment management patterns for robust Python-Prolog integration.

## Files

### Core Files
- `environment_detector.py` - Automatic environment detection and configuration
- `chapter02_tutorial.pl` - Main tutorial with all examples
- `README.md` - This documentation

### Generated Files (created during tutorial)
- `chapter02_config.json` - Saved environment configuration
- `environment_setup.pl` - Auto-generated Prolog setup code

## Running the Tutorial

### Quick Start
```
?- go2.                    % Navigate to chapter 2
?- test_all_ch2.           % Run complete tutorial
```

### Individual Example Categories
```
?- test_basic_ch2.         % Basic environment detection and setup
?- test_compatibility_ch2. % Environment compatibility testing
?- test_advanced_ch2.      % Advanced patterns and virtual environments
```

### Specific Examples
```
?- detect_current_environment.        % See your environment details
?- setup_adaptive_environment.        % Test adaptive configuration
?- test_environment_compatibility.    % Check package availability
?- generate_environment_config.       % Create configuration files
```

## Key Concepts Demonstrated

### Environment Detection
- Automatic Python environment type detection (system/conda/virtualenv/WinPython)
- Path discovery and validation
- Configuration file generation

### Modular Configuration
- Separation of project paths from system paths
- Conditional environment setup
- Fallback mechanisms for different installations

### Adaptive Setup
- Multi-environment support in single codebase
- Graceful degradation when packages unavailable
- Environment-specific optimizations

### Development Workflow
- Virtual environment integration
- Configuration persistence
- Environment switching and validation

## Environment Types Supported

### WinPython
- Portable Python distribution
- Self-contained package management
- Multiple version support

### Conda/Miniconda
- Environment-based package management
- Scientific computing focus
- Cross-platform compatibility

### Virtual Environments
- Project-specific package isolation
- Standard Python tooling
- Lightweight and portable

### System Python
- System-wide Python installation
- Fallback option for basic functionality
- Compatible with most setups

## Common Issues and Solutions

### Issue: Environment not detected correctly
**Solution**: Check that your Python installation is in the standard location and properly configured.

### Issue: Packages not found after setup
**Solution**: Verify that `py_lib_dirs(Dirs)` shows the correct paths for your installation.

### Issue: Permission errors with virtual environments
**Solution**: Ensure you have write permissions in the project directory.

### Issue: Path conflicts between environments
**Solution**: Use `setup_adaptive_environment` to automatically select the best configuration.

## Prerequisites

- Completed Chapter 1
- Understanding of Python installation types
- Access to file system for configuration files
- Optional: Virtual environment tools for advanced examples

## Next Chapter

Chapter 3 introduces `wrapped_exec` for dynamic code execution, building on the reliable environment foundation established here.


This **Chapter 2** provides comprehensive environment management patterns that build naturally on Chapter 1's foundation while preparing for the more advanced integration patterns in later chapters. The modular design allows students to understand different environment types and choose appropriate patterns for their specific use cases.
