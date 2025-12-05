"""
chapter01_numpy.py - Tutorial-specific NumPy examples

This module contains functions unique to the tutorial that demonstrate
NumPy capabilities beyond polynomial operations.
"""

import numpy as np

# Tutorial-specific functions only
def array_stats(data):
    """Calculate basic statistics of an array."""
    arr = np.array(data)
    return {
        'mean': float(np.mean(arr)),
        'std': float(np.std(arr)),
        'min': float(np.min(arr)),
        'max': float(np.max(arr)),
        'sum': float(np.sum(arr))
    }

def matrix_multiply(matrix1, matrix2):
    """Matrix multiplication using numpy."""
    m1 = np.array(matrix1)
    m2 = np.array(matrix2)
    result = np.matmul(m1, m2)
    return result.tolist()

# NO imports from core needed - tutorial functions are independent
