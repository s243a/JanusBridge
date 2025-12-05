% appendix_c_remote.pl - Appendix C: Remote Python Integration via RPyC
% 
% This appendix demonstrates secure, configurable remote Python execution
% using RPyC with optional SSH tunneling, SSL, or unsecured connections.

:- encoding(utf8).
:- use_module(library(janus)).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section C.1: Secure SSH Tunneling (Default Configuration)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Example C.1.1: Basic SSH-Tunneled Remote Connection

setup_ssh_remote_python(Host, User, Proxy) :-
    format('~n=== C.1.1: SSH-Tunneled Remote Python Setup ===~n'),
    format('Setting up secure SSH tunnel to ~w@~w~n', [User, Host]),
    
    py_call(importlib:import_module('remote_execution'), RemoteExec),
    py_call(RemoteExec:create_ssh_bridge(Host, user=User), Bridge),
    
    format('✓ SSH bridge created~n'),
    py_call(Bridge:secure_connection(), Context),
    py_call(Context:'__enter__'(), Proxy),
    format('✓ Secure SSH connection established~n').

% Example C.1.2: Remote Object-Oriented Programming

ssh_remote_object_demo :-
    format('~n=== C.1.2: Remote Object-Oriented Programming ===~n'),
    
    % Setup connection (replace with actual host)
    setup_ssh_remote_python('remote-server', 'user', Proxy),
    
    % Access remote modules with same syntax as local Python
    py_call(Proxy:modules(), Modules),
    
    % Create remote NumPy array
    format('Creating remote NumPy array...~n'),
    RemoteNumpy = Modules.'numpy',
    py_call(RemoteNumpy:array([1,2,3,4,5]), RemoteArray),
    format('Remote array created: ~w~n', [RemoteArray]),
    
    % Perform remote computation
    py_call(RemoteArray:sum(), RemoteSum),
    format('Remote computation result: ~w~n', [RemoteSum]),
    
    % Use remote dict_wrapper if available
    format('Testing remote dict_wrapper integration...~n'),
    catch(
        (RemoteDictWrapper = Modules.'dict_wrapper',
         py_call(RemoteDictWrapper:'DictWrapper'(test_data=42, host='remote'), RemoteDict),
         py_call(RemoteDict:get('test_data'), Value),
         format('Remote DictWrapper test: ~w~n', [Value])),
        Error,
        format('Remote dict_wrapper not available: ~w~n', [Error])
    ).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section C.2: SSL/TLS Configuration
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Example C.2.1: SSL Certificate-Based Connection

setup_ssl_remote_python(Host, Proxy) :-
    format('~n=== C.2.1: SSL Certificate-Based Remote Python ===~n'),
    format('Setting up SSL connection to ~w~n', [Host]),
    
    py_call(importlib:import_module('remote_execution'), RemoteExec),
    
    % Setup SSL bridge with certificates
    py_call(RemoteExec:create_ssl_bridge(
        Host, 
        keyfile='client.key',
        certfile='client.cert', 
        ca_certs='ca.cert'
    ), Bridge),
    
    format('✓ SSL bridge created with certificates~n'),
    py_call(Bridge:secure_connection(), Context),
    py_call(Context:'__enter__'(), Proxy),
    format('✓ Secure SSL connection established~n').

% Example C.2.2: SSL Remote Computing

ssl_remote_computing_demo :-
    format('~n=== C.2.2: SSL Remote Computing Demo ===~n'),
    
    % This example requires SSL certificates to be set up
    catch(
        (setup_ssl_remote_python('secure-server', Proxy),
         demonstrate_remote_computing(Proxy, ssl)),
        Error,
        format('SSL demo requires certificates: ~w~n', [Error])
    ).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section C.3: Unsecured Mode (Learning/VM Only)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Example C.3.1: Unsecured Connection (With Comprehensive Warnings)

setup_unsecured_remote_python(Host, Proxy) :-
    format('~n=== C.3.1: Unsecured Remote Python (DEVELOPMENT ONLY) ===~n'),
    format('⚠️  Setting up UNSECURED connection to ~w~n', [Host]),
    format('⚠️  This should ONLY be used for learning or VMs!~n'),
    
    py_call(importlib:import_module('remote_execution'), RemoteExec),
    py_call(RemoteExec:create_unsecured_bridge(Host), Bridge),
    
    format('✓ Unsecured bridge created (with warnings)~n'),
    py_call(Bridge:secure_connection(), Context),
    py_call(Context:'__enter__'(), Proxy),
    format('✓ Unsecured connection established~n').

% Example C.3.2: Learning Environment Demo

unsecured_learning_demo :-
    format('~n=== C.3.2: Learning Environment Demo ===~n'),
    format('This demo shows unsecured connection for learning purposes.~n'),
    format('In production, always use SSH or SSL tunneling!~n'),
    
    % Use localhost for learning (assumes RPyC server running locally)
    catch(
        (setup_unsecured_remote_python('localhost', Proxy),
         demonstrate_remote_computing(Proxy, unsecured)),
        Error,
        format('Learning demo failed (start RPyC server first): ~w~n', [Error])
    ).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section C.4: Advanced Remote Integration Patterns
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Example C.4.1: Remote Code Execution with Local Results

remote_code_execution_demo(TunnelType) :-
    format('~n=== C.4.1: Remote Code Execution Demo (~w) ===~n', [TunnelType]),
    
    % Setup connection based on tunnel type
    setup_connection_by_type(TunnelType, 'localhost', Proxy),
    
    % Execute remote code with wrapped_exec pattern
    format('Executing remote Python code...~n'),
    py_call(Proxy:wrapped_exec("
import numpy as np
import sys

# Remote computation
data = np.array([1, 2, 3, 4, 5])
mean_value = np.mean(data)
std_value = np.std(data)

# Remote system info
python_version = sys.version
remote_hostname = 'remote-host'  # Would be actual hostname

# Combine results
result = {
    'computation': {
        'mean': float(mean_value),
        'std': float(std_value),
        'data_sum': int(np.sum(data))
    },
    'system': {
        'python_version': python_version,
        'hostname': remote_hostname
    }
}
"), RemoteResult),
    
    % Extract and display results
    py_call(RemoteResult:get('result'), ResultDict),
    format('Remote computation results: ~w~n', [ResultDict]).

% Example C.4.2: Bidirectional Function Passing

bidirectional_function_demo(TunnelType) :-
    format('~n=== C.4.2: Bidirectional Function Demo (~w) ===~n', [TunnelType]),
    
    setup_connection_by_type(TunnelType, 'localhost', Proxy),
    
    % Define local function to send to remote
    py_call(importlib:import_module('dict_wrapper'), DW),
    py_call(DW:wrapped_exec("
def local_transformer(x):
    return x * 2 + 1

transformer = local_transformer
"), LocalResult),
    py_call(LocalResult:get('transformer'), LocalFunc),
    
    % Send function to remote and use it
    py_call(Proxy:modules(), Modules),
    RemoteBuiltins = Modules.'builtins',
    py_call(RemoteBuiltins:map(LocalFunc, [1,2,3,4,5]), RemoteMapResult),
    py_call(RemoteBuiltins:list(RemoteMapResult), FinalResult),
    
    format('Bidirectional function result: ~w~n', [FinalResult]).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section C.5: Virtual Environment Integration
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Example C.5.1: Remote Virtual Environment Setup

remote_venv_integration_demo :-
    format('~n=== C.5.1: Remote Virtual Environment Integration ===~n'),
    format('Combining Appendix B patterns with remote execution~n'),
    
    % This would typically connect to a remote host with a virtual environment
    catch(
        (setup_connection_by_type(unsecured, 'localhost', Proxy),
         
         % Use remote subprocess to check virtual environment
         py_call(Proxy:modules(), Modules),
         RemoteSubprocess = Modules.'subprocess',
         format('RemoteSubprocess: ~w~n', [RemoteSubprocess]),
         % Check if remote virtual environment exists
         py_call(RemoteSubprocess:run(['python', '-c', 'import sys; print(sys.prefix)'], 
                                     _{capture_output: @true, text: @true}), Result),
         py_call(Result:stdout, RemotePrefix),
         py_call(Result:returncode, RetCode),
         
         ( RetCode =:= 0
         -> format('Remote Python prefix: ~w~n', [RemotePrefix]),
            test_remote_venv_packages(Proxy)
         ; format('Remote Python not available~n')
         )),
        Error,
        format('Remote venv demo failed: ~w~n', [Error])
    ).

test_remote_venv_packages(Proxy) :-
    format('Testing remote virtual environment packages...~n'),
    
    % Test common packages
    TestPackages = ['numpy', 'scipy', 'matplotlib'],
    maplist(test_remote_package(Proxy), TestPackages).

test_remote_package(Proxy, Package) :-
    catch(
        (py_call(Proxy:modules(), Modules),
         RemoteImportlib = Modules.'importlib',
         py_call(RemoteImportlib:import_module(Package), _),
         format(' ✓ ~w available remotely~n', [Package])),
        _Error,
        format(' ✗ ~w not available remotely~n', [Package])
    ).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section C.6: Alternative Python Runtime Integration  
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Example C.6.1: Jython Integration Concepts

jython_integration_concepts :-
    format('~n=== C.6.1: Jython Integration Concepts ===~n'),
    format('The same RPyC proxy patterns can work with Jython/IronPython~n'),
    format('by running RPyC servers on those runtimes.~n~n'),
    
    format('Jython setup example:~n'),
    format('1. Install Jython: java -jar jython-installer.jar~n'),
    format('2. Install RPyC in Jython: jython -m pip install rpyc~n'),
    format('3. Start RPyC server: jython setup_rpyc_server.py --mode unsecured~n'),
    format('4. Connect from Prolog using same patterns~n~n'),
    
    format('This enables Java integration via Jython while maintaining~n'),
    format('the same object-oriented syntax from Prolog.~n').

% Example C.6.2: IronPython Integration Concepts

ironpython_integration_concepts :-
    format('~n=== C.6.2: IronPython Integration Concepts ===~n'),
    format('Similar approach for .NET integration via IronPython:~n~n'),
    
    format('IronPython setup example:~n'),
    format('1. Install IronPython: download from ironpython.net~n'),
    format('2. Install RPyC: ipy -m pip install rpyc~n'),
    format('3. Start RPyC server: ipy setup_rpyc_server.py~n'),
    format('4. Access .NET libraries via same proxy patterns~n~n'),
    
    format('This would enable .NET Framework/Core integration~n'),
    format('while maintaining Prolog-first development style.~n').

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section C.7: Utility Functions and Helpers
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Connection setup utilities

setup_connection_by_type(ssh, Host, Proxy) :-
    setup_ssh_remote_python(Host, 'user', Proxy).

setup_connection_by_type(ssl, Host, Proxy) :-
    setup_ssl_remote_python(Host, Proxy).

setup_connection_by_type(unsecured, Host, Proxy) :-
    setup_unsecured_remote_python(Host, Proxy).

% Generic remote computing demonstration

demonstrate_remote_computing(Proxy, TunnelType) :-
    format('Demonstrating remote computing via ~w connection~n', [TunnelType]),
    
    % Basic remote module access
    py_call(Proxy:modules(), Modules),
    RemoteSys = Modules.'sys',
    py_call(RemoteSys:version, RemoteVersion),
    format('Remote Python version: ~w~n', [RemoteVersion]),
    
    % Remote computation
    py_call(Proxy:wrapped_exec("
import math
result = math.sqrt(42)
pi_value = math.pi
"), ComputeResult),
    py_call(ComputeResult:get('result'), SqrtResult),
    py_call(ComputeResult:get('pi_value'), PiValue),
    format('Remote math.sqrt(42) = ~w~n', [SqrtResult]),
    format('Remote math.pi = ~w~n', [PiValue]).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section C.8: Tutorial Runners and Examples
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Run all Appendix C examples

run_appendix_c_examples :-
    format('~n~n===== APPENDIX C: REMOTE PYTHON INTEGRATION =====~n'),
    format('This appendix demonstrates secure, configurable remote Python~n'),
    format('execution using RPyC with multiple tunneling options.~n~n'),
    
    % Generate server setup script first
    py_call(importlib:import_module('remote_execution'), RemoteExec),
    py_call(RemoteExec:generate_rpyc_server_script(), ServerScript),
    format('✓ Generated RPyC server script: ~w~n', [ServerScript]),
    
    % Demonstrate concepts (most require actual server setup)
    format('~n--- Security Configuration Concepts ---~n'),
    show_security_options,
    
    format('~n--- Integration Concepts ---~n'),
    jython_integration_concepts,
    ironpython_integration_concepts,
    
    % Interactive examples (require manual server setup)
    format('~n--- Interactive Examples ---~n'),
    format('To test remote connections:~n'),
    format('1. Start RPyC server: python setup_rpyc_server.py --mode unsecured~n'),
    format('2. Run: ?- unsecured_learning_demo.~n'),
    format('3. For SSH: ?- ssh_remote_object_demo.~n').

% Show security configuration options

show_security_options :-
    format('~n=== Security Configuration Options ===~n'),
    format('JanusBridge supports multiple tunnel types:~n~n'),
    
    format('1. SSH Tunnel (Default - Recommended):~n'),
    format('   • Password authentication (no key setup required)~n'),
    format('   • Encrypted communication~n'),
    format('   • Works with any SSH server~n'),
    format('   • Usage: create_ssh_bridge(host, user=username)~n~n'),
    
    format('2. SSL/TLS (Certificate-Based):~n'),
    format('   • Certificate authentication~n'),
    format('   • Direct encrypted connection~n'),
    format('   • Requires certificate setup~n'),
    format('   • Usage: create_ssl_bridge(host, keyfile=..., certfile=...)~n~n'),
    
    format('3. Unsecured (Learning/VM Only):~n'),
    format('   • ⚠️  NO ENCRYPTION OR AUTHENTICATION~n'),
    format('   • Multiple warnings and confirmations~n'),
    format('   • Only for isolated environments~n'),
    format('   • Usage: create_unsecured_bridge(host)~n').

% Individual test categories

test_ssh_examples :-
    format('SSH examples require actual remote server setup~n'),
    show_ssh_setup_instructions.

test_ssl_examples :-
    format('SSL examples require certificate generation~n'),
    show_ssl_setup_instructions.

test_unsecured_examples :-
    format('Testing unsecured examples (localhost only)~n'),
    unsecured_learning_demo.

% Setup instruction helpers

show_ssh_setup_instructions :-
    format('~n=== SSH Setup Instructions ===~n'),
    format('1. Ensure SSH server running on remote host~n'),
    format('2. Copy setup_rpyc_server.py to remote host~n'),
    format('3. On remote host: python setup_rpyc_server.py --mode unsecured~n'),
    format('4. From Prolog: ssh_remote_object_demo.~n').

show_ssl_setup_instructions :-
    format('~n=== SSL Setup Instructions ===~n'),
    format('1. Generate certificates:~n'),
    format('   openssl req -new -x509 -days 365 -nodes -out server.cert -keyout server.key~n'),
    format('   openssl req -new -x509 -days 365 -nodes -out client.cert -keyout client.key~n'),
    format('2. Start SSL server: python setup_rpyc_server.py --mode ssl~n'),
    format('3. From Prolog: ssl_remote_computing_demo.~n').

% VPN-aware unsecured connection setup
setup_vpn_unsecured_remote_python(Host, Proxy) :-
    format('~n=== VPN-Secured Unsecured Remote Python ===~n'),
    format('⚠️  Setting up unsecured connection over VPN to ~w~n', [Host]),
    format('Assuming VPN tunnel provides network-level security~n'),
    
    py_call(importlib:import_module('remote_execution'), RemoteExec),
    
    % Create bridge with VPN validation
    py_call(RemoteExec:create_vpn_restricted_bridge(
        Host, 
        allowed_interfaces=['tun', 'vpn', 'wg']  % Common VPN interface names
    ), Bridge),
    
    format('✓ VPN-restricted bridge created~n'),
    py_call(Bridge:secure_connection(), Context),
    py_call(Context:'__enter__'(), Proxy),
    format('✓ VPN-secured connection established~n').

% Example usage scenarios
vpn_production_demo :-
    format('~n=== VPN Production Demo ===~n'),
    format('This demonstrates unsecured RPyC over secure VPN~n'),
    
    % This would be used in production VPN environments
    catch(
        (setup_vpn_unsecured_remote_python('internal-compute-01', Proxy),
         demonstrate_remote_computing(Proxy, vpn_unsecured)),
        Error,
        format('VPN demo requires active VPN connection: ~w~n', [Error])
    ).

% Complete testing workflow with server setup guidance

% Step-by-step testing with clear instructions
test_appendix_c_workflow :-
    format('~n=== Appendix C Testing Workflow ===~n'),
    format('~n1. First, check if RPyC server is running...~n'),
    
    catch(
        test_server_availability,
        _Error,
        provide_server_setup_instructions
    ).

test_server_availability :-
    format('   Testing connection to localhost:18812...~n'),
    py_call(importlib:import_module('socket'), Socket),
    py_call(Socket:socket(), TestSocket),
    py_call(TestSocket:settimeout(2), _),
    py_call(TestSocket:connect(('localhost', 18812)), _),
    py_call(TestSocket:close(), _),
    format('   ✓ Server responding on port 18812~n'),
    format('~n2. Testing RPyC connection...~n'),
    test_rpyc_connection.

test_rpyc_connection :-
    catch(
        (setup_unsecured_remote_python('localhost', Proxy),
         py_call(Proxy:modules(), Modules),
         SysModule = Modules.'sys',
         py_call(SysModule:version, Version),
         format('   ✓ RPyC connection successful~n'),
         format('   ✓ Remote Python: ~w~n', [Version]),
         format('~n=== All tests passed! ===~n')),
        Error,
        (format('   ✗ RPyC connection failed: ~w~n', [Error]),
         provide_troubleshooting_tips)
    ).

provide_server_setup_instructions :-
    format('   ✗ No server detected on localhost:18812~n'),
    format('~n=== Server Setup Instructions ===~n'),
    format('~nOption 1: Use generated script~n'),
    format('   python setup_rpyc_server.py --mode unsecured~n'),
    format('~nOption 2: Quick start script~n'),
    format('   python start_test_server.py~n'),
    format('~nOption 3: Generate and run manually~n'),
    generate_and_show_server_setup.

generate_and_show_server_setup :-
    catch(
        (py_call(importlib:import_module('remote_execution'), RE),
         py_call(RE:generate_rpyc_server_script('manual_server.py'), Script),
         format('   ✓ Generated: ~w~n', [Script]),
         format('   Now run: python ~w --mode unsecured~n', [Script])),
        Error,
        format('   ✗ Could not generate server script: ~w~n', [Error])
    ).

provide_troubleshooting_tips :-
    format('~n=== Troubleshooting Tips ===~n'),
    format('1. Check if server is actually running:~n'),
    format('   netstat -an | findstr 18812  # Windows~n'),
    format('   netstat -an | grep 18812     # Linux/Mac~n'),
    format('~n2. Check firewall settings~n'),
    format('~n3. Try different port:~n'),
    format('   python setup_rpyc_server.py --mode unsecured --port 18813~n'),
    format('~n4. Check dependencies:~n'),
    format('   python -c "import rpyc; print(rpyc.__version__)"~n').

% Simplified test for when server is confirmed running
test_with_running_server :-
    format('=== Testing with Running Server ===~n'),
    format('(Assumes RPyC server is running on localhost:18812)~n'),
    
    catch(
        (setup_unsecured_remote_python('localhost', Proxy),
         
         % Test 1: Basic module access
         py_call(Proxy:modules(), Modules),
         format('✓ Module access working~n'),
         
         % Test 2: System information
         SysModule = Modules.'sys',
         py_call(SysModule:version, Version),
         format('✓ Remote Python version: ~w~n', [Version]),
         
         % Test 3: Math operations
         MathModule = Modules.'math',
         py_call(MathModule:sqrt(144), SqrtResult),
         py_call(MathModule:factorial(5), FactResult),
         format('✓ Remote math.sqrt(144) = ~w~n', [SqrtResult]),
         format('✓ Remote math.factorial(5) = ~w~n', [FactResult]),
         
         % Test 4: Remote code execution
         py_call(Proxy:'_basic_remote_exec'('result = 2 + 2', _{result: 0}), ExecResult),
         format('ExecResult: ',[ExecResult]),
         format('✓ Remote code execution working~n'),
         
         format('~n=== All remote tests passed! ===~n')),
        Error,
        (format('✗ Remote test failed: ~w~n', [Error]),
         provide_troubleshooting_tips)
    ).

% Quick server check without full connection
check_server_only :-
    format('Checking if RPyC server is listening on localhost:18812...~n'),
    catch(
        (py_call(importlib:import_module('socket'), Socket),
         py_call(Socket:socket(), TestSocket),
         py_call(TestSocket:settimeout(1), _),
         py_call(TestSocket:connect(('localhost', 18812)), _),
         py_call(TestSocket:close(), _),
         format('✓ Server is responding~n')),
        _Error,
        format('✗ No server detected - start with: python setup_rpyc_server.py --mode unsecured~n')
    ).

% Original tests with better error messages
test_basic_remote :-
    format('=== Basic Remote Test ===~n'),
    format('Checking server availability first...~n'),
    check_server_only,
    format('Attempting RPyC connection...~n'),
    
    catch(
        (setup_unsecured_remote_python('localhost', Proxy),
         py_call(Proxy:modules(), RemoteModules),
         RemoteSys = RemoteModules.'sys',
         py_call(RemoteSys:version, Version),
         format('Remote Python version: ~w~n', [Version]),
         RemoteMath = RemoteModules.'math',
         py_call(RemoteMath:sqrt(16), Result),
         format('Remote sqrt(16) = ~w~n', [Result])),
        Error,
        (format('Connection failed: ~w~n', [Error]),
         format('~nMake sure RPyC server is running:~n'),
         format('  python setup_rpyc_server.py --mode unsecured~n'))
    ).

test_simple_remote :-
    format('Testing simple remote connection...~n'),
    catch(
        (setup_unsecured_remote_python('localhost', Proxy),
         py_call(Proxy:modules(), Modules),
         format('Modules: ~w~n',[Modules]),
         % Validate Modules is bound and contains 'sys'
         (   nonvar(Modules), 
             py_call(hasattr(Modules, 'sys'), @true)
             
         ->  SysModule = Modules.'sys'
         ;   throw(error(missing_sys_module, "Remote modules lack 'sys' attribute"))
         ),  % This closes the inner conditional block
         
         % Safe access now
         py_call(SysModule:version, Version),
         format('SUCCESS: Remote Python ~w~n', [Version])  % Removed extra parenthesis here
        ),  % This closes the main goal block
        Error,
        (format('FAILED: ~w~n', [Error]),
         format('Troubleshooting: ~n'),
         format('1. Check RPyC server logs ~n'),
         format('2. Test remote Python: py_call(Proxy:wrapped_exec("import sys; print(sys.version)"), _)~n'))
    ).  % This closes the catch/3 call




test_robust_remote :-
    format('=== Robust Remote Connection Test ===~n'),
    
    % Test 1: Server availability
    format('1. Testing server availability...~n'),
    catch(
        (check_server_only,
         format('   ✓ Server detected~n')),
        _Error1,
        (format('   ✗ No server - start with: python setup_rpyc_server.py --mode unsecured~n'), fail)
    ),
    
    % Test 2: Connection establishment
    format('2. Testing connection establishment...~n'),
    catch(
        (setup_unsecured_remote_python('localhost', Proxy),
         format('   ✓ Connection established~n')),
        Error2,
        (format('   ✗ Connection failed: ~w~n', [Error2]), fail)
    ),
    
    % Test 3: Module access  
    format('3. Testing module access...~n'),
    catch(
        (py_call(Proxy:modules(), Modules),
         format('   ✓ Modules accessible~n')),
        Error3,
        (format('   ✗ Module access failed: ~w~n', [Error3]), fail)
    ),
    
    % Test 4: Remote computation
    format('4. Testing remote computation...~n'),
    catch(
        (MathModule = Modules.'math',
         py_call(MathModule:factorial(5), Factorial),
         format('   ✓ Remote factorial(5) = ~w~n', [Factorial])),
        Error4,
        (format('   ✗ Remote computation failed: ~w~n', [Error4]), fail)
    ),
    
    format('=== All tests passed! ===~n').

% Quick validation without extensive setup
validate_rpyc_connection :-
    format('Quick RPyC validation (requires server on localhost:18812)~n'),
    catch(
        (py_call(importlib:import_module('rpyc'), RPyC),
         py_call(RPyC:connect('localhost', 18812), Connection),
         py_call(Connection:modules, Modules),
         SysModule = Modules.'sys',
         py_call(SysModule:version, Version),
         format('✓ RPyC working: ~w~n', [Version]),
         py_call(Connection:close(), _)),
        Error,
        format('✗ RPyC validation failed: ~w~n', [Error])
    ).
    
% Help system    
appendix_C_help :-
    format('~n=== Appendix C: Remote Python Integration Help ===~n'),
    format('Available commands:~n'),
    format(' ?- run_appendix_c_examples.          % Overview and setup~n'),
    format(' ?- show_security_options.            % Security configurations~n'),
    format(' ?- unsecured_learning_demo.          % Local learning demo~n'),
    format(' ?- ssh_remote_object_demo.           % SSH tunnel demo~n'),
    format(' ?- ssl_remote_computing_demo.        % SSL demo~n'),
    format(' ?- remote_venv_integration_demo.     % Virtual env integration~n'),
    format('~n'),
    format('Setup Commands:~n'),
    format(' ?- show_ssh_setup_instructions.      % SSH server setup~n'),
    format(' ?- show_ssl_setup_instructions.      % SSL certificate setup~n'),
    format('~n'),
    format('Integration Concepts:~n'),
    format(' ?- jython_integration_concepts.      % Jython/Java integration~n'),
    format(' ?- ironpython_integration_concepts.  % IronPython/.NET integration~n'),
    format('~n'),
    format('Note: Most examples require RPyC server setup on target host.~n'),
    format('Start with unsecured_learning_demo for local testing.~n').

% Initialization

:- initialization(appendix_c_init).

appendix_c_init :-
    format('~nAppendix C: Remote Python Integration loaded~n'),
    format('For help: ?- appendix_C_help.~n'),
    format('Quick start: ?- run_appendix_c_examples.~n').

