"""
basic_setup.py - Chapter 1: Basic Python setup (no external dependencies)

This file demonstrates simple Python functions that work with Janus
without requiring external packages like NumPy.
"""

def simple_add(a, b):
    """A basic function that adds two numbers."""
    return a + b

def list_multiply(lst, factor):
    """Multiply all elements in a list by a factor."""
    return [x * factor for x in lst]

def polynomial_example(coeffs, x):
    """
    Simple polynomial evaluation example.
    Shows how Python can handle mathematical operations for Prolog.
    """
    result = 0
    for i, coeff in enumerate(coeffs):
        result += coeff * (x ** i)
    return result

def create_sample_dict():
    """Create a sample dictionary for testing."""
    return {'name': 'JanusBridge', 'version': 1.0, 'working': True}

def process_dict_data(data_dict):
    """Process dictionary data - shows why DictWrapper is needed."""
    name = data_dict.get('name', 'Unknown')
    version = data_dict.get('version', 0.0)
    return f"{name} v{version}"

def conv_basic(a, b):
    """Basic convolution without external dependencies."""
    # Simple convolution implementation
    result = [0] * (len(a) + len(b) - 1)
    for i in range(len(a)):
        for j in range(len(b)):
            result[i + j] += a[i] * b[j]
    return result

def conv_mod2_basic(a, b):
    """Basic convolution modulo 2 without NumPy."""
    result = conv_basic(a, b)
    return [x % 2 for x in result]

if __name__ == "__main__":
    print("Chapter 1 Basic Setup Test (No Dependencies)")
    print(f"simple_add(3, 4) = {simple_add(3, 4)}")
    print(f"list_multiply([1, 2, 3], 2) = {list_multiply([1, 2, 3], 2)}")
    print(f"polynomial_example([1, 2, 1], 3) = {polynomial_example([1, 2, 1], 3)}")
    
    sample = create_sample_dict()
    print(f"Sample dict: {sample}")
    print(f"Processed: {process_dict_data(sample)}")
    
    print(f"Basic convolution [1,0,1] * [1,1] = {conv_basic([1,0,1], [1,1])}")
    print(f"Basic conv_mod2 [1,0,1] * [1,1] = {conv_mod2_basic([1,0,1], [1,1])}")
