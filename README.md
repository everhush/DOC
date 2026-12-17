# Dependency-Oriented Computation (DOC)

**DOC is a general-purpose computing model.** You describe what each result depends on. When an input changes, the same graph tells the system what to check again, what it can reuse and what can run in parallel.

This repository contains the DOC programming language, native compiler and runtime for dependency-driven reactive and incremental computation.

[Try an example](#getting-started) · [Explore the model](docs/model/README.md) · [Report an issue](https://github.com/everhush/DOC/issues)

## Why dependencies?

Imagine editing a document. You change two paragraphs, adding three words to one and removing three from the other. The editor can count the two paragraphs in parallel and reuse the counts for every untouched paragraph. The total stays the same, so a reading-time estimate based only on that total needs no update.

You only had to specify how the paragraph counts, total and reading time depend on one another. You did not have to write a separate change handler, cache policy and thread schedule for each step.

## Where dependency-oriented computation can help

- Reactive applications and document processing that recalculate only affected results when inputs change.
- Data transformation and numerical workloads that reuse unchanged intermediate results and run independent operations in parallel.
- Simulations and stateful programs whose outputs depend on previous steps.

These are general use cases for the computing model. The native implementation and research limitations are described below.

## Six properties of one dependency graph

| Property | How the dependencies help |
| --- | --- |
| Reactivity | A changed input tells DOC which calculations to revisit. |
| Result reuse | When DOC can establish that a result is unchanged, that path stops triggering work. Another changed input can still trigger the same downstream task. |
| Implicit parallelism | Independent calculations can run together as soon as their inputs are ready. |
| Memory safety | The runtime can track which values a task still needs and protect them while it runs. Readers keep a complete snapshot during an update. |
| Distribution | If tasks run on different machines, the dependencies identify which values must reach each task. |
| Elasticity | As resources join or leave, the runtime can move work while keeping the same application graph. |

The first three follow from the update rule. The others require [runtime safeguards](docs/model/execution.md) for storage, communication and reassignment. The native implementation supports local CPU execution and eligible GPU work. The distributed tests cover limited scenarios. General multi-machine execution and automatic cluster scaling remain research goals.

## What does the research show?

Getting the same answer is only part of the question. Can a different schedule change **which calculations have to run**?

For a finite graph without cycles, fix the starting state, input update and equality rules. If each calculation is pure, deterministic and always produces a value, and the equality checks are sound and deterministic, every valid schedule that finishes runs the same set of calculations. Each runs at most once during that update.

There is also a guarantee partway through an update. Two schedules that have completed the same calculations agree on the values stored and the work still pending. Even a skipped calculation can impose an order on two others. Running all ready calculations together takes the fewest logical rounds. Actual speed depends on the cost of the work and the hardware.

See the [worked example and scheduling rules](docs/model/repair.md#checks-for-a-scheduler) and [native validation records](verification/NATIVE-VALIDATION.md).

## What you can run today

- Request a specific output and evaluate just the part of the graph it needs.
- Apply a calculation to a collection whose size is known only at runtime.
- Carry values from one step to the next for loops and stateful programs.
- Compile native CPU programs and use generated WGSL kernels for supported GPU operations.
- Use the native host to switch between precompiled graph versions. If an update fails, the previous committed result remains available.

## Getting started

DOC currently targets Linux x86-64. Compilation requires Python 3 and a C toolchain. The source is available in this repository. A ready-to-install package is not yet published. See the [native build and installation guide](release/README.md#relocatable-native-installation-helper) for setting up the `doc` command.

Create a file named `example.doc`:

```text
source a:int=9
source b:int=3
derive sum:int(a,b)=add(a,b)
derive doubled:int(sum)=mul(sum,2)
```

Compile and run it:

```sh
doc example.doc -o example --reactive
./example
```

```text
a: 9
b: 3
sum: 12
doubled: 24
```

A `source` declares a typed input. A `derive` declares a result, its dependencies and the expression used to compute it. Here, `doubled` depends on `sum`, which depends on `a` and `b`.

## Updating inputs

A reactive program can receive successive updates and compute only the requested result:

```sh
./example --demand=doubled a=9 b=3 \
  --next --demand=doubled a=10 b=2 \
  --next --demand=doubled a=10 b=4
```

```text
epoch: 0
doubled: 24
epoch: 1
doubled: 24
epoch: 2
doubled: 28
```

In the second batch, both inputs change but their sum stays the same. DOC can stop propagation at that unchanged value. In the third batch, the sum changes and the requested result is updated.

## Parallel computation

Create `family.doc`:

```text
source xs:ints=[1,2,3]
source bias:int=5
derive ys:ints(xs,bias)=map_ints(xs,item,add(item,bias))
```

```sh
doc family.doc -o family --reactive
./family --demand=ys 'xs=[4,5,6]' bias=10
```

```text
ys: [14,15,16]
```

CPU execution is the default. With a GPU-capable DOC installation and a compatible WebGPU provider, compile the same program for GPU execution:

```sh
doc family.doc -o family-gpu --wgpu-root /path/to/wgpu
./family-gpu --backend=gpu --demand=ys 'xs=[4,5,6]' bias=10
```

Use `--backend=auto` for automatic CPU/GPU placement in a GPU-enabled build, or `--backend=gpu` for strict GPU execution. Only supported operations are eligible for GPU execution.

## Learn more

- [DOC model and implementation guide](docs/model/README.md)
- [Language examples from the Rust reference](docs/GENERAL-PURPOSE-PROGRAMS.md)
- [Computation requirements and implementation scope](MODEL-REQUIREMENT-TRACE.md)
- [Report an issue](https://github.com/everhush/DOC/issues)

## License

Research and documentation are licensed under CC BY 4.0. Original software is additionally available under Apache-2.0. See [LICENSE](LICENSE), [LICENSE-APACHE](LICENSE-APACHE) and [NOTICE](NOTICE). Third-party material retains its applicable terms.

## GSoC 2027 prototype submissions

Submit a pull request to the [`prototype-gsoc-2027` branch](https://github.com/everhush/DOC/tree/prototype-gsoc-2027/PROTOTYPE), placing independent work under `PROTOTYPE/<GitHub username>/`. Submit one consolidated prototype covering the project scope. Start its PR title with `[PROTOTYPE]` (e.g. `[PROTOTYPE] your-github-username`). Include source, reproducible run/test instructions, a showcase video link and a live demo URL where applicable. Follow the [official rules](https://discord.com/channels/1576086775686893618/1576086775686893620) and the [project-specific evaluation](https://discord.com/channels/1576086775686893618/1576680700529348618). Do not submit prototypes against the default development branch.

Automated submission validation limits: at most 500 changed files, 25 MiB per file (including showcase videos), and 50 MiB total per submission directory. Validation runs via PR comments (`issue_comment`), manual dispatch, and scheduled fallback reconciliation.
