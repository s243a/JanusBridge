% Hardcoded fallback environments (no Python required)
hardcoded_environment(winpython, 'C:/WPy64-31050/python-3.10.5.amd64/lib/site-packages') :-
    exists_directory('C:/WPy64-31050/python-3.10.5.amd64/lib/site-packages').

hardcoded_environment(winpython, 'C:/WPy64-31130/python-3.11.3.amd64/lib/site-packages') :-
    exists_directory('C:/WPy64-31130/python-3.11.3.amd64/lib/site-packages').

hardcoded_environment(winpython, 'D:/WinPython/WPy64-31050/python-3.10.5.amd64/lib/site-packages') :-
    exists_directory('D:/WinPython/WPy64-31050/python-3.10.5.amd64/lib/site-packages').

hardcoded_environment(system_python, 'C:/Python39/Lib/site-packages') :-
    exists_directory('C:/Python39/Lib/site-packages').

hardcoded_environment(system_python, 'C:/Python310/Lib/site-packages') :-
    exists_directory('C:/Python310/Lib/site-packages').

% Anaconda/Miniconda common locations
hardcoded_environment(conda, Path) :-
    getenv('USERPROFILE', UserProfile),
    atom_concat(UserProfile, '/anaconda3/lib/python3.10/site-packages', Path),
    exists_directory(Path).

hardcoded_environment(conda, Path) :-
    getenv('USERPROFILE', UserProfile),
    atom_concat(UserProfile, '/miniconda3/lib/python3.10/site-packages', Path),
    exists_directory(Path).
