# DOC: Dependency-Oriented Computation for reactive and parallel programs

Write programs that describe what results depend on, rather than manually coordinating when each calculation runs. DOC is an open source typed programming language, computational model and native compiler. It automatically recomputes affected values when inputs change and can schedule independent work across available CPU and supported GPU resources.

## Why use DOC?

DOC is intended for developers and researchers exploring responsive applications, incremental computation and parallel workloads. The examples below show how to compile a simple program, update inputs and reuse earlier results. Automatic scheduling is not a guarantee that every workload becomes faster.

[Read the language guide](docs/GENERAL-PURPOSE-PROGRAMS.md) · [Report an issue](https://github.com/everhush/DOC/issues)

## Features

- **Implicit and autonomous parallelism:** DOC automatically identifies independent, ready computations and schedules them concurrently when available resources and workload granularity justify it. No explicit threads, locks, synchronization or parallel programming constructs are needed to express independent computation.
- **Automatic heterogeneous execution:** In GPU-enabled builds with automatic backend selection, eligible independent work can execute simultaneously across CPUs and GPUs. The runtime chooses placement and execution granularity, subject to resource availability and operation support.
- **Inherent reactivity and incremental computation:** Input changes automatically trigger repair of affected dependencies rather than restarting the program or requiring a separate notification graph.
- **Persistent result reuse and equality cutoff:** Valid computed values are retained across updates. When sound equality establishes that a recomputed value is unchanged, propagation through that result stops.
- **Demand-driven evaluation:** Request specific results and evaluate only the dependency region required to produce them.
- **Schedule-independent determinism:** For finite acyclic graphs with pure, total, deterministic typed definitions and sound equality checks, every maximal legal repair schedule produces the same stable values as complete reevaluation.
- **Input-dependent computational expansion:** Runtime input sizes determine how much independent work exists, without specifying a fixed worker or dispatch count in the program.
- **Dynamic graph evolution:** Validated graph versions can replace their predecessors atomically, reusing compatible values and repairing changed dependencies.
- **Versioned recurrence:** Iteration and recursive computation can be expressed through successive dependency-linked epochs rather than same-epoch cycles.
- **Automatic memory lifetime management:** The runtime manages its owned values, protects active uses and reclaims unreachable storage without manual lifetime management of ordinary DOC values.
- **Atomic publication and failure isolation:** Computation is evaluated privately and complete stable results are published together. Failed reactive attempts retain the previous committed state. Irreversible external effects require explicit recovery policies.
- **Native compilation:** Compile DOC programs into standalone native CPU executables, with compiler-generated WGSL kernels for supported GPU operations.

The model exposes parallelism rather than promising that parallel execution is always faster. Distributed consensus and production multi-host scaling remain research and engineering work.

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

- [DOC language and general-purpose programs](docs/GENERAL-PURPOSE-PROGRAMS.md)
- [Computation requirements and implementation scope](MODEL-REQUIREMENT-TRACE.md)
- [Report an issue](https://github.com/everhush/DOC/issues)

## License

Research and documentation are licensed under CC BY 4.0. Original software is additionally available under Apache-2.0. See [LICENSE](LICENSE), [LICENSE-APACHE](LICENSE-APACHE) and [NOTICE](NOTICE). Third-party material retains its applicable terms.

## GSoC 2027 prototype submissions

Submit a pull request to the [`prototype-gsoc-2027` branch](https://github.com/everhush/DOC/tree/prototype-gsoc-2027/PROTOTYPE), placing independent work under `PROTOTYPE/<GitHub username>/`. Submit one consolidated prototype covering the project scope. Start its PR title with `[PROTOTYPE]` (e.g. `[PROTOTYPE] your-github-username`). Include source, reproducible run/test instructions, a showcase video link and a live demo URL where applicable. Follow the [official rules](https://discord.com/channels/1576086775686893618/1576086775686893620) and the [project-specific evaluation](https://discord.com/channels/1576086775686893618/1576680700529348618). Do not submit prototypes against the default development branch.

Automated submission validation limits: at most 500 changed files, 25 MiB per file (including showcase videos), and 50 MiB total per submission directory. Validation runs via PR comments (`issue_comment`), manual dispatch, and scheduled fallback reconciliation.
