% ============ Smart Wrap Test #1: Module with local class ==========
% Test with 'sys' module which should exist locally
:- use_module('../../core/remote_execution').
test_smart_1 :-
    setup_proxy(Proxy, RE,[]),
    py_call(Proxy:smart_root:get_wrapped_smartly('sys'), SysModule),
    format('SysModule type: ~w~n', [SysModule]),
    % Since sys exists locally, it might not wrap
    py_call(SysModule:version, Version),
    format('Python version: ~w~n', [Version]).

% ============ Smart Wrap Test #2: Module without local class ==========
% Test with a server-only module

test_smart_2 :-
    setup_proxy(Proxy, RE,[]),
    py_call(Proxy:smart_root:get_wrapped_smartly('dict_wrapper'), DW),
    format('DW: ~w~n', [DW]),
    % First create a custom module on server that doesn't exist locally
    py_call(DW:wrapped_exec("
import types
custom_module = types.ModuleType('custom_remote_module')
custom_module.test_value = 'I only exist on server'
custom_module.compute = lambda x: x * 42
"), NS),
    
    % Now try to access it
    py_call(Proxy:smart_root:eval_expression('custom_module',NS), CustomMod),
    format('CustomMod type: ~w~n', [CustomMod]),
    % This should be wrapped since it doesn't exist locally
    py_call(CustomMod:test_value, Value),
    format('Custom module value: ~w~n', [Value]).

% ============ Smart Wrap Test #3: Mixed hierarchy ==========
% Test navigation through objects with mixed local / remote classes

test_smart_3 :-
    setup_proxy(Proxy, RE),
    % os module exists locally, but server might have different attributes
    py_call(Proxy:smart_root:import_top_module('os'), OS),
    format('OS type: ~w~n', [OS]),
    
    % environ is a dict-like object
    py_call(OS:environ, Environ),
    format('Environ type: ~w~n', [Environ]),
    
    % Try to get a value
    py_call(Environ:get('PATH', 'no-path'), PathValue),
    format('PATH length: ~w chars~n', [length(PathValue)]).

% ============ Smart Wrap Test #4: Performance comparison ==========
% Compare wrapping overhead between auto and smart

test_smart_4 :-
    setup_proxy(Proxy, RE),
    
    % Test with auto_root
    get_time(T1),
    py_call(Proxy:auto_root:import_top_module('json'), JsonAuto),
    py_call(JsonAuto:dumps([1,2,3]), _),
    get_time(T2),
    AutoTime is T2 - T1,
    
    % Test with smart_root  
    get_time(T3),
    py_call(Proxy:smart_root:import_top_module('json'), JsonSmart),
    py_call(JsonSmart:dumps([1,2,3]), _),
    get_time(T4),
    SmartTime is T4 - T3,
    
    format('Auto wrap time: ~3f seconds~n', [AutoTime]),
    format('Smart wrap time: ~3f seconds~n', [SmartTime]),
    format('Difference: ~3f seconds~n', [AutoTime - SmartTime]).

% ============ Smart Wrap Test #5: Reverse proxy communication ==========
% Test passing local class info to server

test_smart_5 :-
    setup_proxy(Proxy, RE),
    
    % Create a list of locally available classes
    findall(Class, 
        (py_call(builtins:globals(), Globals),
         py_call(Globals:items(), Items),
         member([Name, Class], Items),
         py_call(builtins:type(Class), Type),
         Type == type),
        LocalClasses),
    
    length(LocalClasses, Count),
    format('Found ~w local classes~n', [Count]),
    
    % Send this info to server
    py_call(Proxy:wrapped_exec("
local_classes_info = local_classes
print(f'Server received info about {len(local_classes)} classes')
"), [local_classes=LocalClasses]).

% ============ Smart Wrap Test #6: Debug mode ==========
% Test with debug output to see wrapping decisions

test_smart_6 :-
    setup_proxy(Proxy, RE),
    
    % Enable debug mode somehow
    py_call(RE:setup_logging('DEBUG'), _),
    
    % Test various objects
    py_call(Proxy:smart_root:import_top_module('datetime'), DateTime),
    py_call(DateTime:datetime, DateTimeClass),
    py_call(DateTimeClass:now(), Now),
    format('Current time: ~w~n', [Now]).