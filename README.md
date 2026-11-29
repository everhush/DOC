# DOC — Dependency-Oriented Computation

DOC is a typed programming language and native compiler for computations whose inputs change over time. Declare values and their dependencies, and DOC determines what needs to be recomputed.

- **Incremental computation:** update inputs without rerunning unaffected work.
- **Demand-driven evaluation:** request the results you need.
- **Parallel execution:** independent work can run concurrently on the CPU or, for supported operations, the GPU.
- **Native compilation:** compile DOC programs into standalone native CPU executables.

## Getting started

DOC currently targets Linux x86-64. Compilation requires Python 3 and a C toolchain. The source is available in this repository; a ready-to-install package is not yet published. See the [native build and installation guide](release/README.md#relocatable-native-installation-helper) for setting up the `doc` command.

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

The input list determines the amount of independent work. The program does not need to specify a worker count or GPU dispatch size.

CPU execution is the default. With a GPU-capable DOC installation and a compatible WebGPU provider, compile the same program for GPU execution:

```sh
doc family.doc -o family-gpu --wgpu-root /path/to/wgpu
./family-gpu --backend=gpu --demand=ys 'xs=[4,5,6]' bias=10
```

Use `--backend=auto` for automatic CPU/GPU placement in a GPU-enabled build, or `--backend=gpu` for strict GPU execution. Only supported operations are eligible for GPU execution.

## Learn more

- [DOC language and general-purpose programs](docs/GENERAL-PURPOSE-PROGRAMS.md)
- [Computation model and semantics](model/dependency-oriented-computation.typ)
- [Report an issue](https://github.com/everhush/DOC/issues)

## License

Research and documentation are licensed under CC BY 4.0. Original software is additionally available under Apache-2.0. See [LICENSE](LICENSE), [LICENSE-APACHE](LICENSE-APACHE) and [NOTICE](NOTICE). Third-party material retains its applicable terms.

## GSoC 2027 MVP submissions

Submit a pull request to the [`mvp-gsoc-2027` branch](https://github.com/everhush/DOC/tree/mvp-gsoc-2027/MVP), placing independent work under `MVP/<GitHub username>/`. Include source, reproducible run/test instructions, a showcase video link and a live demo URL where applicable. Follow the [official rules](https://discord.com/channels/1576086775686893618/1576086775686893620) and the [project-specific evaluation](https://everhush.vercel.app/ideas/gsoc/2027). Do not submit MVPs against the default development branch.
