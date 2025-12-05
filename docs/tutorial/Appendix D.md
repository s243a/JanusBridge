# Appendix D: Proxy Design Patterns for Remote Python Integration

## Overview

This appendix explores advanced proxy patterns for handling complex remote Python objects in JanusBridge, particularly when dealing with RPyC's limitations and Janus/Prolog integration challenges. These patterns build on the remote execution capabilities from Appendix C, providing sophisticated object handling strategies.

## The Core Problems

When working with remote Python objects through RPyC and Janus:

1. **Serialization Issues**: Some objects (like `xml` package) lack `__str__` methods, causing serialization failures
2. **Missing Class Definitions**: Server-side classes not defined on the client cause Janus to return `[]` instead of proper proxies
3. **Two-Stage Method Calls**: Janus performs `getattr(obj, 'method_name')` then calls the result, which can bypass proxy logic
4. **Attribute Resolution Complexity**: Python's `__getattr__` interacts unexpectedly with special methods when accessed via strings

## Pattern 1: RootProxy (Hybrid Server Pattern)

The RootProxy pattern provides a hybrid approach that routes calls to either remote exposed methods or local helper methods. This is the foundation for more sophisticated proxy patterns.

### Implementation

```python
class RootProxy:
    def __init__(self, parent_proxy):
        self._parent_proxy = parent_proxy
        
    def __getattr__(self, name):
        # Try remote exposed_ method first
        exposed_name = 'exposed_' + name
        proxy = self._parent_proxy
        
        if hasattr(proxy.conn.root, exposed_name):
            def remote_method(*args, **kwargs):
                result = getattr(proxy.conn.root, exposed_name)(*args, **kwargs)
                print(f"{exposed_name} called with args={args}, kwargs={kwargs}, result={result}")
                return result
            return remote_method
            
        # Fallback to local methods
        if hasattr(proxy.local_methods, name):
            return getattr(proxy.local_methods, name)
            
        raise AttributeError(f"No remote or local method named '{name}'")
```

### Use Cases

- Custom RPyC services with exposed methods
- Hybrid services mixing classic and custom patterns
- Creating local routing functions that return remote objects

### Key Insight

The functions returned by `RootProxy` are **local Python functions** that call remote methods. This creates a challenge: when these functions return remote objects that Janus can't handle, we need additional wrapping strategies.

## Pattern 2: Server-Side Wrapping

For objects that can't be serialized or don't have client-side class definitions, we create wrappers on the server.

### Server-Side RemoteModuleWrapper

```python
# In setup_rpyc_server.py
class RemoteModuleWrapper:
    def __init__(self, module_proxy, module_name):
        self._proxy = module_proxy
        self._module_name = module_name
    
    @property
    def is_remoteWrapper(self):
        return True
    
    def __getattr__(self, name):
        return getattr(self._proxy, name)
    
    def __str__(self):
        return f"<RemoteModuleWrapper for '{self._module_name}'>"
    
    def __repr__(self):
        return self.__str__()
```


## Pattern 3: ClientModuleAdapter (Manual Wrapping)

For explicit control over wrapping, the ClientModuleAdapter provides manual wrapping capabilities.

```python
class ClientModuleAdapter:
    """Client-side wrapper for remote module proxies."""
    def __init__(self, remote_proxy):
        self._remote = remote_proxy

    def __getattr__(self, name):
        result = getattr(self._remote, name)
        # Note: This returns a client-side RemoteModuleWrapper
        # Different from the server-side version!
        return RemoteModuleWrapper(result, getattr(result, '__name__', name))
```

### Important Note

We have `RemoteModuleWrapper` defined differently on client and server. This should be refactored:
- Server: `ServerRemoteModuleWrapper` 
- Client: `ClientModuleWrapper`

## Pattern 4: AutoWrapProxy (Automatic Smart Wrapping)

The AutoWrapProxy pattern automatically wraps objects that Janus can't handle, providing seamless navigation through remote object hierarchies.

### Complete Working Implementation

```python
class AutoWrapProxy:
    """Automatically wraps RPyC proxies for better usability."""
    
    def __init__(self, remote_proxy, name=None, pre_shouldWrap=None, post_shouldWrap=None):
        # Use object.__setattr__ to avoid recursion during initialization
        object.__setattr__(self, '_remote', remote_proxy)
        object.__setattr__(self, '_name', name or self._get_safe_name(remote_proxy))
        
        object.__setattr__(self, 'pre_shouldWrap', pre_shouldWrap or (lambda x: False))
        object.__setattr__(self, 'post_shouldWrap', post_shouldWrap or (lambda x,y: y))
    
    def _get_safe_name(self, obj):
        """Safely get a name for the object."""
        try:
            if hasattr(obj, '__name__'):
                return obj.__name__
            elif hasattr(obj, '__class__'):
                return obj.__class__.__name__
            else:
                return str(type(obj).__name__)
        except:
            return 'UnknownProxy'
    
    def __getattr__(self, name):
        # Critical: Return our own __call__ method, not the wrapped object's
        if name == '__call__':
            return object.__getattribute__(self, '__call__')
        
        # Use object.__getattribute__ to avoid recursion
        _remote = object.__getattribute__(self, '_remote')
        attr = getattr(_remote, name)
        
        # Only wrap if needed
        if self.should_wrap(attr):
            result = AutoWrapProxy(attr, name)
            return result
        return attr
    
    def __call__(self, *args, **kwargs):
        _remote = object.__getattribute__(self, '_remote')
        result = _remote(*args, **kwargs)
        
        # Wrap the result if needed
        if self.should_wrap(result):
            return AutoWrapProxy(result, self._get_safe_name(result))
        return result
    
    def should_wrap(self, obj):
        # Use object.__getattribute__ to avoid recursion
        pre_shouldWrap = object.__getattribute__(self, 'pre_shouldWrap')
        post_shouldWrap = object.__getattribute__(self, 'post_shouldWrap')
        
        wrap_value = False
        
        if pre_shouldWrap(obj):
            wrap_value = True
        elif is_RemoteModuleWrapper(obj):
            wrap_value = True  # Server-side wrappers need client-side wrapping
        elif is_rpyc_proxy(obj) and not is_simple_type(obj):
            wrap_value = True
        elif is_routing_remote_method(obj):
            wrap_value = True  # Local functions that return remote objects
        
        if post_shouldWrap(obj, wrap_value):
            return True
        return False
    
    def __str__(self):
        try:
            proxied_type = type(object.__getattribute__(self, '_remote')).__name__
            name = object.__getattribute__(self, '_name')
        except Exception:
            proxied_type = "Unknown"
            name = "Unknown"
        return f"<AutoWrapProxy for '{name}' [{proxied_type}]>"
    
    def __repr__(self):
        try:
            name = object.__getattribute__(self, '_name')
        except Exception:
            name = "Unknown"
        return f"<AutoWrapProxy for '{name}' at {hex(id(self))}>"
```

### Key Implementation Details

1. **Careful Attribute Access**: Uses `object.__setattr__` and `object.__getattribute__` to avoid recursion
2. **Special Method Handling**: Explicitly returns its own `__call__` method to prevent Janus from bypassing the proxy
3. **Comprehensive Wrapping Logic**: Handles server-side wrappers, RPyC proxies, and local routing methods

### Helper Functions

```python
def is_rpyc_proxy(obj):
    """Check if an object is an RPyC proxy (netref)."""
    if hasattr(obj, '__class__') and getattr(obj.__class__, '__module__', '').startswith('rpyc.core.netref'):
        return True
    elif isinstance(obj, rpyc.core.netref.BaseNetref):
        return True
    return False

def is_RemoteModuleWrapper(obj):
    """Check for server-side wrapper."""
    return bool(getattr(obj, 'is_remoteWrapper', False))

def is_simple_type(obj):
    """Check if object is a simple type that doesn't need wrapping."""
    return isinstance(obj, (int, float, str, bytes, bool, type(None), list, dict, tuple, set))

def is_routing_remote_method(obj):
    """Detects if obj is a local routing function from RootProxy."""
    return (
        type(obj) is types.FunctionType and
        getattr(obj, '__name__', '') == 'remote_method' and
        'RootProxy.__getattr__' in getattr(obj, '__qualname__', '')
    )
```

## 
## Usage in SecureRPyCProxy

```python
class SecureRPyCProxy:
    @property
    def root(self):
        """Basic routing to exposed methods."""
        return RootProxy(self)
    
    @property       
    def wrapped_root(self):
        """Manual wrapping with ClientModuleAdapter."""
        return ClientModuleAdapter(self.root)
    
    @property
    def auto_root(self):
        """Automatic wrapping with AutoWrapProxy."""
        return AutoWrapProxy(self.root)
    
    @property
    def smart_root(self):
        """Intelligent wrapping with SmartAutoWrapProxy."""
        return SmartAutoWrapProxy(self.root)
```

## Usage Examples

### Example 1: Handling Problematic Modules

```prolog
% Direct access fails for xml module
% py_call(Proxy:modules:xml, XML).  % Returns []

% Solution 1: Server-side wrapping
?- py_call(Proxy:root:import_top_module('xml'), XMLModule).

% Solution 2: Automatic client-side wrapping
?- py_call(Proxy:auto_root:import_top_module('xml'), XMLModule),
   py_call(XMLModule:dom:minidom, Minidom).
```

### Example 2: Seamless Navigation

```prolog
% Navigate through complex object hierarchies
?- py_call(Proxy:auto_root:import_top_module('os'), OS),
   py_call(OS:path, PathModule),
   py_call(PathModule:'__name__', PathName).
% Result: PathName = 'ntpath' (on Windows)
```

## Key Lessons for Janus Integration

### 1. **Two-Stage Method Calls**

Janus performs method calls in two stages:
1. `getattr(obj, 'method_name')` 
2. Call the returned method

This can bypass proxy logic if not handled carefully. Solution: Check for special methods in `__getattr__`.

### 2. **Client-Side Objects and Janus**

- Janus CAN create proxies for client-side objects if the class is imported
- Janus returns `[]` for objects it can't understand
- Server-side objects (RPyC netrefs) are handled differently than client-side objects

### 3. **Attribute Access Patterns**

Use `object.__setattr__` and `object.__getattribute__` to:
- Avoid infinite recursion
- Prevent inadvertent proxy calls
- Ensure correct method resolution

## Debugging Strategies

```python
import logging
logger = logging.getLogger('JanusBridge.Proxy')

class DebugAutoWrapProxy(AutoWrapProxy):
    def __getattr__(self, name):
        logger.debug(f"__getattr__ called for: {name}")
        return super().__getattr__(name)
    
    def __call__(self, *args, **kwargs):
        logger.debug(f"__call__ with args={args}, kwargs={kwargs}")
        result = super().__call__(*args, **kwargs)
        logger.debug(f"__call__ returning: {type(result)}")
        return result
```


## Testing and Integration

### Testing Proxy Patterns


```python
def test_proxy_patterns():
    # Test each proxy type
    proxy = create_connection()
    
    # Test root proxy
    result1 = proxy.root.some_method()
    
    # Test wrapped root
    result2 = proxy.wrapped_root.modules.sys
    
    # Test auto root
    result3 = proxy.auto_root.deep.nested.access
```
## Summary

The proxy patterns form a hierarchy of solutions:

1. **RootProxy**: Foundation for routing to remote methods
2. **Server-Side Wrapping**: Handle non-serializable objects
3. **ClientModuleAdapter**: Manual control over wrapping
4. **AutoWrapProxy**: Automatic wrapping with Janus compatibility
5. **SmartAutoWrapProxy**: Intelligent wrapping based on local class availability

Choose the appropriate level based on your needs:
- Development/debugging: AutoWrapProxy for maximum visibility
- Production with known classes: SmartAutoWrapProxy for efficiency
- Future: Dynamic class transfer for transparent remoting

These patterns, combined with the connection security from Appendix C, provide a complete solution for sophisticated remote Python integration in JanusBridge.