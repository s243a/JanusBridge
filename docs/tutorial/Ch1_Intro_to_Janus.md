# JanusBridge: Advanced Python-Prolog Integration

## Chapter 1: Introduction to Janus Integration

### Why Integrate Python and Prolog?

Python and Prolog represent two powerful but fundamentally different programming paradigms. Python excels at numerical computation, data science, and has vast libraries like NumPy, SciPy, and TensorFlow. Prolog shines at symbolic reasoning, constraint solving, and logical inference. The **JanusBridge** project demonstrates how to effectively combine these strengths.

Consider a Reed-Muller code analysis problem: you need Prolog's pattern matching for logical transformations and Python's NumPy for efficient polynomial arithmetic. Traditional approaches force you to choose one language or suffer through crude integration via files or subprocess calls.

### The Challenge: Dictionary Management in Janus

When we first attempted Python-Prolog integration using SWI-Prolog's Janus interface, a fundamental challenge emerged: **Python dictionaries don't behave predictably across the language boundary**. This led to the creation of our core utility, `dict_wrapper.py`.

#### The Problem:

**Code Block 1.1: How not to retrieve a dictionary value**
```prolog
% This seems simple but breaks in complex scenarios
?- py_call(dict(a=1, b=2), MyDict),
   py_call(MyDict.get('a'), Value).
```

Janus restricts direct method calls on Python objects to maintain **predictable backtracking**. You can't simply call `dict.get()` or `dict.update()` directly through the Prolog interface.

#### Our Solution: DictWrapper


**Code Block 1.2a: Introducing the DictWrapper Class**
```python
# dict_wrapper.py - Our first and most essential utility
class DictWrapper:
    def __init__(self, arg=None, **args):
        if arg is None:
            self.dict = dict(**args)
        else:
            self.dict = arg
            self.dict.update(dict(**args))
    
    def get(self, key):
        return self.dict.get(key)
    
    def set(self, key, value):
        self.dict[key] = value
        
    def update(self, other):
        if hasattr(other, 'dict'):  # Another DictWrapper
            self.dict.update(other.dict)
        else:  # Assume it's a dictionary-like object
            self.dict.update(other)
```
and on the prolog side:

**Code Block 1.2b: Example DictWrapper Ussage**
```prolog
% import DictWrapper
py_call(importlib:import_module('dict_wrapper'), DW),

% Create a wrapped python Dictionary
py_call(DW:'DictWrapper'(name='JanusBridge', version=1.0, status='working'), WrappedDict),

% Set the Chapter
py_call(WrappedDict:set('chapter', 1), _), 

# Get and print the Chapter Number
py_call(WrappedDict:get('chapter'), Chapter),
format('After set(''chapter'', 1): ~w~n', [Chapter]),
```
* See "dict_wrapper_example" in chapter01_tutorial.pl for a more extensive example.

This wrapper provides **Janus-safe** dictionary operations that work reliably across the language boundary.

### A Working Example

Let's see JanusBridge in action with a simple but complete example:

#### Python Side (polynomial_ops.py)

**Code Block 1.3a: Convolution with numpy
```python
import numpy as np

def conv_mod2(a, b):
    """Convolution modulo 2 for polynomial arithmetic."""
    return np.mod(np.convolve(a, b), 2).tolist()
```

#### Prolog Side

**Code Block 1.3b: Convolution in prolog with numpy**
```prolog
:- use_module(library(janus)).

% Setup and use Python function
compute_polynomial_product :-
    py_call(importlib:import_module('polynomial_ops'), PolyMod),
    py_call(PolyMod:conv_mod2([1,0,1], [1,1]), Result),
    format('Polynomial product: ~w~n', [Result]).

?- compute_polynomial_product.
% Output: Polynomial product: [1,1,1]
```
*  

This works, but what if you want to **extract** the function and use it independently? Or pass it between different Python execution contexts? These scenarios require more sophisticated patterns.

### The Evolution: From Simple Calls to Advanced Patterns

Our JanusBridge project addresses progressively complex integration challenges:

1. **Basic Function Calls** - Simple interoperability
2. **Dictionary Management** - Reliable data exchange  
3. **Dynamic Code Execution** - Runtime Python generation
4. **Closure Preservation** - Maintaining function context
5. **Module System Integration** - Full Python ecosystem access

### What You'll Learn

This guide teaches you to build robust, production-ready Python-Prolog integration systems. By the end, you'll understand:

- **Environment Management**: Custom Python setups and path configuration
- **Namespace Control**: Executing Python code with controlled contexts  
- **Closure Patterns**: Creating portable functions that carry their context
- **Meta-programming**: Runtime class access and function generation
- **Module Integration**: Dynamic module creation and sys.modules registration
- **Design Patterns**: Factory functions, decorators, and partial application

### The JanusBridge Philosophy

Our approach emphasizes:

**Explicit Over Implicit**: Make integration boundaries clear and controlled
**Context Preservation**: Functions should be portable with their execution environment  
**Prolog-Friendly**: Design Python utilities that work naturally from Prolog
**Production-Ready**: Handle errors, edge cases, and performance considerations

### Prerequisites

- Basic Python knowledge (functions, classes, modules)
- Basic Prolog knowledge (predicates, unification, queries)  
- SWI-Prolog with Janus support installed
- Python environment with NumPy (examples use scientific computing)

### Getting Started

Clone the JanusBridge repository and examine the core files:

```
JanusBridge/
├── src/
│   ├── core/                    # Core library code (dict_wrapper.py, etc.)
│   │   ├── dict_wrapper.py
│   │   ├── exportable_functions.py
│   │   ├── polynomial_ops.py
│   │   └── reed_muller_ops.py
│   ├── examples/                # Production-ready demonstrations
│   │   ├── python_test_module_patterns.pl
│   │   ├── basic_integration_demo.py
│   │   └── advanced_patterns_demo.pl
│   └── tutorials/               # Tutorial chapter code
│       ├── chapter01/
│       │   ├── basic_setup.py
│       │   └── first_integration.pl
│       ├── chapter02/
│       │   ├── environment_setup.py
│       │   └── winpython_demo.pl
│       └── chapter03/
│           ├── wrapped_exec_demo.py
│           └── namespace_examples.pl
├── scripts/                     # Environment setup scripts
│   ├── init.pl
│   ├── setup_janus_console.bat
│   └── install_requirements.py
├── docs/
│   └── tutorial/                # Markdown → LaTeX documentation
├── tests/
└── README.md

```

The `dict_wrapper.py` file (imported as `DW` throughout our code) contains the fundamental utilities that make advanced integration possible. Every pattern in this guide builds on these foundations.

### What's Next

**Chapter 2** covers environment setup and the crucial `setup_winpython_env` pattern that lets you use custom Python environments from Prolog. This is essential for real-world projects where you need specific packages or Python versions.

**Chapter 3** introduces `wrapped_exec` - our solution for dynamic Python code execution that maintains proper namespace control. This pattern enables runtime code generation and is the foundation for more advanced techniques.

The journey from simple function calls to sophisticated meta-programming patterns mirrors the evolution of the JanusBridge project itself - each chapter builds naturally on challenges encountered in real integration scenarios.

---

*JanusBridge emerged from practical need: integrating symbolic Prolog reasoning with numerical Python computation for Reed-Muller code analysis. The patterns you'll learn solve real problems encountered in production systems.*


## Chapter 1 Exercises

### Recommended approach to the exercises

The recommended way to approach these exercises is to:
1. run `init.pl` (located in the scripts folder)
2. use the loaded tutorial navigation commands (see Exercise 1.1)

`init.pl` has two types of navigation commands.

To see the list of navigation commands type:
`nav_help.`

The first type of navigation command simply changes the directory to the directory containing the exercise scripts. For instance you can go to the directory directory containing the chapter one tutorial scripts with either the commands:
`cd1.`or
cd_tutorial(1).

Once in the directory you can load them the standard prolog way:
`[chapter01_tutorial.pl].`

The last steps (i.e. changing the directory and loading the tutorial code), can be done in one step. For instance, for chapter one either of the following commands can be used:

`go1.` or
`cd_and_load_tutorial(1).`
### Alternative approach to the exercises

Alternatively one can change to the directory open a terminal in the director (e.g. cmd) and then open prolog with either the commands:
swipl or:
swipl-win

the related files (swipl.exe or swipl-win.exe), must be in the search path. The .exe should be optional when calling the command.

However, init.pl sets up the search path, so that the tutorial files can find files in key directories. For example:
```prolog
atom_concat(InitDir, '/../src/core', CorePath),
...
assert(user:file_search_path(janus_core, CorePath)),
```
and so not all commands in the tutorial are guaranteed to work in this alternate approach, without either setting up the search path in an alternate way, or using relative addressing, for finding key files.

That said, one might want to use this alternate approach, if they are working on code that is meant to be standalone, and independent of anything set up in init.pl.

### Exercise 1.1: Environment Setup
**Objective**: Verify your JanusBridge environment is working correctly.

**Tasks**:
1. Run `scripts/setup_janus_console.bat`
2. Execute the following commands:
   ```
   ?- janus_init_dir(Dir).
   ?- py_call(importlib:import_module('dict_wrapper'), DW).
   ```
3. **Expected Output**: Should show your scripts directory and successful module loading
4. **Troubleshooting**: If this fails, review the manual tests in `scripts/README.md`

### Exercise 1.2: Dictionary Problem Demonstration  
**Objective**: Experience the dictionary access problem firsthand.

**Tasks**:
1. Navigate to Chapter 1 and load the tutorial file (i.e. chapter01_tutorial.pl): 
   `?- go1.`
2. Run: 
   `?- dict_wrapper_example.`
3. **Observe**: Note the error message when direct dictionary access fails
4. **Compare**: How does the DictWrapper solution differ between "Code Block 1.2" in the tutorial vs "Example 1.1.3" in the sample code (i.e. chapter01_tutorial.pl)?
5. **Analysis**: What additional functionality does the full example provide?
* Note: "Example 1.1.3" is located in :
  `/src/tutorials\chapter01\chapter01_tutorial.pl`
### Exercise 1.3: Full Test
**Objective**: Test your full setup for tutorial 1. Not all tests are guaranteed to pass.

**Tasks**:
1. Navigate to Chapter 1 and load the tutorial file (i.e. chapter01_tutorial.pl): 
   `?- go1.`
2. Run all tests via the following command: 
   `?- test_all_ch1
3. **Observe**: 
	1. the same error as Exercise 1.2
	2. tests 1.1.1 to 1.1.6 should pas (the error mentioned above is expected and caught)
	3. tests  1.2.1 to 1.2.3 will only pass if numpy is sucessfuuly installed. We will discuss python and numpy setup in the next chapter. For now simply print the output, which will be either the error message or successful tests for 1.2.1 to 1.2.3`

### **Chapter 1 Exercise Progression**

```markdown
### Exercise 1.1: First Steps
?- go1.
?- test_all_ch1.

### Exercise 1.2: Basic Integration Patterns  
Compare Code Block 1.3 with `hello_world_example`

### Exercise 1.3: Dictionary Problem Deep Dive
Run `dict_wrapper_example` and analyze the error handling

### Exercise 1.4: Function Factory Analysis
Compare the two calling methods in `factory_example`

### Exercise 1.5: Advanced Patterns
Explore the complete examples in `src/examples/python_test_module_patterns.pl`
```

## **Exercise Validation**

This section gives more info on what to expect from the above exercisers:


**Expected Output for Exercise 3.2**:
```
ERROR (expected): error(type_error(atom,dict),context(janus:py_call/2,_7572))
```
This error can be resolved by using the DictWrapper Class:
`WrappedDict.get('name') = JanusBridge`

**If you see different output**: [troubleshooting guidance]


