# DOC model guide for implementers

Dependency-Oriented Computation (DOC) is a general-purpose computing model. The DOC language and runtime implement it by maintaining a graph of typed values. An input change can make a stored result stale. The graph tells the runtime which results to check, which checks can run together and where an unchanged result stops further work. The same rules apply to document processing, games and numerical programs.

The [six properties](../../README.md#six-properties-of-one-dependency-graph) have different requirements. Reactivity, reuse and implicit parallelism follow from the graph and update rule. Memory safety, distribution and elasticity depend on how the runtime protects values and manages resources.

Start with [finite repair](repair.md) for any implementation. Read the extension rules for the features you support. The [runtime guarantees](execution.md) apply whenever an implementation stores, moves or publishes values.

| Question | Where to look |
| --- | --- |
| What can run, what can be reused, and what must a request return? | [Finite repair, cutoff, demand and scheduling](repair.md) |
| Can a compiler split a calculation or vary the number of tasks? | [Expansion and input-sized families](evolution.md#expanding-a-definition) |
| How do loops, changing dependencies and new graph versions work? | [Recurrence and graph changes](evolution.md#forward-recurrence) |
| When may a reader see a result, or a runtime free it? | [Publication and lifetime](execution.md#publication-and-failure) |
| What survives a device failure or a late message? | [Placement, transport and recovery](execution.md#placement-and-communication) |
| What happens if computation triggers an external action? | [Effects and event history](execution.md#external-interaction) |

The [requirement trace](../../MODEL-REQUIREMENT-TRACE.md) summarizes scope. This guide gives the implementation rules and examples. The [native implementation notes](../../runtime-doc/README.md) and [backend contract](../../BACKEND-EXECUTION-CONTRACT.md) describe supported profiles. The [typed IR](../DOC-TYPED-IR-V1.md) documents the frozen reference handoff. Its representation and limits do not define the model.

## Checking a change

Start from the same graph and facts. Replay the same finite sequence of accepted input batches, observations and graph replacements in the implementation and a fresh evaluator. Include epoch indices in recurrent requests. Compare **each requested stable value in order**. A test trace need not be kept as application history.

For the same starting snapshot, fixed graph and deterministic cutoff policy, also check [selected work, pending work and rounds](repair.md#checks-for-a-scheduler). Compare work counts only for the same logical representation and demand scope. Physical retries, reconstruction, fused kernels and worker counts are separate measurements. A correct final answer alone cannot detect lost reuse or an illegal intermediate schedule.

### Small regression cases

These examples use mathematical definitions and exact cutoff unless stated otherwise.

| Setup and action | Expected result |
| --- | --- |
| From the [introductory example](../../README.md#updating-inputs), change `(9,3)` to `(10,2)`, then `(10,4)` | First evaluate only the sum. The doubled value stays 24. Next evaluate the sum and then the doubled value, giving 28. |
| Set `a = x mod 2`, `b = y + 1`, `c = a + b`. Change `(x,y)` from `(0,0)` to `(2,1)` | Either order or one round for `a,b` leaves only `c` pending. Only `b` publishes among the two. The final value of `c` is 2. |
| In the preceding case, request only `a`, then request `c` without another update | The first request returns 0. The second returns 2 even if `b` was deferred. |
| From the original (0,0) inputs change only `x` from 0 to 2. Let the test at `a` always return false | The equal value at `a` publishes and activates `c`. The extra work leaves the final values unchanged. |
| Submit a batch containing a valid assignment and a duplicate target | Reject the entire batch. No partial source change or new observation is visible. |
| Hold a reader across graph replacement, then deliver a result from the retired generation | The reader keeps its old complete snapshot. The late result cannot change the new generation. |

### Native code and regression tests

Follow the [independent build workflow](../../.github/workflows/doc-independent.yml) for compiler prerequisites and test arguments. These are entry points for checking changes. Each suite exercises a bounded profile.

| Area | Implementation | Tests |
| --- | --- | --- |
| Graph validation, activation, frontier and demand masks | [Planner](../../runtime-doc/runtime/repair_plan.doc), [scans](../../runtime-doc/runtime/repair_core.doc) | [Independent DAG oracle](../../runtime-doc/tests/test_repair.py) |
| Typed evaluation and reactive updates | [Frontend](../../runtime-doc/compiler/general.doc), [reactive lowering](../../runtime-doc/compiler/managed_reactive.doc) | [Typed programs](../../runtime-doc/tests/test_general.py), [managed updates](../../runtime-doc/tests/test_managed_reactive.py) |
| Families and heterogeneous scheduling | [Placement](../../runtime-doc/runtime/placement_policy.doc), [GPU planning](../../runtime-doc/compiler/gpu_plan.doc) | [Families](../../runtime-doc/tests/test_cpu_family.py), [placement](../../runtime-doc/tests/test_placement_policy.py), [GPU](../../runtime-doc/tests/test_gpu.py) |
| Carry, defaults and stopping | [Recurrence policy](../../runtime-doc/runtime/recurrence_policy.doc) | [Epochs](../../runtime-doc/tests/test_recurrence.py), [policy](../../runtime-doc/tests/test_recurrence_policy.py) |
| Graph replacement | [Generation policy](../../runtime-doc/runtime/graph_generation.doc) | [Replacement and readers](../../runtime-doc/tests/test_graph_generation.py) |
| Publication, cancellation and storage | [Epoch authority](../../runtime-doc/runtime/epoch_authority.doc), [managed values](../../runtime-doc/runtime/reactive_values.h) | [Snapshots](../../runtime-doc/tests/test_epoch_authority.py), [allocation failures](../../runtime-doc/tests/test_allocation_failure.py) |
| Resource changes and transport | [Role policy](../../runtime-doc/runtime/placed_policy.doc) | [Bounded transport](../../runtime-doc/tests/test_placed_transport.py) |
| Effects | [Admission policy](../../runtime-doc/runtime/effects_policy.doc) | [Input effects](../../runtime-doc/tests/test_effects.py), [game effects](../../runtime-doc/tests/test_game_effects.py) |

## Keeping the guide aligned

The model paper is maintained separately. For a semantic change, compare the applicable definitions and assumptions in the original Typst source with the relevant guide page and at least one positive and one rejection or boundary case. Record any unsupported behavior in the implementation profile. For an optimization, identify the stable observations it preserves and check whether it changes the logical graph or only the execution strategy.

The paper's core semantics and mathematical properties correspond to [repair](repair.md). Demand uses that same rule. The typed expression example, recurrence and graph versions correspond to [evolution](evolution.md). Execution contracts and observable conformance correspond to [execution](execution.md) and the checks above. Keep benchmark numbers, tool versions and historical acceptance records in their existing locations.
