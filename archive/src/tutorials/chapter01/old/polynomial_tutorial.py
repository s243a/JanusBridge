"""
polynomial_tutorial.py - Chapter 1: Advanced polynomial operations (requires NumPy)

This file shows the same operations but using NumPy for efficiency.
Demonstrates the progression from basic Python to scientific computing.
"""

def conv_mod2(a, b):
    """Convolution modulo 2 using NumPy for efficiency."""
    import numpy as np
    return np.mod(np.convolve(a, b), 2).tolist()

def advanced_polynomial_ops(coeffs1, coeffs2):
    """Demonstrate various polynomial operations with NumPy."""
    import numpy as np
    
    # Convert to numpy arrays
    p1 = np.array(coeffs1)
    p2 = np.array(coeffs2)
    
    # Convolution (polynomial multiplication)
    conv_result = np.convolve(p1, p2)
    conv_mod2_result = np.mod(conv_result, 2)
    
    return {
        'convolution': conv_result.tolist(),
        'convolution_mod2': conv_mod2_result.tolist(),
        'p1_sum': np.sum(p1).item(),
        'p2_sum': np.sum(p2).item()
    }

def compare_implementations(a, b):
    """Compare basic vs NumPy implementations."""
    # Basic implementation (import the function from basic_setup)
    import sys
    import os
    sys.path.append(os.path.dirname(__file__))
    
    try:
        from basic_setup import conv_mod2_basic
        basic_result = conv_mod2_basic(a, b)
    except ImportError:
        basic_result = "basic_setup.py not found"
    
    # NumPy implementation
    numpy_result = conv_mod2(a, b)
    
    return {
        'basic_implementation': basic_result,
        'numpy_implementation': numpy_result,
        'results_match': basic_result == numpy_result if isinstance(basic_result, list) else False
    }

if __name__ == "__main__":
    print("Chapter 1 Polynomial Tutorial (NumPy Required)")
    print(f"conv_mod2([1,0,1], [1,1]) = {conv_mod2([1,0,1], [1,1])}")
    
    result = advanced_polynomial_ops([1,0,1], [1,1])
    print(f"Advanced operations: {result}")
    
    comparison = compare_implementations([1,0,1], [1,1])
    print(f"Implementation comparison: {comparison}")
