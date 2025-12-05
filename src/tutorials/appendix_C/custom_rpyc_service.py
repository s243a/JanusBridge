#!/usr/bin/env python3
"""
custom_rpyc_service.py - Custom RPyC service exposing dict_wrapper functionality

This demonstrates a non-classic RPyC service that provides controlled access
to JanusBridge capabilities without exposing the entire Python runtime.
"""

import rpyc
from rpyc.utils.server import ThreadedServer
import sys
import os

# Import dict_wrapper - adjust path as needed
sys.path.insert(0, os.path.join(os.path.dirname(__file__), 'core'))
try:
    from dict_wrapper import DictWrapper, wrapped_exec, call_function
except ImportError:
    print("Warning: dict_wrapper not found, basic functionality only")
    DictWrapper = None

class JanusBridgeService(rpyc.Service):
    """
    Custom RPyC service that exposes dict_wrapper functionality.
    
    This is more secure than ClassicService as it only exposes
    specific methods, not the entire Python runtime.
    """
    
    def on_connect(self, conn):
        """Called when a client connects."""
        print(f"Client connected from {conn._channel.stream.sock.getpeername()}")
    
    def on_disconnect(self, conn):
        """Called when a client disconnects."""
        print("Client disconnected")
    
    def exposed_get_dict_wrapper_class(self):
        """
        Expose the DictWrapper class for client use.
        This gives clients powerful capabilities while maintaining some control.
        """
        if DictWrapper is None:
            raise ImportError("dict_wrapper module not available")
        return DictWrapper
    
    def exposed_create_dict_wrapper(self, **kwargs):
        """Create a DictWrapper instance with given keyword arguments."""
        if DictWrapper is None:
            raise ImportError("dict_wrapper module not available")
        return DictWrapper(**kwargs)
    
    def exposed_wrapped_exec(self, code, initial_vars=None):
        """
        Execute Python code in a controlled manner.
        Returns a DictWrapper with the results.
        """
        if DictWrapper is None:
            # Fallback implementation
            namespace = initial_vars or {}
            exec(code, {'__builtins__': __builtins__}, namespace)
            return namespace
        
        return wrapped_exec(code, initial_vars)
    
    def exposed_call_function(self, func, *args, **kwargs):
        """
        Call a function with given arguments.
        Useful for calling functions returned by wrapped_exec.
        """
        if callable(func):
            return func(*args, **kwargs)
        else:
            raise TypeError(f"Object {func} is not callable")
    
    def exposed_import_module(self, module_name):
        """
        Controlled module import.
        You can add a whitelist here for security.
        """
        # Example whitelist (customize for your needs)
        whitelist = [
            'math', 'json', 'datetime', 'collections',
            'itertools', 'functools', 'numpy', 'pandas'
        ]
        
        if module_name not in whitelist:
            raise ImportError(f"Module '{module_name}' not in whitelist")
        
        return __import__(module_name)
    
    def exposed_eval_expression(self, expression, context=None):
        """
        Evaluate a Python expression in a controlled context.
        More limited than exec but safer.
        """
        if context is None:
            context = {}
        
        # Restrict builtins for safety
        safe_builtins = {
            'abs': abs, 'all': all, 'any': any, 'bool': bool,
            'dict': dict, 'float': float, 'int': int, 'len': len,
            'list': list, 'max': max, 'min': min, 'pow': pow,
            'range': range, 'round': round, 'sorted': sorted,
            'str': str, 'sum': sum, 'tuple': tuple, 'zip': zip
        }
        
        return eval(expression, {'__builtins__': safe_builtins}, context)


class JanusBridgeServiceUnrestricted(JanusBridgeService):
    """
    Unrestricted version that doesn't use whitelists.
    Use only in trusted environments!
    """
    
    def exposed_import_module(self, module_name):
        """Import any module without restrictions."""
        return __import__(module_name)
    
    def exposed_eval_expression(self, expression, context=None):
        """Evaluate with full builtins available."""
        if context is None:
            context = {}
        return eval(expression, {'__builtins__': __builtins__}, context)


def start_custom_service(port=18812, restricted=True):
    """
    Start the custom RPyC service.
    
    Args:
        port: Port to listen on
        restricted: If True, use whitelist restrictions
    """
    ServiceClass = JanusBridgeService if restricted else JanusBridgeServiceUnrestricted
    
    print(f"Starting JanusBridge {'Restricted' if restricted else 'Unrestricted'} Service")
    print(f"Listening on port {port}")
    print("This service exposes dict_wrapper functionality")
    print("without full ClassicService access")
    
    server = ThreadedServer(
        ServiceClass,
        port=port,
        protocol_config={
            "allow_all_attrs": True,
            "allow_pickle": False  # Safer without pickle
        }
    )
    
    try:
        server.start()
    except KeyboardInterrupt:
        print("\nShutting down...")


if __name__ == '__main__':
    import argparse
    
    parser = argparse.ArgumentParser(description='JanusBridge Custom RPyC Service')
    parser.add_argument('--port', type=int, default=18812,
                       help='Port to listen on (default: 18812)')
    parser.add_argument('--unrestricted', action='store_true',
                       help='Run without whitelist restrictions (development only!)')
    
    args = parser.parse_args()
    
    start_custom_service(args.port, restricted=not args.unrestricted)