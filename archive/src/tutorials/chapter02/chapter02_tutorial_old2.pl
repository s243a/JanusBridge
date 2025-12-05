% chapter02_tutorial.pl - Chapter 2: Environment Setup and Configuration
% 
% This tutorial demonstrates Prolog-first environment detection followed by
% Python validation and enhancement.

:- encoding(utf8).
:- use_module(library(janus)).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section 1: Prolog-Side Environment Detection
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Example 2.1: WinPython Detection from Prolog
detect_winpython_environment :-
    format('~n=== Example 2.1: WinPython Detection from Prolog ===~n'),
    
    % Check for WinPython-specific environment variables
    (   getenv('WINPYDIRBASE', WinPyBase)
    ->  format('✓ WINPYDIRBASE found: ~w~n', [WinPyBase]),
        
        % Check other WinPython variables
        (   getenv('WINPYDIR', WinPyDir)
        ->  format('✓ WINPYDIR: ~w~n', [WinPyDir])
        ;   format('- WINPYDIR not set~n')
        ),
        
        (   getenv('WINPYVER', WinPyVer)
        ->  format('✓ WinPython Version: ~w~n', [WinPyVer])
        ;   format('- WINPYVER not set~n')
        ),
        
        (   getenv('PYTHON', PythonExe)
        ->  format('✓ Python Executable: ~w~n', [PythonExe])
        ;   format('- PYTHON executable not set~n')
        ),
        
        % Construct expected site-packages path
        atom_concat(WinPyDir, '/Lib/site-packages', SitePackages),
        (   exists_directory(SitePackages)
        ->  format('✓ Site-packages found: ~w~n', [SitePackages])
        ;   format('✗ Site-packages not found at: ~w~n', [SitePackages])
        )
        
    ;   format('✗ WinPython environment not detected~n'),
        format('  WINPYDIRBASE environment variable not found~n')
    ).

% Example 2.2: Conda Environment Detection from Prolog
detect_conda_environment :-
    format('~n=== Example 2.2: Conda Environment Detection from Prolog ===~n'),
    
    (   getenv('CONDA_PREFIX', CondaPrefix)
    ->  format('✓ Conda environment detected: ~w~n', [CondaPrefix]),
        
        % Check for conda-related variables
        (   getenv('CONDA_DEFAULT_ENV', DefaultEnv)
        ->  format('✓ Default environment: ~w~n', [DefaultEnv])
        ;   format('- Default environment not set~n')
        ),
        
        (   getenv('CONDA_PYTHON_EXE', CondaPython)
        ->  format('✓ Conda Python: ~w~n', [CondaPython])
        ;   format('- Conda Python executable not set~n')
        ),
        
        % Construct expected site-packages path
        atom_concat(CondaPrefix, '/lib/python3.10/site-packages', SitePackages),
        (   exists_directory(SitePackages)
        ->  format('✓ Conda site-packages found: ~w~n', [SitePackages])
        ;   % Try python3.11
            atom_concat(CondaPrefix, '/lib/python3.11/site-packages', SitePackages11),
            (   exists_directory(SitePackages11)
            ->  format('✓ Conda site-packages found: ~w~n', [SitePackages11])
            ;   format('✗ Conda site-packages not found~n')
            )
        )
        
    ;   format('✗ Conda environment not detected~n'),
        format('  CONDA_PREFIX environment variable not found~n')
    ).

% Example 2.3: Virtual Environment Detection from Prolog
detect_virtual_environment :-
    format('~n=== Example 2.3: Virtual Environment Detection from Prolog ===~n'),
    
    (   getenv('VIRTUAL_ENV', VirtEnv)
    ->  format('✓ Virtual environment detected: ~w~n', [VirtEnv]),
        
        % Check for virtual env structure
        atom_concat(VirtEnv, '/lib/python3.10/site-packages', SitePackages),
        (   exists_directory(SitePackages)
        ->  format('✓ Virtual env site-packages: ~w~n', [SitePackages])
        ;   % Try python3.11
            atom_concat(VirtEnv, '/lib/python3.11/site-packages', SitePackages11),
            (   exists_directory(SitePackages11)
            ->  format('✓ Virtual env site-packages: ~w~n', [SitePackages11])
            ;   format('✗ Virtual env site-packages not found~n')
            )
        ),
        
        % Check activation script
        atom_concat(VirtEnv, '/Scripts/activate.bat', ActivateScript),
        (   exists_file(ActivateScript)
        ->  format('✓ Windows activation script found~n')
        ;   atom_concat(VirtEnv, '/bin/activate', ActivateUnix),
            (   exists_file(ActivateUnix)
            ->  format('✓ Unix activation script found~n')
            ;   format('- Activation script not found~n')
            )
        )
        
    ;   format('✗ Virtual environment not detected~n'),
        format('  VIRTUAL_ENV environment variable not found~n')
    ).

% Example 2.4: Comprehensive Prolog Environment Survey
prolog_environment_survey :-
    format('~n=== Example 2.4: Comprehensive Environment Survey ===~n'),
    
    % Check all major environment types
    detect_winpython_environment,
    detect_conda_environment,
    detect_virtual_environment,
    
    % Check for Python on PATH
    format('~n--- System Python Detection ---~n'),
    (   catch(process_create(path(python), ['--version'], [stdout(pipe(Out))]), _, fail)
    ->  read_string(Out, 1000, Version),
        close(Out),
        format('✓ System Python found: ~w', [Version])
    ;   format('✗ Python not found on PATH~n')
    ).

% Example 2.5: Environment-Specific Path Construction
construct_environment_paths :-
    format('~n=== Example 2.5: Environment-Specific Path Construction ===~n'),
    
    % Try WinPython first
    (   winpython_site_packages_path(WinPyPath)
    ->  format('WinPython site-packages: ~w~n', [WinPyPath])
    ;   true
    ),
    
    % Try Conda
    (   conda_site_packages_path(CondaPath)
    ->  format('Conda site-packages: ~w~n', [CondaPath])
    ;   true
    ),
    
    % Try Virtual Environment
    (   virtual_env_site_packages_path(VirtPath)
    ->  format('Virtual env site-packages: ~w~n', [VirtPath])
    ;   true
    ).

% Helper predicates for path construction
winpython_site_packages_path(Path) :-
    getenv('WINPYDIR', WinPyDir),
    atom_concat(WinPyDir, '/Lib/site-packages', Path),
    exists_directory(Path).

conda_site_packages_path(Path) :-
    getenv('CONDA_PREFIX', CondaPrefix),
    member(Version, ['python3.10', 'python3.11', 'python3.9']),
    atom_concat(CondaPrefix, '/lib/', BaseLib),
    atom_concat(BaseLib, Version, LibVer),
    atom_concat(LibVer, '/site-packages', Path),
    exists_directory(Path),
    !.

virtual_env_site_packages_path(Path) :-
    getenv('VIRTUAL_ENV', VirtEnv),
    member(Version, ['python3.10', 'python3.11', 'python3.9']),
    atom_concat(VirtEnv, '/lib/', BaseLib),
    atom_concat(BaseLib, Version, LibVer),
    atom_concat(LibVer, '/site-packages', Path),
    exists_directory(Path),
    !.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section 2: Hybrid Prolog-Python Environment Validation
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Example 2.6: Prolog Detection + Python Validation
hybrid_environment_detection :-
    format('~n=== Example 2.6: Hybrid Environment Detection ===~n'),
    
    % Step 1: Prolog-side detection
    format('Step 1: Prolog-side environment detection~n'),
    findall(env(Type, Path), detected_environment(Type, Path), Environments),
    
    (   Environments = []
    ->  format('No environments detected from Prolog side~n')
    ;   format('Detected environments:~n'),
        maplist(print_detected_env, Environments)
    ),
    
    % Step 2: Python-side validation
    format('~nStep 2: Python validation of detected environments~n'),
    validate_detected_environments(Environments).

detected_environment(winpython, Path) :-
    winpython_site_packages_path(Path).

detected_environment(conda, Path) :-
    conda_site_packages_path(Path).

detected_environment(virtualenv, Path) :-
    virtual_env_site_packages_path(Path).

print_detected_env(env(Type, Path)) :-
    format('  ~w: ~w~n', [Type, Path]).

validate_detected_environments(Environments) :-
    (   Environments = []
    ->  format('No environments to validate~n')
    ;   maplist(validate_single_environment, Environments)
    ).

validate_single_environment(env(Type, Path)) :-
    format('Validating ~w environment...~n', [Type]),
    
    % Add path temporarily for validation
    py_add_lib_dir(Path),
    
    % Test basic functionality
    catch(
        (py_call(importlib:import_module('sys'), Sys),
         py_call(Sys:version, Version),
         format('  ✓ Python accessible: ~w~n', [Version])),
        Error,
        format('  ✗ Python validation failed: ~w~n', [Error])
    ),
    
    % Test NumPy availability (common package)
    catch(
        (py_call(importlib:import_module('numpy'), _),
         format('  ✓ NumPy available~n')),
        _,
        format('  - NumPy not available~n')
    ).

% Example 2.7: Smart Environment Setup
smart_environment_setup :-
    format('~n=== Example 2.7: Smart Environment Setup ===~n'),
    
    % Find all available environments
    findall(env(Type, Path), detected_environment(Type, Path), Environments),
    
    (   Environments = []
    ->  format('No suitable environments found~n'),
        format('Attempting fallback to system Python...~n'),
        fallback_system_setup
    ;   format('Found ~w environment(s), selecting best...~n', [length(Environments)]),
        select_best_environment(Environments, BestEnv),
        setup_selected_environment(BestEnv)
    ).

select_best_environment([env(Type, Path)], env(Type, Path)) :- !.
select_best_environment(Environments, BestEnv) :-
    % Prefer environments in this order: virtualenv, conda, winpython
    (   member(env(virtualenv, Path), Environments)
    ->  BestEnv = env(virtualenv, Path)
    ;   member(env(conda, Path), Environments)
    ->  BestEnv = env(conda, Path)
    ;   member(env(winpython, Path), Environments)
    ->  BestEnv = env(winpython, Path)
    ;   Environments = [BestEnv|_]  % Fallback to first
    ).

setup_selected_environment(env(Type, Path)) :-
    format('Setting up ~w environment from: ~w~n', [Type, Path]),
    py_add_lib_dir(Path),
    
    % Validate setup
    catch(
        (py_call(importlib:import_module('dict_wrapper'), DW),
         format('✓ JanusBridge core modules accessible~n')),
        Error,
        format('⚠ Warning: Core modules not accessible: ~w~n', [Error])
    ).

fallback_system_setup :-
    format('Setting up system Python fallback...~n'),
    % This would typically use system site-packages
    % For now, just indicate the fallback
    format('System Python setup completed~n').

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section 3: Environment-Aware Configuration
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Example 2.8: Environment-specific configuration
environment_specific_configuration :-
    format('~n=== Example 2.8: Environment-Specific Configuration ===~n'),
    
    % Configure based on detected environment
    (   getenv('WINPYDIRBASE', _)
    ->  configure_for_winpython
    ;   getenv('CONDA_PREFIX', _)
    ->  configure_for_conda
    ;   getenv('VIRTUAL_ENV', _)
    ->  configure_for_virtualenv
    ;   configure_for_system_python
    ).

configure_for_winpython :-
    format('Configuring for WinPython environment...~n'),
    getenv('WINPYDIR', WinPyDir),
    atom_concat(WinPyDir, '/Lib/site-packages', SitePackages),
    py_add_lib_dir(SitePackages),
    
    % WinPython-specific optimizations
    format('  ✓ Added WinPython site-packages~n'),
    format('  ✓ WinPython typically includes scientific packages~n').

configure_for_conda :-
    format('Configuring for Conda environment...~n'),
    getenv('CONDA_PREFIX', CondaPrefix),
    conda_site_packages_path(SitePackages),
    py_add_lib_dir(SitePackages),
    
    format('  ✓ Added Conda site-packages~n'),
    format('  ✓ Conda environment configured~n').

configure_for_virtualenv :-
    format('Configuring for Virtual Environment...~n'),
    getenv('VIRTUAL_ENV', VirtEnv),
    virtual_env_site_packages_path(SitePackages),
    py_add_lib_dir(SitePackages),
    
    format('  ✓ Added virtual env site-packages~n'),
    format('  ✓ Virtual environment isolated from system~n').

configure_for_system_python :-
    format('Configuring for System Python...~n'),
    format('  ⚠ Using system Python - package availability may vary~n').

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Tutorial Runners
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Run all Prolog-side detection examples
run_prolog_detection_examples :-
    format('~n========== PROLOG-SIDE ENVIRONMENT DETECTION ==========~n'),
    detect_winpython_environment,
    detect_conda_environment,
    detect_virtual_environment,
    prolog_environment_survey,
    construct_environment_paths,
    format('~n========== Prolog detection examples complete ==========~n').

% Run hybrid detection examples
run_hybrid_detection_examples :-
    format('~n========== HYBRID PROLOG-PYTHON DETECTION ==========~n'),
    hybrid_environment_detection,
    smart_environment_setup,
    environment_specific_configuration,
    format('~n========== Hybrid detection examples complete ==========~n').

% Run complete Chapter 2 tutorial
run_ch2_tutorial :-
    format('~n~n===== CHAPTER 2: ENVIRONMENT SETUP AND CONFIGURATION =====~n'),
    run_prolog_detection_examples,
    run_hybrid_detection_examples.

% Chapter-specific test predicates
test_all_ch2 :- run_ch2_tutorial.
test_prolog_detection_ch2 :- run_prolog_detection_examples.
test_hybrid_detection_ch2 :- run_hybrid_detection_examples.

% Initialization message
:- initialization(format('~nChapter 2 Tutorial loaded. Run ?- test_all_ch2. to see all examples.~n')).
