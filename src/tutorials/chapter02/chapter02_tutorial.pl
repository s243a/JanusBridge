% chapter02_tutorial.pl - Chapter 2: Environment Setup and Configuration
% 
% This tutorial demonstrates Prolog-first environment detection, dynamic predicates,
% configuration files, and progressive environment management patterns for JanusBridge.

:- encoding(utf8).
:- use_module(library(janus)).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section 2.A: Static Environment Patterns (Hardcoded Configurations)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Example 2.1: Basic Hardcoded Environment Setup
basic_winpython_setup :-
    format('~n=== Example 2.1: Basic Hardcoded Environment Setup ===~n'),
    % Pattern 1: Direct hardcoded path
    WinPythonPath = 'C:/WPy64-31050/python-3.10.5.amd64/lib/site-packages',
    (   exists_directory(WinPythonPath)
    ->  py_add_lib_dir(WinPythonPath),
        format('✓ WinPython configured: ~w~n', [WinPythonPath])
    ;   format('✗ WinPython path not found: ~w~n', [WinPythonPath])
    ).

% Example 2.2: Modular Environment Configuration
modular_environment_setup :-
    format('~n=== Example 2.2: Modular Environment Configuration ===~n'),
    setup_project_core_dirs,
    setup_winpython_packages,
    format('✓ Modular environment setup complete~n').

setup_project_core_dirs :-
    % Add core directory for dict_wrapper.py and other project utilities
    py_add_lib_dir('../core'),
    format('  ✓ Project core directory added~n').

setup_winpython_packages :-
    % Add WinPython packages directory
    WinPythonPath = 'C:/WPy64-31050/python-3.10.5.amd64/lib/site-packages',
    (   exists_directory(WinPythonPath)
    ->  py_add_lib_dir(WinPythonPath),
        format('  ✓ WinPython packages added~n')
    ;   format('  - WinPython not available~n')
    ).

% Example 2.3: Conditional Environment Setup Based on Context
conditional_environment_setup :-
    format('~n=== Example 2.3: Conditional Environment Setup ===~n'),
    (   current_prolog_flag(argv, Argv),
        member('-l', Argv),
        member(InitFile, Argv),
        atom_concat(_, 'init.pl', InitFile)
    ->  format('Running via init.pl - using WinPython only~n'),
        setup_winpython_packages
    ;   format('Running standalone - full setup~n'),
        setup_project_core_dirs,
        setup_winpython_packages
    ).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section 2.B: Prolog-Side Environment Detection (Environment Variables)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Example 2.4: WinPython Detection via Environment Variables
detect_winpython_environment :-
    format('~n=== Example 2.4: WinPython Detection via Environment Variables ===~n'),
    (   getenv('WINPYDIRBASE', WinPyBase)
    ->  format('✓ WINPYDIRBASE found: ~w~n', [WinPyBase]),
        check_winpython_details
    ;   format('✗ WinPython environment not detected~n'),
        format('  WINPYDIRBASE environment variable not found~n')
    ).

check_winpython_details :-
    % Check other WinPython variables
    (   getenv('WINPYDIR', WinPyDir)
    ->  format('✓ WINPYDIR: ~w~n', [WinPyDir]),
        % Construct and verify site-packages path
        atom_concat(WinPyDir, '/Lib/site-packages', SitePackages),
        (   exists_directory(SitePackages)
        ->  format('✓ Site-packages found: ~w~n', [SitePackages]),
            py_add_lib_dir(SitePackages)
        ;   format('✗ Site-packages not found at: ~w~n', [SitePackages])
        )
    ;   format('- WINPYDIR not set~n')
    ),
    
    (   getenv('WINPYVER', WinPyVer)
    ->  format('✓ WinPython Version: ~w~n', [WinPyVer])
    ;   format('- WINPYVER not set~n')
    ).

% Example 2.5: Multi-Environment Detection
detect_all_environment_types :-
    format('~n=== Example 2.5: Multi-Environment Detection ===~n'),
    detect_winpython_from_env,
    detect_conda_from_env,
    detect_virtual_env_from_env.

detect_winpython_from_env :-
    format('--- WinPython Detection ---~n'),
    (   getenv('WINPYDIR', WinPyDir),
        atom_concat(WinPyDir, '/Lib/site-packages', SitePackages),
        exists_directory(SitePackages)
    ->  format('✓ WinPython: ~w~n', [SitePackages])
    ;   format('✗ WinPython not detected~n')
    ).

detect_conda_from_env :-
    format('--- Conda Detection ---~n'),
    (   getenv('CONDA_PREFIX', CondaPrefix)
    ->  format('✓ Conda environment: ~w~n', [CondaPrefix]),
        find_conda_site_packages(CondaPrefix)
    ;   format('✗ Conda not detected~n')
    ).

find_conda_site_packages(CondaPrefix) :-
    % Try different Python versions
    member(Version, ['python3.10', 'python3.11', 'python3.9']),
    atom_concat(CondaPrefix, '/lib/', BaseLib),
    atom_concat(BaseLib, Version, LibVer),
    atom_concat(LibVer, '/site-packages', SitePackages),
    exists_directory(SitePackages),
    !,  % Cut to take first successful match
    format('  ✓ Site-packages: ~w~n', [SitePackages]).
find_conda_site_packages(_) :-
    format('  ✗ Site-packages not found~n').

detect_virtual_env_from_env :-
    format('--- Virtual Environment Detection ---~n'),
    (   getenv('VIRTUAL_ENV', VirtEnv)
    ->  format('✓ Virtual environment: ~w~n', [VirtEnv]),
        find_venv_site_packages(VirtEnv)
    ;   format('✗ Virtual environment not detected~n')
    ).

find_venv_site_packages(VirtEnv) :-
    % Try different Python versions
    member(Version, ['python3.10', 'python3.11', 'python3.9']),
    atom_concat(VirtEnv, '/lib/', BaseLib),
    atom_concat(BaseLib, Version, LibVer),
    atom_concat(LibVer, '/site-packages', SitePackages),
    exists_directory(SitePackages),
    !,
    format('  ✓ Site-packages: ~w~n', [SitePackages]).
find_venv_site_packages(_) :-
    format('  ✗ Site-packages not found~n').

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section 2.C: Dynamic Predicates and Environment Caching
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Dynamic predicate declarations
:- dynamic environment_path_pattern/3.
:- dynamic detected_environment_cache/3.
:- dynamic configured_environment/6.

% Example 2.6: Environment Path Patterns
setup_environment_patterns :-
    format('~n=== Example 2.6: Environment Path Patterns ===~n'),
    
    % Clear existing patterns
    retractall(environment_path_pattern(_, _, _)),
    
    % Define path patterns
    assertz(environment_path_pattern(winpython, 'WINPYDIR', '/Lib/site-packages')),
    assertz(environment_path_pattern(conda, 'CONDA_PREFIX', '/lib/python3.10/site-packages')),
    assertz(environment_path_pattern(virtualenv, 'VIRTUAL_ENV', '/lib/python3.10/site-packages')),
    
    % List patterns
    format('Configured environment patterns:~n'),
    environment_path_pattern(Type, EnvVar, PathSuffix),
    format('  ~w: ~w + ~w~n', [Type, EnvVar, PathSuffix]),
    fail.
setup_environment_patterns.

% Example 2.7: Dynamic Environment Detection with Caching
detect_and_cache_environments :-
    format('~n=== Example 2.7: Dynamic Environment Detection with Caching ===~n'),
    
    % Clear old cache
    retractall(detected_environment_cache(_, _, _)),
    
    % Detect all available environments
    forall(
        environment_path_pattern(Type, _, _),
        ignore(detect_and_cache_single_environment(Type))
    ),
    
    % Report cached results
    format('~nCached environments:~n'),
    detected_environment_cache(Type, Path, Timestamp),
    format('  ~w: ~w (cached at ~w)~n', [Type, Path, Timestamp]),
    fail.
detect_and_cache_environments.

detect_and_cache_single_environment(Type) :-
    % Check if already cached
    detected_environment_cache(Type, _, _),
    !.  % Cut to prevent re-detection

detect_and_cache_single_environment(Type) :-
    % Detect using pattern
    environment_path_pattern(Type, EnvVar, PathSuffix),
    getenv(EnvVar, BaseDir),
    atom_concat(BaseDir, PathSuffix, Path),
    exists_directory(Path),
    
    % Cache the result
    get_time(Timestamp),
    assertz(detected_environment_cache(Type, Path, Timestamp)),
    format('Cached ~w environment: ~w~n', [Type, Path]).

% Example 2.8: Using Cached Environments
use_cached_environments :-
    format('~n=== Example 2.8: Using Cached Environments ===~n'),
    
    % Ensure environments are detected
    detect_and_cache_environments,
    
    % Collect cached environments
    findall(env(Type, Path), 
            detected_environment_cache(Type, Path, _), 
            Environments),
    
    length(Environments, Count),
    format('Found ~w cached environments~n', [Count]),
    
    % Apply environments
    maplist(apply_environment, Environments).

apply_environment(env(Type, Path)) :-
    py_add_lib_dir(Path),
    format('✓ Applied ~w environment: ~w~n', [Type, Path]).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section 2.D: Configuration File Approach
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Example 2.9: Loading Environment Configuration from JSON
load_environment_config_demo :-
    format('~n=== Example 2.9: Configuration File Demo ===~n'),
    
    % First, generate a sample configuration
    generate_sample_config,
    
    % Then load and use it
    load_environment_config('chapter02_config.json').

generate_sample_config :-
    format('Generating sample configuration file...~n'),
    
    % Create sample configuration using simple JSON string
    JSONContent = '{
  "environments": [
    {
      "type": "winpython",
      "name": "WinPython 3.10.5",
      "path": "C:/WPy64-31050/python-3.10.5.amd64/lib/site-packages",
      "priority": 10,
      "active": true
    },
    {
      "type": "conda", 
      "name": "miniconda-base",
      "path": "C:/Users/User/miniconda3/lib/python3.10/site-packages",
      "priority": 8,
      "active": true
    },
    {
      "type": "virtualenv",
      "name": "project-venv", 
      "path": "C:/Projects/myapp/venv/lib/python3.10/site-packages",
      "priority": 12,
      "active": false
    }
  ],
  "default_type": "winpython",
  "last_updated": "2025-06-27T19:56:00Z"
}',
    
    catch(
        (% Write JSON string directly to file
         open('chapter02_config.json', write, Stream),
         write(Stream, JSONContent),
         close(Stream),
         format('✓ Sample configuration written to chapter02_config.json~n')),
        Error,
        format('Error creating config: ~w~n', [Error])
    ).

load_environment_config(ConfigFile) :-
    format('Loading configuration from ~w...~n', [ConfigFile]),
    
    catch(
        (% Read JSON configuration using Prolog then parse with Python
         py_call(importlib:import_module('json'), JSON),
         
         % Read file content with Prolog
         open(ConfigFile, read, Stream),
         read_string(Stream, _, JSONString),
         close(Stream),
         
         % Parse JSON string with Python - this returns a Prolog dictionary
         py_call(JSON:loads(JSONString), Config),
         
         % Clear existing configuration
         retractall(configured_environment(_, _, _, _, _, _)),
         
         % Access environments using Prolog dictionary syntax (not py_call!)
         Environments = Config.get('environments'),
         process_config_environments(Environments),
         
         format('✓ Configuration loaded successfully~n')),
        Error,
        format('✗ Failed to load configuration: ~w~n', [Error])
    ).

process_config_environments([]).
process_config_environments([EnvDict|Rest]) :-
    % Extract environment details using Prolog dictionary syntax
    Type = EnvDict.get('type'),
    Name = EnvDict.get('name'),
    Path = EnvDict.get('path'),
    Priority = EnvDict.get('priority'),
    Active = EnvDict.get('active'),
    
    % Store as dynamic fact
    assertz(configured_environment(Type, Name, Path, Priority, [], Active)),
    format('  ✓ Configured ~w: ~w~n', [Name, Type]),
    
    process_config_environments(Rest).

% Example 2.10: Using Configured Environments
setup_configured_environments :-
    format('~n=== Example 2.10: Using Configured Environments ===~n'),
    
    % Find active environments, sorted by priority
    findall(priority(Priority, Type, Name, Path),
            configured_environment(Type, Name, Path, Priority, _, true),
            ActiveEnvs),
    sort(ActiveEnvs, SortedEnvs),
    reverse(SortedEnvs, HighestPriorityFirst),
    
    format('Configuring environments by priority:~n'),
    maplist(configure_environment, HighestPriorityFirst).

configure_environment(priority(Priority, Type, Name, Path)) :-
    format('  ~w (~w, priority ~w): ', [Name, Type, Priority]),
    (   exists_directory(Path)
    ->  py_add_lib_dir(Path),
        format('✓ configured~n')
    ;   format('✗ path not found~n')
    ).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section 2.E: Hybrid Prolog-Python Environment Validation
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Example 2.11: Prolog Detection + Python Validation
hybrid_environment_detection :-
    format('~n=== Example 2.11: Hybrid Prolog-Python Detection ===~n'),
    
    % Step 1: Prolog-side detection
    format('Step 1: Prolog-side environment detection~n'),
    findall(env(Type, Path), prolog_detected_environment(Type, Path), Environments),
    
    (   Environments = []
    ->  format('No environments detected from Prolog side~n')
    ;   length(Environments, Count),
        format('Detected ~w environments:~n', [Count]),
        maplist(print_detected_env, Environments)
    ),
    
    % Step 2: Python-side validation
    format('~nStep 2: Python validation of detected environments~n'),
    validate_detected_environments(Environments).

prolog_detected_environment(winpython, Path) :-
    getenv('WINPYDIR', WinPyDir),
    atom_concat(WinPyDir, '/Lib/site-packages', Path),
    exists_directory(Path).

prolog_detected_environment(conda, Path) :-
    getenv('CONDA_PREFIX', CondaPrefix),
    member(Version, ['python3.10', 'python3.11', 'python3.9']),
    atom_concat(CondaPrefix, '/lib/', BaseLib),
    atom_concat(BaseLib, Version, LibVer),
    atom_concat(LibVer, '/site-packages', Path),
    exists_directory(Path),
    !.

prolog_detected_environment(virtualenv, Path) :-
    getenv('VIRTUAL_ENV', VirtEnv),
    member(Version, ['python3.10', 'python3.11', 'python3.9']),
    atom_concat(VirtEnv, '/lib/', BaseLib),
    atom_concat(BaseLib, Version, LibVer),
    atom_concat(LibVer, '/site-packages', Path),
    exists_directory(Path),
    !.

print_detected_env(env(Type, Path)) :-
    format('  ~w: ~w~n', [Type, Path]).

validate_detected_environments([]).
validate_detected_environments([env(Type, Path)|Rest]) :-
    format('Validating ~w environment...~n', [Type]),
    validate_single_environment(Type, Path),
    validate_detected_environments(Rest).

validate_single_environment(_Type, Path) :-
    % Add path temporarily for validation
    py_add_lib_dir(Path),
    
    % Test basic Python functionality
    catch(
        (py_call(importlib:import_module('sys'), Sys),
         py_call(Sys:version, Version),
         format('  ✓ Python accessible: ~w~n', [Version])),
        Error,
        format('  ✗ Python validation failed: ~w~n', [Error])
    ),
    
    % Test common package availability
    test_package_availability(Path).

test_package_availability(_Path) :-
    % Test NumPy availability
    catch(
        (py_call(importlib:import_module('numpy'), _),
         format('  ✓ NumPy available~n')),
        _,
        format('  - NumPy not available~n')
    ),
    
    % Test dict_wrapper availability (our core module)
    catch(
        (py_call(importlib:import_module('dict_wrapper'), _),
         format('  ✓ dict_wrapper accessible~n')),
        Error,
        format('  - dict_wrapper not accessible: ~w~n', [Error])
    ).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section 2.F: Smart Environment Selection and Setup
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Example 2.12: Smart Environment Selection
smart_environment_setup :-
    format('~n=== Example 2.12: Smart Environment Selection ===~n'),
    
    % Find all available environments
    findall(env(Type, Path), prolog_detected_environment(Type, Path), Environments),
    
    (   Environments = []
    ->  format('No suitable environments found~n'),
        format('Attempting fallback to system Python...~n'),
        fallback_system_setup
    ;   length(Environments, Count),
        format('Found ~w environment(s), selecting best...~n', [Count]),
        select_best_environment(Environments, BestEnv),
        setup_selected_environment(BestEnv)
    ).

select_best_environment([env(Type, Path)], env(Type, Path)) :- !.
select_best_environment(Environments, BestEnv) :-
    % Prefer environments in this order: virtualenv, conda, winpython
    (   member(env(virtualenv, Path), Environments)
    ->  BestEnv = env(virtualenv, Path),
        format('Selected virtual environment (highest priority)~n')
    ;   member(env(conda, Path), Environments)
    ->  BestEnv = env(conda, Path),
        format('Selected Conda environment~n')
    ;   member(env(winpython, Path), Environments)
    ->  BestEnv = env(winpython, Path),
        format('Selected WinPython environment~n')
    ;   Environments = [BestEnv|_],  % Fallback to first
        format('Using first available environment~n')
    ).

setup_selected_environment(env(Type, Path)) :-
    format('Setting up ~w environment from: ~w~n', [Type, Path]),
    py_add_lib_dir(Path),
    
    % Validate setup
    catch(
        (py_call(importlib:import_module('dict_wrapper'), _),
         format('✓ JanusBridge core modules accessible~n')),
        Error,
        format('⚠ Warning: Core modules not accessible: ~w~n', [Error])
    ).

fallback_system_setup :-
    format('Setting up system Python fallback...~n'),
    % This would typically try to find system site-packages
    catch(
        (py_call(importlib:import_module('site'), Site),
         py_call(Site:getsitepackages(), SitePackages),
         member(SitePath, SitePackages),
         py_add_lib_dir(SitePath),
         format('✓ System Python configured: ~w~n', [SitePath])),
        Error,
        format('✗ System Python setup failed: ~w~n', [Error])
    ).

% Example 2.13: Comprehensive Environment Report
generate_environment_report :-
    format('~n=== Example 2.13: Comprehensive Environment Report ===~n'),
    
    % Detect all environments
    detect_and_cache_environments,
    
    % Generate report
    format('=== ENVIRONMENT DETECTION REPORT ===~n'),
    format('Timestamp: '), get_time(Time), format_time(atom(TimeStr), '%Y-%m-%d %H:%M:%S', Time), format('~w~n', [TimeStr]),
    
    % Report cached environments
    findall(detected_environment_cache(Type, Path, Timestamp), 
            detected_environment_cache(Type, Path, Timestamp), 
            CachedEnvs),
    length(CachedEnvs, CachedCount),
    format('~nCached Environments: ~w~n', [CachedCount]),
    maplist(report_cached_env, CachedEnvs),
    
    % Report configured environments
    findall(configured_environment(Type, Name, Path, Priority, Packages, Active),
            configured_environment(Type, Name, Path, Priority, Packages, Active),
            ConfiguredEnvs),
    length(ConfiguredEnvs, ConfiguredCount),
    format('~nConfigured Environments: ~w~n', [ConfiguredCount]),
    maplist(report_configured_env, ConfiguredEnvs),
    
    % Report current Python library directories
    py_lib_dirs(LibDirs),
    length(LibDirs, LibDirCount),
    format('~nCurrent Python Library Directories: ~w~n', [LibDirCount]),
    maplist(report_lib_dir, LibDirs).

report_cached_env(detected_environment_cache(Type, Path, Timestamp)) :-
    format('  ~w: ~w (cached: ~w)~n', [Type, Path, Timestamp]).

report_configured_env(configured_environment(Type, Name, Path, Priority, _, Active)) :-
    format('  ~w (~w): ~w [Priority: ~w, Active: ~w]~n', [Type, Name, Path, Priority, Active]).

report_lib_dir(Dir) :-
    format('  ~w~n', [Dir]).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section 2.G: Virtual Environment Management
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

get_venv_site_packages(VenvPath, SitePackages) :-
    % Construct site-packages path for the virtual environment
    py_call(importlib:import_module('os'), OS),
    py_call(OS:name, OSName),
    (   OSName = 'nt'  % Windows
    ->  atom_concat(VenvPath, '/Lib/site-packages', SitePackages)
    ;   atom_concat(VenvPath, '/lib/python3.10/site-packages', SitePackages)  % Unix-like
    ).

% Example 2.14: Detecting Existing Virtual Environments
detect_existing_virtual_environments :-
    format('~n=== Example 2.14: Detecting Existing Virtual Environments ===~n'),
    
    % Method 1: Check current VIRTUAL_ENV environment variable
    check_active_virtual_env,
    
    % Method 2: Search common virtual environment locations
    find_local_virtual_environments,
    
    % Method 3: Use configured virtual environments
    check_configured_virtual_environments.

check_active_virtual_env :-
    format('--- Checking Active Virtual Environment ---~n'),
    (   getenv('VIRTUAL_ENV', VirtEnv)
    ->  format('✓ Active virtual environment: ~w~n', [VirtEnv]),
        validate_virtual_environment_structure(VirtEnv)
    ;   format('- No VIRTUAL_ENV environment variable set~n')
    ).

find_local_virtual_environments :-
    format('--- Searching Local Directories ---~n'),
    findall(VenvDir, detect_local_venv(VenvDir), VenvDirs),
    (   VenvDirs = []
    ->  format('- No local virtual environments found~n')
    ;   format('Found ~w local virtual environment(s):~n', [length(VenvDirs)]),
        maplist(report_found_venv, VenvDirs)
    ).

detect_local_venv(VenvDir) :-
    member(VenvDir, ['./venv', './env', './.venv', './my_venv', './chapter02_venv']),
    exists_directory(VenvDir),
    validate_virtual_environment_structure(VenvDir).

report_found_venv(VenvDir) :-
    format('  ✓ ~w~n', [VenvDir]).

check_configured_virtual_environments :-
    format('--- Checking Configured Virtual Environments ---~n'),
    findall(VenvPath, configured_environment(virtualenv, _, VenvPath, _, _, true), ConfiguredVenvs),
    (   ConfiguredVenvs = []
    ->  format('- No configured virtual environments~n')
    ;   format('Found ~w configured virtual environment(s):~n', [length(ConfiguredVenvs)]),
        maplist(report_configured_venv, ConfiguredVenvs)
    ).

report_configured_venv(VenvPath) :-
    format('  ✓ ~w~n', [VenvPath]).


% Example 2.15: Using Existing Virtual Environments
use_existing_virtual_environment :-
    format('~n=== Example 2.15: Using Existing Virtual Environments ===~n'),
    
    % Find all available virtual environments
    findall(VenvPath, detect_available_venv(VenvPath), VenvPaths),
    
    (   VenvPaths = []
    ->  format('No virtual environments available.~n'),
        format('To create one externally:~n'),
        format('  python -m venv my_venv~n'),
        format('  my_venv\\Scripts\\activate  # Windows~n'),
        format('  pip install numpy scipy~n')
    ;   format('Found ~w virtual environment(s), testing integration:~n', [length(VenvPaths)]),
        maplist(configure_and_test_venv, VenvPaths)
    ).

detect_available_venv(VenvPath) :-
    % Check active virtual environment
    (   getenv('VIRTUAL_ENV', VenvPath)
    ;   % Check local directories
        member(VenvPath, ['./venv', './env', './.venv', './my_venv', './chapter02_venv']),
        exists_directory(VenvPath)
    ),
    validate_virtual_environment_structure(VenvPath).

configure_and_test_venv(VenvPath) :-
    format('~nConfiguring virtual environment: ~w~n', [VenvPath]),
    
    % Get site-packages path
    get_venv_site_packages(VenvPath, SitePackages),
    format('  Site-packages: ~w~n', [SitePackages]),
    
    % Add to Python path for embedded Python
    py_add_lib_dir(SitePackages),
    format('  ✓ Added to embedded Python path~n'),
    
    % Test package availability
    test_venv_packages(VenvPath).

test_venv_packages(VenvPath) :-
    format('  Testing packages in ~w:~n', [VenvPath]),
    
    % Test common packages
    test_venv_package('sys'),        % Always available
    test_venv_package('numpy'),      % Might be in virtual environment  
    test_venv_package('scipy'),      % Might be in virtual environment
    test_venv_package('dict_wrapper'). % Our custom module

test_venv_package(PackageName) :-
    catch(
        (py_call(importlib:import_module(PackageName), _),
         format('    ✓ ~w available~n', [PackageName])),
        _Error,
        format('    - ~w not available~n', [PackageName])
    ).

% Example 2.16: Virtual Environment Integration Testing
test_virtual_environment_integration :-
    format('~n=== Example 2.16: Virtual Environment Integration Testing ===~n'),
    
    % Find all available virtual environments
    findall(VenvPath, detect_available_venv(VenvPath), VenvPaths),
    
    (   VenvPaths = []
    ->  format('No virtual environments available for testing~n'),
        format('~nTo test virtual environment integration:~n'),
        format('1. Create a virtual environment externally:~n'),
        format('   python -m venv test_venv~n'),
        format('2. Activate and install packages:~n'),
        format('   test_venv\\Scripts\\activate  # Windows~n'),
        format('   pip install numpy scipy~n'),
        format('3. Run this test again~n')
    ;   format('Testing integration with ~w virtual environment(s)~n', [length(VenvPaths)]),
        test_integration_with_current_paths,
        maplist(test_single_venv_integration, VenvPaths),
        test_integration_priority
    ).

test_integration_with_current_paths :-
    format('~n--- Current Python Path Integration ---~n'),
    py_lib_dirs(CurrentDirs),
    length(CurrentDirs, Count),
    format('Current Python library directories: ~w~n', [Count]),
    
    % Test if we can access packages from current configuration
    test_current_integration.

test_current_integration :-
    format('Testing current package availability:~n'),
    test_venv_package('numpy'),
    test_venv_package('scipy'),
    test_venv_package('dict_wrapper'),
    test_venv_package('polynomial_ops').

test_single_venv_integration(VenvPath) :-
    format('~n--- Testing Virtual Environment: ~w ---~n', [VenvPath]),
    
    % Temporarily add virtual environment to path
    get_venv_site_packages(VenvPath, SitePackages),
    
    % Store current path state
    py_lib_dirs(OriginalDirs),
    
    % Add virtual environment path
    py_add_lib_dir(SitePackages),
    format('Added to Python path: ~w~n', [SitePackages]),
    
    % Test packages with virtual environment in path
    test_with_venv_integration(VenvPath),
    
    % Note: We don't remove from path as py_add_lib_dir is cumulative
    format('Virtual environment path remains active~n').

test_with_venv_integration(VenvPath) :-
    format('Testing packages with ~w in path:~n', [VenvPath]),
    
    % Test that our core integration still works
    catch(
        (py_call(importlib:import_module('dict_wrapper'), DW),
         py_call(DW:'DictWrapper'(venv_test=VenvPath), TestDict),
         py_call(TestDict:get('venv_test'), Value),
         format('  ✓ dict_wrapper integration: ~w~n', [Value])),
        Error,
        format('  ✗ dict_wrapper integration failed: ~w~n', [Error])
    ),
    
    % Test numerical computing
    catch(
        (py_call(importlib:import_module('numpy'), NP),
         py_call(NP:array([1,2,3]), Array),
         py_call(NP:sum(Array), Sum),
         format('  ✓ NumPy integration working~n')),
        Error,
        format('  ✗ NumPy integration failed: ~w~n', [Error])
    ).

test_integration_priority :-
    format('~n--- Integration Priority Testing ---~n'),
    format('Testing package source priority with multiple environments:~n'),
    
    % Show current library directory order
    py_lib_dirs(Dirs),
    format('Package search order (~w directories):~n', [length(Dirs)]),
    findall(Dir, (member(Dir, Dirs), format('  ~w~n', [Dir])), _),
    
    % Test which environment provides key packages
    test_package_source_priority.

test_package_source_priority :-
    format('Identifying package sources:~n'),
    
    % Try to determine where key packages come from
    test_package_source('numpy'),
    test_package_source('scipy'),
    test_package_source('dict_wrapper').

test_package_source(PackageName) :-
    catch(
        (py_call(importlib:import_module(PackageName), Module),
         % Try to get module file location if possible
         catch(
             (py_call(getattr(Module, '__file__'), File),
              format('  ~w: ~w~n', [PackageName, File])),
             _,
             format('  ~w: available (location not accessible)~n', [PackageName])
         )),
        _Error,
        format('  ~w: not available~n', [PackageName])
    ).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Tutorial Runners and Test Predicates
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Run basic environment patterns
run_basic_environment_examples :-
    format('~n========== BASIC ENVIRONMENT PATTERNS ==========~n'),
    basic_winpython_setup,
    modular_environment_setup,
    conditional_environment_setup,
    format('~n========== Basic patterns complete ==========~n').

% Run environment detection examples
run_environment_detection_examples :-
    format('~n========== ENVIRONMENT DETECTION PATTERNS ==========~n'),
    setup_environment_patterns,
    detect_winpython_environment,
    detect_all_environment_types,
    detect_and_cache_environments,
    use_cached_environments,
    format('~n========== Detection patterns complete ==========~n').

% Run configuration examples
run_configuration_examples :-
    format('~n========== CONFIGURATION FILE PATTERNS ==========~n'),
    load_environment_config_demo,
    setup_configured_environments,
    format('~n========== Configuration patterns complete ==========~n').

% Run hybrid detection examples
run_hybrid_detection_examples :-
    format('~n========== HYBRID DETECTION PATTERNS ==========~n'),
    hybrid_environment_detection,
    smart_environment_setup,
    generate_environment_report,
    format('~n========== Hybrid detection complete ==========~n').

% Run complete Chapter 2 tutorial
run_ch2_tutorial :-
    format('~n~n===== CHAPTER 2: ENVIRONMENT SETUP AND CONFIGURATION =====~n'),
    run_basic_environment_examples,
    run_environment_detection_examples,
    run_configuration_examples,
    run_hybrid_detection_examples,
    run_virtual_environment_examples.

% Chapter-specific test predicates
test_all_ch2 :- run_ch2_tutorial.
test_basic_ch2 :- run_basic_environment_examples.
test_detection_ch2 :- run_environment_detection_examples.
test_config_ch2 :- run_configuration_examples.
test_hybrid_ch2 :- run_hybrid_detection_examples.
test_venv_ch2 :- run_virtual_environment_examples.

% Individual example tests
test_patterns_ch2 :- setup_environment_patterns.
test_caching_ch2 :- detect_and_cache_environments.
test_smart_setup_ch2 :- smart_environment_setup.
test_report_ch2 :- generate_environment_report.

% Virtual environment specific tests

detect_existing_venvs_ch2 :- detect_existing_virtual_environments.
use_existing_venv_ch2 :- use_existing_virtual_environment.
test_venv_integration_ch2 :- test_virtual_environment_integration.

run_virtual_environment_examples :-
    format('~n========== WORKING WITH EXISTING VIRTUAL ENVIRONMENTS ==========~n'),
    detect_existing_virtual_environments,
    use_existing_virtual_environment,
    test_virtual_environment_integration,
    format('~n========== Virtual environment integration complete ==========~n').

% Quick validation tests
validate_environment_setup :-
    format('~n=== Quick Environment Validation ===~n'),
    
    % Test if any Python environment is accessible
    catch(
        (py_call(importlib:import_module('sys'), Sys),
         py_call(Sys:version, Version),
         format('✓ Python accessible: ~w~n', [Version])),
        Error,
        format('✗ Python not accessible: ~w~n', [Error])
    ),
    
    % Test if dict_wrapper is accessible
    catch(
        (py_call(importlib:import_module('dict_wrapper'), _),
         format('✓ dict_wrapper accessible~n')),
        Error,
        format('✗ dict_wrapper not accessible: ~w~n', [Error])
    ).

% Test just the configuration functionality
test_config_simple :-
    format('~n=== Configuration File Integration Issues ===~n'),
    
    % Parse JSON successfully
    py_call(importlib:import_module('json'), JSON),
    py_call(JSON:loads('{"test": "value", "number": 42}'), ParsedData),
    format('JSON parsed: ~w~n', [ParsedData]),
    
    % Method 1: Prolog dictionary access (works)
    format('~n--- Prolog Dictionary Access (Works) ---~n'),
    TestValue = ParsedData.get('test'),
    NumberValue = ParsedData.get('number'),
    format('Test value: ~w~n', [TestValue]),
    format('Number value: ~w~n', [NumberValue]),
    
    % Method 2: Try Python method calls (fails)
    format('~n--- Python Method Calls (Fails) ---~n'),
    catch(
        (py_call(ParsedData:update({'new_key': 'new_value'}), _),
         format('✓ Python update succeeded~n')),
        Error,
        format('✗ Python update failed (expected): ~w~n', [Error])
    ),
    
    % Explanation
    format('~n--- Analysis ---~n'),
    format('ParsedData is a Prolog dictionary representation~n'),
    format('You can READ with Prolog syntax: ParsedData.get(key)~n'),
    format('You CANNOT call Python methods: ParsedData:update(...)~n'),
    format('~nThis limitation will be addressed in Chapter 3.~n'),
    format('~nvia dict_wrapper.call_and_wrap(func, *args, **kwargs)~n~n',[]).

% Manual JSON file creation test
test_manual_config :-
    format('~n=== Manual Configuration Test ===~n'),
    
    % Create configuration manually
    open('simple_config.json', write, Stream),
    write(Stream, '{"environments": [{"type": "test", "name": "TestEnv", "priority": 1}]}'),
    close(Stream),
    
    % Try to load it
    open('simple_config.json', read, ReadStream),
    read_string(ReadStream, _, Content),
    close(ReadStream),
    
    py_call(importlib:import_module('json'), JSON),
    py_call(JSON:loads(Content), Config),
    format('Config: ~w~n', [Config]),
    
    % CORRECT: Access using Prolog dictionary syntax
    Envs = Config.get('environments'),
    format('Environments (Prolog access): ~w~n', [Envs]),
    
    % Show individual environment access
    [FirstEnv|_] = Envs,
    EnvType = FirstEnv.get('type'),
    EnvName = FirstEnv.get('name'),
    format('First environment: ~w (~w)~n', [EnvName, EnvType]).

% Test Python executable detection
test_python_executable :-
    format('~n=== Python Executable Detection ===~n'),
    
    % What does sys.executable return?
    py_call(importlib:import_module('sys'), Sys),
    py_call(Sys:executable, PythonExe),
    format('sys.executable returns: ~w~n', [PythonExe]),
    
    % Is this actually a Python executable?
    (   atom_concat(_, 'python.exe', PythonExe)
    ->  format('✓ Looks like a Python executable~n')
    ;   atom_concat(_, 'python', PythonExe)
    ->  format('✓ Looks like a Python executable (Unix)~n')  
    ;   format('✗ Does NOT look like a Python executable!~n'),
        format('This is likely the problem with virtual environment creation~n')
    ),
    
    % Try to run python --version with this executable
    catch(
        (py_call(importlib:import_module('subprocess'), Subprocess),
         py_call(Subprocess:run([PythonExe, '--version'], _{capture_output: true, text: true}), Result),
         py_call(Result:stdout, Output),
         format('Version check output: ~w~n', [Output])),
        Error,
        format('Version check failed: ~w~n', [Error])
    ).

% Initialization message
:- initialization(format('~nChapter 2 Tutorial loaded. Key commands:~n')).
:- initialization(format('  ?- test_all_ch2.           % Run complete tutorial~n')).
:- initialization(format('  ?- test_basic_ch2.         % Basic patterns only~n')).
:- initialization(format('  ?- test_detection_ch2.     % Detection patterns~n')).
:- initialization(format('  ?- test_config_ch2.        % Configuration files~n')).
:- initialization(format('  ?- test_hybrid_ch2.        % Hybrid detection~n')).
:- initialization(format('  ?- test_venv_ch2.          % Virtual environments~n')).
:- initialization(format('  ?- validate_environment_setup. % Quick validation~n')).
:- initialization(format('~nDiagnostic commands:~n')).
:- initialization(format('  ?- test_config_simple.     % JSON handling explanation~n')).
:- initialization(format('  ?- test_manual_config.     % Configuration test~n')).
:- initialization(format('  ?- test_python_executable. % Diagnose venv issues~n')).