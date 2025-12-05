% Pure Prolog environment search (no Python required)
pure_prolog_environment_search :-
    format('=== Pure Prolog Environment Search ===~n'),
    
    % Search common Python installation patterns
    findall(env(Type, Path), search_python_installations(Type, Path), Environments),
    
    % Test each environment using file system checks only
    include(validate_environment_prolog_only, Environments, ValidEnvironments),
    
    format('Found ~w valid Python environments~n', [length(ValidEnvironments)]),
    maplist(print_environment, ValidEnvironments).

% Search for Python installations using common patterns
search_python_installations(Type, Path) :-
    python_search_pattern(Type, Pattern),
    expand_file_name(Pattern, Matches),
    member(Match, Matches),
    construct_site_packages_path(Type, Match, Path),
    exists_directory(Path).

% Common Python installation patterns
python_search_pattern(winpython, 'C:/WPy*/python-*/lib/site-packages').
python_search_pattern(winpython, 'D:/WinPython/WPy*/python-*/lib/site-packages').
python_search_pattern(system_python, 'C:/Python*/Lib/site-packages').
python_search_pattern(system_python, 'C:/Program Files/Python*/Lib/site-packages').

% User profile based searches
python_search_pattern(conda, UserCondaPattern) :-
    getenv('USERPROFILE', UserProfile),
    atom_concat(UserProfile, '/anaconda*/lib/python*/site-packages', UserCondaPattern).

python_search_pattern(conda, UserMinicondaPattern) :-
    getenv('USERPROFILE', UserProfile),
    atom_concat(UserProfile, '/miniconda*/lib/python*/site-packages', UserMinicondaPattern).

% Construct site-packages path from installation root
construct_site_packages_path(winpython, Match, Match).  % Already points to site-packages
construct_site_packages_path(system_python, Match, Match).  % Already points to site-packages
construct_site_packages_path(conda, Match, Match).  % Already points to site-packages

% Validate environment using only Prolog file system operations
validate_environment_prolog_only(env(Type, Path)) :-
    exists_directory(Path),
    % Check for key Python files that indicate a working installation
    python_installation_markers(Type, Path, Markers),
    maplist(check_marker_exists(Path), Markers).

% Key files that indicate a working Python installation
python_installation_markers(winpython, Path, ['numpy', 'scipy']) :-
    % WinPython typically comes with scientific packages
    true.

python_installation_markers(system_python, Path, ['os.py', 'sys.py']) :-
    % Check for standard library files
    true.

python_installation_markers(conda, Path, ['numpy', 'conda']) :-
    % Conda environments typically have conda and numpy
    true.

python_installation_markers(virtualenv, Path, []) :-
    % Virtual environments might be minimal
    true.

check_marker_exists(SitePackagesPath, Marker) :-
    atom_concat(SitePackagesPath, '/', BasePath),
    atom_concat(BasePath, Marker, MarkerPath),
    (   exists_directory(MarkerPath)  % Package directory
    ;   atom_concat(MarkerPath, '.py', PyFile),
        exists_file(PyFile)  % Python file
    ).
