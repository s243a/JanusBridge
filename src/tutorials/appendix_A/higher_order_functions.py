"""
higher_order_functions.py - Extended higher-order function utilities for JanusBridge

These functions extend the basic call_function approach to enable sophisticated
functional programming patterns across the Python-Prolog boundary.
"""

def call_with_filter(func, data, predicate):
    """Apply function only to elements that pass the predicate."""
    if callable(predicate):
        filtered_data = [x for x in data if predicate(x)]
        return func(filtered_data)
    else:
        # Simple value filtering
        filtered_data = [x for x in data if x > predicate]
        return func(filtered_data)

def call_if_valid(func, *args, validator=None):
    """Call function only if arguments pass validation."""
    if validator and not validator(*args):
        return None
    return func(*args)

def call_with_default(func, *args, default_value=None, **kwargs):
    """Call function with fallback to default value on error."""
    try:
        return func(*args, **kwargs)
    except Exception:
        return default_value

def call_with_transformation(func, args, transform_func):
    """Transform arguments before calling function."""
    if callable(transform_func):
        transformed_args = [transform_func(arg) for arg in args]
    else:
        # Simple numeric transformation
        transformed_args = [arg * transform_func for arg in args]
    return func(*transformed_args)

def compose_functions(func1, func2):
    """Create function composition func1(func2(x))."""
    return lambda *args, **kwargs: func1(func2(*args, **kwargs))

def call_with_sorted_args(func, args_list, key_func=None):
    """Call function with arguments sorted by key function."""
    sorted_args = sorted(args_list, key=key_func) if key_func else sorted(args_list)
    return func(*sorted_args)

def call_with_retry(func, *args, max_attempts=3, **kwargs):
    """Call function with retry logic."""
    last_error = None
    for attempt in range(max_attempts):
        try:
            return func(*args, **kwargs)
        except Exception as e:
            last_error = e
            if attempt == max_attempts - 1:
                raise e
    return None

def call_with_memoization(func, *args, cache=None, **kwargs):
    """Call function with result caching."""
    if cache is None:
        cache = {}
    key = str(args) + str(kwargs)
    if key not in cache:
        cache[key] = func(*args, **kwargs)
    return cache[key]

def call_with_timing(func, *args, **kwargs):
    """Call function and return result with timing information."""
    import time
    start_time = time.time()
    result = func(*args, **kwargs)
    end_time = time.time()
    return {
        'result': result,
        'execution_time': end_time - start_time,
        'function_name': getattr(func, '__name__', 'anonymous')
    }

# Extended partial application classes
class GeneralPartialApplication:
    """Extended partial application supporting multiple argument positions."""
    
    def __init__(self, func, *fixed_args, **fixed_kwargs):
        self.func = func
        self.fixed_args = fixed_args
        self.fixed_kwargs = fixed_kwargs
    
    def __call__(self, *args, **kwargs):
        # Combine fixed and new arguments
        combined_args = self.fixed_args + args
        combined_kwargs = {**self.fixed_kwargs, **kwargs}
        return self.func(*combined_args, **combined_kwargs)

class CurryableFunction:
    """Function that supports progressive argument application (currying)."""
    
    def __init__(self, func, arity):
        self.func = func
        self.arity = arity
        self.accumulated_args = []
    
    def __call__(self, *args):
        new_args = self.accumulated_args + list(args)
        if len(new_args) >= self.arity:
            # Execute function with required arguments
            return self.func(*new_args[:self.arity])
        else:
            # Return new curried function with accumulated arguments
            curried = CurryableFunction(self.func, self.arity)
            curried.accumulated_args = new_args
            return curried

# Factory functions for complex patterns
def create_polynomial_pipeline(operations_list):
    """Create a processing pipeline for polynomial operations."""
    def pipeline(poly):
        result = poly
        for operation in operations_list:
            if callable(operation):
                result = operation(result)
            else:
                # Assume it's a (function, args) tuple
                func, args = operation
                result = func(result, *args)
        return result
    return pipeline

def call_pipeline(pipeline_func, input_data, error_handler=None):
    """Execute pipeline with error handling."""
    try:
        return pipeline_func(input_data)
    except Exception as e:
        if error_handler:
            return error_handler(e, input_data)
        raise

def create_logging_wrapper(func, log_function=None):
    """Create a wrapper that logs function calls."""
    def wrapper(*args, **kwargs):
        if log_function:
            log_function(f"Calling {func.__name__} with args={args}, kwargs={kwargs}")
        result = func(*args, **kwargs)
        if log_function:
            log_function(f"Result: {result}")
        return result
    return wrapper

def create_validation_wrapper(func, input_validator=None, output_validator=None):
    """Create a wrapper that validates inputs and outputs."""
    def wrapper(*args, **kwargs):
        if input_validator and not input_validator(*args, **kwargs):
            raise ValueError("Input validation failed")
        result = func(*args, **kwargs)
        if output_validator and not output_validator(result):
            raise ValueError("Output validation failed")
        return result
    return wrapper

def create_polynomial_processor(preprocess_funcs=None, postprocess_funcs=None):
    """Factory for creating configured polynomial processors."""
    def processor(poly_func, *args, **kwargs):
        data = args[0] if args else []
        
        # Apply preprocessing
        if preprocess_funcs:
            for prep_func in preprocess_funcs:
                data = prep_func(data)
        
        # Apply main function
        result = poly_func(data, *args[1:], **kwargs)
        
        # Apply postprocessing
        if postprocess_funcs:
            for post_func in postprocess_funcs:
                result = post_func(result)
        
        return result
    return processor
