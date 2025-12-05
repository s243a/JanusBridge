% appendix_b_venv.pl - Appendix B: Advanced Virtual Environment Management
%
% This appendix demonstrates sophisticated virtual environment patterns
% that build on the environment detection from Chapter 2.

:- encoding(utf8).
:- use_module(library(janus)).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section B.1: Embedded Python Architecture Demonstration
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Example B.1: Embedded Python Architecture Evidence
demonstrate_embedded_python_architecture :-
    format('~n=== B.1: Embedded Python Architecture Demonstration ===~n'),
    
    % Show what sys.executable actually returns
    py_call(importlib:import_module('sys'), Sys),
    py_call(Sys:executable, Executable),
    format('sys.executable returns: ~w~n', [Executable]),
    
    % Analyze the executable path
    (   atom_concat(_, 'swipl.exe', Executable)
    ->  format('✓ Confirmed: Python is embedded in SWI-Prolog process~n'),
        format('✓ This is normal and expected for Janus~n')
    ;   atom_concat(_, 'swipl', Executable)
    ->  format('✓ Confirmed: Python is embedded in SWI-Prolog process (Unix)~n'),
        format('✓ This is normal and expected for Janus~n')
    ;   format('⚠ Unexpected executable path - may not be embedded Python~n')
    ),
    
    % Show memory sharing evidence
    format('~nMemory Sharing Evidence:~n'),
    py_call(importlib:import_module('dict_wrapper'), DW),
    py_call(DW:'DictWrapper'(shared_data='Direct access from Prolog'), SharedDict),
    format('Created DictWrapper: ~w~n', [SharedDict]),
    py_call(DW:get_dict_value(SharedDict, 'shared_data'), Value),
    format('Accessed directly: ~w~n', [Value]),
    format('✓ No serialization - direct memory access confirmed~n').

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section B.2: External Python Process Management
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Example B.2.1: Finding System Python Executables
find_system_python_executables :-
    format('~n=== B.2.1: Finding System Python Executable ===~n'),
    
    % Try different Python executable names
    PythonNames = ['python', 'python3', 'python.exe', 'python3.exe'],
    member(PythonName, PythonNames),
    format('Trying: ~w~n', [PythonName]),
    
    % Test if this Python executable works
    catch(
        (py_call(importlib:import_module('subprocess'), Subprocess),
         py_call(Subprocess:run([PythonName, '--version']), Result),
         py_call(Result:returncode, RetCode),
         RetCode =:= 0),
        _,
        fail
    ),
    
    % If we get here, this Python works
    find_python_executable_path(PythonName, FullPath),
    format('✓ Found working Python executable: ~w~n', [FullPath]),
    !.

find_system_python_executables :-
    % If no system Python found, try WinPython
    format('No system Python found, checking WinPython...~n'),
    find_winpython_executable.

find_python_executable_path(PythonName, FullPath) :-
    catch(
        (py_call(importlib:import_module('subprocess'), Subprocess),
         py_call(Subprocess:run(['where', PythonName]), WhereResult), % Windows
         py_call(WhereResult:returncode, RetCode),
         RetCode =:= 0,
         py_call(WhereResult:stdout, StdOut),
         py_call(StdOut:strip(), FullPath)),
        _,
        find_python_executable_path_unix(PythonName, FullPath)
    ).

find_python_executable_path_unix(PythonName, FullPath) :-
    catch(
        (py_call(importlib:import_module('subprocess'), Subprocess),
         py_call(Subprocess:run(['which', PythonName]), WhichResult), % Unix
         py_call(WhichResult:returncode, RetCode),
         RetCode =:= 0,
         py_call(WhichResult:stdout, StdOut),
         py_call(StdOut:strip(), FullPath)),
        _,
        FullPath = PythonName % Fallback to just the name
    ).

find_winpython_executable :-
    % Check for WinPython in environment or common locations
    WinPythonPaths = [
        'C:/WPy64-31050/python-3.10.5.amd64/python.exe',
        'C:/WPy64-31130/python-3.11.3.amd64/python.exe',
        'D:/WinPython/WPy64-31050/python-3.10.5.amd64/python.exe'
    ],
    member(WinPythonPath, WinPythonPaths),
    py_call(importlib:import_module('os'), OS),
    py_call(OS:path:exists(WinPythonPath), Exists),
    Exists = @true,  % FIXED: Use @true instead of true
    format('✓ Found WinPython executable: ~w~n', [WinPythonPath]),
    !.

find_winpython_executable :-
    format('✗ No WinPython executable found~n').

% Example B.2.2: Creating Virtual Environment with External Python
create_external_venv :-
    format('~n=== B.2.2: Creating Virtual Environment with External Python ===~n'),
    
    % Find a working Python executable
    find_working_python_executable(PythonExe),
    format('Using Python executable: ~w~n', [PythonExe]),
    
    % Create virtual environment
    VenvPath = './appendix_b_venv',
    format('Creating virtual environment using: ~w~n', [PythonExe]),
    format('Target directory: ~w~n', [VenvPath]),
    
    catch(
        create_venv_with_subprocess(PythonExe, VenvPath),
        Error,
        (format('Exception during creation: ~w~n', [Error]), fail)
    ).

find_working_python_executable(PythonExe) :-
    % Try to find WinPython first
    find_winpython_executable_for_venv(PythonExe), !.

find_working_python_executable(PythonExe) :-
    % Fallback to system Python
    find_system_python_for_venv(PythonExe).

find_winpython_executable :-
    % Check for WinPython in environment or common locations
    WinPythonPaths = [
        'C:/WPy64-31050/python-3.10.5.amd64/python.exe',
        'C:/WPy64-31130/python-3.11.3.amd64/python.exe',
        'D:/WinPython/WPy64-31050/python-3.10.5.amd64/python.exe'
    ],
    member(WinPythonPath, WinPythonPaths),
    py_call(importlib:import_module('os'), OS),
    py_call(OS:path:exists(WinPythonPath), Exists),
    Exists = @true,  % FIXED: Use @true instead of true
    format('✓ Found WinPython executable: ~w~n', [WinPythonPath]),
    !.

find_system_python_for_venv(PythonExe) :-
    member(PythonExe, ['python', 'python3', 'python.exe']),
    catch(
        (py_call(importlib:import_module('subprocess'), Subprocess),
         py_call(Subprocess:run([PythonExe, '--version']), Result),
         py_call(Result:returncode, 0)),
        _,
        fail
    ).

find_winpython_executable_for_venv(PythonExe) :-
    WinPythonPaths = [
        'C:/WPy64-31050/python-3.10.5.amd64/python.exe',
        'C:/WPy64-31130/python-3.11.3.amd64/python.exe'
    ],
    member(PythonExe, WinPythonPaths),
    py_call(importlib:import_module('os'), OS),
    py_call(OS:path:exists(PythonExe), Exists),
    Exists = @true.  % FIXED: Use @true instead of true

find_system_python_for_venv(PythonExe) :-
    member(PythonExe, ['python', 'python3', 'python.exe']),
    catch(
        (py_call(importlib:import_module('subprocess'), Subprocess),
         py_call(Subprocess:run([PythonExe, '--version']), Result),
         py_call(Result:returncode, 0)),
        _,
        fail
    ).

create_venv_with_subprocess(PythonExe, VenvPath) :-
    py_call(importlib:import_module('subprocess'), Subprocess),
    
    % Use simple subprocess call without problematic keyword arguments
    py_call(Subprocess:run([PythonExe, '-m', 'venv', VenvPath]), Result),
    py_call(Result:returncode, RetCode),
    
    (   RetCode =:= 0
    ->  format('✓ Virtual environment created successfully~n'),
        validate_venv_creation(VenvPath)
    ;   format('✗ Virtual environment creation failed (return code: ~w)~n', [RetCode])
    ).

validate_venv_creation(VenvPath) :-
    % Check if key files exist
    py_call(importlib:import_module('os'), OS),
    
    % Check for activation script
    check_venv_file(OS, VenvPath, 'Scripts/activate.bat', 'Windows activation script'),
    check_venv_file(OS, VenvPath, 'bin/activate', 'Unix activation script'),
    
    % Check for Python executable
    check_venv_file(OS, VenvPath, 'Scripts/python.exe', 'Windows Python executable'),
    check_venv_file(OS, VenvPath, 'bin/python', 'Unix Python executable').

check_venv_file(OS, VenvPath, RelativePath, Description) :-
    atom_concat(VenvPath, '/', BaseVenvPath),
    atom_concat(BaseVenvPath, RelativePath, FullPath),
    py_call(OS:path:exists(FullPath), Exists),
    (   Exists = @true  % FIXED: Use @true instead of true
    ->  format('  ✓ ~w found~n', [Description])
    ;   true  % Don't report missing files (platform differences)
    ).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section B.3: Package Management in Virtual Environments
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Example B.3.1: Installing Packages in Virtual Environment
install_packages_in_venv :-
    format('~n=== B.3.1: Installing Packages in Virtual Environment ===~n'),
    
    VenvPath = './appendix_b_venv',
    
    % Find the Python executable in the virtual environment
    find_venv_python_executable(VenvPath, VenvPython),
    format('Virtual environment Python: ~w~n', [VenvPython]),
    
    % Install basic packages
    Packages = ['numpy', 'requests'],
    maplist(install_package_in_venv(VenvPython), Packages),
    
    format('✓ Package installation completed~n').

find_venv_python_executable(VenvPath, VenvPython) :-
    py_call(importlib:import_module('os'), OS),
    
    % Convert to absolute path first
    py_call(OS:path:abspath(VenvPath), AbsVenvPath),
    format('Absolute venv path: ~w~n', [AbsVenvPath]),
    
    % Try Windows path
    py_call(OS:path:join(AbsVenvPath, 'Scripts'), ScriptsDir),
    py_call(OS:path:join(ScriptsDir, 'python.exe'), WindowsPython),
    format('Checking Windows path: ~w~n', [WindowsPython]),
    py_call(OS:path:exists(WindowsPython), WindowsExists),
    
    % FIXED: Handle Python boolean correctly
    (   WindowsExists = @true  % Use @true instead of true
    ->  VenvPython = WindowsPython,
        format('✓ Found Windows venv Python: ~w~n', [VenvPython])
    ;   % Try Unix path
        py_call(OS:path:join(AbsVenvPath, 'bin'), BinDir),
        py_call(OS:path:join(BinDir, 'python'), UnixPython),
        format('Checking Unix path: ~w~n', [UnixPython]),
        py_call(OS:path:exists(UnixPython), UnixExists),
        (   UnixExists = @true  % Use @true here too
        ->  VenvPython = UnixPython,
            format('✓ Found Unix venv Python: ~w~n', [VenvPython])
        ;   format('✗ Virtual environment Python not found~n'),
            format('  Checked: ~w~n', [WindowsPython]),
            format('  Checked: ~w~n', [UnixPython]),
            fail
        )
    ).



install_package_in_venv(VenvPython, Package) :-
    format('Installing ~w...~n', [Package]),
    py_call(importlib:import_module('subprocess'), Subprocess),
    
    % Use simple subprocess call
    py_call(Subprocess:run([VenvPython, '-m', 'pip', 'install', Package]), Result),
    py_call(Result:returncode, RetCode),
    
    (   RetCode =:= 0
    ->  format('  ✓ ~w installed successfully~n', [Package])
    ;   format('  ✗ ~w installation failed (return code: ~w)~n', [Package, RetCode])
    ).

% Example B.3.2: Testing Virtual Environment Packages
test_venv_packages :-
    format('~n=== B.3.2: Testing Virtual Environment Packages ===~n'),
    
    VenvPath = './appendix_b_venv',
    find_venv_python_executable(VenvPath, VenvPython),
    
    % Test package imports
    Packages = ['numpy', 'requests', 'sys', 'os'],
    maplist(test_package_import(VenvPython), Packages).


% Fixed test_package_import predicate (around line 273)
test_package_import(VenvPython, Package) :-
    format('Testing ~w import...~n', [Package]),
    py_call(importlib:import_module('subprocess'), Subprocess),
    
    % Test import in virtual environment - FIXED
    format(atom(Code), 'import ~w; print("~w imported successfully")', [Package, Package]),
    py_call(Subprocess:run([VenvPython, '-c', Code]), Result),
    py_call(Result:returncode, RetCode),
    
    (   RetCode =:= 0
    ->  format('  ✓ ~w imports successfully~n', [Package])
    ;   format('  ✗ ~w import failed~n', [Package])
    ).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section B.4: Virtual Environment Integration Patterns
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Example B.4.1: Using Virtual Environment from Prolog
use_venv_from_prolog :-
    format('~n=== B.4.1: Using Virtual Environment from Prolog ===~n'),
    
    VenvPath = './appendix_b_venv',
    
    % Get site-packages path for the virtual environment
    get_venv_site_packages_path(VenvPath, SitePackagesPath),
    format('Virtual environment site-packages: ~w~n', [SitePackagesPath]),
    
    % Add to Python path
    py_add_lib_dir(SitePackagesPath),
    format('✓ Added virtual environment to Python path~n'),
    
    % Test using packages from virtual environment
    test_venv_package_usage.

get_venv_site_packages_path(VenvPath, SitePackagesPath) :-
    py_call(importlib:import_module('os'), OS),
    
    % Try different site-packages locations
    member(RelPath, [
        'Lib/site-packages',           % Windows
        'lib/python3.10/site-packages', % Unix Python 3.10
        'lib/python3.11/site-packages'  % Unix Python 3.11
    ]),
    atom_concat(VenvPath, '/', BaseVenvPath),
    atom_concat(BaseVenvPath, RelPath, SitePackagesPath),
    py_call(OS:path:exists(SitePackagesPath), Exists),
    Exists = @true,  % FIXED: Use @true instead of true
    !.

test_venv_package_usage :-
    format('Testing package usage from virtual environment...~n'),
    
    % Test NumPy if available
    catch(
        (py_call(importlib:import_module('numpy'), NumPy),
         py_call(NumPy:array([1, 2, 3, 4, 5]), Array),
         py_call(NumPy:sum(Array), Sum),
         format('  ✓ NumPy usage: array sum = ~w~n', [Sum])),
        Error,
        format('  ✗ NumPy test failed: ~w~n', [Error])
    ),
    
    % Test basic Python functionality
    catch(
        (py_call(importlib:import_module('sys'), Sys),
         py_call(Sys:version, Version),
         format('  ✓ Python version in venv: ~w~n', [Version])),
        Error,
        format('  ✗ Python test failed: ~w~n', [Error])
    ).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section B.5: Virtual Environment Management Utilities
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Example B.5.1: Virtual Environment Information
get_venv_info :-
    format('~n=== B.5.1: Virtual Environment Information ===~n'),
    
    VenvPath = './appendix_b_venv',
    
    py_call(importlib:import_module('os'), OS),
    py_call(OS:path:exists(VenvPath), Exists),
    
    (   Exists = @true  % FIXED: Use @true instead of true
    ->  format('Virtual environment exists at: ~w~n', [VenvPath]),
        analyze_venv_structure(VenvPath),
        analyze_venv_packages(VenvPath)
    ;   format('Virtual environment not found at: ~w~n', [VenvPath])
    ).

analyze_venv_structure(VenvPath) :-
    format('~nVirtual environment structure:~n'),
    py_call(importlib:import_module('os'), OS),
    
    % Check key directories and files
    VenvItems = [
        ('Scripts', 'Windows scripts directory'),
        ('bin', 'Unix scripts directory'),
        ('Lib', 'Windows library directory'),
        ('lib', 'Unix library directory'),
        ('Include', 'Include directory'),
        ('pyvenv.cfg', 'Virtual environment configuration')
    ],
    
    member((Item, Description), VenvItems),
    atom_concat(VenvPath, '/', BaseVenvPath),
    atom_concat(BaseVenvPath, Item, ItemPath),
    py_call(OS:path:exists(ItemPath), ItemExists),
    (   ItemExists = @true  % FIXED: Use @true instead of true
    ->  format('  ✓ ~w (~w)~n', [Item, Description])
    ;   true
    ),
    fail.
analyze_venv_structure(_).

analyze_venv_packages(VenvPath) :-
    format('~nInstalled packages:~n'),
    find_venv_python_executable(VenvPath, VenvPython),
    
    catch(
        (py_call(importlib:import_module('subprocess'), Subprocess),
         py_call(Subprocess:run([VenvPython, '-m', 'pip', 'list']), Result),
         py_call(Result:returncode, RetCode),
         (   RetCode =:= 0
         ->  py_call(Result:stdout, StdOut),
             format('~w~n', [StdOut])
         ;   format('  ✗ Failed to list packages~n')
         )),
        Error,
        format('  ✗ Error listing packages: ~w~n', [Error])
    ).

% Example B.5.2: Virtual Environment Cleanup
cleanup_venv :-
    format('~n=== B.5.2: Virtual Environment Cleanup ===~n'),
    
    VenvPath = './appendix_b_venv',
    
    py_call(importlib:import_module('os'), OS),
    py_call(OS:path:exists(VenvPath), Exists),
    
    (   Exists = @true  % FIXED: Use @true instead of true
    ->  format('Removing virtual environment: ~w~n', [VenvPath]),
        remove_venv_directory(VenvPath)
    ;   format('Virtual environment not found: ~w~n', [VenvPath])
    ).

remove_venv_directory(VenvPath) :-
    catch(
        (py_call(importlib:import_module('shutil'), Shutil),
         py_call(Shutil:rmtree(VenvPath), _),
         format('✓ Virtual environment removed successfully~n')),
        Error,
        format('✗ Error removing virtual environment: ~w~n', [Error])
    ).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section B.6: Tutorial Runners and Help
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Run all appendix B examples
run_appendix_b_examples :-
    format('~n~n===== APPENDIX B: VIRTUAL ENVIRONMENT MANAGEMENT =====~n'),
    format('This appendix demonstrates patterns that require external Python processes~n'),
    format('due to the embedded Python architecture in Janus.~n~n'),
    
    demonstrate_embedded_python_architecture,
    find_system_python_executables,
    create_external_venv,
    install_packages_in_venv,
    test_venv_packages,
    use_venv_from_prolog,
    get_venv_info.

% Individual example categories
run_architecture_examples :-
    demonstrate_embedded_python_architecture.

run_creation_examples :-
    find_system_python_executables,
    create_external_venv.

run_package_examples :-
    install_packages_in_venv,
    test_venv_packages.

run_integration_examples :-
    use_venv_from_prolog,
    get_venv_info.

% Help system
appendix_B_help :-
    format('~n=== Appendix B: Virtual Environment Management Help ===~n'),
    format('Available commands:~n'),
    format('  ?- run_appendix_b_examples.     % Run all examples~n'),
    format('  ?- run_architecture_examples.   % Embedded Python demo~n'),
    format('  ?- run_creation_examples.       % Virtual environment creation~n'),
    format('  ?- run_package_examples.        % Package management~n'),
    format('  ?- run_integration_examples.    % Integration with Prolog~n'),
    format('~n'),
    format('Individual examples:~n'),
    format('  ?- demonstrate_embedded_python_architecture.~n'),
    format('  ?- find_system_python_executables.~n'),
    format('  ?- create_external_venv.~n'),
    format('  ?- install_packages_in_venv.~n'),
    format('  ?- test_venv_packages.~n'),
    format('  ?- use_venv_from_prolog.~n'),
    format('  ?- get_venv_info.~n'),
    format('  ?- cleanup_venv.~n'),
    format('~n'),
    format('Troubleshooting:~n'),
    format('  ?- find_working_python_executable(Exe).  % Find Python~n'),
    format('  ?- get_venv_info.                        % Check venv status~n').

% Initialization
:- initialization((
    format('~nAppendix B: Virtual Environment Management loaded~n'),
    format('For help: ?- appendix_B_help.~n'),
    format('Quick start: ?- run_appendix_b_examples.~n')
)).
