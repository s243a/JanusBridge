# JanusBridge: Advanced Python-Prolog Integration

## Chapter 1: Introduction to Janus Integration

### Why Integrate Python and Prolog?

Python and Prolog represent two powerful but fundamentally different programming paradigms. Python excels at numerical computation, data science, and has vast libraries like NumPy, SciPy, and TensorFlow. Prolog shines at symbolic reasoning, constraint solving, and logical inference. The **JanusBridge** project demonstrates how to effectively combine these strengths.

Consider a Reed-Muller code analysis problem: you need Prolog's pattern matching for logical transformations and Python's NumPy for efficient polynomial arithmetic. Traditional approaches force you to choose one language or suffer through crude integration via files or subprocess calls.

### The Challenge: Dictionary Management in Janus

When we first attempted Python-Prolog integration using SWI-Prolog's Janus interface, a fundamental challenge emerged: **Python dictionaries don't behave predictably across the language boundary**. This led to the creation of our core utility, `dict_wrapper.py`.

#### The Problem

```prolog
% This seems simple but breaks in complex scenarios
?- py_call(dict(a=1, b=2), MyDict),
   py_call(MyDict.get('a'), Value).
```

Janus restricts direct method calls on Python objects to maintain **predictable backtracking**. You can't simply call `dict.get()` or `dict.update()` directly through the Prolog interface.

#### Our Solution: DictWrapper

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

This wrapper provides **Janus-safe** dictionary operations that work reliably across the language boundary.

### A Working Example

Let's see JanusBridge in action with a simple but complete example:

#### Python Side (polynomial_ops.py)
```python
import numpy as np

def conv_mod2(a, b):
    """Convolution modulo 2 for polynomial arithmetic."""
    return np.mod(np.convolve(a, b), 2).tolist()
```

#### Prolog Side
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
│   ├── dict_wrapper.py          # Core utilities (DW)
│   ├── exportable_functions.py  # Self-contained functions
│   └── polynomial_ops.py        # Example domain code
├── examples/
│   └── python_test_module_patterns.pl  # Comprehensive examples
└── docs/
    └── tutorial/                # This guide
```

The `dict_wrapper.py` file (imported as `DW` throughout our code) contains the fundamental utilities that make advanced integration possible. Every pattern in this guide builds on these foundations.

### What's Next

**Chapter 2** covers environment setup and the crucial `setup_winpython_env` pattern that lets you use custom Python environments from Prolog. This is essential for real-world projects where you need specific packages or Python versions.

**Chapter 3** introduces `wrapped_exec` - our solution for dynamic Python code execution that maintains proper namespace control. This pattern enables runtime code generation and is the foundation for more advanced techniques.

The journey from simple function calls to sophisticated meta-programming patterns mirrors the evolution of the JanusBridge project itself - each chapter builds naturally on challenges encountered in real integration scenarios.

---

*JanusBridge emerged from practical need: integrating symbolic Prolog reasoning with numerical Python computation for Reed-Muller code analysis. The patterns you'll learn solve real problems encountered in production systems.*

[1] https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/c05cf376-3ee2-4a7b-9a6a-a184724481b4/exportable_functions.py.txt
[2] https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/6c7971bc-4fdd-46e4-bc3e-bc6e5524eee4/polynomial_ops.py.txt
[3] https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/9965e1d4-2126-49fc-87ac-8ceb513db635/reed_muller_ops.py.txt
[4] https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/0e0721a0-dc2e-4361-8621-251c366fe257/dict_wrapper.py.txt
[5] https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/21ea9ea1-4309-4a03-aff5-fde70f167e19/python_test_module_patterns.pl.txt
[6] https://mimo.org/glossary/python/dictionary-dict-function
[7] https://arxiv.org/pdf/2308.15893.pdf
[8] https://www.dataquest.io/blog/python-dictionaries/
[9] https://www.digitalocean.com/community/tutorials/python-add-to-dictionary
[10] https://stackoverflow.com/questions/52593803/how-to-set-the-python-type-hinting-for-a-dictionary-variable
[11] https://www.ionos.ca/digitalguide/websites/web-development/python-dictionary/
[12] https://www.youtube.com/watch?v=Hgcd86lQc70
[13] https://scribehow.com/library/project-documentation-examples
[14] https://www.swi-prolog.org/pldoc/man?section=janus-call-prolog
[15] https://janus.conf.meetecho.com/docs/rest.html