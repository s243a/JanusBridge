% first_integration.pl - Chapter 1: Introduction to Janus Integration
% 
% This file demonstrates basic Prolog-Python integration patterns
% and shows both working examples and common pitfalls.

:- encoding(utf8).
:- use_module(library(janus)).

% Setup Python environment for this tutorial
% Note: This assumes init.pl has been loaded, but works standalone too
setup_tutorial_environment :-
    % Add the tutorial directory to Python path
    py_add_lib_dir('.'),
    % Add core directory for dict_wrapper access
    py_add_lib_dir('../../core'),
    % Add WinPython if available
    catch(
        py_add_lib_dir('C:/WPy64-31050/python-3.10.5.amd64/lib/site-packages'),
        _,
        true  % Ignore if WinPython not available
    ).

% Demo 1: Basic Python function calls
demo_basic_calls :-
    format('~n=== Demo 1: Basic Python Function Calls ===~n'),
    
    % Import our tutorial module
    py_call(importlib:import_module('basic_setup'), BasicMod),
    
    % Call simple functions
    py_call(BasicMod:simple_add(3, 4), Sum),
    format('Python simple_add(3, 4) = ~w~n', [Sum]),
    
    py_call(BasicMod:list_multiply([1, 2, 3], 2), Doubled),
    format('Python list_multiply([1,2,3], 2) = ~w~n', [Doubled]),
    
    py_call(BasicMod:polynomial_example([1, 2, 1], 3), PolyResult),
    format('Python polynomial_example([1,2,1], 3) = ~w~n', [PolyResult]).

% Demo 2: The Dictionary Problem (this shows the issue)
demo_dictionary_problem :-
    format('~n=== Demo 2: Dictionary Access Problem ===~n'),
    
    % This works - creating a dictionary
    py_call(dict(a=1, b=2), MyDict),
    format('Created Python dict: ~w~n', [MyDict]),
    
    % This breaks - trying to call methods on dictionary objects
    format('Attempting MyDict.get(\'a\')...~n'),
    catch(
        (py_call(MyDict:get('a'), Value),
         format('SUCCESS: Value = ~w~n', [Value])),
        Error,
        format('ERROR (expected): ~w~n', [Error])
    ).

% Demo 3: The DictWrapper Solution
demo_dictionary_solution :-
    format('~n=== Demo 3: DictWrapper Solution ===~n'),
    
    % Import dict_wrapper
    py_call(importlib:import_module('dict_wrapper'), DW),
    
    % Create wrapped dictionary
    py_call(DW:'DictWrapper'(a=1, b=2, name='JanusBridge'), WrappedDict),
    format('Created DictWrapper: ~w~n', [WrappedDict]),
    
    % Now this works reliably
    py_call(WrappedDict:get('a'), Value),
    format('WrappedDict.get(\'a\') = ~w~n', [Value]),
    
    py_call(WrappedDict:get('name'), Name),
    format('WrappedDict.get(\'name\') = ~w~n', [Name]),
    
    % Update the dictionary
    py_call(WrappedDict:set('version', 1.0), _),
    py_call(WrappedDict:get('version'), Version),
    format('After update, version = ~w~n', [Version]).

% Demo 4: Comparison with polynomial operations
demo_polynomial_comparison :-
    format('~n=== Demo 4: Polynomial Operations Comparison ===~n'),
    
    % Using our basic tutorial function
    py_call(importlib:import_module('basic_setup'), BasicMod),
    py_call(BasicMod:conv_basic([1,0,1], [1,1]), BasicResult),
    format('Basic convolution result: ~w~n', [BasicResult]),
    
    % Using the more sophisticated polynomial_ops (if available)
    catch(
        (py_call(importlib:import_module('polynomial_ops'), PolyMod),
         py_call(PolyMod:conv_mod2([1,0,1], [1,1]), ModResult),
         format('polynomial_ops conv_mod2 result: ~w~n', [ModResult])),
        Error,
        format('polynomial_ops not available: ~w~n', [Error])
    ).

% Demo 5: Working with Python dictionaries through functions
demo_safe_dictionary_operations :-
    format('~n=== Demo 5: Safe Dictionary Operations ===~n'),
    
    py_call(importlib:import_module('basic_setup'), BasicMod),
    
    % Create dictionary through function
    py_call(BasicMod:create_sample_dict(), SampleDict),
    format('Created sample dict: ~w~n', [SampleDict]),
    
    % Process it through a function (this works)
    py_call(BasicMod:process_dict_data(SampleDict), Processed),
    format('Processed result: ~w~n', [Processed]).

% Run all demos in sequence
run_chapter1_demos :-
    setup_tutorial_environment,
    demo_basic_calls,
    demo_dictionary_problem,
    demo_dictionary_solution,
    demo_polynomial_comparison,
    demo_safe_dictionary_operations,
    format('~n=== Chapter 1 Demos Complete ===~n').

% Individual test predicates for experimentation
test_problem_case :-
    % This demonstrates the exact code from the chapter that breaks
    format('Testing the problematic case...~n'),
    catch(
        (py_call(dict(a=1, b=2), MyDict),
         py_call(MyDict:get('a'), Value),
         format('Unexpected success: ~w~n', [Value])),
        Error,
        format('Expected error: ~w~n', [Error])
    ).

test_solution_case :-
    % This demonstrates the working solution
    format('Testing the solution case...~n'),
    py_call(importlib:import_module('dict_wrapper'), DW),
    py_call(DW:'DictWrapper'(a=1, b=2), MyDict),
    py_call(MyDict:get('a'), Value),
    format('Working solution: ~w~n', [Value]).

% Helper predicate for testing individual components
test_python_availability :-
    format('Testing Python availability...~n'),
    catch(
        (py_call(importlib:import_module('sys'), Sys),
         py_call(Sys:version, Version),
         format('Python version: ~w~n', [Version])),
        Error,
        format('Python not available: ~w~n', [Error])
    ).

% Add this after the existing setup predicates:

% Demo: Basic polynomial computation (no dependencies)
demo_basic_polynomial :-
    format('~n=== Demo: Basic Polynomial Operations ===~n'),
    
    py_call(importlib:import_module('basic_setup'), BasicMod),
    py_call(BasicMod:conv_mod2_basic([1,0,1], [1,1]), Result),
    format('Basic conv_mod2 result: ~w~n', [Result]).

% Demo: Advanced polynomial computation (requires NumPy)
demo_advanced_polynomial :-
    format('~n=== Demo: Advanced Polynomial Operations (NumPy) ===~n'),
    
    catch(
        (py_call(importlib:import_module('polynomial_tutorial'), PolyMod),
         py_call(PolyMod:conv_mod2([1,0,1], [1,1]), Result),
         format('NumPy conv_mod2 result: ~w~n', [Result]),
         
         % Also demonstrate the comparison
         py_call(PolyMod:compare_implementations([1,0,1], [1,1]), Comparison),
         format('Implementation comparison: ~w~n', [Comparison])),
        Error,
        format('NumPy not available: ~w~n', [Error])
    ).

% Your requested predicate
compute_polynomial_product :-
    format('~n=== Computing Polynomial Product ===~n'),
    
    % First try the existing polynomial_ops module
    catch(
        (py_call(importlib:import_module('polynomial_ops'), PolyMod),
         py_call(PolyMod:conv_mod2([1,0,1], [1,1]), Result),
         format('Polynomial product (polynomial_ops): ~w~n', [Result])),
        Error1,
        % Fallback to tutorial version
        catch(
            (py_call(importlib:import_module('polynomial_tutorial'), TutorialMod),
             py_call(TutorialMod:conv_mod2([1,0,1], [1,1]), Result),
             format('Polynomial product (tutorial): ~w~n', [Result])),
            Error2,
            % Final fallback to basic implementation
            (py_call(importlib:import_module('basic_setup'), BasicMod),
             py_call(BasicMod:conv_mod2_basic([1,0,1], [1,1]), Result),
             format('Polynomial product (basic): ~w~n', [Result]))
        )
    ).

% Updated demo runner with dependency handling
run_chapter1_demos :-
    setup_tutorial_environment,
    demo_basic_calls,
    demo_dictionary_problem,
    demo_dictionary_solution,
    demo_basic_polynomial,          % No dependencies required
    demo_advanced_polynomial,       % NumPy required (with graceful fallback)
    compute_polynomial_product,     % Your requested predicate
    demo_safe_dictionary_operations,
    format('~n=== Chapter 1 Demos Complete ===~n').
