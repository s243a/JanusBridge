Excellent idea! You're right - during our development of the **JanusBridge** environment, we did extensive manual testing to validate all the integration patterns. Let me create a comprehensive manual testing guide for the `scripts/` folder.

## **scripts/README.md - JanusBridge Manual Testing Guide**

```markdown
# JanusBridge Manual Testing Guide

This guide provides step-by-step manual tests to verify your **JanusBridge** environment is working correctly after setup.

## Prerequisites

1. Run `setup_janus_console.bat` to start the JanusBridge environment
2. Ensure you see the startup box:
   ```
   ╔════════════════════════════════════════╗
   ║        JanusBridge Development         ║
   ╚════════════════════════════════════════╝
   ```

## Basic Environment Tests

### Test 1: Python Path Configuration
```
?- py_lib_dirs(Dirs), length(Dirs, Count), 
   format('Python directories configured: ~w~n', [Count]).
```
**Expected**: Should show 10+ directories including your core directory

### Test 2: Core Module Loading
```
?- py_call(importlib:import_module('dict_wrapper'), DW),
   format('✓ dict_wrapper loaded: ~w~n', [DW]).
```
**Expected**: Should show successful module loading like `(...)`

### Test 3: Directory Storage
```
?- janus_init_dir(Dir),
   format('✓ Init directory stored: ~w~n', [Dir]).
```
**Expected**: Should show your scripts directory path

## Navigation System Tests

### Test 4: Basic Navigation
```
?- pwd.                    % Show current directory
?- cd_root.                % Go to project root
?- cd_core.                % Go to src/core
?- cd_examples.            % Go to src/examples
?- cd_tutorials.           % Go to src/tutorials (if implemented)
```
**Expected**: Each command should show directory change and current location

### Test 5: Tutorial Navigation
```
?- cd1.                    % Go to chapter01
?- pwd.                    % Verify location
```
**Expected**: Should navigate to `src/tutorials/chapter01/` and show the path

### Test 6: Navigation Help
```
?- nav_help.
```
**Expected**: Should display comprehensive help with all navigation commands

## Tutorial System Tests

### Test 7: Tutorial Discovery
```
?- list_tutorials.
```
**Expected**: Should list available tutorial chapters like `chapter01`

### Test 8: Tutorial Loading
```
?- go1.                    % Navigate to and load Chapter 1
```
**Expected**: Should navigate to chapter01 and load the tutorial file

### Test 9: Chapter 1 Functionality
```
?- factory_example.
```
**Expected**: Should show both function calling methods and result `7 × 6 = 42`

## Core Integration Tests

### Test 10: DictWrapper Functionality
```
?- py_call(importlib:import_module('dict_wrapper'), DW),
   py_call(DW:'DictWrapper'(test=42, name='JanusBridge'), TestDict),
   py_call(TestDict:get('test'), Value),
   format('✓ DictWrapper test: ~w~n', [Value]).
```
**Expected**: Should show `✓ DictWrapper test: 42`

### Test 11: Function Calling Utilities
```
?- py_call(importlib:import_module('dict_wrapper'), DW),
   py_call(importlib:import_module('math'), Math),
   py_call(DW:call_function(Math:sqrt, 16), Result),
   format('✓ call_function test: ~w~n', [Result]).
```
**Expected**: Should show `✓ call_function test: 4.0`

### Test 12: Wrapped Execution
```
?- py_call(importlib:import_module('dict_wrapper'), DW),
   py_call(DW:wrapped_exec("test_var = 'JanusBridge works!'"), Results),
   py_call(Results:get('test_var'), Value),
   format('✓ wrapped_exec test: ~w~n', [Value]).
```
**Expected**: Should show `✓ wrapped_exec test: JanusBridge works!`

## Advanced Pattern Tests

### Test 13: BoundCallable Constructor Access
```
?- py_call(importlib:import_module('dict_wrapper'), DW),
   py_call(DW:get_class_constructor('BoundCallable'), BC),
   format('✓ BoundCallable constructor: ~w~n', [BC]).
```
**Expected**: Should show `✓ BoundCallable constructor: (...)`

### Test 14: Module Loading Patterns
```
?- py_call(importlib:import_module('dict_wrapper'), DW),
   py_call(importlib:import_module('exportable_functions'), EF),
   py_call(importlib:import_module('polynomial_ops'), PO),
   format('✓ All core modules loaded successfully~n').
```
**Expected**: Should complete without errors

### Test 15: Complex Integration Example
```
?- cd_examples,
   consult(python_test_module_patterns),
   extract_functions.
```
**Expected**: Should show Pattern 2 output with extracted functions and result `[1,1,1,1]`

## Tutorial Content Tests

### Test 16: Chapter 1 Complete Test
```
?- cd1,
   consult(chapter01_tutorial),
   test_basic.
```
**Expected**: Should run all basic examples without NumPy dependencies

### Test 17: Chapter 1 Full Test (if NumPy available)
```
?- test_all.
```
**Expected**: Should run all examples including NumPy-based ones

### Test 18: Polynomial Product Example
```
?- compute_polynomial_product.
```
**Expected**: Should show `Polynomial product: [1,1,1,1]`

## Development Workflow Tests

### Test 19: Module Reloading
```
?- py_call(importlib:import_module('dict_wrapper'), DictWrapperModule),
   py_call(importlib:reload(DictWrapperModule), DW),
   format('✓ Module reload successful: ~w~n', [DW]).
```
**Expected**: Should show successful reload

### Test 20: Cross-Directory Operation
```
?- cd_core,
   py_call(importlib:import_module('dict_wrapper'), DW),
   cd_examples,
   py_call(DW:'DictWrapper'(location='examples'), Dict),
   py_call(Dict:get('location'), Location),
   format('✓ Cross-directory test: ~w~n', [Location]).
```
**Expected**: Should work from any directory and show `✓ Cross-directory test: examples`

## Error Handling Tests

### Test 21: Graceful Error Handling
```
?- catch(
       py_call(importlib:import_module('nonexistent_module'), _),
       Error,
       format('✓ Error handled gracefully: ~w~n', [Error])
   ).
```
**Expected**: Should show graceful error message, not crash

### Test 22: Missing Dependencies
```
?- catch(
       (py_call(importlib:import_module('chapter01_numpy'), NumpyMod),
        py_call(NumpyMod:conv_mod2([1][1], [1][1]), _)),
       Error,
       format('NumPy test result: ~w~n', [Error])
   ).
```
**Expected**: Should either work (if NumPy available) or show informative error

## Performance Tests

### Test 23: Startup Time
```
?- get_time(Start),
   setup_python_environment,
   get_time(End),
   Time is End - Start,
   format('✓ Environment setup time: ~2f seconds~n', [Time]).
```
**Expected**: Should complete in reasonable time (< 5 seconds typically)

## Troubleshooting Guide

### Common Issues and Solutions

#### Issue: `prolog_load_context(directory, _)` returns false
**Solution**: This is normal during interactive queries. Check that `janus_init_dir(Dir)` returns your scripts directory.

#### Issue: Navigation commands fail
**Solution**: Ensure `init.pl` loaded successfully and `janus_init_dir/1` is populated.

#### Issue: Python modules not found
**Solution**: Check `py_lib_dirs(Dirs)` includes your core directory.

#### Issue: Tutorial files not loading
**Solution**: Verify you're in the correct directory with `pwd` and check file exists.

#### Issue: NumPy examples fail
**Solution**: This is expected if NumPy not installed. Basic examples should still work.

## Success Criteria

Your **JanusBridge** environment is working correctly if:

✓ All basic environment tests (1-3) pass  
✓ Navigation system works (4-6)  
✓ Tutorial loading functions (7-9)  
✓ Core integration patterns work (10-12)  
✓ At least one advanced pattern works (13-15)  
✓ Chapter 1 basic tests work (16, 18)  
✓ Error handling is graceful (21-22)  

## Quick Test Summary

For a rapid environment check, run these essential tests:

```
% Essential validation sequence
?- py_call(importlib:import_module('dict_wrapper'), DW).           % Core loading
?- janus_init_dir(Dir).                                            % Path storage  
?- cd1.                                                            % Navigation
?- compute_polynomial_product.                                     % Integration
?- nav_help.                                                       % Help system
```

If all five commands work, your **JanusBridge** environment is ready for development!

## Getting Help

- `?- nav_help.` - Show all navigation commands
- `?- list_tutorials.` - Show available tutorials  
- `?- pwd.` - Show current directory
- Check `scripts/quick_test.bat` for automated testing
- Review `src/examples/python_test_module_patterns.pl` for advanced examples

---
*This manual testing guide validates the complete **JanusBridge** development environment and ensures all integration patterns are working correctly.*
```

This comprehensive manual testing guide captures all the key tests we performed during development and provides a systematic way to validate that the **JanusBridge** environment is working correctly. It covers everything from basic setup through advanced integration patterns, and provides troubleshooting guidance for common issues.

[1] https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/c05cf376-3ee2-4a7b-9a6a-a184724481b4/exportable_functions.py.txt
[2] https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/6c7971bc-4fdd-46e4-bc3e-bc6e5524eee4/polynomial_ops.py.txt
[3] https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/9965e1d4-2126-49fc-87ac-8ceb513db635/reed_muller_ops.py.txt
[4] https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/167085a2-9af7-419d-94b0-74c2574e8bc1/dict_wrapper.py.txt
[5] https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/a7067fea-870c-4747-bd48-b6ad3bc19f98/python_test_module_patterns.pl.txt
[6] https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/60b00e8b-de7e-4580-a4a9-b0c8edbbe74e/ConEMU_winpython-Console.bat
[7] https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/a8df25e4-1df4-47a6-90d8-9a7b3d67d5a4/ConEMU_Prolog-Console.bat
[8] https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/5675242b-87a3-4cc8-adec-6f75ec886a42/setup_janus_console.bat
[9] https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/6b17ff27-4e31-4617-b36d-59063224c1eb/chapter01_basic.py
[10] https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/082eeac9-d0a1-4ecf-99c5-3061f8f491c4/chapter01_numpy.py
[11] https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/59f5d4cb-625d-4507-a97b-545db23a9d6e/chapter01_README.md
[12] https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/cb9c17a7-6fe4-44d9-8722-75889e3122f4/chapter01_tutorial.pl
[13] https://ppl-ai-file-upload.s3.amazonaws.com/web/direct-files/attachments/42496500/35a0db01-2505-41ef-ac24-4119a97bcaf7/init.pl
[14] https://www.apwide.com/test-environment-set-up/
[15] https://apidog.com/blog/manual-testing-guide/
[16] https://www.browserstack.com/guide/what-is-test-environment
[17] https://www.statsig.com/perspectives/types-of-environments-in-software-testing
[18] https://testsigma.com/blog/test-environment-management/
[19] https://www.opkey.com/blog/uat-test-automation-vs-manual-uat-testing-pros-cons
[20] https://www.testdevlab.com/blog/manual-testing
[21] https://www.rainforestqa.com/blog/manual-software-testing-services
[22] https://www.withcoherence.com/post/test-environment-management
[23] https://www.ibm.com/docs/en/omegamon-networks/5.5.0?topic=environment-verifying-zos-setup
[24] https://janus.conf.meetecho.com/docs/README.html
[25] https://www.neso.energy/document/33181/download
[26] https://testsigma.com/guides/test-cases-for-manual-testing/
[27] https://www.lambdatest.com/learning-hub/manual-testing
[28] https://daily.dev/blog/8-test-environment-setup-best-practices
[29] https://www.youtube.com/watch?v=HVmhXwVKbd4
[30] https://cybarcode.com/sites/cy/files/manuals/intermec/j2010_manual_4mb_version.pdf
[31] https://book.kubebuilder.io/reference/envtest.html