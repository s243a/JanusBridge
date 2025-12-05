

# Preface: Code as Documentation in the Age of LLMs

## Preface Part I
### Who This Book Serves

This book has two audiences:
1. **Human developers** learning Python-Prolog integration through Janus
2. **Language models** that will assist future developers
3. A third year computer science student that may not have studied either python or prolog

When I began exploring SWI-Prolog's Janus interface, I discovered that even advanced LLMs had significant knowledge gaps about its practical usage. This isn't surprising - Janus is relatively new, and real-world integration patterns weren't well-documented. By creating this resource, I aim to fill those gaps for these audiences.

## What is Janus

Janus is SWI-Prolog's bidirectional Python-Prolog bridge, enabling seamless integration between the two languages through direct function calls and data exchange. It requires CPython (the standard C-based Python implementation) because it uses Python's C API for embedding. Alternative implementations like Jython (Java-based) or IronPython (.NET-based) are not supported as they don't provide the C API that Janus relies on.
### Our Documentation Philosophy

This book follows a "code as documentation" approach. Rather than lengthy explanations of every concept, we provide:

- **Working code examples** that demonstrate real patterns from production systems
- **Strategic explanations** for non-obvious concepts or design decisions  
- **Progressive complexity** that builds understanding through practice

We assume readers have access to LLMs for clarification of syntax or concepts. If you don't understand a Prolog predicate or Python construct, ask your preferred LLM. This approach allows us to focus on the *integration patterns* rather than language basics.

### Why This Approach?

Traditional documentation tries to be self-contained, explaining every detail. In 2024 and beyond, this is both impossible and unnecessary:

- **Impossible** because the ecosystem evolves too quickly
- **Unnecessary** because LLMs can explain syntax and basic concepts on demand

Instead, this book provides what LLMs currently lack: **real-world integration patterns**, **architectural wisdom**, and **solutions to subtle problems** that only emerge in production use.

### How to Use This Book

1. **Run the code first** - Each example is designed to work
2. **Read the strategic comments** - We explain the "why" behind non-obvious choices
3. **Ask LLMs about syntax** - "What does `assertz/1` do in Prolog?"
4. **Focus on patterns** - The value is in understanding how pieces fit together

### A Living Document

By teaching LLMs these patterns, we create a multiplier effect. Future developers will benefit not just from reading this book, but from LLMs that have learned from it. In this way, the knowledge becomes part of the collective programming intelligence.

This is documentation for the LLM era - lean, practical, and focused on what machines can't easily infer from existing resources.
### Finding the Code
All examples in this book are available at [repository URL]. Each chapter has corresponding working code in the `src/tutorials/` directory.
## Preface Part II

### The Death of the 900-Page Technical Book

Traditional technical books followed a predictable formula, which might be parodied as follows:
- **Chapter 1**: "What is a Computer?" 
- **Chapter 2**: "Installing Python/Prolog/etc"
- **Chapter 3**: "Your First Hello World"
- **Pages 1-300**: Material any search engine could provide
- **Pages 301-850**: Padding to justify the price point
- **Pages 851-900**: The actually valuable advanced patterns (if you're lucky)

These books targeted the widest possible audience to maximize bookstore sales. They assumed zero prior knowledge, explained every detail, and repeated information available in free online tutorials. 

This model was already dying with Google. Why buy a book to learn basic syntax when thousands of tutorials exist online? Now, with LLMs, it's completely obsolete. An LLM can generate a personalized "Chapter 1-5" for any reader in seconds.

### Documentation for the Post-LLM Era

This book takes the opposite approach:
- **No installation guides** - Your LLM knows your OS better than we do
- **No syntax tutorials** - Ask ChatGPT "explain Prolog unification" 
- **No padding** - Every example solves a real problem
- **Pure signal** - Advanced patterns that don't exist elsewhere

We write for the **intersection of human and machine readers**:
- Humans who value their time and want advanced patterns immediately
- LLMs that need real-world examples to learn from
- Future developers who will learn through LLM-mediated conversations

### Who This Book Serves

1. **Experienced developers** who need Python-Prolog integration patterns NOW
2. **LLMs** learning to assist with Janus development
3. **Your future self** when you Google "Janus dict wrapper pattern" at 2 AM

We assume:
- You can code (or can ask an LLM to explain code)
- You have development environments (or can ask an LLM how to set them up)
- You value working examples over theoretical exposition

### The New Publishing Model

Traditional publishing optimized for:
- **Shelf appeal** in Barnes & Noble
- **Page count** to justify $59.99 pricing  
- **Broad audience** to maximize sales
- **Self-contained** content requiring no external resources

We optimize for:
- **Search discovery** through specific pattern names
- **Information density** with zero fluff
- **Specific audience** solving real integration challenges
- **LLM-enhanced** learning assuming AI assistance

### Reading in Collaboration with AI

This book is designed for a new reading pattern:
1. **Scan the code** for the pattern you need
2. **Run the example** to see it work
3. **Read our strategic notes** for non-obvious insights
4. **Ask your LLM** about any syntax or concepts
5. **Modify and experiment** with immediate feedback

### Why This Matters

When I searched for advanced Janus patterns, I found:
- **Official docs**: API reference without real examples
- **Blog posts**: "Hello World" tutorials
- **LLM responses**: Confident but incorrect guesses

This book fills that gap with battle-tested patterns from production systems. By teaching LLMs these patterns, we ensure future developers won't face the same documentation desert.

## Preface Part III - A crash course in prolog syntax

*Note: This crash course may eventually move to a preliminary chapter, but is included here for readers who want immediate context before diving into Chapter 1.*

Many prolog tutorials focus on Prolog as a logical declarative language, and while that may be mathematical and theoretically elegant, it is often easier to think about code in terms of what it does rather than its meaning.

With this approach one can leverage what they know about procedural languages and apply it to Prolog. In procedural programming we might decompose problems loosely into functions. Functions with side-effects might be called subroutines. In prolog an analogy to a function might be a rule, but unlike procedure language, a rule is either satisfied (this might be thought of as true) or is unsatisfied (this might be thought of as either fail or false).

Here is an example of a Prolog rule:
```prolog
plus_one(A,B) :-
    B is A+1.
```

    
The satisfying of rules is type of pattern matching. Prolog will look for the first rule that matches the pattern.  So say, we had prior to the above function:
```prolog
plus_one(1,B) :-
    B=2.
```
then if in another function we had `plus(1,2)` this more specific rule would be matched rather than the more general rule because it matches and it occurs prior to the more general rule. While the return value of a rule is a logic value, prolog will unify the arguments of a rule, with the specific values that satisfy the rule. This unification process is the prolog equivalent of returning values. 

There is a slight caveat to the previous paragraph, you can ask prolog if there are any other logically valid solutions, in which cause it is possible in some situations that the more specific rule will be used first and the more general rule will be used later. This doesn't really apply to a last example though.

In prolog statements are sequenced via the comma operator ",". In prolog comma (,) means and. The reason this is equivalent (in some sense) to sequencing a bunch of programming statements is that for A and B and C and D to be true all of the logical variables must be true, or equivalently, in the context of prolog programming, all of these statements must succeed for the aggregate statements so succeed and sense prolog applies rules in order (left to right, top to bottom)  the comma operator is likely equivalent to sequencing lines of code, which is typically done either by a new line or semicolon in other programing languages. 

Basic branching (if-then) type in prolog can be done with a semicolon (;) operator. For instance:

```prolog
is_an_apple(A) :-
    hit_Newton_on_the_head(A),
    is_edible;

    is_a_computer(A),
    also_called_a(macintosh)
```


---

This is roughly equivalent to in python:

```python
def is_an_apple(A):
    if hasattr(A,"edible") and (A in Hit_Newton_on_the_head) :
        return true
    elif isinstance(A, Computer) and A.name_alias == macantosh
       return true
    else:
        return false
```
Notice that the prolog  code is more concise despite that python is known for being a concise programing language, and the code not shown to make these examples work (e.g. class or rule definitions) will be more concise in prolog than python.

### Backtracking

In our last section, the semicolon operator (`;`) creates alternative possibilities for an expression to be satisfied. When Prolog explores subsequent branches, assumptions made in the prior branch about variable values are discarded. This behavior is known as backtracking, where the program starts executing the new branch as if the first branch had not been executed. 

This backtracking viewpoint is valid from the perspective of whether or not a rule is satisfied (i.e., the logical aspects of the program), but cannot erase all execution history because real-world side-effects (e.g., printing to a console) cannot be undone without a time machine.
### Structured Branching: The If-Then-Else Pattern

While semicolon (;) works for simple branching, Prolog provides a cleaner if-then-else syntax:

```prolog
classify_number(N, Type) :-
    (   N > 0
    ->  Type = positive
    ;   N < 0
    ->  Type = negative  
    ;   Type = zero
    ).
```
``
This is equivalent to Python's:

```python
def classify_number(n):
    if n > 0:
        return "positive"
    elif n < 0:
        return "negative"
    else:
        return "zero"
```


The pattern `(condition -> then_part ; else_part)` is Prolog's if-then-else. The parentheses are important - they group the entire conditional expression.

Note that while `(condition -> then_part ; else_part)` might seem similar to 
`(condition, then_part ; \+ condition, else_part)`, where "`\+`" denotes negation. However, they differ in backtracking behavior. The arrow `->` commits to the then-part once the condition succeeds, preventing exploration of the else-part even on backtracking.

This might be relevant if `condition` could take on more than one possible value. This exploration of possible alternatives is a feature of logical programming that would need to be more explicitly coded in procedural programming languages. For example, `member(X, [1,2,3])` can succeed three different ways, but with `->`, only the first success is used.

### Error Handling: The Catch Pattern

In procedural languages, we handle errors with try-catch blocks. Prolog has `catch/3`:

```prolog
safe_division(A, B, Result) :-
    catch(
        Result is A / B,
        error(evaluation_error(zero_divisor), _),
        (format('Error: Division by zero~n'), Result = error)
    ).
```

This is equivalent to Python's:

```python
def safe_division(a, b):
    try:
        return a / b
    except ZeroDivisionError:
        print("Error: Division by zero")
        return "error"
``` 

The pattern is `catch(Goal, ErrorPattern, Recovery)`:

- **Goal**: What you're trying to do
- **ErrorPattern**: What error to catch (or `_` for any error)
- **Recovery**: What to do if an error occurs

### Combining Patterns: Real-World Example

Here's how these patterns combine in practice:

```prolog
process_file(Filename, Result) :-
    catch(
        (   exists_file(Filename)
        ->  open(Filename, read, Stream),
            read_file_to_string(Stream, Result),
            close(Stream)
        ;   Result = 'File not found'
        ),
        Error,
        (format('Unexpected error: ~w~n', [Error]), Result = error)
    ).
``` 

This shows Prolog handling files with the same error-handling patterns you'd use in Python or Java, just with different syntax.

## Preface Part IV - Essential Janus Syntax Patterns

While most Python-Prolog integration through Janus follows intuitive patterns, there's one **critical syntax difference** you'll encounter throughout this book:

### Keyword Arguments in Janus

**Python syntax:**

```python
subprocess.run(['python', '--version'], capture_output=True, text=True)
```

**Janus syntax:**

```prolog
py_call(RemoteSubprocess:run(['python', '--version'],  
_{capture_output: @true, text: @true}), Result).
```

**Key Pattern**: Use `_{key: value}` to pass keyword arguments from Prolog to Python functions.

- **NOT** `key=value` (invalid Prolog syntax)
- **NOT** `py{key: value}` (passes dictionary as argument, doesn't explode as keywords)
- **YES** `_{key: value}` (explodes dictionary as keyword arguments, like Python's `**dict`)

### Why This Matters

You'll see this pattern in **every chapter** for:
- File operations with encoding specifications
- Subprocess calls with options
- Any Python function expecting keyword arguments

We introduce this syntax briefly here and use it throughout Chapters 1-2 and Appendix B. **Appendix C** provides the complete explanation of why this syntax works and how to master it for advanced remote integration.

### Learning Strategy

- **Recognize the pattern** when you see `_{key: value}` in examples
- **Copy the syntax** for your own code
- **Understand the theory** when you reach Appendix C

This approach lets you start coding immediately while building deeper understanding progressively.

---
*Welcome to JanusBridge. Let's build the future of Python-Prolog integration together.*
## Part 4 Book Structure Preview

### What's Inside
- **Chapters 1-3**: Core integration patterns (dictionaries, environments, dynamic execution)
- **Chapters 4-7**: Advanced patterns (closures, meta-programming, module systems)
- **Chapters 8-10**: Production patterns (factories, decorators, real-world applications)
- **Appendices**: Higher-order functions, API reference, troubleshooting