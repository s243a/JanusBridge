% Enhanced environment detection with fallback tiers
robust_environment_detection :-
    format('=== Robust Environment Detection with Fallbacks ===~n'),
    
    % Tier 1: Environment variable detection (pure Prolog)
    findall(env(Type, Path), env_var_detected_environment(Type, Path), EnvVarEnvironments),
    
    % Tier 2: Hardcoded fallbacks (pure Prolog)
    findall(env(Type, Path), hardcoded_environment(Type, Path), HardcodedEnvironments),
    
    % Tier 3: Python-assisted detection (if Python available)
    (   python_available
    ->  findall(env(Type, Path), python_detected_environment(Type, Path), PythonEnvironments)
    ;   PythonEnvironments = []
    ),
    
    % Combine all detected environments
    append(EnvVarEnvironments, HardcodedEnvironments, BasicEnvironments),
    append(BasicEnvironments, PythonEnvironments, AllEnvironments),
    
    % Remove duplicates and report
    sort(AllEnvironments, UniqueEnvironments),
    report_detected_environments(UniqueEnvironments).

% Pure Prolog environment variable detection
env_var_detected_environment(winpython, SitePackages) :-
    getenv('WINPYDIR', WinPyDir),
    atom_concat(WinPyDir, '/Lib/site-packages', SitePackages),
    exists_directory(SitePackages).

env_var_detected_environment(conda, SitePackages) :-
    getenv('CONDA_PREFIX', CondaPrefix),
    member(Version, ['python3.10', 'python3.11', 'python3.9']),
    atom_concat(CondaPrefix, '/lib/', BaseLib),
    atom_concat(BaseLib, Version, LibVer),
    atom_concat(LibVer, '/site-packages', SitePackages),
    exists_directory(SitePackages).

env_var_detected_environment(virtualenv, SitePackages) :-
    getenv('VIRTUAL_ENV', VirtEnv),
    member(Version, ['python3.10', 'python3.11', 'python3.9']),
    atom_concat(VirtEnv, '/lib/', BaseLib),
    atom_concat(BaseLib, Version, LibVer),
    atom_concat(LibVer, '/site-packages', SitePackages),
    exists_directory(SitePackages).

% Check if Python is available for advanced detection
python_available :-
    catch(
        (process_create(path(python), ['--version'], [stdout(pipe(Out))]),
         close(Out)),
        _,
        fail
    ).
