% appendix_a_examples.pl - Examples demonstrating higher-order function patterns
% 
% These examples show how the dict_wrapper approach enables sophisticated
% functional programming patterns across the Python-Prolog boundary.

:- encoding(utf8).
:- use_module(library(janus)).

% Setup for appendix examples
setup_appendix_environment :-
    py_call(importlib:import_module('dict_wrapper'), DW),
    py_call(importlib:import_module('higher_order_functions'), HOF),
    assertz(appendix_modules(DW, HOF)).

:- dynamic(appendix_modules/2).
:- setup_appendix_environment.

% Example 1: Function composition
test_function_composition :-
    format('~n=== Example 1: Function Composition ===~n'),
    appendix_modules(DW, HOF),
    py_call(importlib:import_module('math'), Math),
    
    % Create composed function: sqrt(abs(x))
    py_call(HOF:compose_functions(Math:sqrt, Math:abs), ComposedFunc),
    
    % Use the composed function
    py_call(DW:call_function(ComposedFunc, -16), Result),
    format('sqrt(abs(-16)) = ~w~n', [Result]).

% Example 2: Function filtering
test_function_filtering :-
    format('~n=== Example 2: Function Filtering ===~n'),
    appendix_modules(DW, HOF),
    
    % Create a simple sum function and filter
    py_call(sum, SumFunc),
    py_call(lambda x: x > 0, PositiveFilter),
    
    % Apply function only to positive numbers
    py_call(HOF:call_with_filter(SumFunc, [-1, 2, -3, 4, 5], PositiveFilter), Result),
    format('Sum of positive numbers in [-1,2,-3,4,5] = ~w~n', [Result]).

% Example 3: Function with retry logic
test_function_retry :-
    format('~n=== Example 3: Function with Retry ===~n'),
    appendix_modules(DW, HOF),
    
    % Create a function that sometimes fails
    py_call(DW:wrapped_exec("
import random
def unreliable_function(x):
    if random.random() < 0.3:  # 30% success rate
        return x * 2
    else:
        raise ValueError('Random failure')
"), Results),
    
    py_call(Results:get('unreliable_function'), UnreliableFunc),
    
    % Call with retry logic
    py_call(HOF:call_with_retry(UnreliableFunc, 5, max_attempts=10), Result),
    format('Unreliable function result (with retry): ~w~n', [Result]).

% Example 4: Function timing
test_function_timing :-
    format('~n=== Example 4: Function Timing ===~n'),
    appendix_modules(DW, HOF),
    py_call(importlib:import_module('polynomial_ops'), PolyMod),
    
    % Time a polynomial operation
    py_call(HOF:call_with_timing(PolyMod:conv_mod2, [1,0,1], [1,1]), TimedResult),
    py_call(TimedResult:get('result'), Result),
    py_call(TimedResult:get('execution_time'), Time),
    format('Polynomial result: ~w (took ~w seconds)~n', [Result, Time]).

% Example 5: Partial application with BoundCallable
test_partial_application :-
    format('~n=== Example 5: Partial Application Comparison ===~n'),
    appendix_modules(DW, HOF),
    py_call(importlib:import_module('polynomial_ops'), PolyMod),
    
    % Method 1: Using BoundCallable (your approach)
    py_call(DW:wrapped_exec("
import types
dynamic_module = types.ModuleType('test_module')
dynamic_module.np = __import__('numpy')
conv_lambda = lambda self, a, b: self.np.mod(self.np.convolve(a, b), 2).tolist()
"), NS),
    
    py_call(NS:get('conv_lambda'), ConvLambda),
    py_call(NS:get('dynamic_module'), TestModule),
    py_call(DW:get_class_constructor('BoundCallable'), BoundCallable),
    py_call(BoundCallable(ConvLambda, TestModule), BoundConv),
    
    % Method 2: Using GeneralPartialApplication
    py_call(HOF:'GeneralPartialApplication'(ConvLambda, TestModule), PartialConv),
    
    % Test both methods
    py_call(DW:call_function(BoundConv, [1,0,1], [1,1]), Result1),
    py_call(DW:call_function(PartialConv, [1,0,1], [1,1]), Result2),
    
    format('BoundCallable result: ~w~n', [Result1]),
    format('PartialApplication result: ~w~n', [Result2]).

% Example 6: Processing pipeline
test_processing_pipeline :-
    format('~n=== Example 6: Processing Pipeline ===~n'),
    appendix_modules(DW, HOF),
    
    % Create preprocessing functions
    py_call(DW:wrapped_exec("
def normalize_coefficients(poly):
    max_val = max(abs(x) for x in poly) if poly else 1
    return [x / max_val for x in poly] if max_val > 0 else poly

def remove_zeros(poly):
    # Remove trailing zeros
    while poly and poly[-1] == 0:
        poly.pop()
    return poly or [0]

def scale_by_two(poly):
    return [x * 2 for x in poly]

operations = [normalize_coefficients, remove_zeros, scale_by_two]
"), NS),
    
    py_call(NS:get('operations'), Operations),
    
    % Create pipeline
    py_call(HOF:create_polynomial_pipeline(Operations), Pipeline),
    
    % Apply pipeline
    py_call(DW:call_function(Pipeline, [2, 4, 0, 0]), Result),
    format('Pipeline result for [2,4,0,0]: ~w~n', [Result]).

% Run all appendix examples
run_appendix_examples :-
    format('~n========== APPENDIX A: HIGHER-ORDER FUNCTION EXAMPLES ==========~n'),
    test_function_composition,
    test_function_filtering,
    test_function_retry,
    test_function_timing,
    test_partial_application,
    test_processing_pipeline,
    format('~n========== Appendix A examples complete ==========~n').

% Individual test predicates
test_composition :- test_function_composition.
test_filtering :- test_function_filtering.
test_retry :- test_function_retry.
test_timing :- test_function_timing.
test_partial :- test_partial_application.
test_pipeline :- test_processing_pipeline.
test_appendix :- run_appendix_examples.
