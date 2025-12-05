% chapter01_tutorial.pl - Chapter 1: Getting Started with Janus
% A progressive tutorial starting with basic examples

:- encoding(utf8).
:- use_module(library(janus)).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section 1.1: Basic Python Integration (No Dependencies)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Example 1.1.1: Hello World
hello_world_example :-
    format('~n=== Example 1.1.1: Hello World ===~n'),
    py_call(importlib:import_module('chapter01_basic'), BasicMod),
    py_call(BasicMod:greet('Prolog'), Greeting),
    format('Result: ~w~n', [Greeting]).

% Example 1.1.2: Simple arithmetic
arithmetic_example :-
    format('~n=== Example 1.2: Simple Arithmetic ===~n'),
    py_call(importlib:import_module('chapter01_basic'), BasicMod),
    py_call(BasicMod:add_numbers(5, 3), Sum),
    format('5 + 3 = ~w~n', [Sum]),
    
    py_call(BasicMod:list_sum([1, 2, 3, 4, 5]), Total),
    format('Sum of [1,2,3,4,5] = ~w~n', [Total]).

% Example 1.1.3: Dictionary Access Problem and DictWrapper Solution
dict_wrapper_example :-
    format('~n=== Example 1.1.3: Dictionary Access Problem & Solution ===~n'),
    
    % Demonstrate the problem: direct dictionary method calls fail
    format('1. The Problem - Direct dictionary access in Janus:~n'),
    py_call(dict(name='JanusBridge', version=1.0, status='working'), PyDict),
    format('Created Python dict: ~w~n', [PyDict]),
    
    format('Attempting PyDict.get(''name'')...~n'),
    catch(
        (py_call(PyDict:get('name'), Value),
         format('SUCCESS: ~w~n', [Value])),
        Error,
        format('ERROR (expected): ~w~n', [Error])
    ),
    
    % Demonstrate the solution: DictWrapper
    format('~n2. The Solution - DictWrapper:~n'),
    py_call(importlib:import_module('dict_wrapper'), DW),
    
    % Create wrapped dictionary
    py_call(DW:'DictWrapper'(name='JanusBridge', version=1.0, status='working'), WrappedDict),
    format('Created DictWrapper: ~w~n', [WrappedDict]),
    
    % Demonstrate get method
    py_call(WrappedDict:get('name'), Name),
    format('WrappedDict.get(''name'') = ~w~n', [Name]),
    
    py_call(WrappedDict:get('version'), Version),
    format('WrappedDict.get(''version'') = ~w~n', [Version]),
    
    % Demonstrate update methods
    format('~n3. Updating the dictionary:~n'),
    py_call(WrappedDict:set('chapter', 1), _),
    py_call(WrappedDict:get('chapter'), Chapter),
    format('After set(''chapter'', 1): ~w~n', [Chapter]),
    
    % Demonstrate update with multiple values
    py_call(DW:'DictWrapper'(new_feature='tutorials', tested=true), UpdateDict),
    py_call(WrappedDict:update(UpdateDict), _),
    py_call(WrappedDict:get('new_feature'), Feature),
    py_call(WrappedDict:get('tested'), Tested),
    format('After update: new_feature=~w, tested=~w~n', [Feature, Tested]),
    
    % Show the final state
    format('~nFinal dictionary state: ~w~n', [WrappedDict]).

% Example 1.1.4: Working with classes
class_example :-
    format('~n=== Example 1.1.4: Working with Classes ===~n'),
    py_call(importlib:import_module('chapter01_basic'), BasicMod),
    
    % Create calculator instance
    py_call(BasicMod:'Calculator'(10), Calc),
    format('Created calculator with initial value 10~n'),
    
    % Use calculator methods
    py_call(Calc:add(5), V1),
    format('After adding 5: ~w~n', [V1]),
    
    py_call(Calc:multiply(2), V2),
    format('After multiplying by 2: ~w~n', [V2]),
    
    py_call(Calc:get_value(), Final),
    format('Final value: ~w~n', [Final]).

% Example 1.1.5: Polynomial multiplication (without numpy)
basic_polynomial_example :-
    format('~n=== Example 1.5: Basic Polynomial Multiplication ===~n'),
    py_call(importlib:import_module('chapter01_basic'), BasicMod),
    
    % Regular multiplication
    py_call(BasicMod:poly_multiply_simple([1, 2], [1, 3]), Result1),
    format('[1,2] * [1,3] = ~w~n', [Result1]),
    
    % Modulo 2 multiplication (for Reed-Muller)
    py_call(BasicMod:poly_multiply_mod2([1, 0, 1], [1, 1]), Result2),
    format('[1,0,1] * [1,1] (mod 2) = ~w~n', [Result2]).

% Example 1.1.6: Function factories
factory_example :-
    format('~n=== Example 1.6: Function Factories ===~n'),
    
    % Standard dict_wrapper setup pattern
    py_call(importlib:import_module('dict_wrapper'), DictWrapperModule),
    py_call(importlib:reload(DictWrapperModule), DW),
    
    py_call(importlib:import_module('chapter01_basic'), BasicMod),
    
    % Create a multiplier function
    py_call(BasicMod:make_multiplier(7), Times7),
    format('Created multiplier function (factor=7)~n'),
    
    % Use it with dict_wrapper call_function (fixed line),
    
    format('Method#1: py_call(DW:call_function(Times7, 6), Result1) ~n'),
    py_call(DW:call_function(Times7, 6), Result1),
    format('7 × 6 = ~w~n', [Result1]),    

    format('Method#2: py_call(Times7:''__call__''(6), Result2), ~n'),
    py_call(Times7:'__call__'(6), Result2),
    format('7 × 6 = ~w~n', [Result2]).


% Run all basic examples
run_basic_examples :-
    format('~n========== BASIC EXAMPLES (No Dependencies) ==========~n'),
    hello_world_example,
    arithmetic_example,
    dict_wrapper_example,           % New example
    class_example,
    basic_polynomial_example,
    factory_example,
    format('~n========== Basic examples complete ==========~n').


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section 1.2: NumPy Integration (Requires numpy installation)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Setup for numpy (optional WinPython path)
setup_numpy :-
    % Uncomment if using WinPython
    % py_add_lib_dir('C:/WPy64-31050/python-3.10.5.amd64/lib/site-packages'),
    true.

% Example 1.2.1: Efficient polynomial multiplication
numpy_polynomial_example :-
    format('~n=== Example 1.2.1: NumPy Polynomial Multiplication ===~n'),
    setup_numpy,
    catch(
        (py_call(importlib:import_module('polynomial_ops'), PolyMod),
         py_call(PolyMod:conv_mod2([1, 0, 1], [1, 1]), Result),
         format('Polynomial product using numpy: ~w~n', [Result])),
        Error,
        format('NumPy not available: ~w~n', [Error])
    ).

% Example 1.2.2: Use core polynomial_ops with correct function name
fft_example :-
    format('~n=== Example 1.2.2: FFT-based Multiplication ===~n'),
    setup_numpy,
    catch(
        (py_call(importlib:import_module('polynomial_ops'), PolyMod),
         py_call(PolyMod:fft_multiply([1, 0, 1], [1, 1]), Result),
         format('FFT multiplication result: ~w~n', [Result])),
        Error,
        format('FFT example failed: ~w~n', [Error])
    ).

% Example 1.2.3: Array statistics
statistics_example :-
    format('~n=== Example 2.3: Array Statistics ===~n'),
    setup_numpy,
    
    catch(
        (py_call(importlib:import_module('chapter01_numpy'), NumpyMod),
         py_call(NumpyMod:array_stats([1, 2, 3, 4, 5, 6, 7, 8, 9, 10]), Stats),
         format('Statistics: ~w~n', [Stats])),
        Error,
        format('Statistics example failed: ~w~n', [Error])
    ).

% Run numpy examples
run_numpy_examples :-
    format('~n========== NUMPY EXAMPLES (Requires numpy) ==========~n'),
    numpy_polynomial_example,
    fft_example,
    statistics_example,
    format('~n========== NumPy examples complete ==========~n').

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Main tutorial runner
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Run the complete tutorial
run_ch1_tutorial :-
    format('~n~n===== CHAPTER 1: JANUS PYTHON-PROLOG INTEGRATION =====~n'),
    
    % Always run basic examples
    run_basic_examples,
    
    % Try numpy examples (gracefully handle if not installed)
    format('~n~nAttempting NumPy examples...~n'),
    run_numpy_examples.

% Quick test - the example from the tutorial
compute_polynomial_product :-
    py_call(importlib:import_module('chapter01_basic'), BasicMod),
    py_call(BasicMod:poly_multiply_mod2([1,0,1], [1,1]), Result),
    format('Polynomial product: ~w~n', [Result]).

% Individual test predicates for each section
test_all_ch1 :- run_ch1_tutorial.
test_basic_ch1 :- run_basic_examples.
test_numpy_ch1 :- rtestun_numpy_examples.


% Initialization message
:- initialization(format('~nChapter 1 Tutorial loaded. Run ?- test_all. to see all examples.~n')).