% Test JanusBridge setup
test_janus_bridge :-
    format('~n=== Testing JanusBridge Environment ===~n'),
    
    % Test Python access
    format('Testing Python access...~n'),
    catch(
        (py_call(importlib:import_module('sys'), Sys),
         py_call(Sys:version, Version),
         format('  ✓ Python: ~w~n', [Version])),
        Error,
        format('  ✗ Python error: ~w~n', [Error])
    ),
    
    % Test dict_wrapper
    format('Testing core modules...~n'),
    catch(
        (py_call(importlib:import_module('dict_wrapper'), DW),
         format('  ✓ dict_wrapper loaded~n')),
        Error,
        format('  ✗ dict_wrapper error: ~w~n', [Error])
    ),
    
    % Test paths
    format('Current paths:~n'),
    py_lib_dirs(Dirs),
    length(Dirs, Count),
    format('  ✓ ~w Python library directories configured~n', [Count]),
    
    format('~n').% init.pl - JanusBridge initialization script

:- encoding(utf8).

:- use_module(library(janus)).

% Define file search paths
:- multifile user:file_search_path/2.
:- dynamic user:file_search_path/2.

% Store the init directory during file loading
:- dynamic(janus_init_dir/1).

% Project-specific Python path setup
setup_python_project_dirs :-
    prolog_load_context(directory, InitDir),
    atom_concat(InitDir, '/../src/core', CorePath),
    
    % Add Python paths for Janus - use 'first' to prioritize project code
    py_add_lib_dir(CorePath, first),
    
    format('Added core Python path: ~w~n', [CorePath]).

% WinPython environment setup
setup_winpython_env :-
    % Add WinPython packages directory
    py_add_lib_dir('C:/WPy64-31050/python-3.10.5.amd64/lib/site-packages').

% Coordinated Python environment setup
setup_python_environment :-
    setup_python_project_dirs,
    setup_winpython_env.

% Prolog path setup
setup_prolog_paths :-
    prolog_load_context(directory, InitDir),
    
    % Store the init directory for navigation functions
    retractall(janus_init_dir(_)),
    assertz(janus_init_dir(InitDir)),
    
    atom_concat(InitDir, '/../src/core', CorePath),
    atom_concat(InitDir, '/../src/examples', ExamplesPath),
    atom_concat(InitDir, '/../src/tutorials', TutorialsPath),
    atom_concat(InitDir, '/../tests', TestsPath),
    atom_concat(InitDir, '/../docs', DocsPath),
    
    % Define path aliases for Prolog
    assert(user:file_search_path(janus_core, CorePath)),
    assert(user:file_search_path(janus_examples, ExamplesPath)),
    assert(user:file_search_path(janus_tutorials, TutorialsPath)),
    assert(user:file_search_path(janus_tests, TestsPath)),
    assert(user:file_search_path(janus_docs, DocsPath)),
    
    format('JanusBridge Prolog paths configured.~n'),
    format('Init directory stored: ~w~n', [InitDir]).

% Test core module access
test_core_modules :-
    catch(
        (py_call(importlib:import_module('dict_wrapper'), DW),
         format('Core module dict_wrapper loaded: ~w~n', [DW])),
        Error,
        format('Warning: Could not load dict_wrapper: ~w~n', [Error])
    ).

% Main initialization
setup_janus_environment :-
    setup_prolog_paths,
    setup_python_environment,
    test_core_modules,
    writeln('JanusBridge environment ready.').

% Call setup during initialization
:- setup_janus_environment.

% Test JanusBridge setup
test_janus_bridge :-
    format('~n=== Testing JanusBridge Environment ===~n'),
    
    % Test Python access
    format('Testing Python access...~n'),
    catch(
        (py_call(importlib:import_module('sys'), Sys),
         py_call(Sys:version, Version),
         format('  ✓ Python: ~w~n', [Version])),
        Error,
        format('  ✗ Python error: ~w~n', [Error])
    ),
    
    % Test dict_wrapper
    format('Testing core modules...~n'),
    catch(
        (py_call(importlib:import_module('dict_wrapper'), DW),
         format('  ✓ dict_wrapper loaded~n')),
        Error,
        format('  ✗ dict_wrapper error: ~w~n', [Error])
    ),
    
    % Test paths
    format('Current paths:~n'),
    py_lib_dirs(Dirs),
    length(Dirs, Count),
    format('  ✓ ~w Python library directories configured~n', [Count]),
    
    format('~n').

% Development helper predicates
% Fixed load_tutorial that actually loads the file
load_tutorial(Chapter) :-
    janus_init_dir(InitDir),
    
    % Format chapter name with zero-padding
    (   integer(Chapter)
    ->  format(atom(ChapterStr), '~|~`0t~d~2+', [Chapter])
    ;   ChapterStr = Chapter
    ),
    
    % Build path to tutorial file
    atom_concat(InitDir, '/../src/tutorials/chapter', BasePath),
    atom_concat(BasePath, ChapterStr, ChapterPath),
    atom_concat(ChapterPath, '/chapter', FileBase),
    atom_concat(FileBase, ChapterStr, FileBaseFull),
    atom_concat(FileBaseFull, '_tutorial.pl', TutorialFile),
    
    format('Loading tutorial from: ~w~n', [TutorialFile]),
    
    % Resolve and load
    absolute_file_name(TutorialFile, AbsPath),
    (   exists_file(AbsPath)
    ->  consult(AbsPath),
        format('✓ Chapter ~w tutorial loaded~n', [Chapter]),
        % Check for chapter-specific test predicates
        atom_concat('test_all_ch', ChapterStr, TestPredicate),
        (   current_predicate(TestPredicate/0)
        ->  format('Try: ?- ~w.~n', [TestPredicate])
        ;   format('Try: ?- test_all.~n')
        )
    ;   format('✗ Tutorial not found: ~w~n', [AbsPath])
    ).

% Load appendix file
load_appendix(Appendix) :-
    % Convert appendix identifier to lowercase if needed
    (   atom(Appendix)
    ->  downcase_atom(Appendix, AppendixLower)
    ;   AppendixLower = Appendix
    ),
    
    % Check if we're already in an appendix directory
    working_directory(CWD, CWD),
    (   sub_atom(CWD, _, _, _, 'appendix_')
    ->  % We're already in an appendix directory, load locally
        load_appendix_in_current_dir(AppendixLower)
    ;   % We're elsewhere, use full path from init directory
        load_appendix_from_init(AppendixLower)
    ).

% Load appendix when already in the appendix directory
load_appendix_in_current_dir(AppendixLower) :-
    % Find the appendix file in current directory
    atom_concat('appendix_', AppendixLower, FileBase),
    
    % First try the most common pattern
    atom_concat(FileBase, '_venv.pl', CommonFile),
    (   exists_file(CommonFile)
    ->  AppendixFile = CommonFile
    ;   % Otherwise search for any matching file
        directory_files('.', Files),
        (   find_appendix_file(FileBase, Files, AppendixFile)
        ->  true
        ;   format('✗ No appendix file matching pattern ~w_*.pl found~n', [FileBase]),
            fail
        )
    ),
    
    format('Loading appendix from current directory: ~w~n', [AppendixFile]),
    
    consult(AppendixFile),
    format('✓ Appendix ~w loaded~n', [AppendixLower]),
    suggest_appendix_tests(AppendixLower).

% Load appendix from init directory perspective
load_appendix_from_init(AppendixLower) :-
    janus_init_dir(InitDir),
    
    % Build path to appendix directory
    atom_concat(InitDir, '/../src/tutorials/appendix_', BasePath),
    atom_concat(BasePath, AppendixLower, AppendixPath),
    
    % Find the appendix file (pattern: appendix_X_*.pl)
    atom_concat('appendix_', AppendixLower, FileBase),
    
    % Try to find the actual file
    (   catch(directory_files(AppendixPath, Files), _, fail)
    ->  (   find_appendix_file(FileBase, Files, AppendixFile)
        ->  atom_concat(AppendixPath, '/', PathWithSlash),
            atom_concat(PathWithSlash, AppendixFile, FullPath),
            
            format('Loading appendix from: ~w~n', [FullPath]),
            
            % Resolve and load
            absolute_file_name(FullPath, AbsPath),
            (   exists_file(AbsPath)
            ->  consult(AbsPath),
                format('✓ Appendix ~w loaded~n', [AppendixLower]),
                suggest_appendix_tests(AppendixLower)
            ;   format('✗ Appendix not found: ~w~n', [AbsPath])
            )
        ;   format('✗ No appendix file matching pattern ~w_*.pl found in ~w~n', [FileBase, AppendixPath])
        )
    ;   format('✗ Cannot access appendix directory: ~w~n', [AppendixPath])
    ).

% Find appendix file matching the pattern
find_appendix_file(FileBase, Files, AppendixFile) :-
    member(File, Files),
    atom_concat(FileBase, _, File),
    file_name_extension(_, pl, File),
    !,
    AppendixFile = File.

% Suggest test predicates for appendices
suggest_appendix_tests(a) :-
    format('Try: ?- test_higher_order_functions.~n').
suggest_appendix_tests(b) :-
    format('Try: ?- run_appendix_c_examples. or ?- appendix_B_help.~n').
suggest_appendix_tests(_) :-
    format('Check the loaded file for available test predicates.~n').

load_example(ExampleName) :-
    atom_concat(ExampleName, '.pl', ExampleFile),
    consult(janus_examples(ExampleFile)).
 
% Enhanced navigation that works with existing load functions
cd_and_load_tutorial(Chapter) :-
    cd_tutorial(Chapter),
    catch(
        load_tutorial(Chapter),
        Error,
        format('Could not load tutorial ~w: ~w~n', [Chapter, Error])
    ).

cd_and_load_example(ExampleName) :-
    cd_examples,
    catch(
        load_example(ExampleName),
        Error,
        format('Could not load example ~w: ~w~n', [ExampleName, Error])
    ).

% New: Combined navigation and loading for appendices
cd_and_load_appendix(Appendix) :-
    cd_appendix(Appendix),
    catch(
        load_appendix(Appendix),
        Error,
        format('Could not load appendix ~w: ~w~n', [Appendix, Error])
    ).

:- writeln('JanusBridge development environment loaded.').
:- writeln('Usage examples:').
:- writeln('  ?- load_example(python_test_module_patterns).').
:- writeln('  ?- load_tutorial(01).').

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Directory Navigation Utilities
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Get current working directory
pwd :-
    working_directory(CWD, CWD),
    format('Current directory: ~w~n', [CWD]).

% Change to project root
cd_root :-
    janus_init_dir(InitDir),
    atom_concat(InitDir, '/..', RootPath),
    working_directory(_, RootPath),
    pwd.

% Change to tutorial chapter directory
cd_tutorial(Chapter) :-
    janus_init_dir(InitDir),
    atom_concat(InitDir, '/../src/tutorials/chapter', BasePath),
    format_tutorial_path(Chapter, BasePath, TutorialPath),
    
    % Resolve the relative path to absolute path
    absolute_file_name(TutorialPath, AbsolutePath),
    
    (   exists_directory(AbsolutePath)
    ->  working_directory(_, AbsolutePath),
        format('Changed to tutorial chapter ~w~n', [Chapter]),
        pwd
    ;   format('Tutorial chapter ~w not found at: ~w~n', [Chapter, AbsolutePath]),
        list_tutorials
    ).

% New: Change to appendix directory
cd_appendix(Appendix) :-
    janus_init_dir(InitDir),
    
    % Convert to lowercase if needed
    (   atom(Appendix)
    ->  downcase_atom(Appendix, AppendixLower)
    ;   AppendixLower = Appendix
    ),
    
    atom_concat(InitDir, '/../src/tutorials/appendix_', BasePath),
    atom_concat(BasePath, AppendixLower, AppendixPath),
    
    % Resolve the relative path to absolute path
    absolute_file_name(AppendixPath, AbsolutePath),
    
    (   exists_directory(AbsolutePath)
    ->  working_directory(_, AbsolutePath),
        format('Changed to appendix ~w~n', [Appendix]),
        pwd
    ;   format('Appendix ~w not found at: ~w~n', [Appendix, AbsolutePath]),
        list_appendices
    ).

% Format tutorial path with zero-padding
format_tutorial_path(Chapter, BasePath, TutorialPath) :-
    (   integer(Chapter)
    ->  format(atom(ChapterStr), '~|~`0t~d~2+', [Chapter])  % Zero-pad to 2 digits
    ;   ChapterStr = Chapter
    ),
    atom_concat(BasePath, ChapterStr, TutorialPath).

% Change to core directory
cd_core :-
    janus_init_dir(InitDir),
    atom_concat(InitDir, '/../src/core', CorePath),
    working_directory(_, CorePath),
    format('Changed to core directory~n'),
    pwd.

% Change to examples directory
cd_examples :-
    janus_init_dir(InitDir),
    atom_concat(InitDir, '/../src/examples', ExamplesPath),
    working_directory(_, ExamplesPath),
    format('Changed to examples directory~n'),
    pwd.

% Change to docs directory
cd_docs :-
    janus_init_dir(InitDir),
    atom_concat(InitDir, '/../docs', DocsPath),
    working_directory(_, DocsPath),
    format('Changed to docs directory~n'),
    pwd.

% List available tutorial chapters
list_tutorials :-
    janus_init_dir(InitDir),
    atom_concat(InitDir, '/../src/tutorials', TutorialsPath),
    format('Available tutorial chapters:~n'),
    (   exists_directory(TutorialsPath)
    ->  directory_files(TutorialsPath, Files),
        include(tutorial_directory, Files, TutorialDirs),
        sort(TutorialDirs, SortedDirs),
        maplist(print_tutorial, SortedDirs)
    ;   format('Tutorials directory not found: ~w~n', [TutorialsPath])
    ).

% New: List available appendices
list_appendices :-
    janus_init_dir(InitDir),
    atom_concat(InitDir, '/../src/tutorials', TutorialsPath),
    format('Available appendices:~n'),
    (   exists_directory(TutorialsPath)
    ->  directory_files(TutorialsPath, Files),
        include(appendix_directory, Files, AppendixDirs),
        sort(AppendixDirs, SortedDirs),
        maplist(print_appendix, SortedDirs)
    ;   format('Tutorials directory not found: ~w~n', [TutorialsPath])
    ).

% Check if directory name looks like a tutorial chapter
tutorial_directory(Dir) :-
    atom_concat('chapter', _, Dir),
    Dir \= '.', Dir \= '..'.

% Check if directory name looks like an appendix
appendix_directory(Dir) :-
    atom_concat('appendix_', _, Dir),
    Dir \= '.', Dir \= '..'.

% Print tutorial directory info
print_tutorial(Dir) :-
    format('  ~w - Use: ?- cd_tutorial(~w).~n', [Dir, Dir]).

% Print appendix directory info
print_appendix(Dir) :-
    atom_concat('appendix_', Letter, Dir),
    upcase_atom(Letter, UpperLetter),
    format('  ~w - Use: ?- cd_appendix(~w). or ?- go~w.~n', [Dir, UpperLetter, UpperLetter]).

% List project structure
list_structure :-
    format('JanusBridge Project Structure:~n'),
    format('  Root: ?- cd_root.~n'),
    format('  Core: ?- cd_core.~n'),
    format('  Examples: ?- cd_examples.~n'),
    format('  Docs: ?- cd_docs.~n'),
    format('  Tutorials: ?- list_tutorials.~n'),
    format('  Appendices: ?- list_appendices.~n'),
    format('~nCurrent location:~n'),
    pwd.

% Quick navigation shortcuts for chapters
cd1 :- cd_tutorial(1).
cd2 :- cd_tutorial(2). 
cd3 :- cd_tutorial(3).
cd01 :- cd_tutorial('01').
cd02 :- cd_tutorial('02').
cd03 :- cd_tutorial('03').

% Quick navigation shortcuts for appendices
cdA :- cd_appendix('A').
cdB :- cd_appendix('B').
cdC :- cd_appendix('C').
cda :- cd_appendix('a').
cdb :- cd_appendix('b').
cdc :- cd_appendix('c').

% Enhanced shortcuts that both navigate AND load for chapters
go1 :- cd_and_load_tutorial(1).
go2 :- cd_and_load_tutorial(2).
go3 :- cd_and_load_tutorial(3).
go01 :- cd_and_load_tutorial('01').

% Enhanced shortcuts that both navigate AND load for appendices
goA :- cd_and_load_appendix('A').
goB :- cd_and_load_appendix('B').
goC :- cd_and_load_appendix('C').
goa :- cd_and_load_appendix('a').
gob :- cd_and_load_appendix('b').
goc :- cd_and_load_appendix('c').

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Enhanced Help System
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


% Check if file has .pl extension
prolog_file(File) :-
    file_name_extension(_, pl, File).

% Print file loading option
print_file_option(File) :-
    file_name_extension(Name, _, File),
    format('  ?- consult(~w).~n', [Name]).

% Load tutorial file from current directory (consolidated version)
load_tutorial_here :-
    working_directory(CWD, CWD),
    directory_files(CWD, Files),
    include(tutorial_prolog_file, Files, TutorialFiles),
    (   TutorialFiles = [SingleFile]
    ->  format('Loading ~w...~n', [SingleFile]),
        consult(SingleFile),
        % Check if chapter-specific test predicates are now available
        check_tutorial_loaded(SingleFile)
    ;   TutorialFiles = []
    ->  format('No tutorial files found in current directory~n'),
        format('Available files: ~w~n', [Files]),
        suggest_navigation
    ;   format('Multiple tutorial files found:~n'),
        maplist(print_load_option, TutorialFiles),
        format('~nUse consult/1 to load a specific file.~n')
    ).

% Enhanced tutorial file detection
tutorial_prolog_file(File) :-
    file_name_extension(Base, pl, File),
    (   % Files starting with 'chapter'
        sub_atom(Base, 0, _, _, 'chapter')
    ;   % Files ending with 'tutorial'  
        sub_atom(Base, _, _, 0, 'tutorial')
    ;   % Files containing 'tutorial' (like chapter01_tutorial)
        sub_atom(Base, _, _, _, 'tutorial')
    ;   % Files starting with 'appendix'
        sub_atom(Base, 0, _, _, 'appendix')
    ).

% Check if tutorial loaded successfully and provide guidance
check_tutorial_loaded(TutorialFile) :-
    % Extract chapter number if possible
    (   extract_chapter_from_filename(TutorialFile, Chapter)
    ->  atom_concat('test_all_ch', Chapter, TestPredicate),
        format('✓ Tutorial loaded successfully~n'),
        (   current_predicate(TestPredicate/0)
        ->  format('Try: ?- ~w.~n', [TestPredicate])
        ;   format('Try: ?- test_all. or ?- test_basic.~n')
        )
    ;   extract_appendix_from_filename(TutorialFile, Appendix)
    ->  format('✓ Appendix ~w loaded successfully~n', [Appendix]),
        suggest_appendix_tests(Appendix)
    ;   format('✓ Tutorial loaded. Try: ?- test_all.~n')
    ).
    
% Extract chapter number from filename like 'chapter01_tutorial.pl' 
extract_chapter_from_filename(Filename, Chapter) :-
    file_name_extension(Base, _, Filename),
    sub_atom(Base, Start, _, _, 'chapter'),
    StartAfter is Start + 7,  % Length of 'chapter'
    sub_atom(Base, StartAfter, 2, _, ChapterStr),  % Get next 2 chars
    atom_chars(ChapterStr, [C1, C2]),
    char_type(C1, digit),
    char_type(C2, digit),
    Chapter = ChapterStr.

% Extract appendix letter from filename like 'appendix_b_venv.pl'
extract_appendix_from_filename(Filename, Appendix) :-
    file_name_extension(Base, _, Filename),
    sub_atom(Base, Start, _, _, 'appendix_'),
    StartAfter is Start + 9,  % Length of 'appendix_'
    sub_atom(Base, StartAfter, 1, _, AppendixChar),
    downcase_atom(AppendixChar, Appendix).

% Suggest navigation if no tutorial files found
suggest_navigation :-
    format('~nSuggestions:~n'),
    format('  ?- cd1.                    % Go to chapter 1~n'),
    format('  ?- go1.                    % Go to chapter 1 and load~n'),
    format('  ?- goB.                    % Go to appendix B and load~n'),
    format('  ?- list_tutorials.         % Show available tutorials~n'),
    format('  ?- list_appendices.        % Show available appendices~n'),
    format('  ?- nav_help.               % Show all commands~n').

% Enhanced load option printing with chapter info
print_load_option(File) :-
    file_name_extension(Name, _, File),
    (   extract_chapter_from_filename(File, Chapter)
    ->  format('  ?- consult(~w).          % Chapter ~w~n', [Name, Chapter])
    ;   extract_appendix_from_filename(File, Appendix)
    ->  upcase_atom(Appendix, AppendixUpper),
        format('  ?- consult(~w).          % Appendix ~w~n', [Name, AppendixUpper])
    ;   format('  ?- consult(~w).~n', [Name])
    ).