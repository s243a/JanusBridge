### What You'll Learn in This Chapter

This chapter provides practical patterns for:

1. **Environment Detection**: Automatically identify Python installation types
2. **Modular Configuration**: Separate project paths from system paths  
3. **Adaptive Setup**: Handle different environment types gracefully
4. **Virtual Environment Integration**: Work with isolated Python environments
5. **Configuration Management**: Project-specific environment files
6. **Development Workflow**: Seamless environment switching

### Prerequisites for Chapter 2

- Completed Chapter 1 exercises
- Understanding of Python installation types (system, virtual env, conda, WinPython)
- Basic knowledge of file paths and directory structures
- Access to a Python installation (C-based)

### Getting Started

The Chapter 2 tutorial files are located in:
```
src/tutorials/chapter02/
├── environment_detector.py     # Environment detection utilities
├── environment_config.py       # Project configuration management  
├── virtual_env_manager.py      # Virtual environment support
├── chapter02_tutorial.pl       # Main tutorial file
└── README.md                   # Chapter-specific documentation
```

## Chapter 2: Environment Setup and Configuration

### Introduction

While Chapter 1 demonstrated basic Janus integration, real-world projects require careful environment management. Different projects may need specific Python versions, custom packages, or isolated environments. **JanusBridge** provides sophisticated environment setup patterns that make complex integration projects maintainable and portable.

This chapter covers the essential `setup_winpython_env` pattern and explores how to configure custom Python environments for seamless Prolog integration.

#### The Environment Challenge

Consider these common scenarios:
- **Data Science Projects**: Require NumPy, SciPy, Pandas with specific versions
- **Machine Learning**: Need TensorFlow or PyTorch with GPU support
- **Enterprise Integration**: Must use company-specific Python installations
- **Development vs Production**: Different environments with different packages

Traditional approaches force you to modify system Python or create complex activation scripts. **JanusBridge** provides elegant solutions for environment management.

### Part 2.A: Basic Environment Setup (Patterns 1-3)

- Pattern 1: Hardcoded Python Location 
- Pattern 2: Modular Environment Setup 
- Pattern 3: Environment Variable Detection

#### Pattern 1: Hardcoded Python Location

The simplest way to specify which version of python to use is to hardcode the path to the desired version of Python. It is good practice to create a specific prolog rule to handle this  so that One only needs to change one line of code in order to change the version of Python.

For instance if we want to use WinPython our rule might look like:

**Code Block 2.1a: Basic WinPython Configuration**
```
setup_winpython_env :-
    % Add WinPython packages directory
    py_add_lib_dir('C:/WPy64-31050/python-3.10.5.amd64/lib/site-packages').
```

However, the more critical user specific settings we hard code the more onus that will be placed on the user and as a consequence the less portable the code will be.

#### Pattern 2: Modular Environment Setup

In addition to system specific configurations, there will also be project specific considerations. One such configuration parameter might be where to find the core python or prolog scripts for a project. As before by creating a dedicated function to do this we improve maintainability by making  one place in this code where this directory is specified.

**Code Block 2.1b: Project Specific Configuration**
```prolog
setup_python_project_dirs :-
    % Add core directory for dict_wrapper.py and other project utilities
    py_add_lib_dir('../core').
```

While we could also achieve the same result by creating a single rule, which set both configuration values and also such approach would make the code more concise, the resulting code would be less modular. 

Reducing modularity can in many circumstances reduce maintainability and flexibility. To decide whether this additional modularity is warranted one might ask, would we ever want to use these rules individually outside of a singular configuration script, or alternatively, would we ever want to expand the complexity of these rules. 

For instance we could expand upon the `setup_winpython_env` rule by also trying to find a version of python that has specific libraries we need (e.g. numpy). Granted, if we did so we should either rename the rule or make a new rule.

Also, the modularity gained by putting these one-liners into separate rules like we did above helps reduce the mental clutter, when combining these two separate rules into an overall configuration script. 

For instance in the following code we only setup the python environment if it is not already setup via our initialize script (i.e. `init.pl`).

**Code Block 2.1c: Initialization dependent Configuration**
```
setup_python_environment :-
    % Check if we're running from init.pl context
    (   current_prolog_flag(argv, Argv),
        member('-l', Argv),
        member(InitFile, Argv),
        atom_concat(_, 'init.pl', InitFile)
    ->  % Running via init.pl - project paths already set, just add WinPython
        setup_winpython_env
    ;   % Running standalone - add both project and WinPython paths
        setup_python_project_dirs,
        setup_winpython_env
    ).
```

One reason to do this might be a desire to separate the production environment (i.e. that initialized by init.pl) from a unit test that wants to test stand-alone functionality. This is useful in prototyping solutions to problems because it is often easier to troubleshoot code when the amount of dependencies is reduced. This narrows down possible causes of errors.

> **Prolog control reminder:**  
	`Condition -> Success ; Fallback.`  
	This structure says: if `Condition` succeeds, do `Success`; otherwise, try `Fallback`. It's Prolog’s way of branching deterministically while preserving logical clarity.
#### Pattern 3: Environment Variable Detection

**Code Block 2.2: WinPython Detection from Prolog**
```
detect_winpython_environment :-
    % Check for WinPython-specific environment variables
    (   getenv('WINPYDIRBASE', WinPyBase)
    ->  format('✓ WINPYDIRBASE found: ~w~n', [WinPyBase]),
        getenv('WINPYDIR', WinPyDir),
        atom_concat(WinPyDir, '/Lib/site-packages', SitePackages),
        py_add_lib_dir(SitePackages)
    ;   format('✗ WinPython not detected~n')
    ).
```

This approach demonstrates the **JanusBridge philosophy**: use Prolog's strengths (logic, pattern matching, environment introspection) before calling Python for detailed validation.

##### Shell/Execution Environments

The way a program is launched in an operating system gives context needed to run this program. Part of this context takes the form of environmental variables. These variables could be set by the system, or via a startup script to shape an environment prior to running a program.

Some versions of python might set environmental variables that indicate the version of python we should use. For instance, if we are using WinPython we might see the following:

`WINPYDIR=C:\WPy64-31050\python-3.10.5.amd64`

since this environmental variable is not typically set system wide, if we see it in the environment, it conveys an intent to use winpython as the python version.

### Part 2.B: Understanding Prolog Data Structures: 

#### 2.B.i Compound Terms

Before we dive deeper into environment detection, it's important to understand a fundamental Prolog concept: **predicates can serve as both code and data**.

##### Simple Environment Facts (e.g. The `env(Type, Path)` Compound Term)

We can represent discovered environments as simple **facts** in Prolog:

**Code Block 2.3a: An Environment Predicate**
```prolog
% These are compound terms - Prolog's equivalent of structs or records  
env(winpython, 'C:/WPy64-31050/python-3.10.5.amd64/lib/site-packages').
env(conda, 'C:/Users/User/miniconda3/lib/python3.10/site-packages').
env(virtualenv, '/home/user/project/venv/lib/python3.10/site-packages').
```

Think of `env(Type, Path)` like a simple data class in Python:

**Code Block 2.3b: A Python Environment Class**
```python
class PythonEnvironment:
    def __init__(self, type, path):
        self.type = type  # 'winpython', 'conda', 'virtualenv', etc.
        self.path = path  # '/path/to/site-packages'
```

#####  Structured Environment Patterns

However, for **environment detection**, we need more structure. Instead of hardcoding paths, we can store the **patterns** for constructing paths:

**Code Block 2.4a: An Environment Pattern

```prolog
% Facts: Environment path construction patterns
environment_path_pattern(winpython, 'WINPYDIR', '/Lib/site-packages').
environment_path_pattern(conda, 'CONDA_PREFIX', '/lib/python3.10/site-packages').
environment_path_pattern(virtualenv, 'VIRTUAL_ENV', '/lib/python3.10/site-packages').
```

This three-argument pattern stores:

- **Type**: Environment type (`winpython`, `conda`, etc.)
    
- **EnvVar**: Environment variable to check (`'WINPYDIR'`, `'CONDA_PREFIX'`)
    
- **PathSuffix**: What to append to the base directory
    

**Code Block 2.4b: Checking an Environment Path
```prolog
% General rule: Check any environment type using the pattern facts
check_environment(Type, Path) :-
    environment_path_pattern(Type, EnvVar, PathSuffix),
    getenv(EnvVar, BaseDir), % Prolog built-in for environment variables
    atom_concat(BaseDir, PathSuffix, Path),
    exists_directory(Path).
```

###### Step-by-Step Execution

**Step 1**: `environment_path_pattern(Type, EnvVar, PathSuffix)` 
- **Unifies** `Type` with an environment type from our facts
- **Binds** `EnvVar` to the corresponding environment variable name
- **Binds** `PathSuffix` to the path suffix for that environment

**Step 2**: `getenv(EnvVar, BaseDir)`
- **Retrieves** the environment variable value
- **Fails** if the environment variable is not set

**Step 3**: `atom_concat(BaseDir, PathSuffix, Path)`
- **Constructs** the full path by concatenating base directory + suffix

**Step 4**: `exists_directory(Path)`
- **Verifies** the constructed path actually exists on the filesystem
- **Fails** if directory doesn't exist

#### 2.B.iii Dynamic Predicates & Caching

In the previous example, we verified a path to an instance of Python. Once a path is confirmed as valid, we may want to store that result for later use. The existence of such paths is a _fact_, which in Prolog we represent using a **dynamic predicate**. It’s _dynamic_ because we can modify it at runtime, and it’s a _predicate_ in the logical sense because it expresses a relationship we can reason about—namely, whether a given path belongs to the set of detected environments.

In the programmatic sense, asking that question is known as _querying_. However, when we query, we aren’t directly asking “Is this fact true?” but rather “Does this fact exist in Prolog’s knowledge base?” This distinction aligns with Prolog’s **closed world assumption**: if something isn't known (i.e. isn't stored), we treat it as false.

#### Declaring Dynamic Predicates

The code to declare a predicate as dynamic is as follows:

**Code Block 2.5a: Storing the Environment Path
```
% Dynamic storage for detected environments
:- dynamic detected_environment_cache/3.  % Type, Path, Timestamp
```

this predicate acts like a record with three fields (i.e. type, path and Timestamp). We specify the type as an atom (e.g. winpython). This tells us which version of python that the path is for. Atoms start with lower case letters unless they are surrounded by strings. They could be thought of as somewhat analogous to static variables. So for instance one fact in our cache might be:

`detected_environment_cache(system, /usr/lib/python,1751151034.893267)`

##### Cache Retrieval Pattern

In the code below two separate rules are created to detect these environments. The first rule just checks if we've already detected the environment, so that we don't have to re-check the path.

**Code Block 2.5b.1: Cache Retrieval (Detecting an Environment Path)
```Prolog
% Enhanced environment detection with caching
detect_and_cache_environment(Type, Path) :-
    % First check if already cached
    detected_environment_cache(Type, Path, _),
    !.  % Cut to prevent re-detection


```

#####  Cache Storage Pattern

The second rule uses our previously defined `check_environment` rule to test the path, and if it is valid stores the result.

**Code Block 2.5b.2: Setting the Cache (Detecting an Environment Path)
```Prolog
detect_and_cache_environment(Type, Path) :-
    % Detect using the basic pattern
    % Uses environment_path_pattern to map type to environmental variable
    check_environment(Type, Path), %If valid returns path, which is
                                   %construction from the environmental variable
    
    % Cache the result with timestamp
    get_time(Timestamp),
    assertz(detected_environment_cache(Type, Path, Timestamp)),
    format('Cached ~w environment: ~w~n', [Type, Path]).
```

#####  Looping over Static Facts

While dynamic facts are essential for meaningful program interaction with the outside world, we can at times hardcode information within the program, to help us know what to look for. In prolog these hard coded predicates  are called static facts when they are not conditional on an antecedent (i.e. the condition of a rule). 

> Rules in prolog take the form:
> consequent :- antecedents
> 
> anything denoted with the :- is a rule in prolog.

For example, we might hardcode as facts the location of the python lib directory relative to the installation directory:

`environment_path_pattern(conda, 'CONDA_PREFIX', '/lib/python3.10/site-packages').`

and then we create rules to use this information to deduce the full path by reading the environmental variable specified in the above fact. 

`detect_and_cache_environment(Type, _)`

If we have many such facts (in our case static), then we can loop over them in prolog using the forall predicat. (See "*Code Block 2.5c: Detecting all relevant environment Path*" below)

Note: *The inform below explain in detail, how forall works, which we believe is important to obtain a strong grasp of prolog. However, we've sperated it out into a callout both for the expert prolog reader or people that are new to prolog and would first rather see more examples then getting too deep into the theory of how it works. If you skip over this section we recommend that you come back to it later.*


> [!NOTE]
> #### forall in prolog
> 
>  Say we had the following facts:
> 
> ```prolog
> environment_path_pattern(conda, 'CONDA_PREFIX', '/lib/python3.10/site-packages').
> environment_path_pattern(conda, 'CONDA_PREFIX', '/lib/python3.11/site-packages').
> environment_path_pattern(virtualenv, 'VIRTUAL_ENV', '/lib/python3.10/site-packages').
> ```
> then we can in prolog itterate over each of these facts using `forall`, which takes the following form:
> 
> `forall(Generator, Action)`
> 
> ##### the generator part of forall
> 
> The `Generator` iterates over all facts that match its pattern. Each matching fact provides a _complete logical context_—a specific instance of the predicate with concrete values—over which the `Action` will be evaluated. These concrete values are sometimes called bindings.
> 
> In our case the generator is as follows:
> 
> `environment_path_pattern(Type, _, _)`
> 
> the underscore (i.e. "\_"), means that we don't care about the last two arguments of these facts. This is because for each variable assigned to `Type` (e.g. `conda`), we are caching a single path. (*for a multi-path approach see exercise X.X.*).  
> 
> ##### caching acts like a "continue" in forall
> 
> The single path approach gives us efficiency benefits. The first efficiency benefit comes from putting the rule to retrieve the cache (see Code Block 2.5b.1: Cache Retrieval ) prior to the rule that generates the cache. This is faster than generating the cache for multiple reasons, such as not having to do a system call to verify the path. 
> 
> However the efficiency benefits don't just stop there. Placing the cut operator after the cache lookup ensures that once a matching environment is found and cached for a given `Type`, further attempts to re-detect that `Type` are skipped. This avoids unnecessary system checks and adds a second layer of efficiency
> 
> If we wanted to cache multiple paths, for a given value of "Type" (e.g. conda), there are different strategies we could take. These strategies include:
> 
> 1. make the cache key multi-valued (e.g. Type & Version), 
> 2. Store valid paths in an array, as opposed to a single string,
> 3. Take the latest version perhaps less than some max version (e.g. a major version number change)
> 4. Pick the first valid version that has the needed libraries.
> 5. Pick the best version based on some rating function
> 
> ##### the action part of forall
> 
> As is likely evident from above for each generated fact in the forall loop we perform the specified action. The principle part our our action is:
> 
> `detect_and_cache_environment(Type, _)`
> 
> the value bound to Type, is the first argument of the generated fact. The complete set of arguments for the fact (including the predicate name, also called the functor), forms a logical context for either the rules that match  or are indirectly used as a consequence of  preforming the action.
> 
> So well, at the top level, we only explicitly bind the variable type, when we are setting the cache we implicitly bind the remaining argument to variables because inside check_environment, we have:
> 
> `environment_path_pattern(Type, EnvVar, PathSuffix)`
> 
> but if the cache is already set then we don't need the remaining arguments bound to variables and consequently this is another efficiency boost provided by our caching approach.
> 
> ##### The `ignore` built-in in the context of forall
>  
> our complete action has ``detect_and_cache_environment`, wrapped inside an ignore predicate.
> 
> `ignore(detect_and_cache_environment(Type, _))`
> 
> What this does, is to prevent the failure of a given environment pattern from stopping the `forall` predicate from generating the remaining matching facts. Forall is designed to stop at the first failure, but in this case we aren't testing logical truth, we are caching successfully detected python environments. 
> 
> In this context, we’re using `forall` less like a logical verifier and more like a **task dispatcher**: “Try this rule for every known pattern. If it fails, move on.” `ignore/1` lets us treat failure as _non-disruption_, which is essential when our goal is side-effects like caching, not logical truth.

In the following code, we loop over the static fact patterns discussed above

`environment_path_pattern(Type, _, _)`

Then we will ask prolog to check all of these patterns against our system, looking to see if the relevant environmental variables are set, and then verifying the path. Once verified we cache the result.

**Code Block 2.5c: Detecting all relevant environment Path
```prolog
% Detect all available environments and cache them
detect_all_environments :-
    % Clear old cache
    retractall(detected_environment_cache(_, _, _)),
    
    % Try to detect each environment type
    forall(
        environment_path_pattern(Type, _, _),
        ignore(detect_and_cache_environment(Type, _))
    ).
```

#### `findall/3`: Gathering Results, Not Just Triggering

In `detect_all_environments`, we use `forall/2` to trigger detection and caching side-effects for each known pattern. But once we’ve done that, we want to retrieve that cached knowledge in a reusable, list-like structure—enter `findall/3`.

```prolog
% Query cached environments
get_cached_environments(Environments) :-
    findall(env(Type, Path), 
            detected_environment_cache(Type, Path, _), 
            Environments).
```

This says:

“Find **all combinations** of `Type` and `Path` that match the `detected_environment_cache/3` predicate, and collect them as a list of `env(Type, Path)` terms.”

Unlike `forall/2`, which succeeds or fails based on whether all actions succeed, `findall/3` **always succeeds**—even if the result is an empty list. And while `forall/2` walks the rule tree to produce _side-effects_, `findall/3` walks the same tree to _harvest data_.

You might think of it as the logical equivalent to the python:

```python
[env for env in cached_environments()]
```

findall collects the results into a prolog list. We can easily print the results contained int he list as follows:

```prolog
% List all cached environments
list_cached_environments :-
    get_cached_environments(Environments),
    length(Environments, Count),
    format('Found ~w cached environments:~n', [Count]),
    maplist(print_cached_env, Environments).

print_cached_env(env(Type, Path)) :-
    format('  ~w: ~w~n', [Type, Path]).
```

In prolog the format rule replaces template variables (i.e. ~w), with the variables supplied in a list in the second argument; and then prints the result. For a complete list of options available for format see:

https://www.swi-prolog.org/pldoc/man?predicate=format%2f2

Also note that maplist works by applying a rule (e.g. `print_cached_env`) to each element of the list.

With our understanding of Prolog's data structures and collection patterns, we can now build more sophisticated environment detection systems that combine Prolog's logical reasoning with Python's runtime introspection.

### Part 2.C: Advanced Detection Patterns (Patterns 4-6)

So far, our Prolog logic has **looked outward**: it inspects environment variables, guesses site-packages paths, and checks if those directories exist. It's system-aware, but external to Python.

This Python module flips that model: it **looks inward**—from inside the running Python interpreter—and reports back what it sees. It's introspective, authoritative, and often more reliable.

#### #### Pattern 4: Python-Side Environment Detection

The key insight is that Python knows its own environment better than Prolog can guess. We can leverage this in two practical ways:

1. **Direct querying from Prolog**: Ask Python about its environment at runtime
```prolog
?- py_call(environment_detector:detect_python_environment(), EnvInfo).
```
   
2. **Generate Prolog configuration**: Let Python write the setup code for us

```prolog
?- py_call(environment_detector:generate_prolog_setup(), SetupCode),
   write(SetupCode).
```

Let's see how this works in practice:

**Code Block 2.3: Smart Environment Detection**
```
# environment_detector.py
import os
import sys
from pathlib import Path

def detect_python_environment():
    """Detect the current Python environment type and configuration."""
    env_info = {
        'type': 'unknown',
        'python_version': sys.version,
        'executable': sys.executable,
        'site_packages': [],
        'is_virtual_env': False,
        'is_conda': False,
        'is_winpython': False
    }
    
    # Check for virtual environment
    if hasattr(sys, 'real_prefix') or (hasattr(sys, 'base_prefix') and sys.base_prefix != sys.prefix):
        env_info['type'] = 'virtualenv'
        env_info['is_virtual_env'] = True
    
    # Check for Conda
    if 'conda' in sys.executable.lower() or 'CONDA_PREFIX' in os.environ:
        env_info['type'] = 'conda'
        env_info['is_conda'] = True
    
    # Check for WinPython
    if 'winpython' in sys.executable.lower() or 'WPy' in sys.executable:
        env_info['type'] = 'winpython'
        env_info['is_winpython'] = True
    
    # Get site-packages directories
    import site
    env_info['site_packages'] = site.getsitepackages()
    
    return env_info

def get_recommended_paths():
    """Get recommended Python paths for JanusBridge integration."""
    env_info = detect_python_environment()
    
    if env_info['is_winpython']:
        # Extract WinPython base and construct paths
        executable_path = Path(env_info['executable'])
        winpython_base = executable_path.parent.parent
        site_packages = winpython_base / 'python-3.10.5.amd64' / 'lib' / 'site-packages'
        return [str(site_packages)]
    
    elif env_info['is_conda']:
        return env_info['site_packages']
    
    elif env_info['is_virtual_env']:
        return env_info['site_packages']
    
    else:
        # System Python
        return env_info['site_packages']

def generate_prolog_setup():
    """Generate Prolog setup code for current environment."""
    paths = get_recommended_paths()
    env_info = detect_python_environment()
    
    setup_code = "% Auto-generated environment setup\n"
    setup_code += f"% Environment: {env_info['type']}\n"
    setup_code += f"% Python: {env_info['python_version'].split()}\n\n"
    
    setup_code += "setup_detected_environment :-\n"
    for path in paths:
        setup_code += f"    py_add_lib_dir('{path}'),\n"
    setup_code += "    writeln('Environment configured automatically').\n"
    
    return setup_code
```


#### Pattern 5: Configuration Files

While our earlier patterns focused on runtime discovery and caching of available Python environments, most real-world systems also benefit from **explicit configuration**. This gives you consistency across runs, clarity for collaborators, and an easy way to integrate environment setup into version control.

In this pattern, we create a configurable Python module that encapsulates:

- Project structure awareness (e.g. `src/core`, `src/tutorials`)
- Conditional environment resolution (WinPython vs Conda)
- Auto-generated Prolog setup code based on detected paths

This approach complements dynamic detection, providing a **declarative anchor** for environments that are already known—or that should be enforced for a particular workflow.

**Code Block 2.4: Environment Configuration File**
```
# config/environment.py
"""
Environment configuration for JanusBridge projects.
This file can be customized per-project.
"""

import os
from pathlib import Path

class EnvironmentConfig:
    """Configuration for Python environment setup."""
    
    def __init__(self, project_root=None):
        self.project_root = Path(project_root) if project_root else self._find_project_root()
        self.core_dir = self.project_root / 'src' / 'core'
        self.examples_dir = self.project_root / 'src' / 'examples'
        self.tutorials_dir = self.project_root / 'src' / 'tutorials'
        
    def _find_project_root(self):
        """Find project root by looking for key files."""
        current = Path.cwd()
        while current != current.parent:
            if (current / 'scripts' / 'init.pl').exists():
                return current
            current = current.parent
        return Path.cwd()
    
    def get_python_paths(self):
        """Get Python paths for this project."""
        paths = [str(self.core_dir)]
        
        # Add environment-specific paths
        if self._detect_winpython():
            paths.extend(self._get_winpython_paths())
        elif self._detect_conda():
            paths.extend(self._get_conda_paths())
        
        return paths
    
    def _detect_winpython(self):
        """Check if WinPython is available."""
        import sys
        return 'winpython' in sys.executable.lower() or 'WPy' in sys.executable
    
    def _detect_conda(self):
        """Check if Conda is available."""
        return 'CONDA_PREFIX' in os.environ
    
    def _get_winpython_paths(self):
        """Get WinPython-specific paths."""
        # This could be configured per-installation
        winpython_paths = [
            'C:/WPy64-31050/python-3.10.5.amd64/lib/site-packages',
            'C:/WPy64-31130/python-3.11.3.amd64/lib/site-packages'
        ]
        return [p for p in winpython_paths if Path(p).exists()]
    
    def _get_conda_paths(self):
        """Get Conda environment paths."""
        import site
        return site.getsitepackages()
    
    def generate_prolog_setup(self):
        """Generate Prolog setup code."""
        paths = self.get_python_paths()
        
        code = "% Project-specific environment setup\n"
        code += "setup_project_environment :-\n"
        for path in paths:
            code += f"    py_add_lib_dir('{path}'),\n"
        code += "    writeln('Project environment configured').\n"
        
        return code

# Singleton instance
_config = None

def get_environment_config():
    """Get or create environment configuration."""
    global _config
    if _config is None:
        _config = EnvironmentConfig()
    return _config
```


#### Pattern 6: Conditional Environment Setup

While earlier patterns focused on detecting and caching environments with precision, there are situations—especially in early development, testing, or scripting—where a simpler strategy is preferable.

This pattern introduces a _prioritized setup sequence_, where we check available environment types in order of preference (WinPython, then Conda, then system Python), and configure the first match found.

This approach trades precision for flexibility and ease of use. It’s particularly useful when:

- The environment setup doesn’t need to be perfect—just functional.
- You want minimal configuration overhead for users.
- You’re working across machines or systems that might vary in setup.

The logic follows the Prolog “if-then-else” idiom using `->` and `;`, which mirrors Python’s `if/elif/else` flow but is resolved through Prolog’s search strategy.

**Prolog control reminder:**  
`Condition -> Success ; Fallback.`  
This structure says: if `Condition` succeeds, do `Success`; otherwise, try `Fallback`. It's Prolog’s way of branching deterministically while preserving logical clarity.

That keeps it clean, deliberate, and doesn’t undercut the sophistication of the broader architecture.

**Code Block 2.5: Conditional Environment Loading**
```
% Advanced environment setup with fallbacks
setup_adaptive_environment :-
    % Try different environment configurations in order of preference
    (   setup_winpython_environment
    ->  writeln('WinPython environment configured')
    ;   setup_conda_environment  
    ->  writeln('Conda environment configured')
    ;   setup_system_environment
    ->  writeln('System Python environment configured')
    ;   writeln('Warning: No suitable Python environment found')
    ).

setup_winpython_environment :-
    % Check if WinPython directory exists
    WinPythonPath = 'C:/WPy64-31050/python-3.10.5.amd64/lib/site-packages',
    exists_directory(WinPythonPath),
    py_add_lib_dir(WinPythonPath).

setup_conda_environment :-
    % Check for Conda environment
    getenv('CONDA_PREFIX', CondaPrefix),
    atom_concat(CondaPrefix, '/lib/python3.10/site-packages', CondaPath),
    exists_directory(CondaPath),
    py_add_lib_dir(CondaPath).

setup_system_environment :-
    % Fallback to system Python
    py_call(site:getsitepackages(), SitePackages),
    member(SitePath, SitePackages),
    py_add_lib_dir(SitePath).
```


#### Pattern 7: Virtual Environment Activation

##### Managed Virtual Environments

So far, our environment detection has been reactive: inspecting system settings, guessing locations, and handling inconsistencies. But there are times when you want to stop guessing and just **declare and manage your environment directly**.

This section introduces a Python-side manager that can:

- **Create** virtual environments tied to a project
- **Activate and inspect** their structure
- **Install libraries**, either from `requirements.txt` or ad hoc
- **Emit Prolog setup code** for seamless integration

This pattern is ideal for:

- First-time project setup in new environments
- Testing under clean, isolated conditions
- Automating environment creation as part of CI/CD pipelines


**Code Block 2.6: Virtual Environment Support**
```
# virtual_env_manager.py
"""
Virtual environment management for JanusBridge.
"""

import os
import sys
import subprocess
from pathlib import Path

class VirtualEnvManager:
    """Manage virtual environments for JanusBridge projects."""
    
    def __init__(self, project_root=None):
        self.project_root = Path(project_root) if project_root else Path.cwd()
        self.venv_dir = self.project_root / 'venv'
        
    def create_venv(self, python_version=None):
        """Create a new virtual environment."""
        if self.venv_dir.exists():
            print(f"Virtual environment already exists at {self.venv_dir}")
            return False
            
        python_cmd = python_version or sys.executable
        subprocess.run([python_cmd, '-m', 'venv', str(self.venv_dir)], check=True)
        print(f"Created virtual environment at {self.venv_dir}")
        return True
    
    def get_activation_script(self):
        """Get the activation script path."""
        if os.name == 'nt':  # Windows
            return self.venv_dir / 'Scripts' / 'activate.bat'
        else:  # Unix-like
            return self.venv_dir / 'bin' / 'activate'
    
    def get_python_executable(self):
        """Get the Python executable in the virtual environment."""
        if os.name == 'nt':  # Windows
            return self.venv_dir / 'Scripts' / 'python.exe'
        else:  # Unix-like
            return self.venv_dir / 'bin' / 'python'
    
    def get_site_packages(self):
        """Get the site-packages directory."""
        python_exe = self.get_python_executable()
        if not python_exe.exists():
            return None
            
        # Get site-packages path
        result = subprocess.run([
            str(python_exe), '-c', 
            'import site; print(site.getsitepackages())'
        ], capture_output=True, text=True)
        
        if result.returncode == 0:
            return Path(result.stdout.strip())
        return None
    
    def install_requirements(self, requirements_file=None):
        """Install requirements in the virtual environment."""
        if not requirements_file:
            requirements_file = self.project_root / 'requirements.txt'
            
        if not requirements_file.exists():
            print(f"Requirements file not found: {requirements_file}")
            return False
            
        python_exe = self.get_python_executable()
        subprocess.run([
            str(python_exe), '-m', 'pip', 'install', 
            '-r', str(requirements_file)
        ], check=True)
        return True
    
    def generate_prolog_setup(self):
        """Generate Prolog code to use this virtual environment."""
        site_packages = self.get_site_packages()
        if not site_packages:
            return "% Virtual environment not found or not configured\n"
            
        code = "% Virtual environment setup\n"
        code += f"setup_venv_environment :-\n"
        code += f"    py_add_lib_dir('{site_packages}'),\n"
        code += f"    writeln('Virtual environment activated: {self.venv_dir}').\n"
        
        return code

def setup_project_venv():
    """Set up virtual environment for current project."""
    manager = VirtualEnvManager()
    
    if not manager.venv_dir.exists():
        print("Creating virtual environment...")
        manager.create_venv()
        
        # Install basic requirements
        basic_requirements = ['numpy', 'scipy']
        python_exe = manager.get_python_executable()
        for req in basic_requirements:
            subprocess.run([str(python_exe), '-m', 'pip', 'install', req])
    
    print(manager.generate_prolog_setup())
    return manager
```


### What's Next

**Chapter 3** introduces `wrapped_exec` - dynamic Python code execution with namespace control. The environment patterns you learn here provide the foundation for more sophisticated code generation and execution patterns.

**Chapter 4** covers closure patterns and function extraction, building on the reliable environment setup you'll master in this chapter.

---

*Environment setup is the foundation of reliable integration. The patterns in this chapter ensure your JanusBridge projects work consistently across different machines and deployment scenarios.*

# Chapter 2 Exercises: Environment Setup and Configuration

## Prerequisites

- Completed Chapter 1 exercises
- Access to the JanusBridge environment via `?- go2.`
- Understanding of basic Prolog syntax (predicates, unification, dynamic facts)

## Exercise Structure

These exercises build progressively through environment management concepts:

- **2.1-2.3**: Basic environment setup patterns
- **2.4-2.6**: Environment detection using Prolog
- **2.7-2.9**: Dynamic predicates and caching
- **2.10-2.12**: Configuration files and JSON integration
- **2.13-2.15**: Hybrid detection and smart selection
- **2.16-2.18**: Virtual environment management and creation

---

## Exercise 2.1: Basic Environment Setup

**Objective**: Test hardcoded environment configuration patterns.

**Setup**:

```prolog
?- go2.                           % Navigate to Chapter 2
?- test_basic_ch2.                % Run basic patterns
```

**Tasks**:

1. Run each pattern individually:
    
    ```prolog
    ?- basic_winpython_setup.
    ?- modular_environment_setup.
    ?- conditional_environment_setup.
    ```
    
2. **Observe**: Which patterns succeed/fail on your system?
    
3. **Analysis**: Compare the approaches:
    
    - Direct hardcoding vs modular setup
    - When is conditional setup useful?

**Expected Results**: Should show whether WinPython paths exist on your system and demonstrate modular configuration benefits.

---

## Exercise 2.2: Environment Variable Detection

**Objective**: Understand Prolog-first environment detection using system environment variables.

**Tasks**:

1. Check your current environment variables:
    
    ```prolog
    ?- detect_winpython_environment.
    ?- detect_all_environment_types.
    ```
    
2. **Experiment**: Try setting an environment variable manually:
    
    - Windows: `set WINPYDIR=C:\some\path` (in your console before starting Prolog)
    - Linux/Mac: `export WINPYDIR=/some/path`
3. **Analysis**:
    
    - Which environment types are detected on your system?
    - How does environment variable detection differ from hardcoded paths?

**Expected Results**: Should show which Python environments are properly configured with environment variables.

---

## Exercise 2.3: Understanding Compound Terms and Data Structures

**Objective**: Learn how Prolog represents environment data using compound terms.

**Tasks**:

1. Examine the environment path patterns:
    
    ```prolog
    ?- setup_environment_patterns.
    ```
    
2. **Query the patterns directly**:
    
    ```prolog
    ?- environment_path_pattern(Type, EnvVar, PathSuffix).
    ```
    
3. **Understand the structure**: The pattern `env(winpython, 'C:/path/to/site-packages')` is Prolog's equivalent to:
    
    ```python
    class Environment:
        def __init__(self, type, path):
            self.type = type
            self.path = path
    ```
    

**Key Concepts**:

- Compound terms as data structures
- Pattern matching in queries
- How Prolog represents structured information

---

## Exercise 2.4: Dynamic Predicates and Caching

**Objective**: Learn how to store and retrieve environment information at runtime.

**Tasks**:

1. Test dynamic environment caching:
    
    ```prolog
    ?- detect_and_cache_environments.
    ```
    
2. **Query the cache directly**:
    
    ```prolog
    ?- detected_environment_cache(Type, Path, Timestamp).
    ```
    
3. **Understand caching behavior**:
    
    ```prolog
    ?- use_cached_environments.
    ```
    

**Key Concepts**:

- Dynamic predicates (`:- dynamic`)
- `assertz/1` for adding facts
- `retractall/1` for clearing facts
- `forall/2` for iteration with side effects
- `findall/3` for collecting results

**Analysis Questions**:

- Why cache environment detection results?
- How does the cut (`!`) operator affect re-detection?
- What's the difference between `forall/2` and `findall/3`?

---

## Exercise 2.5: Configuration Files with JSON

**Objective**: Learn to use external configuration files for environment management.

**Tasks**:

1. Generate and load a configuration file:
    
    ```prolog
    ?- load_environment_config_demo.
    ```
    
2. **Examine the generated file**: Look at `chapter02_config.json` in your file system.
    
3. **Test configuration usage**:
    
    ```prolog
    ?- setup_configured_environments.
    ```
    
4. **Query configured environments**:
    
    ```prolog
    ?- configured_environment(Type, Name, Path, Priority, Packages, Active).
    ```
    

**Advanced Task**: Modify the JSON file manually and reload it to see how changes affect the system.

**Key Concepts**:

- JSON integration with Prolog
- Priority-based environment selection
- Separation of environment discovery from environment configuration

---

## Exercise 2.6: Hybrid Detection Patterns

**Objective**: Combine Prolog logic with Python introspection for robust environment detection.

**Tasks**:

1. Run the hybrid detection:
    
    ```prolog
    ?- hybrid_environment_detection.
    ```
    
2. **Observe the two-step process**:
    
    - Step 1: Prolog detects potential environments
    - Step 2: Python validates them
3. **Test smart environment selection**:
    
    ```prolog
    ?- smart_environment_setup.
    ```
    

**Analysis**:

- Why use Prolog for detection and Python for validation?
- How does the priority system work (virtualenv > conda > winpython)?
- What happens when no environments are found?

---

## Exercise 2.7: Environment Reporting and Diagnostics

**Objective**: Generate comprehensive reports about your Python environment setup.

**Tasks**:

1. Generate a full environment report:
    
    ```prolog
    ?- generate_environment_report.
    ```
    
2. **Quick validation check**:
    
    ```prolog
    ?- validate_environment_setup.
    ```
    
3. **Check current Python library paths**:
    
    ```prolog
    ?- py_lib_dirs(Dirs), maplist(format('~w~n'), Dirs).
    ```
    

**Analysis**:

- How many Python library directories are currently configured?
- Which environments were successfully detected vs configured?
- Are there any conflicts or redundancies in your setup?

---

## Exercise 2.8: Testing Individual Components

**Objective**: Test specific functionality for debugging and understanding.

**Tasks**:

1. Test individual components:
    
    ```prolog
    ?- test_patterns_ch2.         % Test pattern setup
    ?- test_caching_ch2.          % Test caching mechanism
    ?- test_smart_setup_ch2.      % Test smart selection
    ```
    
2. **Run detection patterns only**:
    
    ```prolog
    ?- test_detection_ch2.
    ```
    
3. **Run configuration patterns only**:
    
    ```prolog
    ?- test_config_ch2.
    ```
    

**Debugging Practice**: If any tests fail, use the individual components to isolate the problem.

---

## Exercise 2.9: Customization Challenge

**Objective**: Adapt the patterns to your specific environment setup.

**Tasks**:

1. **Identify your Python setup**: Do you use Anaconda, system Python, or something else?
    
2. **Add a new environment pattern**: If you use a Python setup not covered, add support for it:
    
    ```prolog
    % Add to environment_path_pattern facts
    assertz(environment_path_pattern(anaconda, 'ANACONDA_HOME', '/lib/python3.10/site-packages')).
    ```
    
3. **Test your custom pattern**:
    
    ```prolog
    ?- detect_and_cache_environments.
    ```
    

**Advanced Challenge**: Create a custom configuration file for your specific setup and test it.

---

## Exercise 2.10: Integration with Chapter 1

**Objective**: Verify that environment setup doesn't break existing functionality.

**Tasks**:

1. **After running Chapter 2 setup**, test Chapter 1 functionality:
    
    ```prolog
    ?- py_call(importlib:import_module('dict_wrapper'), DW).
    ?- py_call(DW:'DictWrapper'(test=42), TestDict).
    ```
    
2. **Test polynomial operations**:
    
    ```prolog
    ?- py_call(importlib:import_module('polynomial_ops'), PolyMod),
       py_call(PolyMod:conv_mod2([1,0,1], [1,1]), Result).
    ```
    

**Expected**: All Chapter 1 functionality should still work, but now with properly configured environments.

---

## Exercise 2.16: Virtual Environment Creation

**Objective**: Learn to create and manage Python virtual environments programmatically from Prolog.

**Tasks**:

1. Create a project-specific virtual environment:
    
    ```prolog
    ?- create_project_venv.
    ```
    
2. **Observe**: The creation process and resulting directory structure
    
3. **Verify**: Check that the virtual environment was created:
    
    ```prolog
    ?- exists_directory('./chapter02_venv').
    ```
    

**Key Concepts**:

- Programmatic virtual environment creation
- Cross-platform path handling (Windows vs Unix)
- Integration with Python's `venv` module

**Expected Results**: Should create `./chapter02_venv/` directory with proper Python installation structure.

---

## Exercise 2.17: Package Installation in Virtual Environments

**Objective**: Install packages programmatically in isolated virtual environments.

**Tasks**:

1. Install packages in the created virtual environment:
    
    ```prolog
    ?- install_venv_requirements.
    ```
    
2. **Observe**: The pip installation process for each package
    
3. **Understand**: How package installation differs from system-wide installation
    

**Key Concepts**:

- Isolated package management
- pip integration from Prolog
- Package installation validation

**Expected Results**: Should install NumPy and SciPy in the virtual environment only.

---

## Exercise 2.18: Virtual Environment Integration Testing

**Objective**: Validate and use the created virtual environment from Prolog.

**Tasks**:

1. Test the virtual environment integration:
    
    ```prolog
    ?- test_venv_integration.
    ```
    
2. **Compare with system packages**: Test what packages are available in the venv vs system Python
    
3. **Clean up when done**:
    
    ```prolog
    ?- cleanup_project_venv.
    ```
    

**Key Concepts**:

- Virtual environment validation
- Package isolation verification
- Environment cleanup practices

**Analysis Questions**:

- How does package availability differ between the virtual environment and system Python?
- What are the advantages of isolated environments for development?
- When would you use virtual environments vs system Python?

---

## Exercise 2.19: Integration with Earlier Patterns

**Objective**: Combine virtual environment management with configuration and detection patterns.

**Tasks**:

1. **After creating a virtual environment**, run the detection patterns:
    
    ```prolog
    ?- detect_and_cache_environments.
    ```
    
2. **Check if the new virtual environment is detected**:
    
    ```prolog
    ?- detected_environment_cache(Type, Path, _).
    ```
    
3. **Test with the smart selection system**:
    
    ```prolog
    ?- smart_environment_setup.
    ```
    

**Expected Behavior**: The virtual environment should be detected and potentially selected as the preferred environment.

---

## Exercise 2.20: Complete Workflow Integration

**Objective**: Test the complete Chapter 2 workflow including virtual environments.

**Tasks**:

1. Run the complete tutorial including virtual environments:
    
    ```prolog
    ?- test_all_ch2.
    ```
    
2. **Verify all sections work together**:
    
    ```prolog
    ?- test_venv_ch2.                % Virtual environment section only
    ```
    

**Expected Results**: All environment management patterns should work together seamlessly.

---

## Common Issues and Solutions

### Issue: "No environments detected"

**Solution**:

- Check if your Python installation sets environment variables
- Try the hardcoded patterns for your specific installation
- Use `validate_environment_setup` to test basic Python access

### Issue: "Configuration file not found"

**Solution**:

- Ensure you run `load_environment_config_demo` which generates the file
- Check you're in the correct directory with `pwd`

### Issue: "Python validation failed"

**Solution**:

- Your Python path might be detected but not properly configured
- Check `py_lib_dirs(Dirs)` to see what paths are set
- Verify the detected paths actually contain Python libraries

### Issue: "Permission errors"

**Solution**:

- Some paths might require administrator access
- Try running from a different directory or with elevated permissions

## Summary Questions

After completing all exercises, you should be able to answer:

1. **What's the difference between hardcoded, environment variable, and configuration file approaches?**
2. **When would you use dynamic predicates vs static facts?**
3. **How does the two-stage hybrid detection process work?**
4. **What are the advantages of priority-based environment selection?**
5. **How can you debug environment detection problems systematically?**

## Next Steps

**Chapter 3** will build on this foundation to show dynamic Python code execution with `wrapped_exec`. The reliable environment setup you've learned here enables more sophisticated code generation and execution patterns.

The environment management patterns in this chapter are essential for real-world JanusBridge applications that need to work across different machines and deployment scenarios.