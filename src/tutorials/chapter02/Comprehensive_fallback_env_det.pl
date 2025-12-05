% Master environment detection with comprehensive fallbacks
janus_bridge_environment_detection :-
    format('=== JanusBridge Comprehensive Environment Detection ===~n'),
    
    % Strategy 1: Environment variables (fastest, most reliable)
    findall(env(Type, Path), env_var_detected_environment(Type, Path), EnvVarEnvs),
    
    % Strategy 2: Hardcoded known locations (reliable, common setups)
    findall(env(Type, Path), hardcoded_environment(Type, Path), HardcodedEnvs),
    
    % Strategy 3: Pure Prolog filesystem search (comprehensive, slower)
    findall(env(Type, Path), search_python_installations(Type, Path), SearchedEnvs),
    
    % Strategy 4: Python-assisted detection (most detailed, requires Python)
    (   python_available
    ->  format('Python available - using enhanced detection~n'),
        findall(env(Type, Path), python_detected_environment(Type, Path), PythonEnvs)
    ;   format('Python not available - using Prolog-only detection~n'),
        PythonEnvs = []
    ),
    
    % Combine and deduplicate
    append([EnvVarEnvs, HardcodedEnvs, SearchedEnvs, PythonEnvs], AllEnvLists),
    flatten(AllEnvLists, AllEnvs),
    sort(AllEnvs, UniqueEnvs),
    
    % Validate using Prolog-only methods first
    include(validate_environment_prolog_only, UniqueEnvs, ValidEnvs),
    
    % Report results
    length(ValidEnvs, ValidCount),
    format('Found ~w valid Python environments:~n', [ValidCount]),
    maplist(print_environment_details, ValidEnvs),
    
    % Auto-select best environment
    select_best_environment(ValidEnvs, BestEnv),
    setup_selected_environment(BestEnv).

print_environment_details(env(Type, Path)) :-
    format('  ~w: ~w~n', [Type, Path]),
    % Try to get additional details without Python
    catch(
        get_environment_details_prolog_only(env(Type, Path), Details),
        _,
        Details = 'Details unavailable'
    ),
    format('    ~w~n', [Details]).

get_environment_details_prolog_only(env(Type, Path), Details) :-
    % Extract version info from path if possible
    (   sub_atom(Path, _, _, _, 'python-3.10')
    ->  Details = 'Python 3.10'
    ;   sub_atom(Path, _, _, _, 'python-3.11')
    ->  Details = 'Python 3.11'
    ;   sub_atom(Path, _, _, _, 'Python39')
    ->  Details = 'Python 3.9'
    ;   Details = 'Version unknown'
    ).
