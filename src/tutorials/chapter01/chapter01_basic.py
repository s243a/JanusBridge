"""
chapter01_basic.py - Basic Python functions for Janus tutorial
No external dependencies required.
"""

def greet(name):
    """Simple greeting function."""
    return f"Hello, {name}!"

def add_numbers(a, b):
    """Add two numbers."""
    return a + b

def list_sum(numbers):
    """Sum a list of numbers."""
    return sum(numbers)

def poly_multiply_simple(poly1, poly2):
    """
    Simple polynomial multiplication (without numpy).
    For educational purposes - shows the algorithm clearly.
    """
    result = [0] * (len(poly1) + len(poly2) - 1)
    
    for i, coeff1 in enumerate(poly1):
        for j, coeff2 in enumerate(poly2):
            result[i + j] += coeff1 * coeff2
    
    return result

def poly_multiply_mod2(poly1, poly2):
    """
    Polynomial multiplication modulo 2 (without numpy).
    Used in Reed-Muller codes and Boolean algebra.
    """
    result = [0] * (len(poly1) + len(poly2) - 1)
    
    for i, coeff1 in enumerate(poly1):
        for j, coeff2 in enumerate(poly2):
            result[i + j] = (result[i + j] + coeff1 * coeff2) % 2
    
    return result

def make_multiplier(factor):
    """Factory function that returns a configured multiplier."""
    def multiply(x):
        return x * factor
    return multiply

# Example of a class
class Calculator:
    """Simple calculator class for demonstration."""
    
    def __init__(self, initial_value=0):
        self.value = initial_value
    
    def add(self, x):
        self.value += x
        return self.value
    
    def multiply(self, x):
        self.value *= x
        return self.value
    
    def reset(self):
        self.value = 0
        return self.value
    
    def get_value(self):
        return self.value