# Appendix E: Advanced Proxy Patterns and Reverse Proxy Concepts in JanusBridge

## Introduction

This appendix introduces advanced proxy patterns for remote Python integration with JanusBridge, focusing on evolving from basic automatic wrapping to smarter, context-aware proxies and the fundamentals of reverse proxy (bidirectional callback) techniques. These patterns are intended for advanced users who want to push JanusBridge beyond standard remote object access, while remaining mindful of the core design principles and security implications.

> **Note:** Reverse proxy and callback patterns are powerful but advanced topics. They are presented here to inspire further exploration and are not required for most standard JanusBridge workflows.
## 1. Motivation for Advanced Proxies

- **Standard proxies** (like `AutoWrapProxy`) automatically wrap remote objects, enabling seamless attribute and method chaining.
    
- **Limitations:** When the server returns objects whose class is not known to the client, or when more nuanced wrapping is needed (e.g., based on local class availability), standard proxies may not suffice.
    
- **Solution:** Enable smarter wrapping by letting the client inform the server about its environment, or by allowing the server to query the client dynamically.
    
## 1. When to Use Advanced Proxy Patterns

| Use Case                                    | Recommended Pattern             |
| ------------------------------------------- | ------------------------------- |
| Standard remote access                      | AutoWrapProxy                   |
| Avoid unnecessary wrapping of known classes | SmartAutoWrapProxy              |
| Server needs to query client capabilities   | Reverse proxy/callback          |
| Advanced networking or NAT traversal        | Reverse proxy (custom/advanced) |
## Pitfalls

- May not handle dynamically generated classes or environments where class definitions change frequently because this may result in inconsistent class definitions between client and server.
    
- Adds complexity, the resulting complexity could make the system harder to debug.
## 2. SmartAutoWrapProxy: Smarter Wrapping Decisions

## What Is SmartAutoWrapProxy?

- A proxy that decides whether to wrap a remote object based on whether the object's class exists locally.
    
- Reduces unnecessary wrapping for built-in or standard types, while still providing wrappers for server-only classes.
    

## Key Features

- **Local Class Detection:** Checks if the class of a remote object is available locally on the client before wrapping.
    
- **Caching:** Avoids repeated lookups for known classes.
    
- **Extensible:** Can be enhanced to communicate with the server about available client classes.

**Server-side service**
```python
class JanusBridgeService(ClassicService):
    def exposed_wrap_with_client_check(self, obj, client_has_class_func):
        """
        Wrap object based on client's class availability.
        
        Args:
            obj: Object to potentially wrap
            client_has_class_func: Client's function to check classes
        """
        # Get object's class info
        class_info = {
            'module': obj.__class__.__module__,
            'name': obj.__class__.__name__,
            'qualname': getattr(obj.__class__, '__qualname__', '')
        }
        
        print(f"Server checking if client has: {class_info}")
        
        # Call back to client - this executes on client side!
        try:
            client_has_it = client_has_class_func(class_info)
            print(f"Client responded: {client_has_it}")
            has_strAtr = hasattr(obj.__class__,'__str__')
            if client_has_it and has_strAtr:
                return obj  # Send unwrapped
            else:
                return ServerRemoteModuleWrapper(obj, class_info['name'])
        except Exception as e:
            print(f"Callback failed: {e}")
            return ServerRemoteModuleWrapper(obj, class_info['name'])
```


**Client-side implementation**
```python
class SmartAutoWrapProxy(AutoWrapProxy):
    def __init__(self, remote_proxy, name=None, connection=None):
        super().__init__(remote_proxy, name)
        self._connection = connection
    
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
            module = self._connection.root.import_with_smart_wrap(
                module_name, 
                checker  # This becomes a callable proxy on server
            )
            return module
```

## Example Usage

```python
class SmartAutoWrapProxy(AutoWrapProxy):
    def __init__(self, remote_proxy, name=None):
        super().__init__(remote_proxy, name)
        self._local_class = self._check_local_class()

    def should_wrap(self, obj):
        if self._local_class is not None:
            try:
                if isinstance(obj, self._local_class):
                    return False
            except:
                pass
        return super().should_wrap(obj)

```


## 3. Bidirectional Callbacks and Reverse Proxying

## What Are Bidirectional Callbacks?

- In RPyC, when the client passes a callable (function, method, lambda) to the server, RPyC automatically creates a proxy on the server that routes calls back to the client.
    
- The server can call this proxy as if it were a local function; the actual execution happens on the client.
    

## Why Use This Pattern?

- **Dynamic Capability Negotiation:** The server can ask the client, "Do you have class X?" before deciding how to wrap or serialize an object.
    
- **Custom Logic:** The client can influence server-side behavior at runtime, enabling smarter proxying and data exchange.
    


```python
# Server-side service
class JanusBridgeService(ClassicService):
    def exposed_wrap_with_client_check(self, obj, client_has_class_func):
        """
        Wrap object based on client's class availability.
        
        Args:
            obj: Object to potentially wrap
            client_has_class_func: Client's function to check classes
        """
        # Get object's class info
        class_info = {
            'module': obj.__class__.__module__,
            'name': obj.__class__.__name__,
            'qualname': getattr(obj.__class__, '__qualname__', '')
        }
        
        print(f"Server checking if client has: {class_info}")
        
        # Call back to client - this executes on client side!
        try:
            client_has_it = client_has_class_func(class_info)
            print(f"Client responded: {client_has_it}")
            
            if client_has_it:
                return obj  # Send unwrapped
            else:
                return ServerRemoteModuleWrapper(obj, class_info['name'])
        except Exception as e:
            print(f"Callback failed: {e}")
            return ServerRemoteModuleWrapper(obj, class_info['name'])
```

## Bidirection callbacks as reverse proxies

These bidirectional callbacks might be thought of as a reverse proxy, because the server is making requests of the client. Here are some examples:
## Example: Give the server access to local Math Capabilities

**Server-side:**

```python
# Server side (in RPyC service)
class MyService(rpyc.Service):
    def exposed_process_with_callback(self, callback_func, value):
        print(f"Server received callback function: {callback_func}")
        # This calls back to the client!
        result = callback_func(value)
        print(f"Server got result from client: {result}")
        return result
```

**Client-side:**

```python
# Client side
import rpyc

def client_function(x):
    print(f"Client executing: {x} * 2")
    return x * 2

conn = rpyc.connect("localhost", 18812)

# Pass the function to server - RPyC automatically creates callback proxy
result = conn.root.process_with_callback(client_function, 21)
print(f"Result: {result}")  # Result: 42
```

## Example: Class Availability Check

**Server-side:**

```python
class JanusBridgeService(rpyc.Service):
    def exposed_wrap_with_client_check(self, obj, client_has_class_func):
        class_info = {
            'module': obj.__class__.__module__,
            'name': obj.__class__.__name__,
        }
        has_class = client_has_class_func(class_info)
        if has_class:
            return obj
        else:
            return ServerRemoteModuleWrapper(obj, class_info['name'])
```

**Client-side:**

```python
def check_local_class(class_info):
    import importlib
    try:
        module = importlib.import_module(class_info['module'])
        return hasattr(module, class_info['name'])
    except ImportError:
        return False

```




## 4. Practical Applications

- **Smart Wrapping:** Only wrap remote objects when the client cannot handle their class natively.
    
- **Performance Optimization:** Reduce unnecessary network round-trips and proxy layers.
    
- **Security and Control:** Limit what the server exposes based on what the client can handle.
    


    

## 7. Reverse Proxies Security Considerations

- **Bidirectional callbacks and reverse proxies are powerful but can introduce security risks** if not carefully controlled. Only allow trusted code to be executed via callbacks, and never expose sensitive operations without proper authentication and validation.
    
Reverse proxies are often used as a way to get remote access to one's home Network. The reason is that many ISPs block non commercial users from exposing servers to the internet both to help make peoples home networks more secure but also because they want hosted sites to use commercial accounts. ISPs often block workarounds like dedicated rverse proxies sites.

Because RPyCs bidirectional callback capabilities can act like reverse proxies one could use it to work around these networking considerations. While this is a legitimate use it could also allow the hacker to either gain access to one's home network.

For instance the following class might exist on the cloud:

```python
# Cloud server (RPyC service)
class CloudProxyService(rpyc.Service):
    def exposed_connect_to_client_network(self, client_tcp_proxy):
        """Use client's network access to reach internal resources."""
        
        # Example: Access a database behind client's firewall
        print("Server: Requesting connection to internal database")
        
        # This executes on the CLIENT, using client's network access
        db_data = client_tcp_proxy('192.168.1.50', 5432, 'SELECT * FROM users')
        
        print(f"Server: Received {len(db_data)} bytes from client's network")
        return db_data
```

The client connects to the cloud, then the could server can access a server running on the client by calling the above method. In this case the cloud services is accessing a database that exists on the client. The client initiates the connection by calling the exposed method.

The related client code is:

```python
# Client behind firewall/NAT
import socket
import rpyc

def create_tcp_proxy():
    """Create a function that the cloud server can call."""
    
    def tcp_proxy(host, port, data=None):
        # This runs on CLIENT when cloud server calls it
        print(f"Client: Proxying connection to {host}:{port}")
        
        sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        try:
            sock.connect((host, port))
            if data:
                sock.send(data.encode())
            response = sock.recv(4096)
            return response
        finally:
            sock.close()
    
    return tcp_proxy

# Connect to cloud server
conn = rpyc.connect("cloud-server.com", 18812)

# Pass proxy function - server can now access client's network!
proxy_func = create_tcp_proxy()
result = conn.root.connect_to_client_network(proxy_func)
```

While in this case we are simply giving the data back to the client. We could attentively, use this method to ford the service to the the cloud, and the client would use this call back at the direction of the server, which could be controlled from a remote computer., as is done in the following code:

```python
# Advanced: Full bidirectional TCP tunnel
class TCPTunnelClient:
    def __init__(self, cloud_connection):
        self.cloud_conn = cloud_connection
        self.local_sockets = {}
    
    def create_tunnel_callback(self):
        """Create callback that cloud server can use."""
        
        def tunnel_operations(operation, **kwargs):
            if operation == 'connect':
                # Create local socket
                sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
                sock.connect((kwargs['host'], kwargs['port']))
                sock_id = id(sock)
                self.local_sockets[sock_id] = sock
                return sock_id
                
            elif operation == 'send':
                # Send data through local socket
                sock = self.local_sockets[kwargs['sock_id']]
                sock.send(kwargs['data'])
                return len(kwargs['data'])
                
            elif operation == 'recv':
                # Receive from local socket
                sock = self.local_sockets[kwargs['sock_id']]
                return sock.recv(kwargs['size'])
                
            elif operation == 'close':
                # Close local socket
                sock = self.local_sockets.pop(kwargs['sock_id'])
                sock.close()
                return True
        
        return tunnel_operations

# Usage: Cloud server can now create sockets on client's network
tunnel_callback = client.create_tunnel_callback()
sock_id = cloud_server.tunnel_op(tunnel_callback, 'connect', 
                                  host='internal-server', port=80)
cloud_server.tunnel_op(tunnel_callback, 'send', 
                       sock_id=sock_id, data=b'GET / HTTP/1.0\r\n\r\n')
response = cloud_server.tunnel_op(tunnel_callback, 'recv', 
                                  sock_id=sock_id, size=1024)
```

Then on the cloud we create a proxy to the local computer

```python
# Cloud server side
class CloudHTTPProxy(rpyc.Service):
    def exposed_fetch_internal_url(self, client_fetcher, internal_url):
        """Use client's network to fetch internal URLs."""
        print(f"Cloud: Requesting {internal_url} through client")
        
        # This executes on client's network
        response = client_fetcher(internal_url)
        
        return response

# Client side
def create_http_fetcher():
    import requests
    
    def fetch_internal(url):
        # Runs on client - can access internal URLs
        print(f"Client: Fetching {url}")
        
        try:
            resp = requests.get(url, timeout=10)
            return {
                'status': resp.status_code,
                'headers': dict(resp.headers),
                'content': resp.text[:1000]  # Limit size
            }
        except Exception as e:
            return {'error': str(e)}
    
    return fetch_internal

# Setup reverse HTTP proxy
fetcher = create_http_fetcher()
result = cloud_conn.root.fetch_internal_url(fetcher, 
                                            'http://internal-wiki.local/')
```

## 8. Summary Table: Proxy Patterns

| Pattern                | When to Use                        | Key Feature                      |
| ---------------------- | ---------------------------------- | -------------------------------- |
| AutoWrapProxy          | Standard remote integration        | Automatic wrapping of proxies    |
| SmartAutoWrapProxy     | When local class info is available | Wraps only if class not local    |
| Reverse Proxy/Callback | Advanced negotiation, custom logic | Server can call client functions |
## Future Enhancements

### Dynamic Class Transfer

```python
class DynamicClassProxy(SmartAutoWrapProxy):
    """Transfer class definitions dynamically."""
    
    def _ensure_remote_class_available(self, remote_obj):
        if not self._check_local_class():
            # Request class definition from server
            class_def = self._request_class_definition(remote_obj)
            # Create class locally
            self._create_local_class(class_def)
```

## 9. Further Reading

- RPyC Documentation: [https://rpyc.readthedocs.io/](https://rpyc.readthedocs.io/)
    
- Appendix C: Troubleshooting Guide
    
- Appendix D: Advanced Proxy Patterns (for SmartAutoWrapProxy code)
    
- "SmartAutoWrapProxy discussion with Claude.md"
    
- "Discussing Reverse Proxies with Claude.md"
    

**In summary:**  
Advanced proxy and reverse proxy patterns can make JanusBridge even more powerful and flexible. While not needed for most workflows, they are valuable tools for complex or specialized integration scenarios. Use them thoughtfully, and consider security and maintainability as you extend your remote Python-Prolog systems.

## Exercises

### Exercise #1

Review the exercise code, "test_bidirectional_callback"
   
   * *Note*: Remove the following code later, once we create the exercise file.

```python
% Test bidirectional callback
test_bidirectional_callback :-
    setup_proxy(Proxy, RE),
    
    % Create a Prolog-side callback (through Python)
    py_call(RE:wrapped_exec("
def check_class_from_prolog(class_info):
    '''This function will be called by the server'''
    print(f'Prolog-side checker called with: {class_info}')
    
    # Check if we have the module
    import importlib
    try:
        mod = importlib.import_module(class_info['module'])
        result = hasattr(mod, class_info['name'])
        print(f'Prolog-side check result: {result}')
        return result
    except:
        return False

checker_func = check_class_from_prolog
"), Results),
    
    py_call(Results:get('checker_func'), CheckerFunc),
    
    % Pass the checker function to server
    % RPyC automatically creates a callback proxy!
    py_call(Proxy:conn:root:wrap_with_client_check(
        some_object,
        CheckerFunc
    ), WrappedResult),
    
    format('Result from server: ~w~n', [WrappedResult]).
```

then answer the following questions:
1. What is the output?
2. In the code is the class name checked on the client or the server?
3. Why is it checked in this location

### Exercise #2

In this exercise we will test the HTTP proxy on a secure network. This can be two separate environment within the same machine (e.g. a virtual machine as one environment, and the native environment as another), two separate computers in a home network, or a VPN that you control so you might be the only one with access to it. WSL is another possible environment.

On this environment, you must set up a server on one IP address and a client on another. virtual machines typically and WSL typically reside on a different subnet than your native network environment. The goal is to implement the reverse HTTP proxy described in this tutorial.

The environment, must be secure because we haven't yet discussed encryption for this design pattern. We will cover these more advanced techniques either in a different appendix or different project. 

Check sources

1. [https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/acb24d6f-6d45-4b1e-bdc4-96c2c2531cbe/appendix_c_remote.pl](https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/acb24d6f-6d45-4b1e-bdc4-96c2c2531cbe/appendix_c_remote.pl)
2. [https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/aeef28d3-e1a5-412a-beff-e8d10019eb12/Preface.md](https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/aeef28d3-e1a5-412a-beff-e8d10019eb12/Preface.md)
3. [https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/71a8ecaf-4f53-4e22-8cd9-2eebdb865061/Appendix-C-Troubleshooting-Guide.md](https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/71a8ecaf-4f53-4e22-8cd9-2eebdb865061/Appendix-C-Troubleshooting-Guide.md)
4. [https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/5d7a441e-e9cd-4436-b1ba-112095dad375/Appendix_C_Tutorial.md](https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/5d7a441e-e9cd-4436-b1ba-112095dad375/Appendix_C_Tutorial.md)
5. [https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/fdd2e709-648e-4685-b515-712276b93cae/README_Appendix_C.md](https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/fdd2e709-648e-4685-b515-712276b93cae/README_Appendix_C.md)
6. [https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/a11448ca-eedf-4dec-bc63-7216c1584cec/setup_rpyc_server.py](https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/a11448ca-eedf-4dec-bc63-7216c1584cec/setup_rpyc_server.py)
7. [https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/32ef86c2-8277-49c0-922e-9135eb3288fd/remote_execution.py](https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/32ef86c2-8277-49c0-922e-9135eb3288fd/remote_execution.py)
8. [https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/88d3d7c4-8f0b-43cc-8c46-093b8ded46eb/SmartAutoWrapProxy-discussion-with-Claude.md](https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/88d3d7c4-8f0b-43cc-8c46-093b8ded46eb/SmartAutoWrapProxy-discussion-with-Claude.md)
9. [https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/06726b77-0b73-4e0b-bbc5-55ffa7fa73e3/Discussing-Reverse-Proxies-with-Claude.md](https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/06726b77-0b73-4e0b-bbc5-55ffa7fa73e3/Discussing-Reverse-Proxies-with-Claude.md)