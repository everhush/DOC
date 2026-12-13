# Changes in work, time and graph structure

[Model guide](README.md) · [Finite repair](repair.md) · [Runtime guarantees](execution.md)

Start by asking what changed. A larger document may require more independent page analyses, a different import list can change the dependency graph, and a new editor action can advance logical time. All three can occur on one worker.

| Change | Rule |
| --- | --- |
| Input value or selected branch with fixed declared premises | Apply a source batch and repair the existing graph |
| Requested outputs | Change the ancestor closure under demand |
| Number of members in a collection | Evaluate a finite family over the settled collection |
| Next step depends on the previous step | Carry facts forward into a new epoch |
| States, producers or declared edges change | Validate and commit an immutable graph version |
| Workers, devices or storage change | Preserve the graph and update [placement](execution.md) |

## Expanding a definition

A compiler may replace one function by a finite, acyclic graph of pure definitions. Keep the same ordered boundary premises and original result identity. Give internal states fresh identities. For every typed boundary tuple, the new result must equal the old result, including any explicit failure value. This preserves stable observations of the original states. Internal work counts, cutoff opportunities and parallel rounds can change.

### A minimal typed example

The model illustrates this contract with finite expressions over mathematical integers and booleans. Bind a distinct formal variable to each ordered premise position, even when positions refer to the same state. Read only those variables and literals. Require the output type to match the definition.

- Addition, subtraction and multiplication consume two integers and return an integer.
- Equality compares operands of the same type and returns their semantic equality as a boolean.
- A conditional requires a boolean guard and two branches of the same type. Check both branches and retain their declared dependencies. Evaluate the guard and only the selected branch.

These operations give one terminating, typed result for each typed input. A native implementation using bounded integers must account for overflow through admission, an explicit result domain or an unsuccessful attempt. Silent wraparound would change mathematical integer semantics.

### Input-sized families

For a pointwise family, bind each member to the corresponding element of one settled input. Additional shared premises come from that same snapshot. Collect results in input order regardless of completion order. The empty family returns the empty collection. For example, doubling `[2, 5]` and then `[2, 5, 7]` yields `[4, 10]` and then `[4, 10, 14]`.

A fixed-length expansion must agree on every input of that length. A graph generated for one snapshot must agree on that snapshot. A collection-valued definition can also implement the family in batches. The extent determines logical work, not a required thread count. Matching indices alone give no right to reuse a member across versions.

## Forward recurrence

Use an acyclic template, an initial source environment, a rule for requesting successors and a partial carry map. For every successor source, choose exactly one value.

- If carried, read its unique designated origin in the preceding stable epoch. The value must inhabit the target domain.
- Otherwise use an explicit fact for that epoch or its declared fixed default. Reject missing inputs, duplicate assignments and conflicts with carry authority.

Read all carries before overwriting anything. Swapping `(left, right) = (1, 2)` must yield `(2, 1)`. Uncarried values do not implicitly inherit a previous override. Stabilize each successor under the [finite rule](repair.md) before using it as an origin.

Requesting epoch `n` requires only the prefix from 0 through `n`. A declared absorbing halt can preserve the halted result. An unbounded request whose stop condition never holds can diverge. A native step limit must follow its declared failure or stopping policy. Exhausting the limit does not establish a successful halt.

Retention roots determine which old epochs can still be requested. Preserve their values or enough authoritative facts for exact reconstruction, including any epoch-specific inputs. Protect in-flight reads and future carries. Release obsolete history under the [lifetime rules](execution.md).

Iteration and recursion here advance logical time. Within-epoch cycles would need separate convergence and observation rules. Simulating a two-counter machine requires unbounded epochs and natural values, finite case analysis, increment, zero test and conditional decrement. A bounded implementation provides no such resource guarantee.

## Replacing a graph

Treat each version as immutable. Serialize acceptance of a replacement against its expected runtime, graph generation and input snapshot. Resolve stable names across versions. Numeric slot IDs belong to their own version.

1. Stabilize the current graph. Validate the candidate privately before using any candidate index to access state. Check its complete typed source environment. Account for every new source and explicitly assign any changed source facts. Reject missing facts or ambiguous identities.
2. The simplest safe seed initializes every derived state from scratch. For selective reuse, apply the checks below in candidate topological order.
3. Activate every new, changed or unjustified derived state and all its downstream users. Also activate the derived descendants of new or changed sources. Check that every remaining inactive state satisfies its definition on the candidate premises.
4. Stabilize privately. Recheck authority at commit. Atomically install the graph and stable valuation and advance the runtime's generation. Reject stale or foreign results even if their numeric IDs match. Never reuse an exhausted token while old work can still arrive.
5. Failure, cancellation or supersession leaves the last committed generation intact. Protect existing readers until release. Retire obsolete storage according to the [runtime lifetime rules](execution.md).

### When may a value cross versions?

Direct reuse requires the same stable identity, source or derived role, declared domain and equality semantics. A source must still represent the intended candidate fact. A domain migration requires an explicit transformation. Treat a source becoming derived or the reverse as a change.

A derived result additionally requires an equivalence guarantee for its function, identical ordered premise identities and compatible, unaffected values for every premise. The compiler or builder must supply a semantic key whose equality guarantees equivalent behavior on the relevant domain. A matching name, textual hash or one observed output alone is insufficient. If uncertain, recompute.

For example, changing `balance = credit - debit` to `balance = debit - credit` invalidates reuse even when both amounts happen to be equal. Check a later unequal pair as well.

The [native prelinked host](../../runtime-doc/runtime/graph_host.h) carries compatible sources and recomputes derived results. This is a conservative implementation of the rule. It does not require a general derived-value transfer mechanism.

## Generating a graph from input

For a fixed, settled snapshot, a pure deterministic generator must terminate on admitted inputs and produce a finite well-formed graph with unique identities and complete typed source facts. It cannot read an unsettled result of the graph it is constructing. Reject unsupported input without installing anything.

Apply the replacement procedure to that graph and those facts. If the expected snapshot has changed, reject the candidate or order it as a separate validated interaction. Compare a successful result with fresh evaluation of the **generated** graph. Schedule independence holds for that candidate and, inductively, for a fixed sequence of such interactions. It does not resolve conflicting input orders, guarantee termination of arbitrary generation, or permit graph mutation during repair.
