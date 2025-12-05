% remote_execution.pl - Remote Python execution utilities for JanusBridge
% Located in src/core/

:- module(remote_execution, [
    setup_proxy/1,
    setup_proxy/2,
    setup_proxy/3,          % Added: returns both Proxy and RE
    setup_ssh_proxy/3,
    setup_ssl_proxy/2,
    close_proxy/1,
    test_proxy_connection/1,
    with_proxy/2,           % Added: was incomplete
    set_remote_logging/1,   % Added: for debug control
    trace_remote/1          % Added: for trace mode
]).

:- use_module(library(janus)).

%% setup_proxy(-Proxy) is det.
%
% Quick setup for local unsecured proxy (development only).
% Creates a proxy connection to localhost on default port.
%
% @param Proxy The resulting proxy object
%
setup_proxy(Proxy) :-
    setup_proxy(Proxy, []).

%% setup_proxy(-Proxy, +Options) is det.
%
% Setup proxy with options.
%
% @param Proxy The resulting proxy object
% @param Options List of options:
%        - host(Host): Remote host (default: localhost)
%        - port(Port): Remote port (default: 18812)
%        - type(Type): Connection type (unsecured|ssh|ssl)
%
setup_proxy(Proxy, Options) :-
    setup_proxy(Proxy, _, Options).

%% setup_proxy(-Proxy, -RE, +Options) is det.
%
% Setup proxy and return the remote_execution module.
% This is the most general form.
%
% @param Proxy The resulting proxy object
% @param RE The remote_execution Python module
% @param Options List of options
%
setup_proxy(Proxy, RE, Options) :-
    option(host(Host), Options, localhost),
    option(type(Type), Options, unsecured),
    
    % Import and reload to ensure latest version
    py_call(importlib:import_module('remote_execution'), Remote_Execution),
    py_call(importlib:reload(Remote_Execution), RE),
    
    % Create bridge based on type
    (   Type = unsecured
    ->  py_call(RE:create_unsecured_bridge(Host, {}), Bridge)
    ;   Type = ssh
    ->  option(user(User), Options),
        py_call(RE:create_ssh_bridge(Host, user=User), Bridge)
    ;   Type = ssl
    ->  py_call(RE:create_ssl_bridge(Host), Bridge)
    ;   throw(error(unknown_connection_type(Type), _))
    ),
    
    % Establish connection
    py_call(Bridge:secure_connection(), Context),
    py_call(Context:'__enter__'(), Proxy),
    
    % Log connection info
    format('Connected to ~w via ~w~n', [Host, Type]),
    format('Proxy: ~w~n', [Proxy]).

%% setup_ssh_proxy(-Proxy, +Host, +User) is det.
%
% Setup SSH tunneled proxy connection.
%
setup_ssh_proxy(Proxy, Host, User) :-
    setup_proxy(Proxy, [host(Host), type(ssh), user(User)]).

%% setup_ssl_proxy(-Proxy, +Host) is det.
%
% Setup SSL / TLS proxy connection.
%
setup_ssl_proxy(Proxy, Host) :-
    setup_proxy(Proxy, [host(Host), type(ssl)]).

%% close_proxy(+Proxy) is det.
%
% Close a proxy connection properly.
%
close_proxy(Proxy) :-
    catch(
        py_call(Proxy:close(), _),
        Error,
        format('Warning: Error closing proxy: ~w~n', [Error])
    ).

%% test_proxy_connection(+Proxy) is semidet.
%
% Test if a proxy connection is working.
%
test_proxy_connection(Proxy) :-
    catch(
        (   py_call(Proxy:modules:sys, Sys),
            py_call(Sys:version, Version),
            format('✓ Proxy connection working. Remote Python: ~w~n', [Version]),
            true
        ),
        Error,
        (   format('✗ Proxy connection failed: ~w~n', [Error]),
            fail
        )
    ).

%% with_proxy(:Goal, +Options) is det.
%
% Execute Goal with a temporary proxy connection.
% Ensures proxy is closed even if Goal fails.
%
:- meta_predicate with_proxy(0, +).

with_proxy(Goal, Options) :-
    setup_proxy(Proxy, Options),
    setup_call_cleanup(
        true,
        Goal,
        close_proxy(Proxy)
    ).

%% set_remote_logging(+Level) is det.
%
% Set logging level for remote execution.
% Level can be: debug, info, warning, error, critical
%
set_remote_logging(Level) :-
    py_call(importlib:import_module('remote_execution'), RE),
    
    % Convert Prolog atom to Python string
    (   member(Level, [debug, info, warning, error, critical])
    ->  upcase_atom(Level, UpperLevel),
        py_call(RE:setup_logging(UpperLevel), _),
        format('Remote logging set to ~w~n', [Level])
    ;   throw(error(invalid_logging_level(Level), _))
    ).

% Dynamic flag for trace mode
:- dynamic remote_trace_mode/1.
remote_trace_mode(off).

%% trace_remote(+OnOff) is det.
%
% Enable / disable tracing of remote calls.
% OnOff should be 'on' or 'off'.
%
trace_remote(on) :-
    retractall(remote_trace_mode(_)),
    assertz(remote_trace_mode(on)),
    set_remote_logging(debug),
    format('Remote execution tracing enabled~n').

trace_remote(off) :-
    retractall(remote_trace_mode(_)),
    assertz(remote_trace_mode(off)),
    set_remote_logging(info),
    format('Remote execution tracing disabled~n').

% Utility to convert atom to uppercase
upcase_atom(Atom, Upper) :-
    atom_string(Atom, String),
    string_upper(String, UpperString),
    atom_string(Upper, UpperString).

% Helper predicate for option processing
option(Option, Options, Default) :-
    (   member(Option, Options)
    ->  true
    ;   Option =.. [Name, Default]
    ).

% Initialize module message
:- initialization(
    format('JanusBridge remote_execution module loaded~n')
).