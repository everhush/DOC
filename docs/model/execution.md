# Runtime guarantees

[Model guide](README.md) · [Finite repair](repair.md) · [Changing graphs and epochs](evolution.md)

A reader requesting a stable result must get the same logical value whether it was retained, recomputed, fetched from another resource or produced on an accelerator. Compare the ordered observations after each interaction, including intermediate requests. Checking only the last output can hide a bad publication.

## Publication and failure

Distinguish three stages.

1. **Private computation.** Capture the graph, source snapshot, attempt and applicable placement authority. Protect all inputs. Evaluate the selected ready definitions from the same pre-state. Each writes a distinct candidate. Wait for all required work, including device completion and readback. Validate results before committing the group.
2. **Logical round.** Apply the [frontier transition](repair.md) as a unit. A delayed result can contribute only if the definition is still active and ready, its premises still justify that result and its authority remains current. Concurrent groups must admit a legal ordering of rounds.
3. **External observation.** Expose a complete, immutable snapshot once the requested scope has stabilized. Readers may retain a complete earlier snapshot. Never mix versions or expose a private intermediate state as current.

On failure or cancellation, reject partial results and keep the last committed observation. If no observation has succeeded yet, there is no result to return. Preserve obligations for accepted facts until completed or explicitly superseded. Rolling back an uncommitted batch also rolls back its tentative inputs. Cancellation alone does not prove that a worker, device or transport has stopped accessing memory.

## Lifetime and reconstruction

Keep a value logically available while the current program, an allowed observation, a retained epoch, a pending carry, active work or an admitted external root requires it.

- A required value must have a complete usable copy or sufficient authoritative information to reconstruct the same value before use. Preserve any inputs and version-specific definitions needed for reconstruction.
- Protect each physical object captured by an evaluator, observer, publisher or transport until the last use completes. A replacement can remove a logical root while a reader still owns its snapshot.
- Reconstruct privately. Serialize installation with replacement or revalidate identity, epoch and generation at commit. An old reconstruction must never overwrite a newer result.
- Reclaim permanently unreachable storage once protected uses finish and reclamation can progress. Include failed candidates, temporary copies and retired generations. Test cleanup after error paths as well as success.

Ownership, regions, tracing and other strategies can satisfy these rules. Eviction alone does not invalidate a logical result. Retaining unbounded history or external references can require unbounded memory. Runtime allocation counts cover only the storage that the runtime tracks.

## Placement and communication

The application declares dependencies. The runtime chooses how to group ready work using eligibility, capacity, data movement and cost. Serial execution, parallel CPU work and mixed CPU/GPU work must preserve the same typed operations, failure behavior and committed values. See the [current independent backend profile](../../BACKEND-EXECUTION-CONTRACT.md) for device admission, strict versus automatic selection and the limits of the shader subset. A strict device request cannot silently run on the CPU. An admitted device failure cannot publish partial output or masquerade as a successful CPU retry.

For execution across resources, distinguish a role that stores a state's value from one that evaluates a definition. In the single-authority profile each role has one current resource or is temporarily unassigned. Copies do not acquire independent authority. Multiple writers or replicas require an explicit conflict policy.

| Check | Required behavior |
| --- | --- |
| Assignment | Bind a token to the role, assigned resource and placement generation. Check all three at publication, even after reassignment back to the same resource. |
| Delivery | Verify integrity, logical identity, graph, source epoch, type and expected role authority. Admit only the expected epoch. Reject stale messages and prevent future data from entering the current snapshot. |
| Duplicate | Ignore identical repeats for the same admitted identity, role and epoch. Conflicting payloads for that identity are an error. Arrival order cannot decide the value. |
| Join or drain | Change assignments and copies only. Stop new assignments to a draining resource, invalidate obsolete generations and retire protected uses safely. Preserve the graph, source facts and producer identities. |

After discarding duplicates and stale attempts, accepted results must form legal logical transitions. Once source and placement changes stop, progress requires sufficient resources, eventual delivery and completion of every required active role. Graph-level termination alone cannot force a stalled device or network to progress.

### Recovery after loss

A recoverable profile needs a declared authority that durably commits the source facts it acknowledges. Invalidate lost generations, reassign roles, restore those facts and activate every lost derived state and all its transitive users. Repair before exposing the recovered result. A retained descendant can depend on a lost premise, which is why reactivating only the lost node is insufficient. Derived checkpoints are optional if reconstruction is possible.

Agreement with local evaluation requires surviving authoritative facts, a final interval with fixed inputs and no further failures, enough resources, rejection of late work, eventual communication and successful evaluations. If authority is lost, report failure instead of inventing a fact. The bounded transport tests exercise selected cases. Partitions, leader election, quorums, replica agreement on graph versions, stale reads and malicious participants require separate policies.

## External interaction

Represent environmental facts such as input bytes, configuration, time and tool versions as explicit committed inputs when they affect results. A deterministic error can be a typed result. Keep nondeterministic calls and irreversible actions outside speculative evaluation.

For example, a saved document can trigger a notification. Compute the intended notification and its stable idempotency identity as values. Apply the application's authorization and ordering policy. Record intent and attempt state durably where required, perform the action, record the outcome and supply that outcome as a later fact. If a crash separates acceptance by the recipient from recording success, reconcile or deduplicate before retrying. Recomputing the intent cannot guarantee exactly-once delivery.

Dependencies can propagate current values without a separate subscription graph. When every event matters, explicitly model history, replay, consumer positions and buffering. An equality cutoff can suppress propagation of an unchanged value even when two distinct events produced it.
