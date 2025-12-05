# Appendix C Tutorial: Building Remote Python Integration (Revised)

## Learning Objectives

By the end of this tutorial, you'll know how to:

1. **Start** RPyC servers using both canned and custom approaches
2. **Access** remote Python modules using the correct proxy patterns
3. **Implement** configurable security tunneling for RPyC
4. **Handle** network failures and security warnings programmatically
5. **Generate** server setup scripts for deployment

## Prerequisites

- Completed Appendix B (virtual environment patterns)
- Understanding of subprocess patterns from Chapter 2
- Basic networking concepts (SSH, SSL, firewalls)
- Familiarity with `dict_wrapper` patterns

## What's New in This Revision

### 1. **Two Server Startup Methods**

We now document both the "canned" approach (`rpyc_classic`) and custom script approach, explaining when to use each.

### 2. **Improved Module Access Pattern**

Instead of returning proxy objects to Prolog, we use direct module access:

```prolog
% OLD: py_call(Proxy:modules(), Modules), RemoteSys = Modules.'sys'
% NEW: py_call(Proxy:modules:sys, Sys)
```

### 3. **Clarified Tunnel Transparency**

The RPyC server doesn't care if connections are direct or tunneled - it just listens on a port.

---

## Part 1: Server Setup Patterns

### Theory: Why Two Approaches?

RPyC servers can be started in two ways, each with distinct advantages:

1. **Canned/Classic Approach**: Quick, guaranteed to work, perfect for learning
2. **Custom Script Approach**: Flexible, cross-platform, production-ready

### Pattern 1: Canned Server Startup (Quickstart)

**Best for**: Learning, testing, rapid prototyping, LLM tutorials

#### Windows:

```bash
rpyc_classic.exe -m threaded -p 18812
```

#### Linux/macOS:

```bash
python -m rpyc_classic --mode threaded --port 18812
```

**Advantages:**

- ✅ Fastest way to get started
- ✅ Guarantees `conn.modules` is available
- ✅ No script generation needed
- ✅ Works out of the box

### Pattern 2: Custom Server Startup (Development)

**Best for**: Real development, adding features, production deployment

```bash
python setup_rpyc_server.py --mode unsecured
```

**Advantages:**

- ✅ Cross-platform consistency
- ✅ Customizable (logging, environment setup)
- ✅ Integration with JanusBridge patterns
- ✅ Production deployment ready

### Key Insight: Server Perspective

**The RPyC server doesn't know or care about tunnels!**

- Direct connection: Client → Server:18812
- SSH tunnel: Client → localhost:18813 → SSH → Server:18812
- SSL tunnel: Client → SSL → Server:18812

From the server's perspective, it's just listening on port 18812.

---

## Part 2: Module Access Patterns (Critical Update)

### Theory: Why Direct Module Access?

The `modules` proxy object isn't meant to be returned to Prolog - it's a gateway, not data.

### ❌ OLD Pattern (Problematic)

```prolog
% This returns a proxy object that Prolog can't properly represent
py_call(Proxy:modules(), Modules),    % Modules might show as [] or {}
RemoteSys = Modules.'sys',             % Accessing attributes of proxy
py_call(RemoteSys:version, Version).   % May fail or confuse
```

### ✅ NEW Pattern (Recommended)

```prolog
% Direct module access - no proxy object in Prolog
py_call(Proxy:modules:sys, Sys),      % Direct access to sys module
py_call(Sys:version, Version).        % Clean, reliable
```

### Pattern 3: Nested Module Access

For modules with dots in their names:

```prolog
% Access xml.dom.minidom
py_call(Proxy:modules.__getitem__('xml.dom.minidom'), Minidom),
py_call(Minidom:parseString('<root/>'), Doc).
```

### Implementation Exercise: Fix This Code

```prolog
% BROKEN: Returns proxy object
broken_pattern(Proxy) :-
    py_call(Proxy:modules(), AllModules),
    py_call(AllModules:numpy, NumPy).       % Won't work!

% TODO: Rewrite using direct access pattern
fixed_pattern(Proxy) :-
    % Your solution here
```

**Solution:**

```prolog
fixed_pattern(Proxy) :-
    py_call(Proxy:modules:numpy, NumPy).    % Direct access
```

---

## Part 3: Progressive Learning Path

### Exercise 1: Local Unsecured Connection (Learning)

**Goal**: Get a working connection quickly for experimentation.

#### Step 1: Start Server (Choose One)

```bash
# Option A: Canned approach (recommended for first time)
rpyc_classic.exe -m threaded -p 18812

# Option B: Custom approach (if you have the script)
python setup_rpyc_server.py --mode unsecured
```

#### Step 2: Connect from Prolog

```prolog
?- py_call(importlib:import_module('remote_execution'), RE),
   py_call(RE:create_unsecured_bridge('localhost', {}), Bridge),
   py_call(Bridge:secure_connection(), Context),
   py_call(Context:'__enter__'(), Proxy),
   py_call(Proxy:modules:sys, Sys),
   py_call(Sys:version, Version),
   format('Remote Python: ~w~n', [Version]).
```

#### Step 3: Test Module Access Patterns

```prolog
% Test direct access
?- py_call(Proxy:modules:math, Math),
   py_call(Math:sqrt(16), Result).

% Test nested modules
?- py_call(Proxy:modules.__getitem__('json'), JSON),
   py_call(JSON:dumps([1,2,3]), JSONString).
```

### Exercise 2: SSH Tunnel (Production Pattern)

**Goal**: Add security without changing code structure.

#### Step 1: Start Server on Remote Host

```bash
# On remote host (same command, just remote)
python -m rpyc_classic --mode threaded --port 18812
```

#### Step 2: Connect via SSH Tunnel

```prolog
?- setup_ssh_remote_python('remote-host', 'username', Proxy),
   py_call(Proxy:modules:sys, Sys),
   py_call(Sys:version, Version).
```

**Key Insight**: The server doesn't know it's being accessed via SSH!

### Exercise 3: Understanding Tunnel Transparency

**Demonstration**: Same server, different access methods.

```prolog
% Direct connection (development)
test_direct :-
    setup_unsecured_remote_python('server.local', Proxy),
    py_call(Proxy:modules:sys, Sys),
    py_call(Sys:platform, Platform),
    format('Direct: ~w~n', [Platform]).

% SSH tunnel (production)
test_ssh :-
    setup_ssh_remote_python('server.local', 'user', Proxy),
    py_call(Proxy:modules:sys, Sys),
    py_call(Sys:platform, Platform),
    format('SSH: ~w~n', [Platform]).

% Both return the same result!
```

---

## Part 4: Common Patterns and Best Practices

### Pattern 4: Remote Code Execution

```prolog
remote_data_analysis(Proxy) :-
    % Execute analysis remotely
    py_call(Proxy:wrapped_exec("
import pandas as pd
import numpy as np

# Remote data processing
data = pd.DataFrame({'x': range(100), 'y': np.random.randn(100)})
summary = {
    'mean': float(data['y'].mean()),
    'std': float(data['y'].std()),
    'correlation': float(data.corr().iloc[0,1])
}
"), Results),
    
    % Get results locally
    py_call(Results:get('summary'), Summary),
    format('Analysis results: ~w~n', [Summary]).
```

### Pattern 5: Handling Missing Modules Gracefully

```prolog
test_optional_module(Proxy, ModuleName) :-
    catch(
        (py_call(Proxy:modules.__getitem__(ModuleName), Module),
         format('✓ ~w available remotely~n', [ModuleName])),
        Error,
        format('✗ ~w not available: ~w~n', [ModuleName, Error])
    ).
```

### Pattern 6: Server Availability Check

```prolog
check_rpyc_server(Host, Port) :-
    py_call(importlib:import_module('socket'), Socket),
    py_call(Socket:socket(), TestSocket),
    py_call(TestSocket:settimeout(2), _),
    catch(
        (py_call(TestSocket:connect((Host, Port)), _),
         py_call(TestSocket:close(), _),
         format('✓ Server responding on ~w:~w~n', [Host, Port])),
        Error,
        (py_call(TestSocket:close(), _),
         format('✗ No server on ~w:~w: ~w~n', [Host, Port, Error]))
    ).
```

---

## Part 5: Troubleshooting Guide

### Issue: "Modules = []" or "{}"

**Cause**: You're returning the proxy object instead of accessing modules directly.

**Fix**: Use direct access pattern:

```prolog
% Wrong: py_call(Proxy:modules(), Modules)
% Right: py_call(Proxy:modules:sys, Sys)
```

### Issue: "AttributeError: 'modules' object has no attribute 'sys'"

**Cause**: Trying to access modules as data instead of proxy.

**Fix**: Use the colon syntax for proxy traversal:

```prolog
% Wrong: Modules.'sys'
% Right: Proxy:modules:sys
```

### Issue: Connection Refused

**Cause**: No RPyC server running.

**Fix**: Start server first:

```bash
# Quick method
rpyc_classic.exe -m threaded -p 18812

# Or custom method
python setup_rpyc_server.py --mode unsecured
```

### Issue: Module Not Found Remotely

**Cause**: Module not installed in remote Python environment.

**Fix**: Install on remote system or use virtual environment:

```bash
# On remote system
pip install numpy pandas
```

---

## Complete Working Example

Here's a complete example that demonstrates all the patterns:

```prolog
% complete_remote_demo.pl
complete_remote_demo :-
    % 1. Check server availability
    format('~n=== Remote Python Integration Demo ===~n'),
    format('Checking server...~n'),
    check_rpyc_server('localhost', 18812),
    
    % 2. Create connection
    format('~nConnecting...~n'),
    py_call(importlib:import_module('remote_execution'), RE),
    py_call(RE:create_unsecured_bridge('localhost', {}), Bridge),
    py_call(Bridge:secure_connection(), Context),
    py_call(Context:'__enter__'(), Proxy),
    
    % 3. Test basic modules
    format('~nTesting basic modules...~n'),
    py_call(Proxy:modules:sys, Sys),
    py_call(Sys:version, Version),
    format('Python version: ~w~n', [Version]),
    
    % 4. Test computation
    format('~nTesting computation...~n'),
    py_call(Proxy:modules:math, Math),
    py_call(Math:factorial(10), Factorial),
    format('10! = ~w~n', [Factorial]),
    
    % 5. Test nested modules
    format('~nTesting nested modules...~n'),
    py_call(Proxy:modules.__getitem__('urllib.parse'), URLParse),
    py_call(URLParse:quote('Hello World!'), Quoted),
    format('URL encoded: ~w~n', [Quoted]),
    
    % 6. Test remote code execution
    format('~nTesting remote execution...~n'),
    py_call(Proxy:wrapped_exec("
import platform
result = {
    'system': platform.system(),
    'node': platform.node(),
    'processor': platform.processor()
}
"), ExecResult),
    py_call(ExecResult:get('result'), PlatformInfo),
    format('Remote platform: ~w~n', [PlatformInfo]),
    
    format('~n✓ All tests passed!~n').
```

---

## Summary: Key Patterns to Remember

### 1. **Server Startup**

```bash
# Quick: rpyc_classic.exe -m threaded -p 18812
# Custom: python setup_rpyc_server.py --mode unsecured
```

### 2. **Module Access**

```prolog
% Direct: py_call(Proxy:modules:modulename, Module)
% Nested: py_call(Proxy:modules.__getitem__('a.b.c'), Module)
```

### 3. **Tunnel Transparency**

- Server always listens on same port
- Tunnels are network-level, not application-level
- Same Prolog code works for direct/SSH/SSL connections

### 4. **Error Handling**

```prolog
catch(
    py_call(Proxy:modules:some_module, Module),
    Error,
    handle_missing_module(Error)
)
```

**Master these patterns for robust remote Python integration with JanusBridge!**