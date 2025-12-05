% appendix_c_custom_service.pl - Connecting to custom (non-classic) RPyC services
%
% This demonstrates how to work with custom RPyC services that expose
% specific functionality rather than full Python access.

:- encoding(utf8).
:- use_module(library(janus)).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section C.9: Custom RPyC Service Integration
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Example C.9.1: Connecting to Custom JanusBridge Service
connect_custom_rpyc_service(Host, Port, Proxy) :-
    format('~n=== Connecting to Custom RPyC Service ===~n'),
    
    % Connection is the same as classic
    py_call(importlib:import_module('rpyc'), RPyC),
    py_call(RPyC:connect(Host, Port), Conn),
    
    % But service access is different - we use root attribute
    py_call(Conn:root, ServiceRoot),
    
    % Wrap in a custom proxy that understands the service
    create_custom_service_proxy(Conn, ServiceRoot, Proxy),
    
    format('✓ Connected to custom service on ~w:~w~n', [Host, Port]).

% Create a proxy that wraps custom service methods
create_custom_service_proxy(Connection, ServiceRoot, proxy(Connection, ServiceRoot)).

% Example C.9.2: Using Dict Wrapper via Custom Service
test_custom_dict_wrapper :-
    format('~n=== Testing Custom Service Dict Wrapper ===~n'),
    
    % Connect to custom service
    connect_custom_rpyc_service('localhost', 18812, Proxy),
    Proxy = proxy(_Conn, Root),
    
    % Get DictWrapper class from service
    py_call(Root:get_dict_wrapper_class(), DictWrapperClass),
    format('✓ Got DictWrapper class from service~n'),
    
    % Create instance via service
    py_call(Root:create_dict_wrapper(test=42, mode='custom'), RemoteDict),
    format('✓ Created remote DictWrapper~n'),
    
    % Use it normally
    py_call(RemoteDict:get('test'), Value),
    format('✓ Retrieved value: ~w~n', [Value]),
    
    % Execute code remotely
    py_call(Root:wrapped_exec("
import platform
result = {
    'system': platform.system(),
    'python': platform.python_version()
}
"), ExecResult),
    py_call(ExecResult:get('result'), SystemInfo),
    format('✓ Remote system info: ~w~n', [SystemInfo]).

% Example C.9.3: Controlled Module Import
test_custom_module_import :-
    format('~n=== Testing Controlled Module Import ===~n'),
    
    connect_custom_rpyc_service('localhost', 18812, Proxy),
    Proxy = proxy(_Conn, Root),
    
    % Try to import whitelisted module
    catch(
        (py_call(Root:import_module('math'), MathModule),
         py_call(MathModule:pi, Pi),
         format('✓ Whitelisted module works: pi = ~w~n', [Pi])),
        Error,
        format('✗ Math import failed: ~w~n', [Error])
    ),
    
    % Try to import non-whitelisted module (should fail)
    catch(
        (py_call(Root:import_module('os'), _),
         format('✗ Security breach: os module imported!~n')),
        Error,
        format('✓ Non-whitelisted module blocked: ~w~n', [Error])
    ).

% Example C.9.4: Safe Expression Evaluation
test_custom_eval :-
    format('~n=== Testing Safe Expression Evaluation ===~n'),
    
    connect_custom_rpyc_service('localhost', 18812, Proxy),
    Proxy = proxy(_Conn, Root),
    
    % Safe expressions
    py_call(Root:eval_expression('2 + 2'), Result1),
    format('2 + 2 = ~w~n', [Result1]),
    
    py_call(Root:eval_expression('[x*2 for x in range(5)]'), Result2),
    format('List comprehension: ~w~n', [Result2]),
    
    % With context
    py_call(Root:create_dict_wrapper(x=10, y=20), Context),
    py_call(Context:dict, ContextDict),
    py_call(Root:eval_expression('x + y', ContextDict), Result3),
    format('With context (x=10, y=20): x + y = ~w~n', [Result3]).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section C.10: Hidden Socket Connections
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Example C.10.1: Connect via SSH tunnel to hidden socket
connect_hidden_rpyc(LocalPort, Proxy) :-
    format('~n=== Connecting to Hidden RPyC Server ===~n'),
    format('Assuming SSH tunnel is set up on local port ~w~n', [LocalPort]),
    
    % Connection looks normal but goes through tunnel
    py_call(importlib:import_module('rpyc'), RPyC),
    py_call(RPyC:connect('localhost', LocalPort), Conn),
    
    % Check if classic or custom service
    catch(
        (py_call(Conn:modules:sys, _),
         format('✓ Connected to classic service via hidden socket~n'),
         ConnectionType = classic),
        _,
        (format('✓ Connected to custom service via hidden socket~n'),
         ConnectionType = custom)
    ),
    
    % Return appropriate proxy
    (   ConnectionType = classic
    ->  Proxy = Conn
    ;   py_call(Conn:root, Root),
        create_custom_service_proxy(Conn, Root, Proxy)
    ).

% Example C.10.2: Automated hidden server detection
find_hidden_rpyc_port(Port) :-
    % Check for saved port info
    expand_file_name('~/.rpyc_hidden_port', [PortFile]),
    exists_file(PortFile),
    open(PortFile, read, Stream),
    read_line_to_string(Stream, PortStr),
    close(Stream),
    atom_number(PortStr, Port),
    format('Found hidden RPyC on port: ~w~n', [Port]).

% Example C.10.3: Complete secure workflow
secure_rpyc_workflow :-
    format('~n=== Secure RPyC Workflow Demo ===~n'),
    
    % Step 1: Find hidden port
    (   find_hidden_rpyc_port(RemotePort)
    ->  format('Hidden server on remote port: ~w~n', [RemotePort])
    ;   RemotePort = 0,  % Unknown
        format('Hidden port unknown - check server~n')
    ),
    
    % Step 2: User sets up SSH tunnel
    format('~nSet up SSH tunnel:~n'),
    format('  ssh -L 18812:localhost:~w user@remote-host~n', [RemotePort]),
    format('Press Enter when tunnel is ready...'), 
    get_char(_),
    
    % Step 3: Connect through tunnel
    connect_hidden_rpyc(18812, Proxy),
    
    % Step 4: Use the connection
    (   Proxy = proxy(_, Root)  % Custom service
    ->  test_custom_service_operations(Root)
    ;   test_classic_service_operations(Proxy)  % Classic service
    ).

test_custom_service_operations(Root) :-
    format('~nTesting custom service operations...~n'),
    py_call(Root:wrapped_exec("result = 'Custom service works!'"), R),
    py_call(R:get('result'), Result),
    format('Result: ~w~n', [Result]).

test_classic_service_operations(Conn) :-
    format('~nTesting classic service operations...~n'),
    py_call(Conn:modules:sys, Sys),
    py_call(Sys:version, Version),
    format('Python version: ~w~n', [Version]).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Section C.11: Service Comparison and Selection
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Compare different RPyC service types
compare_rpyc_services :-
    format('~n=== RPyC Service Type Comparison ===~n'),
    
    format('~n1. Classic Service:~n'),
    format('   ✓ Full Python access via conn.modules~n'),
    format('   ✓ Any module, any function~n'),
    format('   ✗ Security risk in production~n'),
    format('   Usage: rpyc_classic.exe or ClassicService~n'),
    
    format('~n2. Custom Service (Restricted):~n'),
    format('   ✓ Whitelisted modules only~n'),
    format('   ✓ Controlled execution via wrapped_exec~n'),
    format('   ✓ Safe for production with trusted users~n'),
    format('   ✗ Limited functionality~n'),
    format('   Usage: custom_rpyc_service.py~n'),
    
    format('~n3. Custom Service (Unrestricted):~n'),
    format('   ✓ dict_wrapper full functionality~n'),
    format('   ✓ No module restrictions~n'),
    format('   ~ Medium security (no conn.modules)~n'),
    format('   Usage: custom_rpyc_service.py --unrestricted~n'),
    
    format('~n4. Hidden Socket Variants:~n'),
    format('   ✓ Any service type on hidden socket~n'),
    format('   ✓ Only accessible via SSH tunnel~n'),
    format('   ✓ Maximum network security~n'),
    format('   Usage: hidden_socket_rpyc.py~n').

% Recommendation engine
recommend_rpyc_setup(Scenario, Recommendation) :-
    (   Scenario = learning
    ->  Recommendation = 'Use rpyc_classic on standard port'
    ;   Scenario = development
    ->  Recommendation = 'Use custom service (unrestricted) on localhost'
    ;   Scenario = production_internal
    ->  Recommendation = 'Use custom service (restricted) with SSH tunnel'
    ;   Scenario = production_external
    ->  Recommendation = 'Use hidden socket + SSH tunnel + custom service'
    ;   Recommendation = 'Assess security needs first'
    ).

% Help for custom services
custom_service_help :-
    format('~n=== Custom RPyC Service Help ===~n'),
    format('~nStarting servers:~n'),
    format('  # Custom service (restricted):~n'),
    format('  python custom_rpyc_service.py~n'),
    format('~n'),
    format('  # Custom service (unrestricted):~n'),
    format('  python custom_rpyc_service.py --unrestricted~n'),
    format('~n'),
    format('  # Hidden socket (most secure):~n'),
    format('  python hidden_socket_rpyc.py --service custom~n'),
    format('~n'),
    format('Connecting from Prolog:~n'),
    format('  ?- connect_custom_rpyc_service(\'localhost\', 18812, Proxy).~n'),
    format('  ?- test_custom_dict_wrapper.~n'),
    format('~n'),
    format('Key differences from classic:~n'),
    format('  - Use Conn:root instead of Conn:modules~n'),
    format('  - Call exposed methods via Root:method_name()~n'),
    format('  - dict_wrapper provides most functionality~n').

% Summary predicate
rpyc_security_summary :-
    format('~n=== RPyC Security Summary ===~n'),
    format('~nFor maximum security:~n'),
    format('1. Use hidden_socket_rpyc.py to bind to random/abstract socket~n'),
    format('2. Set up SSH tunnel to access the hidden socket~n'),
    format('3. Use custom service instead of classic~n'),
    format('4. Enable restrictions (whitelist) in production~n'),
    format('~n'),
    format('Security levels (least to most secure):~n'),
    format('1. Classic service on public port (development only!)~n'),
    format('2. Classic service on localhost only~n'),
    format('3. Custom service with dict_wrapper~n'),
    format('4. Custom service with restrictions~n'),
    format('5. Any service on hidden socket + SSH tunnel~n'),
    format('~n'),
    format('Remember: Classic service is great for learning,~n'),
    format('but use custom services for production!~n').