# Model requirement trace

The normative source is [DOC — Model, Semantics and Realization](model/dependency-oriented-computation.typ). The native compiler and runtime are under `runtime-doc/`. The model defines the observable semantics; implementation tests exercise admitted profiles rather than redefine the model.

| Model area | Obligation | Scope |
| --- | --- | --- |
| Finite graph and typed states | Acyclic declared dependencies, typed values, one authoritative definition per derived state, pure total deterministic local transformations | Formal assumptions; native type and graph checks |
| Active-set repair | Valid source batches, dependency-minimal selection, common pre-state, complete candidate publication, sound equality cutoff | Finite mathematical results and native regression tests |
| Stable observations | Termination, unique stable valuation, complete-reevaluation agreement, schedule independence, locality and per-episode evaluation bound | Mathematical results under the stated assumptions; finite tests are not a universal proof |
| Demand | Ancestor-closed restriction and stable requested observations | Defined model extension; bounded native checks |
| Recurrence | Typed forward carry, finite demanded prefixes, explicit authority and retention | Defined extension; bounded native checks; universality requires the mathematical unbounded-domain assumptions |
| Graph evolution | Complete candidate source environment, compatible semantic identity, private stabilization, atomic generation publication | Conditional agreement result; bounded native graph replacement tests |
| Resource lifetime | Complete immutable observations, protected use, safe reclamation, no partial failed publication | Realization contract; native resource, authority and failure regression checks |
| Placement | CPU/GPU assignment independent of logical graph; strict admission, private candidates, join before publication | Local CPU and physical GPU tested; not a guarantee of optimal scheduling or distributed realization |
| Distributed recovery and effects | Generation-bound admission, surviving authority, progress conditions, explicit effect and conflict policy | Conditional realization contracts, not a production multi-host guarantee |

The exact native validation and timing method are in [Native validation](model/VALIDATION.md). For the execution interface see [the backend contract](BACKEND-EXECUTION-CONTRACT.md).

For new implementation changes, check the relevant definitions and hypotheses, positive and negative cases, exact source revision, observable results, and any unsupported profile. Do not infer full semantic conformance from a bounded test or performance measurement.
