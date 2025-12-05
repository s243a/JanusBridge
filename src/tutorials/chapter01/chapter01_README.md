# Chapter 1: Getting Started with Janus Python-Prolog Integration

This chapter provides a progressive introduction to using Python from Prolog with Janus.

## Files

### No Dependencies Required
- `chapter01_basic.py` - Basic Python functions that work without any external libraries
- `chapter01_tutorial.pl` - The main tutorial file with all examples

### NumPy Required
- `chapter01_numpy.py` - Advanced examples using NumPy for efficient computation

## Running the Tutorial

### Quick Start (No Dependencies)
```prolog
?- [chapter01_tutorial].
?- test_basic.
```

This runs all basic examples that don't require any Python packages.

### Full Tutorial (With NumPy)
```prolog
?- [chapter01_tutorial].
?- test_all.
```

This attempts all examples, including NumPy-based ones.

### Individual Examples

```prolog
% Test the simple polynomial example from the text
?- compute_polynomial_product.
Polynomial product: [1,1,1,1]

% Run specific examples
?- hello_world_example.
?- arithmetic_example.
?- class_example.
?- basic_polynomial_example.
?- factory_example.
```

## Example Progression

1. **Hello World** - Basic function calls
2. **Arithmetic** - Passing numbers and lists
3. **Classes** - Creating and using Python objects
4. **Polynomials** - Algorithm without dependencies
5. **Factories** - Functions that return functions
6. **NumPy** - Efficient implementations (if available)

## Key Concepts Demonstrated

- Importing Python modules: `py_call(importlib:import_module('module_name'), Mod)`
- Calling functions: `py_call(Mod:function_name(args), Result)`
- Creating objects: `py_call(Mod:'ClassName'(args), Object)`
- Method calls: `py_call(Object:method_name(args), Result)`
- Handling missing dependencies gracefully with `catch/3`

## Notes

- The basic examples work on any Python installation
- NumPy examples demonstrate more efficient algorithms but are optional
- The polynomial multiplication example is provided in both versions:
  - Basic: Pure Python implementation for learning
  - NumPy: Efficient implementation using convolution