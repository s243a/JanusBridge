% chapter02_tutorial.pl - Chapter 2: Environment Setup and Configuration
% 
% This tutorial demonstrates advanced environment management patterns
% for robust Python-Prolog integration.

:- encoding(utf8).
:- use_module(library(janus)).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section 1: Environment Detection and Configuration
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Example 2.1: Basic environment detection
detect_current_environment :-
    format('~n=== Example 2.1: Environment Detection ===~n'),
    
    % Import environment detector
    py_call(importlib:import_module('environment_detector'), EnvMod),
    
    % Get environment information
    py_call(EnvMod:detect_python_environment(), EnvInfo),
    
    % Extract key information
    py_call(EnvInfo:get('type'), EnvType),
    py_call(EnvInfo:get('python_version'), PythonVersion),
    py_call(EnvInfo:get('executable'), Executable),
    
    format('Environment Type: ~w~n', [EnvType]),
    format('Python Version: ~w~n', [PythonVersion]),
    format('Executable: ~w~n', [Executable]),
    
    % Get recommended paths
    py_call(EnvMod:get_recommended_paths(), Paths),
    py_call(len(Paths), PathCount),
    format('Recommended paths: ~w~n', [PathCount]).

% Example 2.2: Modular environment setup testing
test_modular_setup :-
    format('~n=== Example 2.2: Modular Environment Setup ===~n'),
    
    % Test individual components
    format('Testing project directories setup...~n'),
    (   setup_python_project_dirs
    ->  format('✓ Project directories configured~n')
    ;   format('✗ Project directories failed~n')
    ),
    
    format('Testing WinPython environment setup...~n'),
    (   catch(setup_winpython_env, _, fail)
    ->  format('✓ WinPython environment configured~n')
    ;   format('- WinPython not available~n')
    ),
    
    format('Testing coordinated environment setup...~n'),
    (   setup_python_environment
    ->  format('✓ Full environment configured~n')
    ;   format('✗ Environment setup failed~n')
    ),
    
    % Check final path count
    py_lib_dirs(Dirs),
    length(Dirs, Count),
    format('Total configured paths: ~w~n', [Count]).

% Example 2.3: Adaptive environment configuration
setup_adaptive_environment :-
    format('~n=== Example 2.3: Adaptive Environment Setup ===~n'),
    
    % Try different environment configurations in order of preference
    (   setup_winpython_environment
    ->  format('✓ WinPython environment configured~n')
    ;   setup_conda_environment  
    ->  format('✓ Conda environment configured~n')
    ;   setup_system_environment
    ->  format('✓ System Python environment configured~n')
    ;   format('⚠ Warning: No suitable Python environment found~n')
    ).

% Helper predicates for adaptive setup
setup_winpython_environment :-
    % Check multiple possible WinPython locations
    member(WinPythonPath, [
        'C:/WPy64-31050/python-3.10.5.amd64/lib/site-packages',
        'C:/WPy64-31130/python-3.11.3.amd64/lib/site-packages',
        'D:/WinPython/WPy64-31050/python-3.10.5.amd64/lib/site-packages'
    ]),
    exists_directory(WinPythonPath),
    py_add_lib_dir(WinPythonPath),
    !.

setup_conda_environment :-
    % Check for Conda environment
    (   getenv('CONDA_PREFIX', CondaPrefix)
    ->  (   atom_concat(CondaPrefix, '/lib/python3.10/site-packages', CondaPath),
            exists_directory(CondaPath)
        ->  py_add_lib_dir(CondaPath)
        ;   atom_concat(CondaPrefix, '/lib/python3.11/site-packages', CondaPath11),
            exists_directory(CondaPath11)
        ->  py_add_lib_dir(CondaPath11)
        ;   fail
        )
    ;   fail
    ).

setup_system_environment :-
    % Fallback to system Python - try to get site-packages
    catch(
        (py_call(importlib:import_module('site'), SiteMod),
         py_call(SiteMod:getsitepackages(), SitePackages),
         member(SitePath, SitePackages),
         py_add_lib_dir(SitePath)),
        _,
        fail
    ).

% Example 2.4: Configuration file management
generate_environment_config :-
    format('~n=== Example 2.4: Configuration File Management ===~n'),
    
    % Generate configuration using environment detector
    py_call(importlib:import_module('environment_detector'), EnvMod),
    
    % Save current configuration
    py_call(EnvMod:save_environment_config('chapter02_config.json'), ConfigFile),
    format('Configuration saved to: ~w~n', [ConfigFile]),
    
    % Generate Prolog setup code
    py_call(EnvMod:generate_prolog_setup(), PrologCode),
    format('Generated Prolog setup:~n~w~n', [PrologCode]).

% Example 2.5: Environment compatibility testing
test_environment_compatibility :-
    format('~n=== Example 2.5: Environment Compatibility Testing ===~n'),
    
    % Test basic Python access
    format('Testing basic Python functionality...~n'),
    catch(
        (py_call(importlib:import_module('sys'), Sys),
         py_call(Sys:version, Version),
         format('✓ Python accessible: ~w~n', [Version])),
        Error,
        format('✗ Python access failed: ~w~n', [Error])
    ),
    
    % Test dict_wrapper access
    format('Testing dict_wrapper access...~n'),
    catch(
        (py_call(importlib:import_module('dict_wrapper'), DW),
         format('✓ dict_wrapper accessible~n')),
        Error,
        format('✗ dict_wrapper access failed: ~w~n', [Error])
    ),
    
    % Test optional packages
    format('Testing optional packages...~n'),
    test_package_availability('numpy'),
    test_package_availability('scipy'),
    test_package_availability('pandas').

test_package_availability(PackageName) :-
    catch(
        (py_call(importlib:import_module(PackageName), _),
         format('✓ ~w available~n', [PackageName])),
        _,
        format('- ~w not available~n', [PackageName])
    ).

% Example 2.6: Development workflow helpers
create_project_venv :-
    format('~n=== Example 2.6: Virtual Environment Management ===~n'),
    
    % This would create a virtual environment in real usage
    % For tutorial purposes, we'll demonstrate the concept
    format('Virtual environment creation process:~n'),
    format('1. Check for existing venv directory~n'),
    format('2. Create new virtual environment if needed~n'),
    format('3. Install basic requirements (numpy, scipy)~n'),
    format('4. Generate Prolog configuration~n'),
    
    % Simulate the process
    format('~n[Simulated] Virtual environment created successfully~n'),
    format('[Simulated] Basic packages installed~n'),
    format('[Simulated] Prolog configuration generated~n').

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section 2: Advanced Environment Patterns
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Example 2.7: Environment switching
demonstrate_environment_switching :-
    format('~n=== Example 2.7: Environment Switching ===~n'),
    
    % Show current environment
    py_lib_dirs(InitialDirs),
    length(InitialDirs, InitialCount),
    format('Initial configuration: ~w paths~n', [InitialCount]),
    
    % Clear and reconfigure
    format('Demonstrating environment reconfiguration...~n'),
    
    % Add a test directory (just for demonstration)
    py_add_lib_dir('.'),
    py_lib_dirs(NewDirs),
    length(NewDirs, NewCount),
    format('After reconfiguration: ~w paths~n', [NewCount]).

% Example 2.8: Environment validation
validate_environment :-
    format('~n=== Example 2.8: Environment Validation ===~n'),
    
    % Check Python path configuration
    py_lib_dirs(Dirs),
    length(Dirs, Count),
    format('Python library directories: ~w~n', [Count]),
    
    % Validate each directory
    findall(Dir, (member(Dir, Dirs), exists_directory(Dir)), ValidDirs),
    length(ValidDirs, ValidCount),
    format('Valid directories: ~w/~w~n', [ValidCount, Count]),
    
    % Test core module access
    format('Testing core module access:~n'),
    (   catch(py_call(importlib:import_module('dict_wrapper'), _), _, fail)
    ->  format('✓ dict_wrapper accessible~n')
    ;   format('✗ dict_wrapper not accessible~n')
    ),
    
    % Test environment detector
    (   catch(py_call(importlib:import_module('environment_detector'), _), _, fail)
    ->  format('✓ environment_detector accessible~n')
    ;   format('✗ environment_detector not accessible~n')
    ).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Tutorial Runners
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Run all basic examples
run_basic_environment_examples :-
    format('~n========== BASIC ENVIRONMENT EXAMPLES ==========~n'),
    detect_current_environment,
    test_modular_setup,
    setup_adaptive_environment,
    generate_environment_config,
    format('~n========== Basic environment examples complete ==========~n').

% Run compatibility tests
run_compatibility_tests :-
    format('~n========== COMPATIBILITY TESTS ==========~n'),
    test_environment_compatibility,
    validate_environment,
    format('~n========== Compatibility tests complete ==========~n').

% Run advanced examples
run_advanced_environment_examples :-
    format('~n========== ADVANCED ENVIRONMENT EXAMPLES ==========~n'),
    create_project_venv,
    demonstrate_environment_switching,
    format('~n========== Advanced environment examples complete ==========~n').

% Run complete Chapter 2 tutorial
run_ch2_tutorial :-
    format('~n~n===== CHAPTER 2: ENVIRONMENT SETUP AND CONFIGURATION =====~n'),
    run_basic_environment_examples,
    run_compatibility_tests,
    run_advanced_environment_examples.

% Chapter-specific test predicates
test_all_ch2 :- run_ch2_tutorial.
test_basic_ch2 :- run_basic_environment_examples.
test_compatibility_ch2 :- run_compatibility_tests.
test_advanced_ch2 :- run_advanced_environment_examples.

% Initialization message
:- initialization(format('~nChapter 2 Tutorial loaded. Run ?- test_all_ch2. to see all examples.~n')).
