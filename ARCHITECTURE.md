# VinAl implementation architecture

Source revision: [`dbc34fa33a02852eea571c9fabe3476ff3e14dc8`](https://github.com/dzackgarza/vinal/tree/dbc34fa33a02852eea571c9fabe3476ff3e14dc8) · inspected 2026-12-11. This describes the implemented source at that revision.

[Browse diagrams](docs/architecture/README.md) · [Machine-readable model](docs/architecture/model.json) · [Source ownership census](docs/architecture/source-files.csv)

## Implemented boundary

The installed distribution exposes the **Sage implementation** as the top-level modules `vinal`, `qsolve`, and `coxiter`: setuptools maps those modules to `src/sage`. A separate `src/sympy` implementation, its numerical alternatives, and experimental/test drivers remain in the tree but are not selected by that packaging declaration. Both engines retain their own `VinAl` class and root-search state. [Packaging](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/pyproject.toml), [Sage entrypoint](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sage/vinal.py), [SymPy entrypoint](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sympy/vinal.py).

## Semantic subsystems

| Model element | Responsibility and boundary | Source evidence |
|---|---|---|
| `project.sage_engine` | Constructs the Sage lattice, negative vector and perpendicular submodule; initializes root candidates; filters/enumerates roots; checks the implemented termination predicate; emits roots and progress. `FindRoots` exposes `max_roots`, `max_decompositions`, callback, and `complete`/`truncated` outcome state. | [`VinAl`](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sage/vinal.py#L41) |
| `project.numeric_solver` | Recursively enumerates solutions to the positive quadratic subproblem. NumPy arrays carry coefficients; SciPy conjugate-gradient solves provide the continuous minimum used by recursion. | [`qform_minimum`, `qsolve_iterative`, `qsolve`](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sage/qsolve.py) |
| `project.sympy_engine` | Runs a separate root-search implementation over `Lattice`, the diagonal-coordinate solver, and `Cone`; `run` initializes roots and calls the CoxIter completion adapter. Constructor option `blocks='sage'` replaces three methods with Sage-backed adapters. | [`VinAl`](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sympy/vinal.py) |
| `project.coordinates` | Owns SymPy matrix coordinate transformations, primitive diagonal-basis construction, quotient-shift enumeration, cached `En`, shifts, and coordinate conversion. The explicit-v0 constructor branch raises `NotImplementedError` before its legacy body. | [`Lattice`](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sympy/lattice.py), [`rational_diagonal_form`](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sympy/forms.py) |
| `project.cones` | Maintains a set of generating rays, repeatedly removes redundant rays, and asks pycddlib for dual generators to test nonnegativity and intersection. | [`Cone`, `dual`](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sympy/cone.py) |
| `project.sum_solver` | Provides function and class variants of bounded sum-of-squares enumeration with rational offsets and partial-sum pruning. The main SymPy engine imports the function in `qsolve.py`; the class in `qsolve_class.py` is a separate executable alternative. | [function variant](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sympy/qsolve.py), [class variant](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sympy/qsolve_class.py) |
| `project.sage_blocks` | Alternate methods bound onto a SymPy engine instance for cone initialization and root decomposition/type enumeration. They import Sage and the copied numeric solver in `qsolve_sage.py`. | [method adapters](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sympy/blocks_sage_original.py), [solver](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sympy/qsolve_sage.py) |
| `project.coxiter_adapter` | Two local adapters encode Gram matrices as CoxIter graph files, execute an external binary through a shell, read its text output, and extract the `Finite covolume` answer. Their default executable directories differ. | [Sage adapter](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sage/coxiter.py), [SymPy adapter](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sympy/coxiter.py) |
| `project.validation` | Sage root-count test and usage script; SymPy YAML-driven tests, root probes, profiling/timing fixtures, and standalone experiment drivers. `main.py` constructs a PyNormaliz cone and launches unittest. These are executable source surfaces, not a production CLI. | [Sage test](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/tests/test_U.py), [SymPy tests](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sympy/tests.py), [driver](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sympy/main.py) |
| `project.tooling` | Setuptools distribution, NumPy/SciPy dependencies, separate SymPy requirements, editor/container setup, and shared Python QC recipes. `.gitmodules` names the external CoxIter repository; this snapshot contains only its local ignore file, not the binary implementation. | [manifest](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/pyproject.toml), [SymPy requirements](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sympy/requirements.txt), [recipes](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/justfile), [external source declaration](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/.gitmodules) |

## Execution and delegation

**Installed Sage path.** The caller supplies a Gram matrix to `VinAl`. Initialization computes lattice/perpendicular-space data and candidate lengths. `FindRoots` calls `FundCone`, then consumes `NextRoot`; root decompositions are reduced to `qsolve.qsolve`. Accepted roots accumulate on the object. The default completion branch uses Sage cones and dual rays; `use_coxiter=True` delegates completion to the external executable. The maximum-decomposition check is inside `NextRoot`; reaching a configured bound records truncation. [Initialization and search](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sage/vinal.py#L42), [decomposition boundary](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sage/vinal.py#L184).

**Separate SymPy path.** `VinAl` extends `Lattice`, which computes diagonal coordinates and cached lattice shifts. The engine asks the sum solver for roots with prescribed shift/length, filters them, builds a cone through pycddlib, and calls CoxIter from `finished`. When requested, the constructor replaces the `roots_of_type`, `root_types`, and `fundamental_cone` methods with the Sage adapter functions. The separate import roots use unqualified module names; selecting `src/sage` versus `src/sympy` on the Python path selects different implementations. [Engine](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sympy/vinal.py), [coordinate state](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sympy/lattice.py), [Sage substitution](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sympy/blocks_sage_original.py).

**External-process boundary.** Both CoxIter adapters write `graph.txt`, execute `coxiter -fv` with redirected stdin/stdout, read `answer.txt`, and raise if the expected answer is absent. The Sage adapter defaults to `./CoxIter/`; the SymPy adapter resolves `src/CoxIter/build/` relative to its own file. These filenames are writable process artifacts; there is no database or network service in the implementation. [Sage process boundary](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sage/coxiter.py#L36), [SymPy process boundary](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sympy/coxiter.py#L35).

## State and current scope

Root lists/matrices, coordinate bases, candidate counters, cached shifts, cones, and partial sums live in Python process memory. Sage output can be redirected or disabled via the constructor's output stream. SymPy drivers primarily print to stdout and load the YAML fixture file. Runtime support belongs to installed Sage, NumPy/SciPy, SymPy, pycddlib, optional driver dependencies, and separately built CoxIter. This architecture records the implemented routes, including alternative/legacy code, without claiming that the research drivers or mathematical computations were executed during documentation. [Search state](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sage/vinal.py), [SymPy caches](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sympy/lattice.py), [fixture loading](https://github.com/dzackgarza/vinal/blob/dbc34fa33a02852eea571c9fabe3476ff3e14dc8/src/sympy/tests.py).

## Source-tree coverage

The pinned Git tree contains **43 tracked entries**. The [source census](docs/architecture/source-files.csv) assigns **34 implementation, configuration, build, and test files** to model elements; **9 entries** are classified below. Git blob IDs and byte counts identify the inspected snapshot. File classification checks ownership coverage; it does not assert that every line of every file was semantically read.

| Source role | Files |
|---|---:|
| configuration | 11 |
| implementation | 13 |
| test | 10 |

| Owning model element | Census files |
|---|---:|
| `project.cones` | 1 |
| `project.coordinates` | 3 |
| `project.coxiter_adapter` | 2 |
| `project.numeric_solver` | 1 |
| `project.sage_blocks` | 2 |
| `project.sage_engine` | 1 |
| `project.sum_solver` | 2 |
| `project.sympy_engine` | 1 |
| `project.tooling` | 11 |
| `project.validation` | 10 |

The following counts concern excluded entries within the named prefixes or exact root paths. Implementation files under the same prefix remain in the census. These exclusions do not omit implementation based on a generic filename filter.

| Prefix or exact path | Excluded entries | Classification |
|---|---:|---|
| `AGENTS.md` | 1 | Repository instructions or narrative documentation |
| `LICENSE` | 1 | Non-code assets or stored data; not implementation |
| `README.md` | 1 | Repository instructions or narrative documentation |
| `docs/` | 3 | Narrative/reference text or stored data; implementation/configuration files are retained separately |
| `src/` | 3 | Repository instructions or narrative documentation |

## Regenerating the standard model exports

The canonical model is [model.c4](docs/architecture/model.c4). [Rendered views](docs/architecture/README.md) and [native model JSON](docs/architecture/model.json) are generated by LikeC4 1.61.1. From the repository root, with Node >=22.23.3:

```sh
npx --yes likec4@1.61.1 validate --max-warnings 0 docs/architecture
npx --yes likec4@1.61.1 export markdown docs/architecture
npx --yes likec4@1.61.1 export json --pretty --skip-layout -o docs/architecture/model.json docs/architecture
```

The model was validated and both exports were regenerated. This documentation change does not execute mathematical workloads or claim runtime test results.
