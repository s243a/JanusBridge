"""
remote_execution.py - Fixed version with clean warning system
"""

import rpyc
import subprocess
import time
import warnings
import getpass
import os
import stat
import pathlib
import traceback 
import types
import logging
from contextlib import contextmanager

logger = logging.getLogger("janusbridge.remote")
logger.info("This is INFO before setup_logging.")  # May or may not show, depending on prior config

def setup_logging(level=logging.INFO, format_str=None):
    """
    Set up logging for janusbridge.remote or the current module.
    Can be called explicitly by Janus or user code.
    """
    format_str = format_str or "%(asctime)s [%(levelname)s] %(name)s: %(message)s"
    logging.basicConfig(level=level, format=format_str)
    
    logger.info("Logging configured via setup_logging")

#from dict_wrapper import DictWrapper, wrapped_exec, call_function
try:
    # Try relative import first (when loaded as package)
    from .dict_wrapper import DictWrapper, wrapped_exec, call_function
except ImportError:
    # Fall back to absolute import (when loaded directly)
    from dict_wrapper import DictWrapper, wrapped_exec, call_function
    
class ConfigurableRPyCBridge:
    """
    RPyC bridge with configurable security tunneling.
    """
    
    def __init__(self, host, tunnel_type='ssh', **kwargs):
        self.host = host
        self.tunnel_type = tunnel_type
        self.connection = None
        self.ssh_process = None
        self.config = self._setup_config(**kwargs)
        
        # Security warnings - ONLY ONCE
        if tunnel_type == 'unsecured':
            self._warn_unsecured_connection()
    
    def _setup_config(self, **kwargs):
        """Setup configuration based on tunnel type."""
        config = {
            'remote_port': kwargs.get('remote_port', 18812),
            'local_port': kwargs.get('local_port', 18813),
        }
        
        if self.tunnel_type == 'ssh':
            config.update({
                'ssh_user': kwargs.get('ssh_user', getpass.getuser()),
                'ssh_password': kwargs.get('ssh_password'),
                'ssh_port': kwargs.get('ssh_port', 22)
            })
        elif self.tunnel_type == 'ssl':
            config.update({
                'keyfile': kwargs.get('keyfile', 'client.key'),
                'certfile': kwargs.get('certfile', 'client.cert'),
                'ca_certs': kwargs.get('ca_certs', 'ca.cert')
            })
        
        return config
    
    def _warn_unsecured_connection(self):
        """Clean, single warning for unsecured connections."""
        print("=" * 60)
        print("⚠️  UNSECURED CONNECTION WARNING ⚠️")
        print("=" * 60)
        print("You are using an UNSECURED RPyC connection!")
        print()
        print("This means:")
        print("• All data transmitted in PLAIN TEXT")
        print("• No authentication - anyone can connect") 
        print("• Full Python access to remote host")
        print("• Network traffic is completely visible")
        print()
        print("This mode should ONLY be used for:")
        print("✓ Learning and development")
        print("✓ Isolated virtual machines")
        print("✓ Trusted local networks")
        print("✓ VPN-secured networks with trusted services only")
        print("✓ Networks with external security controls (firewalls, etc.)")
        print()
        print("For internet/untrusted networks, use 'ssh' or 'ssl' tunnel types.")
        print("=" * 60)
        
        response = input("\nAre you in one of these scenarios? (type 'YES' to continue): ")
        if response != 'YES':
            raise ConnectionAbortedError("Unsecured connection cancelled by user")
        
        print("⚠️  Proceeding with unsecured connection as requested...")
    
    @contextmanager
    def secure_connection(self):
        """Context manager for secure RPyC connections."""
        try:
            if self.tunnel_type == 'ssh':
                with self._ssh_tunnel():
                    yield self._connect_via_tunnel()
            elif self.tunnel_type == 'ssl':
                yield self._connect_ssl()
            elif self.tunnel_type == 'unsecured':
                yield self._connect_unsecured()
            else:
                raise ValueError(f"Unknown tunnel type: {self.tunnel_type}")
        finally:
            self._cleanup()
    
    @contextmanager  
    def _ssh_tunnel(self):
        """Create SSH tunnel for secure RPyC connection."""
        ssh_user = self.config['ssh_user']
        ssh_port = self.config['ssh_port'] 
        local_port = self.config['local_port']
        remote_port = self.config['remote_port']
        
        ssh_cmd = [
            'ssh', '-L', f'{local_port}:localhost:{remote_port}',
            '-p', str(ssh_port),
            '-N',
            f'{ssh_user}@{self.host}'
        ]
        
        if self.config.get('ssh_password'):
            ssh_cmd = ['sshpass', '-p', self.config['ssh_password']] + ssh_cmd
        
        print(f"Creating SSH tunnel: {ssh_user}@{self.host}:{ssh_port}")
        print(f"Tunnel: localhost:{local_port} -> {self.host}:{remote_port}")
        
        try:
            self.ssh_process = subprocess.Popen(
                ssh_cmd,
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE
            )
            
            time.sleep(3)
            
            if self.ssh_process.poll() is not None:
                stderr = self.ssh_process.stderr.read().decode()
                raise ConnectionError(f"SSH tunnel failed: {stderr}")
            
            print("✓ SSH tunnel established")
            yield
            
        finally:
            if self.ssh_process:
                self.ssh_process.terminate()
                self.ssh_process.wait()
                print("✓ SSH tunnel closed")
    
    def _connect_via_tunnel(self):
        """Connect to RPyC server via SSH tunnel."""
        local_port = self.config['local_port']
        print(f"Connecting to RPyC server via tunnel (localhost:{local_port})")
        
        conn = rpyc.connect('localhost', local_port)
        return SecureRPyCProxy(conn, self.tunnel_type, self.config)
    
    def _connect_ssl(self):
        """Connect to RPyC server via SSL/TLS."""
        print(f"Connecting to RPyC server via SSL ({self.host})")
        
        conn = rpyc.ssl_connect(
            self.host, 
            self.config['remote_port'],
            keyfile=self.config['keyfile'],
            certfile=self.config['certfile'],
            ca_certs=self.config['ca_certs']
        )
        return SecureRPyCProxy(conn, self.tunnel_type, self.config)
        
    def _cleanup(self):
        """Cleanup resources."""
        if hasattr(self, 'ssh_process') and self.ssh_process:
            try:
                self.ssh_process.terminate()
                self.ssh_process.wait(timeout=3)
            except Exception as e:
                print(f"⚠️  SSH cleanup warning: {str(e)}")
        if hasattr(self, 'connection') and self.connection:
            try:
                self.connection.close()
            except Exception as e:
                print(f"⚠️  Connection cleanup warning: {str(e)}")        
    
    def _connect_unsecured(self):
        """Connect to RPyC server without security."""
        remote_port = self.config['remote_port']
        print(f"⚠️  Connecting UNSECURED to {self.host}:{remote_port}")
        
        try:
            # Attempt connection
            config = {"allow_all_attrs": True} 
            #conn = rpyc.connect(self.host, remote_port, config=config)
            

            conn = rpyc.classic.connect("localhost", port=18812)
            print(conn.modules.sys.version)  # Should print the server's Python version

            print("hello world")
            # Debug: Print connection object properties
            print("✓ TCP Connection established")
            print(f"Connection object type: {type(conn)}")
            #print("Connection attributes:")
            #for attr in dir(conn):
            #    # Skip private attributes to avoid errors
            #    if not attr.startswith('__'):
            #        try:
            #            value = getattr(conn, attr)
            #            print(f"  {attr}: {type(value).__name__}")
            #        except Exception as e:
            #            print(f"  {attr}: <access failed: {str(e)}>")
            
            # Test RPyC-specific functionality
            print("Testing RPyC modules access...")
            modules = conn.modules  # This should work for proper RPyC connections
            print("✓ RPyC modules access successful")
            
            return SecureRPyCProxy(conn, self.tunnel_type, self.config)
            
        except Exception as e:
            # Enhanced error diagnostics
            error_msg = (
                f"Failed to connect to RPyC server at {self.host}:{remote_port}.\n"
                "Possible causes:\n"
                "1. Server not running - Start with: python setup_rpyc_server.py --mode unsecured\n"
                "2. Firewall blocking port 18812\n"
                "3. Server not running RPyC service\n"
                f"Technical details: {type(e).__name__} - {str(e)}"
            )
            raise ConnectionError(error_msg) from e

    
    def _cleanup(self):
        """Cleanup resources."""
        if self.connection:
            try:
                self.connection.close()
            except:
                pass
            self.connection = None
            
class LocalMethods:
    def __init__(self, proxy):
        self._proxy = proxy

    def wrapped_exec(self, code, initial_vars=None):
        """Remote version of dict_wrapper.wrapped_exec."""
        try:
            # Try to use remote dict_wrapper if available
            remote_dict_wrapper = self._proxy.conn.modules['dict_wrapper']
            result = remote_dict_wrapper.wrapped_exec(code, initial_vars)
            return DictWrapper(result.dict if hasattr(result, 'dict') else result)
        except:
            # Fallback to basic remote execution
            return self._basic_remote_exec(code, initial_vars)
    
    def _basic_remote_exec(self, code, initial_vars=None):
        """Basic remote code execution without dict_wrapper."""
        namespace = initial_vars or {}
        
        # Execute code in remote namespace
        remote_builtins = self._proxy.conn.modules.builtins
        remote_builtins.exec(code, remote_builtins.__dict__, namespace)
        
        return DictWrapper(namespace)
    
    def call_function(self, func, *args, **kwargs):
        """Call remote function with JanusBridge call_function pattern."""
        return func(*args, **kwargs)

    def __getattr__(self, name):
        # If the method isn't found locally, route to remote
        if hasattr(self._proxy.conn.root, 'exposed_' + name):
            def remote_method(*args, **kwargs):
                return getattr(self._proxy.conn.root, 'exposed_' + name)(*args, **kwargs)
            return remote_method
        raise AttributeError(f"No local or remote method named '{name}'")
        

class RootProxy:
    def __init__(self, parent_proxy):
        self._parent_proxy = parent_proxy    
    def __getattr__(self, name):
        # Try remote exposed_ method first
        exposed_name = 'exposed_' + name
        proxy=self._parent_proxy
        if hasattr(proxy.conn.root, exposed_name):
            def remote_method(*args, **kwargs):
                result=getattr(proxy.conn.root, exposed_name)(*args, **kwargs)
                logger.debug(f"{exposed_name} called with args={args}, kwargs={kwargs}, result={result}")                
                return result
            return remote_method
        # Fallback: try local_methods
        if hasattr(proxy.local_methods, name):
            return getattr(proxy.local_methods, name)
        raise AttributeError(f"No remote or local method named '{name}'")
class ClientModuleAdapter:
    """Client-side wrapper for remote module proxies."""
    def __init__(self, remote_proxy):
        self._remote = remote_proxy

    def __getattr__(self, name):
        # Forward all attribute access to the remote proxy
        result=getattr(self._remote, name)
        return ClientModuleWrapper(result,getattr(self._remote, name))
def unwrap_value(obj):
    while hasattr(obj, '_proxy'):
        obj = obj._proxy
    return obj
class ClientModuleWrapper:
    def __init__(self, remote_proxy, display_name=None):
        # Use object.__setattr__ to avoid recursion
        object.__setattr__(self, '_proxy', remote_proxy)
        object.__setattr__(self, '_display_name', display_name or self._get_default_name(remote_proxy))
    def _get_default_name(self, obj):
        if hasattr(obj, '__name__'):
            return obj.__name__
        if hasattr(obj, '__class__'):
            return obj.__class__.__name__
        return str(type(obj))
        
    def __getattr__(self, name):
        # Forward all attribute access to the remote proxy
        _proxy = object.__getattribute__(self, '_proxy')
        unwrapped = getattr(_proxy, name)
        return ClientModuleWrapper(unwrapped, getattr(unwrapped, '__name__', name))
    def __get_raw_attr__(self,name):
        return getattr(self._proxy,name)
    def __call__(self, *args, **kwargs):
        _proxy = object.__getattribute__(self, '_proxy')
        logger.debug(f"_proxy: {_proxy}")
        result = _proxy(*args, **kwargs)
        return ClientModuleWrapper(result)
    def __str__(self):
        _display_name = object.__getattribute__(self, '_display_name')
        _proxy = object.__getattribute__(self, '_proxy')        
        return f"<RemoteWrapper for '{_display_name}' [{type(_proxy).__name__}]>"
    def __repr__(self):
        return self.__str__()    
def is_rpyc_proxy(obj):
    """Check if an object is an RPyC proxy (netref)."""
    #logger.debug(f"{hasattr(obj, '__class__')} and {getattr(obj.__class__, '__module__', '')}.startswith('rpyc.core.netref')")
    #return hasattr(obj, '__class__') and getattr(obj.__class__, '__module__', '').startswith('rpyc.core.netref')
    #logger.debug(f"isinstance(obj, rpyc.core.netref.BaseNetref)={isinstance(obj, rpyc.core.netref.BaseNetref)}")
    #logger.debug(f"type(obj)={type(obj)}")
    #logger.debug(f"str(obj)={str(obj)}")
    if hasattr(obj, '__class__') and getattr(obj.__class__, '__module__', '').startswith('rpyc.core.netref'):
        return True
    elif isinstance(obj, rpyc.core.netref.BaseNetref):
        return True
    #elif #Not sure what the plan was here
    #    return self._get_default_name(remote_proxy)
    else:
    
        return False


def is_RemoteModuleWrapper(obj):
    #Change Note:
    #- On the server, ServerRemoteModuleWrapper replaces the RemoteModuleWrapper defined on the server
    #- On the client, ClientModuleWrapper replaces the RemoteModuleWrapper defined on the client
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
        logger.debug(f"AutoWrapProxy._get_safe_name({str(obj)})")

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
        # Special handling for __call__ to ensure our method is used
        if name == '__call__':
            return object.__getattribute__(self, '__call__')
        
        logger.debug(f"AutoWrapProxy.__getattr__({name})")
        # Use object.__getattribute__ to avoid recursion
        _remote = object.__getattribute__(self, '_remote')
        attr = getattr(_remote, name)
        
        # Only wrap RPyC proxies, not simple types
        if self.should_wrap(attr):
             
            _name = object.__getattribute__(self, '_name')
            result2 = self.wrap(attr, _name)
            logger.debug(f"result2: {str(result2)}")
            return result2
        return attr
    def __call__(self, *args, **kwargs):
        logger.debug(f"AutoWrapProxy.__call__(args={args},kwargs={kwargs})")
        _remote = object.__getattribute__(self, '_remote')
        result = _remote(*args, **kwargs)

        # Only wrap if result is an RPyC proxy and not a simple type
        if self.should_wrap(result):
            result2=self.wrap(result)
            logger.debug(f"result2 {str(result2)}")
            return result2
        return result    
    def should_wrap(self, obj):
        logger.debug(f"AutoWrapProxy.should_wrap({str(obj)})")
        # Use object.__getattribute__ to avoid recursion
        pre_shouldWrap = object.__getattribute__(self, 'pre_shouldWrap')
        post_shouldWrap = object.__getattribute__(self, 'post_shouldWrap')
        
        wrap_value = False
        
        if pre_shouldWrap(obj):
            wrap_value = True
        elif is_RemoteModuleWrapper(obj):
            logger.debug("We should wrap this!")
            wrap_value = True
        elif is_rpyc_proxy(obj) and not is_simple_type(obj):
            wrap_value = True
        elif is_routing_remote_method(obj):
            wrap_value = True
            
        logger.debug(f"obj: {obj}")
        if post_shouldWrap(obj, wrap_value):
            logger.debug("Wrapping=True from should_wrap")
            return True
        else:
            logger.debug("Not Wrapping")
            return False
            
    def wrap(self, obj, name=None):
        """Create a new wrapped instance."""
        if name is None:
            name = self._get_safe_name(obj)
        # Return new instance of same class type
        return self.__class__(obj, name)
class SmartAutoWrapProxy(AutoWrapProxy):
    """Smart proxy that only wraps when the class isn't available locally."""
    
    def __init__(self, remote_proxy, name=None, connection=None):
        super().__init__(remote_proxy, name)
        self._connection = connection  # Store connection for callbacks
        self._local_class = self._check_local_class()
    def _check_local_class(self):
        """Check if the remote object's class exists locally."""
        try:
            _remote = object.__getattribute__(self, '_remote')
            remote_class = getattr(_remote, '__class__', None)
            if not remote_class:
                return None
                
            remote_class_name = getattr(remote_class, '__name__', None)
            remote_module_name = getattr(remote_class, '__module__', None)
            
            if not (remote_class_name and remote_module_name):
                return None
            
            import importlib
            try:
                module = importlib.import_module(remote_module_name)
                return getattr(module, remote_class_name, None)
            except (ImportError, AttributeError):
                return None
        except Exception:
            return None        
    def should_wrap(self, obj):
        """Override to consider local class availability."""
        # If we have the class locally, don't wrap
        if self._local_class is not None:
            try:
                if isinstance(obj, self._local_class):
                    return False
            except:
                pass
        
        # Otherwise use parent logic
        return super().should_wrap(obj)
    def _create_class_checker(self):
        """Create a function that the server can call back."""
        def check_class_locally(class_info):
            # This runs on the CLIENT when server calls it
            print(f"Client checking for class: {class_info}")
            
            import importlib
            try:
                module = importlib.import_module(class_info['module'])
                has_class = hasattr(module, class_info['name'])
                print(f"Client has class: {has_class}")
                return has_class
            except ImportError:
                print(f"Client doesn't have module: {class_info['module']}")
                return False
        
        return check_class_locally
    
    def get_wrapped_smartly(self, module_name):
        """Get a module with smart wrapping based on local availability."""
        if self._connection:
            # Create callback function
            checker = self._create_class_checker()
            
            # Pass it to server - RPyC handles the proxy creation
            module = self._connection.root.exposed_import_with_smart_wrap(
                module_name, 
                checker  # This becomes a callable proxy on server
            )
            if self.should_wrap(module):
                return self.wrap(module, module_name)
            else:
                return module    
    def __getattr__(self, name):
        logger.debug(f"SmartAutoWrapProxy.__getattr__(name={name})")
        
        # Check for special method names first
        if name == "import_with_smart_wrap":
            # Return the method itself, not call it
            return self.get_wrapped_smartly
        else:
            return super().__getattr__(name)



class SecureRPyCProxy:
    """
    Secure proxy for RPyC connections that integrates with JanusBridge patterns.
    """
    
    def __init__(self, rpyc_connection, tunnel_type, config=None):
        self.conn = rpyc_connection
        self.tunnel_type = tunnel_type
        self.config = config or {}
        self.local_methods = LocalMethods(self)
        self._setup_remote_environment()

    @property
    def root(self):
        return RootProxy(self)
    @property       
    def wrapped_root(self):
        """Return a client-side wrapper for the remote root object."""
        return ClientModuleAdapter(self.root)
    @property
    def auto_root(self):
        return AutoWrapProxy(self.root)
    @property
    def smart_root(self):
        return SmartAutoWrapProxy(self.root,connection=self.conn)
    def _setup_remote_environment(self):
        """Setup remote environment with comprehensive exception logging."""
        try:
            # Test basic connection first
            if not hasattr(self.conn, 'modules'):
                raise AttributeError("Connection is not a valid RPyC connection")
            
            remote_sys = self.conn.modules.sys
            print("✓ Basic RPyC connection working")

            # Try to import dict_wrapper remotely
            try:
                remote_dict_wrapper = self.conn.modules['dict_wrapper']
                print("✓ dict_wrapper available remotely")
            except Exception as import_error:
                # Capture full import exception with traceback
                import_tb = traceback.format_exc()
                print(f"⚠️ dict_wrapper import error: {import_error}\n{import_tb}")
                print("⚠️ Basic remote execution will work without dict_wrapper")
        except Exception as e:
            # Capture full exception with traceback
            full_tb = traceback.format_exc()
            error_msg = (
                "RPyC connection validation failed\n"
                "--------------------------------\n"
                f"Error: {str(e)}\n"
                "Traceback:\n"
                f"{full_tb}"
                "--------------------------------\n"
                "Possible causes:\n"
                "1. Server-side module path misconfiguration\n"
                "2. Python version mismatch between client/server\n"
                "3. Network issues interrupting module transfer\n"
                "4. Server security restrictions\n"
            )
            print(error_msg)
            raise ConnectionError(error_msg) from e

    
    @property
    def modules(self):
        """Access to remote Python modules."""
        if not hasattr(self.conn, 'modules'):
            raise AttributeError(
                "No RPyC server connection. Start server with: "
                "python setup_rpyc_server.py --mode unsecured"
            )
        return self.conn.modules
    

    
    def close(self):
        """Close the RPyC connection."""
        if self.conn:
            self.conn.close()
    def exposed_import_top_module(self, name):
        """
        Import and return only the top-level module for a dotted name.

        Example:
            import_top_module('xml.dom.minidom')  # returns the 'xml' module
        """
        import builtins
        return builtins.__import__(name)
        return eval(m_name)
    def get_module(self, full_name):
        logger.debug(f"full_name: {full_name}")
        remote_importlib = self.conn.modules.importlib
        logger.debug(str(remote_importlib))
        return remote_importlib.import_module(full_name)

# Factory functions for easy setup

def create_ssh_bridge(host, user=None, password=None, **kwargs):
    """Create SSH-tunneled RPyC bridge (default, most secure)."""
    config = {'ssh_user': user or getpass.getuser()}
    if password:
        config['ssh_password'] = password
    config.update(kwargs)
    
    return ConfigurableRPyCBridge(host, tunnel_type='ssh', **config)

def create_ssl_bridge(host, keyfile=None, certfile=None, ca_certs=None, **kwargs):
    """Create SSL/TLS RPyC bridge."""
    config = {}
    if keyfile: config['keyfile'] = keyfile
    if certfile: config['certfile'] = certfile  
    if ca_certs: config['ca_certs'] = ca_certs
    config.update(kwargs)
    
    return ConfigurableRPyCBridge(host, tunnel_type='ssl', **config)

def create_unsecured_bridge(host, copy_modules=None, **kwargs):
    """Create unsecured RPyC bridge (learning/VM only)."""
    if copy_modules is not None:
        kwargs['copy_modules'] = copy_modules
    
    return ConfigurableRPyCBridge(host, tunnel_type='unsecured', **kwargs)

def generate_rpyc_server_script(output_file='setup_rpyc_server.py'):
    """Generate RPyC server setup script."""
    server_script = '''#!/usr/bin/env python3
"""
RPyC Server for JanusBridge Remote Integration
Generated by JanusBridge Appendix C
"""

import rpyc
from rpyc.utils.server import ThreadedServer
from rpyc.core.service import ClassicService
import sys
import os

class JanusBridgeService(ClassicService):
    """RPyC service with JanusBridge integration."""
    
    def on_connect(self, conn):
        print(f"Client connected")
        self._setup_janus_environment()
    
    def on_disconnect(self, conn):
        print("Client disconnected")
    
    def _setup_janus_environment(self):
        """Setup JanusBridge environment on the server."""
        # Add paths for JanusBridge modules
        sys.path.insert(0, '/tmp/janus_core')
        
        # Try to find core directory
        script_dir = os.path.dirname(os.path.abspath(__file__))
        potential_paths = [
            os.path.join(script_dir, '../../core'),
            os.path.join(script_dir, '../../../src/core'),
            os.path.join(script_dir, 'core'),
            './core',
        ]
        
        for path in potential_paths:
            if os.path.exists(path) and os.path.isdir(path):
                abs_path = os.path.abspath(path)
                sys.path.insert(0, abs_path)
                print(f"Added JanusBridge core path: {abs_path}")
                break
        
        # Import core modules
        try:
            import dict_wrapper
            print("+ dict_wrapper loaded")
        except ImportError as e:
            print(f"- dict_wrapper not found: {e}")

def start_unsecured_server(port=18812):
    """Start unsecured RPyC server."""
    print("=" * 50)
    print("Starting UNSECURED RPyC server")
    print("=" * 50)
    print("This server provides UNSECURED access to Python!")
    print("Only use this for learning or isolated environments.")
    print("=" * 50)
    
    server = ThreadedServer(
        JanusBridgeService,
        port=port,
        protocol_config={"allow_all_attrs": True}  # Add this line
    )
    print(f"RPyC server listening on port {port}")
    print("Press Ctrl+C to stop")
    
    try:
        server.start()
    except KeyboardInterrupt:
        print("\\nStopping server...")

if __name__ == '__main__':
    import argparse
    
    parser = argparse.ArgumentParser(description='JanusBridge RPyC Server')
    parser.add_argument('--mode', choices=['unsecured'], default='unsecured',
                       help='Server security mode')
    parser.add_argument('--port', type=int, default=18812,
                       help='Server port (default: 18812)')
    
    args = parser.parse_args()
    
    start_unsecured_server(args.port)
'''
    
    # Write with explicit UTF-8 encoding to avoid Unicode issues
    pathlib.Path(output_file).write_text(server_script, encoding='utf-8')
    
    # Make executable on Unix-like systems
    try:
        pathlib.Path(output_file).chmod(stat.S_IRWXU | stat.S_IRGRP | stat.S_IROTH)
    except:
        pass
    
    print(f"+ RPyC server script generated: {output_file}")
    return output_file