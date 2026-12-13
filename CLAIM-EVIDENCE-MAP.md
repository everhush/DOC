# DOC claim and evidence map

The canonical model, maintained with the journal manuscript, separates mathematical results, defined extensions, conditional realization contracts and empirical observations. The [requirement trace](MODEL-REQUIREMENT-TRACE.md) identifies the corresponding obligations.

| Claim | Basis | Boundary |
| --- | --- | --- |
| Stable finite repair, termination, uniqueness and schedule independence | Finite model and mathematical proofs | Pure, total, deterministic typed definitions and finite acyclic dependencies |
| Demand restriction and recurrence | Defined extensions and mathematical arguments | Finite requested support; universality is conditional on the unbounded-domain recurrence construction |
| Compatible graph replacement | Conditional agreement argument | Complete validated candidate source facts and explicit compatibility contract |
| Ownership, publication and resource retirement | Realization obligations and bounded native regressions | No universal memory-safety claim for external code |
| Native CPU and GPU execution | [Exact native qualification](https://github.com/everhush/DOC/actions/runs/46127519049), source `dbead7725a12cadf1bcca0861f3f7dc1bd141c20` | Supported local profile; no general multi-host or arbitrary accelerator execution guarantee |
| Performance | [Native validation matrix](verification/NATIVE-VALIDATION.md), independent numerical oracles, physical device verification and measured timing | Workload-dependent, includes slower configurations; not universal acceleration |

All three jobs of the cited qualification completed successfully. The native compiler reproduced itself and passed the clean CPU and physical GPU checks. The model is not proof-assistant mechanized, and native validation is not a proof of every conditional realization. Measurements identify the tested source, not every later revision.
