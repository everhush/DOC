# Repairing a finite graph

[Model guide](README.md) · [Changing the graph or epoch](evolution.md) · [Runtime guarantees](execution.md)

Consider a document editor. A change to a paragraph invalidates its word count. If the new count equals the old one, the document total can stay cached. If a second paragraph changes length in the same update, the total still needs repair. This distinction drives both invalidation and scheduling.

## Graph and values

A program is a finite set of typed states and a partial map from states to definitions. Each state has a stable logical identity independent of its address or worker.

- A source has no definition. A derived state has exactly one definition. A definition with zero premises is a derived constant.
- A definition consists of an ordered sequence of premises and a function from their value domains to the result domain. Preserve argument order and multiplicity. The direct users of a state are the **set** of definitions that name it as a premise.
- Validate identities, roles, references, types and acyclicity before use. Orient edges from premises to results. Include all dependencies that could affect a result, even when a lazy branch does not read them on this run.
- Each function must be pure, deterministic, total and terminating on its declared domain. Represent expected absence or failure as a typed value. A host exception, invalid operation or exhausted resource that prevents a complete result fails the attempt. See [failure and effects](execution.md).
- Each domain defines semantic equality. A cutoff test `same(new, old)` must terminate and may return true only for equal values. False may mean uncertainty. Always returning false is sound. A matching hash, address or tolerance alone is insufficient unless it establishes equality in that domain.

Types constrain which values may flow. The graph and the current inputs determine whether a value is still justified. A cached result of the right type can be stale.

## State invariant

Keep a logical valuation `v` and a set `A` of derived states that require evaluation. A missing logical value is written `⊥`. It differs from an application value such as an empty list and from an evicted but reconstructible value.

A configuration is **repair-admissible** exactly when every source has a typed value and every derived state outside `A` has materialized premises and equals its function applied to those current premises. Only active derived states may be missing. An active state can still retain its old result. An inactive state can depend on an active state that still holds its old value.

Initialize all sources from a complete typed environment. Set every derived value to `⊥` and activate every derived state, including constants. Initialization and later repair use the same loop.

### An assertion for a debug build

Let $D$ be the derived states, $P_d$ the ordered premises of $d$ and $f_d$ its function. After initialization, batch admission and each successful logical round, check the following on a small graph. The first check covers sources. The second covers inactive definitions.

$$
s \notin D \Rightarrow v(s) \ne \bot
$$

$$
d \in D \setminus A \Rightarrow
\left(\forall p \in P_d,\ v(p) \ne \bot\right)
\land v(d) = f_d(v(P_d))
$$

Check premise availability before calling the function. Use semantic equality in this assertion. A conservative cutoff can return false for equal values, so it cannot serve as the test oracle. Recomputing every inactive definition here is a debugging technique and would defeat reuse in normal operation.

## One update

Validate the entire batch as a finite partial function on sources. Reject unknown names, duplicate targets, derived targets and ill-typed assignments before installing anything. Resolve competing proposals by an explicit policy before forming the batch.

The following pseudocode uses sets. An empty union contributes nothing. All right-hand sides within a logical commit use the same pre-state.

```text
X = {s in batch where same_s(batch[s], v[s]) is false}
install batch[s] for every s in X together
A = A ∪ union(users(s) for s in X)

while A is nonempty:
    R = {d in A with no strict ancestor in A}
    choose any nonempty F ⊆ R
    evaluate each candidate[d] = f_d(v[premises[d]]) privately for d in F
    require every selected result to be complete, valid and current
    C = {d in F where v[d] is ⊥ or same_d(candidate[d], v[d]) is false}
    commit together:
        v = v with candidate[d] installed for d in C
        A = (A ∖ F) ∪ union(users(d) for d in C)
```

Never compare a missing value with a candidate. A first value always publishes. A certified equal result discharges its own obligation and retains its old value. It cannot cancel another publisher's activation of a shared user. An already active user stays active until selected.

An empty or certified equal batch preserves pending work. If a later batch is admitted before repair finishes, retain outstanding obligations and invalidate superseded work. This starts a new episode. An internal round may leave active states. Only a stable requested scope can be observed externally.

## Choosing ready work

Activation follows **one edge** per publication. Blocking follows **every path**, including paths through inactive nodes. In topological order mark each node blocked if any premise is active or blocked. Select active unblocked nodes. A nonempty active set with no ready member indicates a broken invariant in a finite DAG.

For a request, take the requested states and all their ancestors. Use the same boundary source facts as the full graph. Repair this induced graph, or intersect readiness with that closure while keeping deferred obligations outside it. When demand expands, repair deferred or missing values before exposing them. A request for a source can return its committed fact without evaluating unrelated definitions.

## Checks for a scheduler

Fix the graph, a repair-admissible starting snapshot `(v0, A0)` after batch admission and the source facts for one episode. Compute `mu` by fresh topological evaluation. This is an independent test oracle. A scheduler need not compute it.

Every legal schedule continued until no work remains terminates and agrees with `mu`. Each derived state is selected at most once in the episode. From a stable start, work stays within descendants of the sources in `X`. Disjoint subsets of one ready frontier may run in either order or together.

For **fixed deterministic cutoff tests** the following stronger checks apply to a fixed scope.

1. Mark `publish(d)` when `v0[d]` is missing or the test fails to certify equality of `mu[d]` and `v0[d]`.
2. Start `E = A0`. Visit definitions in topological order. For each member of `E` marked to publish, add its direct users to `E`. Every complete schedule selects exactly `E`. With exact tests this is also `A0` plus direct users of all missing or unequal derived values relative to `mu`.
3. Order members of `E` by reachability in the **original graph**. After completing a set `K`, the ready states are the minimal remaining members of `E`. A set is reachable precisely when it contains every predecessor in `E` of each of its members.
4. At that prefix the valuation is `mu` on `K` and `v0` elsewhere. Pending work is `(A0 ∪ union(users(d) for d in K if publish(d))) ∖ K`. Compare both values and obligations when schedules meet at the same prefix set.
5. Taking the entire frontier each time minimizes logical rounds. The minimum is the number of members in a longest chain of `E`, zero for empty work. Skipped nodes preserve order without adding a round of their own.

For a small test graph, compute the round bound independently of the scheduler. Write $e \prec d$ when a nonempty path leads from $e$ to $d$ in the original graph. Assign each selected definition a rank in topological order.

$$
r(d) = 1 + \max\left(\{0\} \cup \{r(e) : e \in E,\ e \prec d\}\right)
$$

The largest rank is the expected number of full-frontier rounds. Use zero when $E$ is empty. This catches a scheduler that checks only direct active premises.

For example, let `a = x mod 2`, `b = a + 1` and `c = b + y`. Change `(x,y)` from `(0,0)` to `(2,1)`. Initially `a` and `c` are active. Only `a` is ready. Exact cutoff leaves `a = 0`, skips `b` and then permits `c = 2`. An always-false test at `a` adds a round for `b` with the same final answer.

For the full-frontier scan with stored topological order and user lists, `n` states, `m` premise occurrences and `h` rounds give O((h + 1)(n + m)) bookkeeping and O(n) extra flags. Each publisher traverses its user list once. These counts exclude function evaluation, value handling and equality costs. Logical rounds assume unlimited simultaneous selections. They do not predict elapsed time.
