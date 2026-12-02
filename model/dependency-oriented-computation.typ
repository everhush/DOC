// Dependency-Oriented Computation — canonical model reference.
// Active-set finite core: G=(S, Delta), Q=(nu, A)
// Uses only Typst standard-library features.

#set document(
  title: "Dependency-Oriented Computation: A Persistent Graph Model for Incremental and Parallel Evaluation",
  author: "Rituraj Basak",
  keywords: ("incremental computation", "persistent dependency graphs", "parallel evaluation", "heterogeneous execution", "operational semantics", "runtime systems"),
)
#set page(
  paper: "a4",
  margin: (top: 20mm, bottom: 21mm, left: 22mm, right: 22mm),
  numbering: "1",
  number-align: center,
  header: context {
    if counter(page).get().first() > 1 {
      align(left)[#text(size: 7.8pt, fill: luma(105))[Dependency-Oriented Computation]]
    }
  },
)
#set text(size: 10.2pt, lang: "en")
#set par(justify: true, leading: 0.70em, first-line-indent: 0em)
#set heading(numbering: "1.")
#set figure(gap: 4pt)
#set math.equation(numbering: "(1)")
#set enum(numbering: "1.")
#set list(indent: 1.15em, body-indent: 0.55em)
#set table(inset: 5.5pt, stroke: 0.45pt + luma(205))
#show link: set text(fill: rgb("1f5a88"))
#show heading.where(level: 1): it => block(above: 1.25em, below: 0.65em, sticky: true)[
  #text(size: 15pt, weight: "bold", fill: rgb("203a5f"))[#it]
]
#show heading.where(level: 2): it => block(above: 1.05em, below: 0.48em, sticky: true)[
  #text(size: 12pt, weight: "bold", fill: rgb("284d6d"))[#it]
]
#show heading.where(level: 3): it => block(above: 1.05em, below: 0.55em, sticky: true)[
  #text(size: 10.65pt, weight: "semibold", fill: rgb("354f63"))[#it]
]
#show raw.where(block: true): it => block(
  width: 100%, inset: 8pt, fill: luma(247), stroke: 0.45pt + luma(205),
  radius: 3pt, breakable: true,
)[#it]
#show quote: it => block(
  width: 100%, inset: (x: 10pt, y: 7pt), fill: rgb("edf4fa"),
  stroke: 0.65pt + rgb("203a5f"), radius: 3pt,
  above: 0.55em, below: 0.55em,
)[#it.body]

#let ink = rgb("203a5f")
#let accent = rgb("2f6b92")
#let green = rgb("2f7358")
#let pale = rgb("f5f8fb")
#let warm = rgb("9a5a2b")
#let greenfill = rgb("eef7f1")
#let warmfill = rgb("fff7ed")
#let bluefill = rgb("eef4fa")

// Native Typst coordinate diagrams. Nodes and arrows share one coordinate plane,
// so every connector terminates at an explicit node boundary rather than at a grid gap.
#let dnode(x, y, body, w: 82pt, h: 28pt, fill: white, stroke: accent, size: 8.5pt) = place(
  top + left, dx: x, dy: y,
)[
  #rect(width: w, height: h, fill: fill, stroke: 0.75pt + stroke, radius: 4pt)[
    #align(center + horizon)[#text(size: size, weight: "semibold")[#body]]
  ]
]
#let dpanel(x, y, w, h, title, stroke: accent) = place(top + left, dx: x, dy: y)[
  #rect(width: w, height: h, fill: white, stroke: 0.7pt + stroke, radius: 4pt)[
    #align(center)[#text(size: 8.6pt, weight: "bold")[#title]]
  ]
]
#let dlabel(x, y, body, size: 8pt, fill: luma(70)) = place(top + left, dx: x, dy: y)[
  #text(size: size, fill: fill)[#body]
]
#let dline(x1, y1, x2, y2, stroke: 0.8pt + ink) = place(top + left, dx: x1, dy: y1)[
  #line(start: (0pt, 0pt), end: (x2 - x1, y2 - y1), stroke: stroke)
]
#let darrow(x1, y1, x2, y2, stroke: 0.8pt + ink, fill: ink) = {
  let dx = x2 - x1
  let dy = y2 - y1
  let angle = calc.atan2(dx / 1pt, dy / 1pt)
  dline(x1, y1, x2, y2, stroke: stroke)
  place(top + left, dx: x2, dy: y2)[
    #move(dx: -7pt, dy: -3.5pt)[
      #rotate(angle, origin: right + horizon)[
        #polygon((0pt, 0pt), (7pt, 3.5pt), (0pt, 7pt), fill: fill)
      ]
    ]
  ]
}
#let diagram(h, body, caption) = figure(
  block(width: 100%, height: h, breakable: false, inset: 4pt,
    fill: pale, radius: 4pt, stroke: 0.45pt + luma(215))[
    #body
  ],
  caption: caption,
  kind: "figure",
  supplement: [Figure],
  numbering: "1",
)
#let statement(kind, title, body, tone: "neutral", breakable: true) = {
  let color = if tone == "theorem" { ink }
    else if tone == "definition" { green }
    else if tone == "warning" { warm }
    else { accent }
  let fill = if tone == "theorem" { bluefill }
    else if tone == "definition" { greenfill }
    else if tone == "warning" { warmfill }
    else { rgb("f7f9fb") }
  block(
    width: 100%, inset: (x: 9pt, y: 7pt), radius: 3pt,
    fill: fill, stroke: 0.7pt + color, breakable: breakable,
    above: 0.55em, below: 0.55em,
  )[
    #strong[#kind]
    #(if title == none { [] } else { [#h(0.35em)#emph[#title]] })
    #linebreak()
    #body
  ]
}
#let formal-statement(kind, title, body, tone: "theorem", breakable: true) = figure(
  block(
    width: 100%, inset: (x: 9pt, y: 7pt), radius: 3pt,
    fill: if tone == "definition" { greenfill } else { bluefill },
    stroke: 0.7pt + if tone == "definition" { green } else { ink },
    breakable: breakable, above: 0.55em, below: 0.55em,
  )[
    #context {
      let n = counter(figure.where(kind: lower(kind))).get().first()
      strong[#kind #n.]
      h(0.35em)
      emph[#title]
    }
    #linebreak()
    #body
  ],
  kind: lower(kind),
  supplement: kind,
  numbering: "1",
)
#let definition(title, body) = formal-statement("Definition", title, body, tone: "definition")
#let theorem(title, body) = formal-statement("Theorem", title, body)
#let lemma(title, body) = formal-statement("Lemma", title, body)
#let corollary(title, body) = formal-statement("Corollary", title, body)
#let proof(body) = block(
  width: 100%, inset: (left: 10pt, right: 4pt, top: 3pt, bottom: 5pt),
  stroke: (left: 1.1pt + luma(185)), breakable: true,
  above: 0.25em, below: 0.55em,
)[#strong[Proof.] #body #h(1fr) $square.stroked.tiny$]
#let abstract-box(body) = block(
  width: 100%, breakable: true,
  inset: (x: 11pt, y: 9pt),
  fill: luma(248), stroke: 0.7pt + ink, radius: 3pt,
  above: 0.55em, below: 0.55em,
)[#text(size: 10.2pt)[#strong[Overview.] #body]]
#let principle(title, body) = statement("Principle", title, body)
#let boundary(title, body) = statement("Boundary", title, body, tone: "warning")

#align(center)[
  #v(10mm)
  #text(size: 21.5pt, weight: "bold", fill: ink)[Dependency-Oriented Computation:]
  #linebreak()
  #text(size: 18pt, weight: "bold", fill: ink)[A Persistent Graph Model for Incremental and Parallel Evaluation]
  #v(18pt)
  #text(size: 11.5pt, weight: "semibold")[Rituraj Basak]
  #linebreak()
  #text(size: 9.4pt)[Independent Researcher, India]
  #v(5pt)
  #text(size: 9.2pt)[Contact: #link("mailto:ycantistudy@gmail.com")[ycantistudy\@gmail.com]]
  #linebreak()
  #text(size: 9.2pt)[ORCID: #link("https://orcid.org/0009-0002-7347-7064")[0009-0002-7347-7064]]
]
#v(20pt)

#abstract-box([
Dependency-Oriented Computation (DOC) represents a long-lived program as a persistent typed dependency graph, a retained valuation and a transient set of repair obligations. The same frontier-subset transition handles initial evaluation and subsequent source changes, exposing independent work without programmer-specified scheduling. For finite acyclic graphs with pure, total, deterministic definitions, sound equality tests and a repair-admissible seed, every maximal legal repair schedule terminates at the unique result of complete reevaluation, selecting each derived definition at most once per episode. Demand restriction, versioned recurrence, graph replacement and physical execution are defined under separate contracts. A native implementation evaluates incremental and parallel workloads. Recorded experiments show 99.7% fewer derived evaluations for a sparse update and up to 15.03-fold warm acceleration over one central processing unit worker on a selected graphics processing unit workload, while inexpensive operations and device startup can make acceleration unprofitable. The results establish bounded local execution, not distributed scalability.
])

#block(width: 100%, inset: (x: 2pt, y: 4pt))[
  #text(size: 9.4pt)[#strong[Keywords:] incremental computation, persistent dependency graphs, parallel evaluation, heterogeneous execution, operational semantics, runtime systems.]
]

#pagebreak()

= Introduction

Long-lived programs often compute nearly the same result repeatedly. A compiler receives an edit, a build system receives a file change, and a maintained query receives a transaction. The challenge is to keep results that are still correct, recompute those affected by change, and run independent work concurrently when useful.

DOC represents these relationships in a persistent dependency graph. A *state* is a stable logical identity with a declared value type. A *source* receives an input from the environment. A *derived state* is computed by one definition from its ordered inputs, called premises. A retained derived value remains usable while its dependencies justify it.

== Running example and repair problem

Consider four logical states:

```text
source a = 2
source b = 3
sum     = add(a, b)
doubled = multiply(sum, 2)
```

The dependencies form the graph in @fig:running-graph. The running example illustrates how input changes can leave a downstream result unchanged; @fig:repair-example traces the initial evaluation and subsequent repair.

#diagram(84pt, [
  #dnode(18pt, 8pt, [$a$ source], w: 90pt, fill: greenfill, stroke: green)
  #dnode(18pt, 48pt, [$b$ source], w: 90pt, fill: greenfill, stroke: green)
  #dnode(190pt, 28pt, [$upright("sum")$], w: 92pt, fill: warmfill, stroke: warm)
  #dnode(360pt, 28pt, [$upright("doubled")$], w: 94pt, fill: bluefill)
  #darrow(108pt, 22pt, 190pt, 40pt)
  #darrow(108pt, 62pt, 190pt, 44pt)
  #darrow(282pt, 42pt, 360pt, 42pt)
], [The running program. Premise occurrence in the two local definitions induces the dependency graph used both for evaluation order and later repair.]) <fig:running-graph>

The graph and its computed values persist between updates. Each update creates a temporary set of work that may need repeating. Dependencies determine what can run next, without a separate scheduling or notification graph. Stopping propagation when values are equal is an optimization, not a requirement for correctness.

== Problem statement

Given a finite acyclic graph, its retained values at a stable point, and a valid source update, the goal is a repair rule that (i) exposes no inconsistent intermediate result, (ii) permits any dependency-respecting sequential or parallel schedule, (iii) terminates, and (iv) produces the same values as complete reevaluation. @sec:core defines the rule and @sec:metatheory proves its properties.

The theorem does not cover every practical concern. Real applications invoke fallible tools and interact with files and processes. Such behavior must either be represented by typed values (for example, a success or error result) within a total deterministic transformation, or be handled outside the core through explicit effect or recovery policies. @sec:assumptions states the required assumptions.

== Scope and technical contribution

The contribution is a common operational representation for incremental repair and dependency-respecting parallel execution, rather than a new dependency-tracking technique. For one declared graph version, the persistent program and retained valuation are separated from the transient obligations. A ready frontier is derived from the active set, not from a second task graph. The finite theorem proves agreement with complete reevaluation, termination, at-most-once selection and schedule independence for every legal nonempty frontier-subset choice. It therefore permits sequential execution and concurrent evaluation without imposing a particular scheduler. The proof does not imply that other incremental systems lack these properties. Extensions for demand, finite generated versions and recurrence preserve or restrict this kernel under additional hypotheses.

The implementation contribution is a local central processing unit (CPU) and supported physical graphics processing unit (GPU) realization of these obligations, including retained-state reuse and rollback of incomplete epochs. The evaluation separates reduced logical work, local parallel speedup, backend choice and observation agreement. It also includes negative results and a bounded CPU comparison with a different runtime. No theorem of optimal scheduling or empirical claim of distributed scalability is made.

The distinctions from established and recent incremental and task-based systems are developed in @sec:related-work.

== Semantic boundary

A local definition may contain arithmetic, pattern matching, a query, a vector kernel or another deterministic function. DOC specifies how definitions relate: which results are valid, which may need recomputation, which are ready, and when a result may be observed. It does not prescribe a universal syntax for the inside of every function.

A large definition can be split into a finite dependency subgraph that returns the same result for every valid input. This can expose more opportunities for reuse and parallelism. Conversely, the runtime may combine several definitions when doing so preserves their logical observations.

A computed list of files may determine how many analyses must run. The dynamic generation extension describes how such a settled value can determine the next valid dependency graph. This differs from discovering hidden dependencies in an arbitrary function.

= How DOC works

DOC separates the meaning of a program from how the runtime executes it. @tab:claim-map distinguishes mathematical results, conditional guarantees and implementation evidence.

#figure(
  table(
  columns: (1.08fr, 2.35fr, 1.55fr),
  table.header([*Layer*], [*Contains*], [*Status*]),
  [Finite core], [Typed dependency graph, retained values, active set, source updates, repair steps and observation; acyclic stabilization, unique stable values, complete-reevaluation agreement, schedule independence, sound cutoff and source-local repair], [Mathematical proof under stated assumptions; bounded native regression tests],
  [Demand and versioned recurrence], [Ancestor-closed demand agrees with full evaluation; successive epochs, carried values, finite support for requested prefixes, retention, divergence and universality; unbounded demand supplies partial computation], [Defined extensions; proofs by restriction and induction; bounded native finite-prefix tests],
  [Immutable graph versions], [$G_k arrow.r G_(k+1)$, stable names, semantic compatibility, private validation and atomic commit; agreement with from-scratch evaluation of a compatible candidate], [Conditional proposition under the compatibility contract; bounded native replacement checks],
  [Safe realization], [Private evaluation, complete publication, storage, reconstruction, protected reads and reclamation preserve logical observations], [Conformance contracts and targeted runtime tests of ownership and publication boundaries, not unconditional theorems of the finite kernel],
  [Placed realization], [Resources, logical roles, transport, generations, join, drain, and bounded fail-stop reconstruction preserve logical observations under the placed contract], [Conditional theorem and targeted runtime tests; not a production multi-host guarantee],
  [Application and runtime policies], [Fixed points, conflicts, replicas, partitions, retention and irreversible effects], [Must be explicit; not inferred from dependencies],
  [Performance], [Sparse change can avoid work and coarse frontiers can use granted processors; overhead can dominate dense or fine-grained work], [Environment-specific empirical measurements with correctness oracles and negative controls],
),
  caption: [Claim and evidence map. The finite theorem, extensions, physical contracts, and implementation evidence are intentionally separated.],
) <tab:claim-map>

@tab:structural-properties explains why the dependency graph makes several useful behaviors possible. These are opportunities, not unconditional guarantees. The runtime must still implement scheduling, memory management, communication and safe graph replacement while preserving the model's observations.

#figure(
  table(
  columns: (1.3fr, 3fr),
  table.header([*Property*], [*How the dependency graph enables it*]),
  [Reactivity], [When an input changes, its direct users are marked for repair; no separate notification graph is needed.],
  [Reuse across updates], [Previously computed values remain usable while their dependencies still justify them.],
  [Autonomous parallelism], [Ready definitions do not depend on one another and produce distinct results, so they can run concurrently.],
  [Memory safety], [Stable identities and immutable results allow protected reads and safe reclamation of unused storage, subject to the execution contract.],
  [Distribution], [If a definition uses a remote value, its dependency identifies what must be communicated. Placement and authority are separate policies.],
  [Elasticity], [Resources may be added, drained or lost without changing the logical graph, subject to the placement and recovery contracts.],
),
  caption: [What the dependency graph makes possible and why.],
) <tab:structural-properties>

A *proved result* follows from the stated assumptions. A *defined extension* adds separately stated semantics. A *realization contract* describes what an implementation must preserve. *Executable evidence* shows what was tested, not what is guaranteed for every possible program or deployment.

= Assumptions and scope <sec:assumptions>

@tab:assumptions lists the conditions required for each part of DOC. Fallible tools and external effects must be represented as explicit values or handled outside the pure finite core.

The finite repair rule needs no fairness assumption: every step selects at least one ready definition, and the acyclic graph bounds the number of steps. Physical progress, such as transport or memory reclamation, may require fairness because a runtime can postpone work.

For a compiler or build system, the purity and totality conditions in @tab:assumptions are a modeling obligation rather than a claim that external tools never fail. File contents, command-line arguments, tool versions, configuration, and other relevant environmental facts can be explicit source values. A fallible deterministic tool result can be represented as a typed value such as `Result<Artifact, Error>` if the invocation is fully determined by those premises. Nondeterministic process execution, network calls, authorization, and irreversible external actions instead occur outside the finite local transformation; their committed outcome becomes a later source fact. This distinction is what allows the finite theorem to remain precise without denying effects in the surrounding application.

#figure(
  table(
  columns: (1.05fr, 3fr),
  table.header([*Scope*], [*Assumptions*]),
  [Finite kernel], [The state family and every premise sequence are finite; the induced dependency graph is acyclic; each local transformation is pointwise typed, pure, deterministic, total, and terminating for every typed premise tuple; accepted source batches are pointwise typed; and every cutoff predicate is sound, although it may conservatively return false. A finite program satisfying these conditions is *well formed*. Stabilization begins from a repair-admissible configuration as defined in the finite semantics; stable boundaries are its quiescent special case.],
  [Sources, failures, and effects], [Environmental nondeterminism enters through committed source batches. Recoverable absence or failure is represented explicitly inside a value domain. Host exceptions, cancellation policy, authorization, and irreversible external actions are outside ordinary local transformations.],
  [Versioned recurrence], [Each epoch instance satisfies the finite-kernel assumptions. Carry is a typed single-authority partial function from next-epoch sources to previous-epoch states and points strictly forward in logical time. Every uncarried source receives an explicit epoch-local fact or declared fixed default. A completed observation requests only a finite epoch prefix; an indefinitely extended demand may diverge.],
  [Graph versions], [A candidate graph is well formed, validated and stabilized privately from a repair-admissible seed. Direct reuse requires stable identity, the same source/derived authority role, the same declared value domain and semantic equality, and an explicit observational-compatibility contract before atomic generation commit. A domain change marks the state affected and is expressed by an explicit candidate transformation.],
  [Physical realization], [Logical observations are returned only at committed stable boundaries. Values captured by active evaluation, publication, observation, or transport remain protected. Claims about eventual reclamation, transport, join, drain, or recovery apply only under their stated eventual-progress and quiescence conditions.],
),
  caption: [Standing assumptions by semantic scope. Only the finite-kernel row is assumed by the central stabilization theorem.],
) <tab:assumptions>

= Core semantics <sec:core>

This section defines the finite model used in the proofs of @sec:metatheory: program structure, valid values, initial evaluation, source updates and the repair rule. @tab:claim-map separates the core results from claims requiring further assumptions.

The extensions, physical mechanisms and measurements are separate from the finite program $G$ and repair configuration $Q$.

== Basic objects and satisfaction

A finite DOC program is

$ G=(S,Delta), $ <eq:program>

where $S$ is a finite set of stable logical state identities, and $Delta$ maps each derived state to its definition. Every $s in S$ has a declared value domain $V_s$. Memory addresses, workers and storage locations are not elements of $S$.

=== Typed state

#definition([State], [A state is a stable logical identity $s in S$ with a value domain $V_s$. Its identity is independent of a memory address, thread, process, machine, or storage location.]) <def:state>

A state may not yet have a computed value. Each domain $V_s$ defines what it means for two values to be equal. A realization may also provide a total, decidable equality test for stopping propagation:

$ upright("same")_s: V_s times V_s arrow.r upright("Bool"), #h(1em) upright("same")_s #h(0.08em) (x,y)=upright("true") #h(0.3em) arrow.r.double #h(0.3em) x=y. $ <eq:cutoff-soundness>

The test must never return true for unequal values. It may return false for equal values, in which case DOC may do extra work. An always-false test is valid and never stops propagation. Hash or tolerance tests are valid only if a true result establishes equality in the declared domain.

=== Local definition

#definition([Local definition], [For each derived state $d$, let its ordered premise sequence be
$ P_d=(s_1,dots.h,s_k). $
The partial definition map stores
$ Delta(d)=(P_d,f_d), $
where
$ f_d: V_(s_1) times dots.h.c times V_(s_k) arrow.r V_d $
is a local transformation satisfying the standing finite-kernel assumptions in @sec:assumptions.]) <def:local-definition>

#link(<app:typed-instance>)[Appendix C] gives a concrete finite expression-language instance of these abstract typed transformations. Its syntax is illustrative, not an additional restriction on the DOC model.

The definition's key $d$ identifies its result. No separate computation or producer identity is needed. A definition with no premises gives a constant derived state. $P_d$ denotes the ordered premises already stored in $Delta(d)$.

Let

$ D = upright("dom")(Delta), #h(1.5em) S_(upright("src")) = S-D. $ <eq:state-partition>

States in $D$ are derived; the rest are sources. The definition map gives each derived state exactly one producer.

=== Dependency and users

A state $x$ is a direct premise of $d$ if it appears in the premise sequence of $Delta(d)$. Following one or more such dependencies gives the strict dependency order. A state's direct users are derived from these premises:

$ upright("users")(x) = {d in D | x upright(" occurs in ") P_d}. $ <eq:users>

=== Valuation and satisfaction

A valuation records a typed value, or the absence of a computed value, for each state:

$ nu(s) in V_s union {bot} #h(0.5em) upright("for every") #h(0.5em) s in S, $ <eq:valuation>

where $bot$ means that no logical value has been materialized. It is distinct from application-level null, deletion, failure or unknown data, which must be represented in the value domain itself. For $P_d=(s_1,dots.h,s_k)$, write

$ nu(P_d) := (nu(s_1),dots.h,nu(s_k)). $ <eq:premise-valuation>

If $Delta(d)=(P_d,f_d)$, then $d$ is locally satisfied when every component of $nu(P_d)$ is materialized and

$ nu(d)=f_d(nu(P_d)). $ <eq:satisfaction>

Thus expressions such as $f_d(nu(P_d))$ always mean application of $f_d$ to the ordered tuple in @eq:premise-valuation.

Local satisfaction uses the equality of the declared value domain. The cutoff test may fail to recognize equality but must never identify unequal values. A quotient or approximate domain must define its own equality explicitly; a hash or tolerance cannot change it implicitly.

=== Observation

An observation requests a state's stable value. It is an operation, not another component of $G$. The finite rule below stabilizes the entire graph. Demand-restricted execution instead uses the same rule on the requested state and its dependency ancestors, with the boundary source values supplied.

== Computational expansion

A large local definition may hide opportunities for reuse or parallel execution. Expansion divides it into smaller definitions without changing its result for any valid boundary input.

#definition([Expansion], [If $Delta(d)=(P,f_d)$, an expansion replaces it by a finite pure acyclic DOC subgraph that reads the same boundary premises $P$, publishes to the same boundary state $d$, uses fresh internal identities, and yields $f_d$ for every typed boundary tuple.]) <def:expansion>

#diagram(126pt, [
  #dlabel(10pt, 2pt, [coarse definition], size: 7.8pt)
  #dnode(24pt, 16pt, [$P$], w: 56pt, fill: greenfill, stroke: green)
  #dnode(126pt, 16pt, [opaque $f_d$], w: 88pt, fill: warmfill, stroke: warm)
  #dnode(260pt, 16pt, [$d$], w: 56pt, fill: bluefill)
  #darrow(80pt, 30pt, 126pt, 30pt)
  #darrow(214pt, 30pt, 260pt, 30pt)

  #dlabel(10pt, 60pt, [boundary-equivalent expansion], size: 7.8pt)
  #dnode(24pt, 74pt, [$P$], w: 56pt, fill: greenfill, stroke: green)
  #dnode(116pt, 74pt, [$g_1$], w: 54pt)
  #dnode(196pt, 74pt, [$g_2$], w: 54pt)
  #dnode(276pt, 74pt, [$g_3$], w: 54pt)
  #dnode(368pt, 74pt, [$d$], w: 56pt, fill: bluefill)
  #darrow(80pt, 88pt, 116pt, 88pt)
  #darrow(170pt, 88pt, 196pt, 88pt)
  #darrow(250pt, 88pt, 276pt, 88pt)
  #darrow(330pt, 88pt, 368pt, 88pt)
  #dlabel(120pt, 108pt, [same boundary premises $P$ and conclusion $d$; equal for every typed boundary tuple], size: 7.3pt, fill: ink)
], [Expansion replaces one coarse definition by a finite DOC subgraph with the same premises and boundary result; the two rows are alternatives, not connected computation stages.]) <fig:expansion>

@fig:expansion illustrates this split. Physical execution may combine or batch those definitions while preserving their logical boundaries. Input-dependent expansion is described in @sec:dynamic-generation; the input determines how much logical work exists, not the number of processors.

== Initial and later stabilization

Consider the running program in @fig:running-graph.

=== Initial stabilization

Initially, sources are present, derived states are absent, and every definition is active. `sum` evaluates to $5$; then `doubled` evaluates to $10$.

=== Later stabilization after change

Now one atomic source batch changes both sources:

```text
a := 4
b := 1
```

`sum` is evaluated again and returns $5$. Exact equality lets DOC keep the retained result without activating `doubled`. With an always-false cutoff test, `doubled` would be recomputed and still return $10$.

#diagram(122pt, [
  #dlabel(8pt, 7pt, [initial materialization], size: 7.8pt)
  #dnode(18pt, 22pt, [$a=2, b=3$], w: 116pt, fill: greenfill, stroke: green)
  #dnode(184pt, 22pt, [$upright("sum"):=5$], w: 108pt, fill: warmfill, stroke: warm)
  #dnode(342pt, 22pt, [$upright("doubled"):=10$], w: 116pt, fill: bluefill)
  #darrow(134pt, 36pt, 184pt, 36pt)
  #darrow(292pt, 36pt, 342pt, 36pt)
  #dlabel(8pt, 62pt, [later source batch], size: 7.8pt)
  #dnode(18pt, 76pt, [$a:=4, b:=1$], w: 116pt, fill: greenfill, stroke: green)
  #dnode(184pt, 76pt, [recompute $upright("sum")=5$], w: 108pt, fill: warmfill, stroke: warm)
  #dnode(342pt, 76pt, [equal: retain $10$], w: 116pt, fill: greenfill, stroke: green)
  #darrow(134pt, 90pt, 184pt, 90pt)
  #darrow(292pt, 90pt, 342pt, 90pt)
  #dlabel(338pt, 108pt, [cutoff: `doubled` is not activated], size: 7.6pt, fill: ink)
], [Initial materialization and later repair use the same stabilization relation. Retained equality stops the later wave.]) <fig:repair-example>

The two evaluations in @fig:repair-example differ only in what is already retained: initially each derived state contains $bot$; later repair starts with stable values that may still be useful.

== Finite active-set transition system

With the program $G$ fixed by @eq:program, the operational configuration is

$ Q=(nu,A), #h(2em) A subset.eq D. $ <eq:configuration>

$nu$ holds values across updates. $A$ is temporary: it records derived states that may need recomputation. These are called *repair obligations*. An active state's retained value is not necessarily wrong; recomputation may produce the same value.

A configuration $Q=(nu,A)$ is *repair-admissible* when every source is materialized and every inactive derived state is materialized and locally satisfied:

$ (forall s in S_(upright("src")): nu(s) != bot) #h(1em) upright("and") #h(1em)
  (forall d in D-A: nu(d) != bot #h(0.35em) upright("and") #h(0.35em) d upright(" is locally satisfied")). $ <eq:admissible>

An active derived state may contain a retained value or $bot$. When $A=emptyset$, the configuration is called *quiescent*. A repair-admissible quiescent configuration is a stable valuation. Initial evaluation, source updates, compatible graph replacement and reconstruction all use the same repair rule from a seed satisfying this invariant.

=== Ready frontier

Write $e prec d$ when derived state $e$ is a transitive premise of $d$. For an active set $A$, define the dependency-minimal frontier

$ R(A)={d in A | exists.not e in A: e prec d}. $ <eq:ready-frontier>

A ready state has no active dependency ancestor. All its premises therefore have values: sources are materialized, and inactive derived premises are materialized and satisfied. An active premise or ancestor would prevent readiness. Ready states cannot depend on each other and have distinct results.

=== Initialization

Let $I$ be a total pointwise-typed initial environment over $S_(upright("src"))$. Initialization constructs

$ nu_0(s)=cases(I(s) & s in S_(upright("src")), bot & s in D), #h(1.2em) A_0=D. $ <eq:initial-seed>

$nu_0$ denotes the starting valuation for this repair episode. Initialization is repair-admissible because every derived state is active. In any repair-admissible configuration, only active derived states may contain $bot$.

=== Source update

Let $U_b$ be a finite partial function assigning values of the declared types to source states. All assignments must be validated before acceptance. A list of assignments must reject duplicate targets so that it represents a function.

From a repair-admissible configuration $(nu,A)$, collect the source assignments that the cutoff test does not prove equal to their retained values:

$ X={s in upright("dom")(U_b) | upright("same")_s #h(0.08em) (U_b(s),nu(s)) = upright("false")}. $ <eq:changed-sources>

The accepted source boundary step is

$ nu_0=nu[s arrow.r.bar U_b(s) #h(0.25em) upright("for") #h(0.25em) s in X], $ <eq:update-valuation>

$ A_0=A union union_(s in X) upright("users")(s). $ <eq:update-active>

@eq:update-valuation and @eq:update-active give the starting configuration $(nu_0,A_0)$ after the source update. Install the assignments in $X$ together and add their direct users to the existing active set. This preserves repair-admissibility: a user of a changed source becomes active, and other inactive states remain satisfied until an active premise publishes a changed value. Empty or proven-equal updates leave $A$ unchanged. Conservative equality tests may trigger unnecessary but correct repair. Normally a batch starts from $A=emptyset$; a later batch may also be accepted with outstanding obligations, provided none are lost.

=== One frontier-subset transition

Choose any nonempty finite frontier selection

$ emptyset != F subset.eq R(A). $ <eq:frontier-selection>

For each $d in F$ with $Delta(d)=(P_d,f_d)$, evaluate privately from the same pre-transition valuation:

$ v_d=f_d(nu(P_d)). $ <eq:candidate>

Collect the results that are new or not proven equal to their retained values:

$ C_F={d in F | nu(d)=bot} union
  {d in F | nu(d) != bot #h(0.3em) upright("and") #h(0.3em) upright("same")_d #h(0.08em) (v_d,nu(d)) = upright("false")}. $ <eq:propagating-set>

Publish every candidate in $C_F$ as one logical commit and define

$ nu' = nu[d arrow.r.bar v_d #h(0.3em) upright("for") #h(0.3em) d in C_F], $ <eq:publish>

$ A' = (A-F) union union_(d in C_F) upright("users")(d). $ <eq:next-active>

Then

$ (nu,A) arrow.r (nu',A'). $ <eq:transition>

This is the single finite repair rule. A selection of one state runs sequentially; a larger selection permits parallel evaluation. Every selected definition reads the same settled values, and all selected work must finish before the logical commit. A proven-equal result is removed from $A$ without activating its users on its account. A conservative cutoff test may cause extra publication and repair, but does not change the stable result.

=== Operational algorithm

@alg:finite-stabilization expresses @eq:changed-sources through @eq:transition as an algorithm. It uses exactly the same repair rule for initial evaluation and later updates; only the starting configuration differs.

#figure(
  block(width: 100%, inset: 8pt, fill: luma(247), stroke: 0.45pt + luma(205), radius: 3pt)[
```text
Input: fixed finite program G=(S, Delta) and a repair-admissible seed Q=(nu, A)

1. Boundary step
   - Initial run: install all source facts, set every derived state to absent,
     and set A := D.
   - Later run: validate the whole source batch, atomically install the
     assignments not proven equal, and add their direct users to A.

2. While A is nonempty
   a. Compute R(A), the active states with no active strict ancestor.
   b. Choose any nonempty F subset of R(A).
   c. Evaluate every d in F privately from the same committed pre-valuation:
        v_d := f_d(nu(P_d)).
   d. After all selected evaluations complete, form C_F from candidates that
      are absent or not proven equal to their retained conclusions.
   e. Atomically publish the candidates in C_F.
   f. Remove F from A and add users(d) for every d in C_F.

3. When A is empty, expose the requested stable observation.
```
  ],
  caption: [Finite DOC stabilization. The scheduler may choose any nonempty subset of the ready frontier.],
  kind: "algorithm",
  supplement: [Algorithm],
  numbering: "1",
) <alg:finite-stabilization>

#boundary([Failure before publication], [Typed `Result`, option, or error values are ordinary values when the local function remains total. A thrown host callback violates the finite theorem's totality premise. A realization must not publish a failed or incomplete selected frontier. The native reactive profile evaluates a private epoch and retains the prior committed publication if the attempt fails. Retry, rollback, cancellation and irreversible-action policy belong to the realization or effect boundary rather than to pure stabilization.])

= Mathematical properties <sec:metatheory>

#lemma([Frontier materialization and preservation], [In a repair-admissible configuration, every ready definition has materialized premises. An accepted source boundary step and every valid frontier-subset transition preserve repair-admissibility.]) <lem:preservation>

#proof([
Let $Q=(nu,A)$ be repair-admissible. If $d in R(A)$ and a premise $p$ is a source, $p$ is materialized by admissibility. If $p$ is derived and active, then $p prec d$, contradicting readiness; if it is inactive, admissibility makes it materialized and locally satisfied. Thus every candidate in a valid selection is defined.

For a source batch, consider any derived state left inactive after the batch. It was inactive before, and none of its source premises changed; otherwise it would be a direct user of a member of $X$ and would have been activated. Its value and all premises are therefore unchanged, so it remains materialized and satisfied.

For a frontier transition, let $x$ be inactive in $A'$. If $x in F$, all of its premises are outside $F$ and are unchanged by the commit. The candidate $v_x$ therefore satisfies its definition; if $x in.not C_F$, cutoff soundness gives $v_x=nu(x)$, so the retained value is the same satisfying value. If $x in.not F$, then $x$ was already inactive. Any selected premise that changed would place $x$ in the propagated user union, contrary to $x in.not A'$. Hence its conclusion and premises are unchanged and its prior satisfaction is preserved. Materialization follows in the same cases: selected unmaterialized conclusions are published, selected retained conclusions were already materialized, and previously inactive conclusions remain materialized.
])

#lemma([At-most-once selection and finite progress], [Fix one repair episode, meaning a repair-admissible seed followed only by frontier-subset transitions and no intervening accepted source batch. Every derived definition is selected at most once. Consequently every valid transition sequence in that episode is finite, and every maximal sequence ends quiescent.]) <lem:finite-progress>

#proof([
When $d$ is selected, it has no active strict ancestor. Suppose some strict ancestor of $d$ later became active, and choose the first such activation. Activation can arise only from publication by one of that ancestor's direct premises. That publishing premise is itself a strict ancestor of $d$ and must be active immediately before the transition causing the first later activation. But no strict ancestor was active at the selection of $d$, and none has been activated in the intervening transitions, a contradiction. Sources do not change inside the fixed episode. Thus no strict ancestor of $d$ can publish after $d$ is selected, its premises cannot later change, and $d$ cannot be reactivated.

At most $|D|$ definitions are therefore selected, while each transition selects a nonempty set, so no valid sequence is infinite. If a finite maximal sequence ended with $A != emptyset$, acyclicity of the finite dependency order would give a minimal member of $A$, hence a nonempty ready frontier and another valid transition. Therefore a maximal sequence ends with $A=emptyset$.
])

#lemma([Canonical stable valuation], [For fixed current source values, there is exactly one stable valuation, namely complete topological reevaluation of every derived definition.]) <lem:canonical>

#proof([
Choose a topological order of $D$. Keep each current source value and define $mu(d)=f_d(mu(P_d))$ in that order. Totality and typing make $mu$ exist. Any stable valuation has the same source values. Inductively, when all premises of $d$ agree with $mu$, local satisfaction and determinism force its conclusion to equal $mu(d)$. Thus every stable valuation equals $mu$, and $mu$ is exactly complete reevaluation.
])

#theorem([Finite stabilization], [For every well-formed finite acyclic DOC program, begin from any repair-admissible configuration and hold sources fixed during the repair episode. Every valid frontier-subset transition sequence is finite. Every maximal sequence ends in the unique stable valuation produced by complete topological reevaluation. The result is independent of the eligible selections and their valid order, and sound exact cutoff does not change that result.]) <thm:finite-stabilization>

#proof([
@lem:preservation keeps every reached configuration repair-admissible. @lem:finite-progress makes every valid sequence finite and every maximal sequence quiescent. Quiescence together with repair-admissibility makes every derived state materialized and locally satisfied, so the terminal valuation is stable by @eq:admissible. @lem:canonical then identifies that terminal valuation uniquely with complete reevaluation. Hence every valid maximal schedule has the same result.

For exact cutoff, if $upright("same")_d(v_d,nu(d))$ is true, @eq:cutoff-soundness gives $v_d=nu(d)$. Retaining the old materialization is therefore observationally identical to publishing the candidate. An inactive direct user was satisfied before the transition and sees no changed premise, so it remains satisfied; an already active user remains active. Omitting activation through that equal conclusion therefore loses no repair obligation. Conservative false negatives may activate additional users, but preservation and uniqueness still force the same terminal valuation.
])

#corollary([Initial/later unity], [First materialization and later reactive repair are the same stabilization relation with different retained valuations.]) <cor:initial-later>

#corollary([Semantic caching and work bound], [At a stable boundary, every retained derived value is the unique correct value for its current premises. During one fixed repair episode each definition evaluates at most once. An accepted later source batch starts a new episode and unions its direct users with obligations retained after any exceptional failure.]) <cor:work-bound>

#corollary([Independent ready selections commute], [Let $F_1$ and $F_2$ be disjoint subsets of the same ready frontier. No selected conclusion is a premise of another selected conclusion, all candidates read the same settled values, writes target distinct states, and propagated users combine by set union. Evaluating and committing $F_1$ then $F_2$, $F_2$ then $F_1$, or $F_1 union F_2$ therefore yields the same valuation and active set.]) <cor:commute>

#corollary([Source-update locality], [For a source batch applied at a stable boundary, let $upright("Reach")^*(X)$ be the reflexive-transitive user closure containing the changed sources and every state reachable from them. Initial activation enters only direct users of $X$, and every later activation follows one user edge. No state outside that closure is selected or modified, so it retains its value.]) <cor:locality>

#corollary([Conservative cutoff], [Any cutoff predicate satisfying only the stated one-way soundness condition is correct. Returning false for equal values can add work inside the reachable region but cannot change the unique stable valuation.]) <cor:cutoff>

#theorem([Expansion preservation], [Replacing one definition by a finite acyclic boundary-equivalent expansion preserves every stable observation over the original states.]) <thm:expansion>

#proof([
Fix the source values and compare complete reevaluation of the original and expanded graphs. Every original state upstream of the replaced definition is unchanged. The fresh internal expansion has a unique stable valuation by @thm:finite-stabilization, and boundary equivalence makes its published value at $d$ equal to $f_d$ on the same boundary premises. A topological induction over the remaining original descendants then gives the same value at every original state. Schedule independence from @thm:finite-stabilization extends the argument from complete reevaluation to every valid stabilization schedule.
])

== Reactivity, reuse, and parallelism

Reactive systems often use subscriptions, callbacks or event handlers. DOC needs no second event graph to maintain derived values: the declared dependencies already identify which definitions may be affected.

Consider the chain:

```text
temperature -> thermostat policy -> heater command
```

When `temperature` changes, the thermostat policy is marked active. Its result may change, activating the heater command. If the new policy is proven equal to the retained one, propagation through that result stops and the old heater command remains correct. Otherwise the command may be reevaluated. The dependency graph already defines evaluation order, possible impact and the path of recomputation.

== Reusing computed values

At a stable boundary, each retained result is the unique correct value for the current inputs. Reuse is justified by the semantics, rather than a cache guess. Storage may temporarily hold an outdated object, but that object cannot be returned as the current stable value merely because it is still present.

The active set records which results may need recomputation. It does not duplicate the dependency graph and becomes empty when stabilization finishes.

== Incremental repair and equality cutoff

Repair follows the affected descendants rather than reevaluating the whole graph. Exact equality stops propagation at unchanged results; a conservative test may do more work. For updates from a stable boundary, all states outside $upright("Reach")^*(X)$ retain their stable values.

If a recomputed result is proven equal to its retained value, its users need not be activated on its account. Determinism and the repair rule ensure the final result still agrees with complete reevaluation. If no useful equality test is available, the always-false test remains correct. Cutoff is optional.

The benefit depends on the workload. A large change may affect nearly the entire graph. Expensive equality tests can outweigh savings, and cheap definitions may cost less to compute than to schedule or track. DOC exposes available reuse but cannot create reuse where none exists.

== Implicit and autonomous parallelism

The same dependencies that determine what needs repair also determine what can run independently. The active set records possible work; the ready frontier identifies work that can proceed now without waiting for other active definitions.

#diagram(126pt, [
  #dlabel(164pt, 48pt, [same ready frontier $F subset.eq R(A)$], size: 7.9pt, fill: ink)
  #dnode(28pt, 8pt, [source $a$], w: 108pt, fill: greenfill, stroke: green)
  #dnode(28pt, 50pt, [left branch], w: 108pt, fill: warmfill, stroke: warm)
  #dnode(28pt, 92pt, [result $u$], w: 108pt, fill: bluefill)
  #dnode(330pt, 8pt, [source $b$], w: 108pt, fill: greenfill, stroke: green)
  #dnode(330pt, 50pt, [right branch], w: 108pt, fill: warmfill, stroke: warm)
  #dnode(330pt, 92pt, [result $v$], w: 108pt, fill: bluefill)
  #darrow(82pt, 36pt, 82pt, 50pt)
  #darrow(82pt, 78pt, 82pt, 92pt)
  #darrow(384pt, 36pt, 384pt, 50pt)
  #darrow(384pt, 78pt, 384pt, 92pt)
], [Independent active branches can belong to one ready frontier. No horizontal dependency edge connects the branches, and the program contains no thread count or concurrency syntax.]) <fig:frontier-parallelism>

@fig:frontier-parallelism shows two independent active branches. If one ready state depended on another, it would have an active ancestor and would not be ready. Each definition also produces a distinct result because $Delta$ is keyed by its conclusion state.

A DOC program therefore need not specify threads, locks, queues or worker counts to expose independent work. The runtime can execute ready definitions sequentially or concurrently on available processors and accelerators. It must still protect shared input values and complete the selected work before publication. Such coordination belongs to the realization, not the application program.

#principle([One dependency graph], [The same graph determines which results may need recomputation, which remain reusable, and which computations are ready to run independently. Parallelism follows from declared dependencies rather than a separate programming instruction.])

== Optimizing one computation and reusing results

Avoiding repeated work inside a single computation and reusing results across updates are separate, compatible goals. @tab:optimization-boundaries compares them.

#figure(
  table(
  columns: (1.22fr, 1.72fr, 1.72fr),
  table.header([*Question*], [*Local reduction optimization*], [*DOC temporal reuse*]),
  [Primary waste], [Repeated work within one execution], [Repeating maintained work after later partial change],
  [Boundary], [Inside a local definition or term], [Across persistent states and source-update epochs],
  [Best unit], [Expression, kernel, algorithm], [Affected dependency region and ready frontier],
  [Compatibility], [May optimize any $f_d$], [May retain or expand that optimized $f_d$ as one node],
),
  caption: [Different optimization boundaries: within one local transformation versus across persistent repair epochs.],
) <tab:optimization-boundaries>

DOC leaves each local function free to use an efficient algorithm, vectorization or hardware-specific optimization. Retaining its result can avoid running even that optimized function again when its inputs have not changed.

== Types and the origin of computed values

Each state has a value domain $V_s$, and each definition has the typed mapping stated by $Delta$. Types answer *what values may flow here?* Dependency answers *which current values justify this conclusion?* The two questions are related but not interchangeable.

For example, a syntax tree can have the same type before and after an edit. The dependency graph also records which current tree, symbol table and options justify the diagnostics. This relationship is computational provenance: how a result was obtained and whether it is current.

$nu$ holds values and $A$ marks results that may need repair. Ordinary result types need not carry a source revision number just to track dependency changes. The runtime preserves currentness by controlling when new values become observable.

DOC does not eliminate dependent types. Value-dependent invariants remain legitimate and often necessary: a vector's length, compatible matrix dimensions, a protocol phase, a verified bound, an arithmetic proposition, or a security property may depend on values. Those properties belong in the local language or the state type system when the program needs them.

#principle([Division of responsibility], [Types constrain values and their invariants. Dependencies, retained values and the active set determine whether computed results are current and what may need repair. DOC does not require ordinary result types to duplicate those graph-level facts.])

= Computing on demand, recurrence and changing graphs

A fixed finite acyclic graph describes a finite computation. To express loops and potentially unbounded computation, DOC uses successive logical epochs. Each finite epoch follows the same core repair rule.

== Demand restriction

#theorem([Demand-restriction agreement], [Let $T subset.eq S$ be a finite requested set and let $H_T$ be the ancestor-closed induced subprogram containing $T$, with every incoming boundary source materialized to the same fact as in the full program. Stabilizing $H_T$ yields exactly the restriction to $H_T$ of the unique stable valuation obtained by stabilizing the full program from those source facts.]) <thm:demand>

#proof([
Let $mu$ be the unique full-program stable valuation and let $mu_T$ be the unique stable valuation of $H_T$. Ancestor closure ensures that every premise of each retained derived definition is either retained in $H_T$ or supplied as a boundary source with the same value as in $mu$. Order the retained derived states topologically. The source and boundary cases agree by construction. If every premise of a retained derived state agrees with $mu$, determinism forces its conclusion to agree as well. Induction gives $mu_T=mu|_(H_T)$, including every requested state. Finite stabilization supplies existence and schedule independence on both graphs; demand restriction changes only the induced subprogram, not the transition rule.
])

== Versioned recurrence

Let $q_t$ denote recurrent state at logical epoch $t$, and let a step transformation satisfying the standing local-definition assumptions define

$ q_(t+1)=T(q_t). $

The dependency points from an earlier epoch to a later epoch, never from a state back to itself inside the same epoch. Every materialized finite prefix therefore remains acyclic.

#definition([Versioned recurrence], [A recurrent DOC program is a finite acyclic graph template indexed by logical epochs, together with an initial epoch, a demand rule, and a typed partial carry function $K:S_(upright("src"))^E arrow.r S^E$. The meaning $K(s)=x$ is that source $s$ of epoch $t+1$ receives the value of state $x$ from epoch $t$. Thus each next-epoch source has at most one carry authority; its carried value must belong to the source domain. Every uncarried source receives an explicit epoch-local fact or declared fixed default. Demanding epoch $n$ instantiates and stabilizes only the finite prefix through $n$. An observation that continues demanding later epochs without reaching its stopping condition diverges.]) <def:recurrence>

#theorem([Finite support of requested recurrence prefixes], [For a finite epoch template, total local definitions, a single typed carry authority for each carried next-epoch source, and explicit facts or fixed defaults for every uncarried source, every requested finite prefix $0, dots, n$ requires only finitely many template instances and finitely many finite-kernel transitions. If an absorbing halt state is reached, requesting later epochs may reuse that same terminal meaning without additional machine progress; alternatively demand may stop at halt.]) <thm:recurrence-prefix>

#proof([
Induct on the requested epoch. Epoch zero has a finite source environment and finite acyclic graph, so finite stabilization terminates. Once epoch $t$ is stable, each carried source of epoch $t+1$ receives exactly one typed value and every other source receives its declared fact or default; the next finite instance is therefore repair-admissible after initialization and terminates. A finite prefix is a finite sum of finite episodes. Duplicate carry authority or an unprovided uncarried source fails construction rather than introducing nondeterminism.
])

Versioned recurrence supports potentially unbounded computation by linking finite epochs, not by adding a cycle to a single graph. Same-epoch fixed points require separate rules for convergence and observation.

=== Iteration and recursion

Iteration repeatedly applies $T$. A loop state holds its variables and control position. Recursion may store a stack or continuation in recurrent state, or create later invocation states with stable identities as demand requires.

For example, factorial may use recurrent state $(n,a)$. While $n>0$, the transition is

$ T(n,a)=(n-1,n a). $

When $n=0$, the state is terminal and $a$ is observed. Each step depends on the preceding step rather than modifying its own input in place.

=== Changing state over time

A change is represented as a new logical fact. Work in epoch $t$ reads complete values from that epoch; the next epoch may use a newly published value. Active work must not see its already-consumed inputs change underneath it.

Each derived state has one authoritative definition, but many contributors may supply separate proposals. An explicit merge, priority, transaction or other conflict rule produces the authoritative result. DOC cannot infer the intended conflict policy. Retention rules also determine which past values remain available and which storage can be reclaimed.

=== Universality of the recurrence extension

A deterministic two-counter machine has a finite instruction table, a program counter, and two unbounded natural-number registers; this classical universality basis is due to Minsky @minsky1967. Encode a configuration as

$ q_t=(upright("pc")_t,r_(1,t),r_(2,t)). $

One finite local `Step` definition performs the instruction selected by the program counter and yields $q_(t+1)$. The forward-only construction is shown in @fig:recurrence. Increment, zero test, conditional decrement, and program-counter update simulate one machine transition.

#diagram(66pt, [
  #dnode(10pt, 18pt, [$q_t$], w: 60pt, fill: greenfill, stroke: green)
  #dnode(90pt, 18pt, [`Step` $t$], w: 70pt, fill: warmfill, stroke: warm, size: 7.9pt)
  #dnode(180pt, 18pt, [$q_(t+1)$], w: 70pt, fill: bluefill)
  #dnode(270pt, 18pt, [`Step` $t+1$], w: 70pt, fill: warmfill, stroke: warm, size: 7.6pt)
  #dnode(360pt, 18pt, [$q_(t+2)$], w: 70pt, fill: bluefill)
  #darrow(70pt, 32pt, 90pt, 32pt)
  #darrow(160pt, 32pt, 180pt, 32pt)
  #darrow(250pt, 32pt, 270pt, 32pt)
  #darrow(340pt, 32pt, 360pt, 32pt)
], [Versioned recurrence applies the finite `Step` transformation separately at each forward epoch, preserving acyclicity within every epoch.]) <fig:recurrence>

#theorem([Universality of versioned recurrence], [DOC with demand-driven unbounded epoch instantiation, unbounded natural values, finite case analysis, increment, zero test, and conditional decrement can simulate every deterministic two-counter machine step for step.]) <thm:universality>

Map each machine configuration to one epoch state and the finite instruction table to finite case analysis inside `Step`. Define the halt configuration as absorbing, or stop demand before requesting its successor. Induction on $t$ then shows that epoch $t$ denotes the machine configuration after $t$ steps. A halting machine yields a finite observed prefix; a non-halting machine demands an unbounded sequence and diverges.

#boundary([Recurrence scope], [The native implementation includes bounded recurrence checks. The universality theorem is about unbounded epoch instantiation with the stated unbounded value domain and operations; finite execution tests do not prove it. Same-epoch fixed points remain a separate semantic problem. The finite expression instance in #link(<app:typed-instance>)[Appendix C] has neither recurrence nor unbounded iteration and does not itself establish this universality result.])

== Immutable graph-version change

Some programs change not only source values but also which logical states and definitions exist. DOC handles this without mutating the graph beneath active work. Let

$ G_0 arrow.r G_1 arrow.r G_2 arrow.r dots $

be an ordered sequence of immutable, individually well-formed graph versions.

#definition([Graph-version commit], [A commit from $G_k$ to candidate $G_(k+1)$ first stabilizes the current version and validates the candidate before reading any candidate-derived index. A current source fact crosses by stable logical name only when the candidate state remains a source with the same declared value domain and semantic equality. A retained derived value requires the same stable name, the same derived authority role, the same declared value domain and semantic equality, an explicit equivalence-bearing semantic key, identical ordered premise identities, and every ordered premise to be carried or retained compatibly and remain unaffected. If a state domain changes, that state is affected; migration is represented by an explicit candidate transformation rather than implicit value reuse. New states and every source/derived authority-role change are structurally affected. The private candidate seed must be repair-admissible; its affected region is then stabilized by the ordinary finite rule. Numeric runtime state identifiers are local to one immutable version, so cross-version update and observation APIs resolve stable names. The complete candidate graph and valuation replace the prior version atomically, advancing a runtime-scoped graph-generation token.]) <def:graph-commit>

An in-flight result captured under graph generation $k$ may publish only while that generation remains current. Retirement removes the old graph's logical roots after active observations release them; ordinary reachability then governs physical reclamation. A newly introduced source uses its declared initial fact and marks its user region affected. A stable name that changes between source and derived authority is likewise affected rather than reused. A newly introduced or structurally changed derived state begins as a repair obligation.

=== Example: deciding whether a result can be reused

Consider a derived state with stable name `tax`, one premise `income`, and declared integer value domain. In graph version $G_k$, the builder installs a definition equivalent to `round(income * 20 / 100)` and assigns semantic key `tax-rule-v3`. A later graph version may replace its source code with a refactored implementation while retaining `tax-rule-v3` *only if the builder's compatibility process certifies the same mapping over the declared domain and the ordered premise identities remain unchanged*. In that case the retained `tax` value may seed the candidate graph.

If the rate changes to 22%, a different key such as `tax-rule-v4` marks `tax` and its dependents for repair. If equivalence cannot be established, treat the definition as changed even if its name is unchanged. A semantic key identifies a compatibility claim justified by the compiler or graph builder; it does not solve arbitrary function equivalence.

#theorem([Conditional graph-version commit agreement], [Under the stated compatibility contract, every successful commit to $G_(k+1)$ has the same stable values as constructing $G_(k+1)$ from its complete validated candidate source environment (including compatible carried facts and explicitly supplied new or changed facts) and evaluating it completely from scratch. Retained compatible values change cost, not meaning.]) <thm:graph-commit>

#proof([
Let $mu^*$ be complete from-scratch evaluation of $G_(k+1)$ from its complete validated candidate source environment. Every candidate source has exactly its assigned value in the private seed; a changed or newly introduced source fact activates its affected user region. Consider an inactive retained derived state in candidate topological order. The compatibility contract permits it to remain inactive only when its authority role, declared domain and equality, equivalence-bearing semantic key, ordered premise identities, and every premise are compatible and unaffected. Its source premises therefore equal $mu^*$, and its earlier retained derived premises equal $mu^*$ by induction. Boundary equivalence of the retained definition then makes its retained conclusion equal $mu^*$ as well. Hence every inactive candidate state is already materialized and locally satisfied; every state not justified by this induction is active. The private seed is repair-admissible.

@thm:finite-stabilization on the candidate graph now terminates at its unique stable valuation, which @lem:canonical identifies with $mu^*$. Atomic generation commit exposes only that stable candidate, and generation rejection prevents an older in-flight result from changing it. Retained compatible values therefore reduce repair work without changing from-scratch meaning.
])

#boundary([Topology identity boundary], [A conforming realization cannot assume that two arbitrary functions are semantically equivalent. Stable names and semantic keys are explicit compiler or builder contracts. Atomic graph replacement is supported within the tested native profile; distributed agreement on which graph version is authoritative remains a replica and partition policy.])

== Dynamic dependency generation and evolution <sec:dynamic-generation>

Some dependencies depend on an input. A compiler may first read a list of files; the list determines which analyses exist, and independent files can be analyzed in parallel. This differs from changing a file's contents in a fixed graph, or selecting a branch of an expression whose declared dependencies remain fixed.

Beyond repair in a fixed graph, DOC distinguishes three forms of dynamic computation: an input-sized family of independent calculations; generation of a new graph with different states or dependencies; and recurrence across successive epochs. Changing the number or kind of physical processors is separate from all three.

#definition([Finite input-dependent generation], [Fix a typed, settled input snapshot $x$ and a pure deterministic generator $Phi$. For an admitted input, $Phi(x)=(G_x,sigma_x)$ terminates and constructs a finite well-formed acyclic graph with a complete typed source environment $sigma_x$. The generator has no read access to an unsettled candidate result from its own construction. State identities are unique within the candidate; identities retained across versions obey the compatibility contract of @def:graph-commit. Any source fact different from a compatibly carried fact must enter through an explicitly validated candidate assignment, not silent reinterpretation of the old value. A generator may reject an inadmissible input without installing a candidate. The existing graph and its committed observation remain authoritative until a successful private stabilization and atomic commit. Admission and commit refer to the same source snapshot and expected generation; superseded work is rejected or ordered as a distinct new interaction.]) <def:dynamic-generation>

For example, a settled natural number $n$ and a typed collection of $n$ inputs may generate a family of $n$ independent applications of one total function, with an ordered collection as the boundary result. A zero-length family returns the empty collection. As a concrete example, doubling the list `(2, 5)` produces `(4, 10)` from two independent member definitions. If the next settled list is `(2, 5, 7)`, the next family has three members and produces `(4, 10, 14)`. It is the input's length, not a worker-count instruction, that determines this amount of logical work. For each fixed admitted input the family can be expanded into a finite acyclic subgraph with fresh internal identities; its ordered boundary value is the same as the original local transformation. The representation may instead retain the family as one collection-valued definition and evaluate its members in batches. Neither representation implies persistent per-member identity or incremental reuse between different lengths. Reuse across changing topology requires explicit identity and compatibility evidence, not merely matching array indices.

#theorem([Conditional generated-version agreement], [For a fixed admitted snapshot $x$, suppose $Phi(x)$ satisfies @def:dynamic-generation, the candidate source facts equal $sigma_x$, and the seed is initialized from scratch or satisfies the graph-version compatibility and repair-admissibility contract. Every maximal legal finite-kernel stabilization of that candidate has the same stable valuation as complete reevaluation of $G_x$ from $sigma_x$. With serialized generation admission and atomic successful commit, the published observation is independent of the candidate's legal repair schedule.]) <thm:generated-version>

#proof([
Determinism of the terminating generator fixes the graph and source environment for the given snapshot. A from-scratch seed activates every derived state. To reuse, first validate the candidate identities, domains, ordered premises and semantic keys as in @thm:graph-commit; explicitly install the complete candidate source environment. Mark every incompatible or newly introduced derived state and its transitive users, and all derived users reachable from source facts that differ or are newly introduced, as affected. If any other retained value is not justified, activate it and its users too. In candidate topological order every remaining inactive derived state has compatible unchanged premises and a satisfying retained value. This supplies a repair-admissible seed; alternatively initialize from scratch. Apply @thm:finite-stabilization to the resulting fixed finite graph. Its unique stable valuation is complete reevaluation from $sigma_x$. Publication exposes only this stable candidate; a rejected, failed, or superseded candidate does not publish. This proof concerns one admitted construction and its stabilization. A finite sequence of such successful interactions is schedule-independent by induction when each next snapshot is determined by prior stable observations and fixed input facts, with the interaction order fixed. It does not assert independence from conflicting source-update orders, termination of a generator outside its domain or of an unbounded succession of versions.
])

Generated versions reuse the finite repair rule rather than changing it during an episode. The construction does not discover arbitrary hidden dependencies or guarantee that every graph generator terminates. Native family and graph-replacement tests cover bounded cases, not unrestricted dynamic graph generation.

= Execution contracts and limitations <sec:execution-contracts>

This section states what physical execution must preserve: who may publish a value, when it must remain available, and when it can be released. These requirements constrain implementations without adding instructions to the finite repair rule.

== Logical availability and safe realization

=== Logical authority and immutable publication

Each derived state has one logical producer, and source updates provide environmental facts. Moving computation or storage to another resource must not create a second authority for the same result.

An implementation evaluates work privately and publishes complete immutable values. A reader sees the previous complete value or the next complete value, never a partially modified object. The same rule applies regardless of how memory is managed.

=== Logical availability and physical residency

#definition([Logical availability], [A logical value is available while the program's current state, a permitted observation, retained recurrence policy, active work, or an admitted external root still entitles it to be observed or consumed. A realization preserves that availability by retaining either a usable complete materialization or sufficient authoritative information to reconstruct an observationally equivalent complete value before use.]) <def:availability>

@fig:logical-availability distinguishes a value's logical availability from where it is stored. A value may be discarded or moved if authoritative information is sufficient to reconstruct the same complete value before use. Once active work or a reader has captured a complete physical object, that object remains protected until the use finishes, even if the state's current value is replaced.

#diagram(132pt, [
  #dnode(12pt, 8pt, [logical value available], w: 124pt, fill: greenfill, stroke: green, size: 7.8pt)
  #dnode(176pt, 8pt, [resident immutable value], w: 120pt, fill: bluefill, size: 7.8pt)
  #dnode(338pt, 8pt, [protected observation], w: 116pt, fill: greenfill, stroke: green, size: 7.7pt)
  #darrow(136pt, 22pt, 176pt, 22pt)
  #darrow(296pt, 22pt, 338pt, 22pt)
  #dnode(12pt, 51pt, [logical value available], w: 124pt, fill: greenfill, stroke: green, size: 7.8pt)
  #dnode(176pt, 51pt, [authoritative information], w: 120pt, fill: warmfill, stroke: warm, size: 7.6pt)
  #dnode(338pt, 51pt, [reconstruct complete value], w: 116pt, fill: bluefill, size: 7.35pt)
  #darrow(136pt, 65pt, 176pt, 65pt)
  #darrow(296pt, 65pt, 338pt, 65pt)
  #dnode(12pt, 94pt, [no availability or pin], w: 124pt, fill: warmfill, stroke: warm, size: 7.5pt)
  #dnode(176pt, 94pt, [unreachable old object], w: 120pt, fill: warmfill, stroke: warm, size: 7.6pt)
  #dnode(338pt, 94pt, [automatic reclaim], w: 116pt, fill: greenfill, stroke: green)
  #darrow(136pt, 108pt, 176pt, 108pt)
  #darrow(296pt, 108pt, 338pt, 108pt)
], [The model determines logical availability. The realization chooses residency, reconstruction, and reclamation while protected uses keep complete physical objects alive.]) <fig:logical-availability>

=== Requirements for safe execution

A conforming safe realization must:

1. preserve every logically available value either as a usable materialization or through authoritative reconstruction information;
2. protect complete values captured by active evaluation, observation, publication, or transport;
3. publish or reconstruct only complete values and never expose a partially constructed candidate;
4. serialize reconstruction admission with replacement, or use equivalent generation checks, so an older reconstruction cannot overwrite a newer publication;
5. prevent dangling access after logical replacement or physical eviction;
6. eventually reclaim physical materializations that remain unreachable under the stated reclamation-progress assumption.

Tracing, ownership, regions, reference counting, arenas, recomputation and other memory-management methods may satisfy the same requirements. Ordinary application code need not manage physical pointers, storage residency or deallocation merely to express dependencies.

=== What automatic reclamation does not mean

Dependencies help identify which values remain needed and how discarded values can be reconstructed, but they are not a memory manager by themselves. The runtime must protect active uses and reclaim unreachable storage safely. No fixed memory bound follows if the application intentionally retains an unbounded sequence of results.

#boundary([Memory-safety ceiling], [DOC can make physical lifetime and cache residency unnecessary in ordinary application code while still requiring an explicit runtime mechanism. It prevents dangling use only when the realization satisfies protected publication, reconstruction, and reclamation obligations; it does not promise bounded storage for intentionally retained logical information.])

== Placement over arbitrary resources

@fig:placement distinguishes logical roles from the resources that carry them. A program does not name the machines used to execute it. The following set identifies the roles of storing a value or evaluating a definition:

$ L_G={upright("value")(s) | s in S} union {upright("eval")(d) | d in D}. $

Let $R_t$ be the resources available at physical time $t$. The bounded single-authority profile uses a partial placement and a generation map

$ pi_t:L_G arrow.r (R_t union {bot}), #h(1.5em) gamma_t:L_G arrow.r NN. $

A role may be temporarily unassigned during resource changes or recovery. This profile assumes one authority per role; replicas need additional policy. Storage and evaluation may share a resource or be separated without changing $G$, $nu$ or logical observations. Resources may be CPU cores, accelerators, machines or storage nodes.

#diagram(174pt, [
  #dpanel(8pt, 8pt, 188pt, 148pt, [Logical graph unchanged], stroke: accent)
  #dnode(22pt, 64pt, [$s_1$], w: 46pt, fill: greenfill, stroke: green)
  #dnode(82pt, 64pt, [$d_1$], w: 46pt)
  #dnode(142pt, 64pt, [$d_2$], w: 46pt)
  #darrow(68pt, 78pt, 82pt, 78pt)
  #darrow(128pt, 78pt, 142pt, 78pt)
  #dlabel(30pt, 111pt, [$G$, $nu$, and logical identities do not move], size: 7.6pt)

  #dpanel(222pt, 8pt, 236pt, 148pt, [Physical roles may move], stroke: warm)
  #dnode(234pt, 42pt, [resource A: $upright("value")(s_1)$], w: 98pt, size: 7.5pt)
  #dnode(348pt, 42pt, [resource B: $upright("eval")(d_1)$], w: 98pt, size: 7.5pt)
  #dnode(234pt, 83pt, [resource C joins], w: 98pt, fill: greenfill, stroke: green)
  #dnode(348pt, 83pt, [$upright("eval")(d_2)$ moves], w: 98pt, fill: bluefill, size: 7.7pt)
  #dnode(234pt, 124pt, [resource B fails or drains], w: 98pt, fill: warmfill, stroke: warm, size: 7.3pt)
  #dnode(348pt, 124pt, [generation changes], w: 98pt, size: 7.7pt)
  #darrow(332pt, 56pt, 348pt, 56pt)
  #darrow(332pt, 97pt, 348pt, 97pt)
  #darrow(332pt, 138pt, 348pt, 138pt)
  #dlabel(201pt, 62pt, [$pi_t$], size: 8.4pt, fill: ink)
  #darrow(196pt, 78pt, 222pt, 78pt)
], [Joining, reassignment, graceful drain, and bounded fail-stop recovery change physical placement, not logical identities or dependency meaning.]) <fig:placement>

=== Dependency transport and message admission

If a definition and a required value are on different resources, their dependency requires communication. The receiving resource must be able to establish the value's logical identity, epoch, role and generation, as well as its integrity. The transport representation and authentication mechanism are implementation choices.

Even reliable communication may be delayed, duplicated or reordered. Accept values only for the expected role and current generation. Older epochs are stale; identical duplicates for the same epoch are harmless; differing values for the same identity, role and epoch are a conflict. A derived result may publish only while its role token remains valid.

The transport contract specifies admission obligations for a realization that places premises and definitions on different resources. The current local CPU and GPU validation does not establish a production multi-host transport implementation.

=== Observing values without knowing their location

An observation names a logical state rather than a machine. The runtime may obtain its value locally, retrieve it remotely, or compute the required dependencies. Each path must return the same stable value; the result need not be stored on every machine.

=== Generation authority

Each assigned physical role $ell$ has a placement generation. Work captures a token $(ell,r,g)$ before execution. At physical time $t$, the token is admissible exactly when

$ pi_t(ell)=r #h(0.5em) upright("and") #h(0.5em) gamma_t(ell)=g. $

A result may publish only while its token is valid. Reassignment, drain or failure advances $gamma_t(ell)$ and may leave $pi_t(ell)$ undefined, preventing late work from the old resource from publishing. A generation must be tied to the role it identifies.

=== Changing resources without changing results

#definition([Placed-epoch conformance], [A physical execution of one finite logical epoch is conforming when: (1) transport copies immutable materializations tagged with source epoch, role, and placement generation but does not alter their logical values; (2) every non-discarded derived publication has a conclusion $d$ that is currently active and belongs to $R(A)$, equals $f_d$ applied to the committed logical pre-valuation of that source epoch, and carries a currently admissible role token; (3) join, reassignment, and graceful drain change only $pi_t$, $gamma_t$, and physical copies, never $G$, source facts, or logical definition authority; and (4) after finitely many placement changes, every required transport and active logical role eventually completes.]) <def:placed-conformance>

#theorem([Failure-free join/drain transparency], [Every conforming placed execution projects, after duplicate and stale physical events are discarded, to a valid sequence of finite frontier-subset transitions. Consequently, after source and placement quiescence, its observable values equal local stabilization.]) <thm:join-drain>

A currently admitted publication is either one legal singleton frontier transition or part of a commuting frontier batch: its conclusion is active and ready, it was evaluated from the committed logical pre-valuation of that source epoch, it publishes one distinct logical conclusion, and it cannot be admitted from obsolete authority. Join and drain change where later work occurs, not the logical transition being represented.

=== Bounded fail-stop reconstruction

#definition([Recoverable placed profile], [Source facts acknowledged as recoverable are durably committed by one declared authority. Pure derived materializations are reconstructible caches. After a finite fail-stop loss, the realization invalidates every lost role generation, assigns the roles to surviving or newly joined resources, restores authoritative source facts, marks every lost derived state and its transitive user region as repair obligations, and stabilizes again.]) <def:recoverable-placement>

#theorem([Finite fail-stop reconstruction], [For a finite acyclic pure DOC graph, if authoritative source facts survive and remain fixed during the final recovery interval, sufficient valid execution resources eventually remain or join, generation invalidation rejects late failed work, required transport and admitted evaluations eventually complete, and no further failure occurs during that interval, reconstruction reaches the same observable stable valuation as local evaluation from those source facts.]) <thm:fail-stop>

The replacement execution begins from the same sources as complete reevaluation. Every lost derived state and its transitive user region is active, so the recovery seed is repair-admissible even when a lost premise was previously used by a retained descendant. @thm:finite-stabilization gives termination and unique values; placement generations prevent obsolete candidates from replacing them. Checkpoints of expensive derived state may reduce work but are not required for correctness.

These are conditional recovery obligations, not a claim that the current local native execution profile implements a general distributed recovery service.

=== Locality and scaling

Dependencies identify which values may need communication and which computations can run independently. Placement may consider computation cost, data size, memory, latency, resource capacity and failures. Related work can stay close together; independent work can use different resources.

Adding resources enlarges $R_t$ while leaving application graph $G$ unchanged. A conforming realization may rebalance future definition roles over the enlarged resource set. Graceful removal requires stopping new assignments, invalidating obsolete generations and retiring protected uses; fail-stop removal additionally requires repair of lost derived values from surviving authoritative information. These are obligations for a placed realization, not a guarantee of live scaling by the current local native implementation.

#principle([Scaling without changing the program], [The programmer declares relationships and supplies access to resources. The realization decides how to distribute independent work. Adding resources need not change the logical graph, but communication, capacity and failure costs still matter.])

#boundary([Distribution boundary], [The conditional placed-realization profile covers finite joins, graceful drains, and bounded fail-stop reconstruction under surviving source authority, eventual resource availability, reliable eventual transport, generation admission, and a final quiescent interval. Network partitions, election, quorum, replica consistency, stale-read policy, Byzantine behavior, and irreversible external effects remain explicit distributed-system policy.])

== Distribution and application structure

DOC programs name logical states and definitions instead of machines, routes, topics, shards or worker counts. A distributed realization may choose how to transfer values, batch work or move computation while preserving those dependencies.

If a broker only notifies known dependents that a current value changed, the dependency graph already identifies those dependents. A realization can route values or repair notifications along these relationships. An equal intermediate result may stop further propagation.

#principle([Current-state propagation], [When communication serves only to maintain derived values, applications need not duplicate their dependency graph with producer, topic and subscription definitions. The realization routes the information needed for stable observations.])

This does not replace durable event logs. Replay, independent consumer offsets, audit history, buffering and exactly-once external actions require other semantics. A log or broker can still be used where those guarantees are needed.

One logical application graph can span multiple execution units without requiring every unit to become a separately programmed service. Explicit service boundaries remain useful for security, public interfaces, independent governance, isolation, failure policies and irreversible effects.

== Effects and external interaction

Nondeterministic inputs enter as source updates. Recoverable absence or failure can be represented by typed option or result values. Cancelled private work has no published effect; its obligation must remain valid or be handled by an explicitly admitted later interaction.

Irreversible interaction remains different. For file publication, payments, network commands, device control, or other externally visible actions, the canonical boundary is:

1. pure derivation of an intended effect value and stable idempotency identity;
2. explicit authorization and ordering policy;
3. durable recording of intent and attempt state where required;
4. external execution;
5. durable outcome recording and application-specific retry, deduplication, or reconciliation.

#boundary([External effects and exactly-once guarantees], [A crash after an external service accepts an action but before its outcome is recorded leaves the attempt uncertain. Retrying may duplicate the effect. Idempotency, reconciliation or explicit policy must resolve that uncertainty; dependencies alone cannot guarantee exactly-once execution or external atomicity.])

== Examples of the model

The following examples use the same finite repair rule with different value types, functions and effect boundaries.

=== Compiler - worked from source batch to observation

Suppose the logical states include source text $T$, compiler options $O$, a parsed declaration graph $P$, exported interface $I$, diagnostics $D_g$, optimized unit $U$, and generated object $B$. Definitions encode

```text
P  = parse(T)
I  = public_interface(P)
Dg = diagnose(P, O)
U  = optimize(P, O)
B  = generate(U)
```

An edit changes $T$ in a source update and adds its direct users to $A$. Initially, only `parse` may be ready. If `P` changes, `diagnose`, `public_interface` and `optimize` may run independently once their other inputs are settled.

If the exported interface $I$ is proven unchanged, code that depends only on that interface need not be rebuilt. Diagnostics and local optimized code may still change. Observing $B$ or $D_g$ requires stabilization of the whole graph or its requested dependency region. File writes, external tools and publication to other systems remain explicit effects.

The example shows how the same dependencies support selective recomputation, reuse, independent execution and stable results.

=== Build system

Source files, configuration, tool identities, build outputs and test results form states. Definitions describe pure transformations or the intention to perform an external action. A changed file marks its direct dependents for repair; an unchanged interface can prevent downstream rebuilding. Remote execution does not change these logical dependencies. Actual file publication and tool invocation require effect handling.

=== Maintained query

Records and query parameters are sources; filters, joins, aggregates and views are derived states. Updates trigger repair along dependencies. An unchanged aggregate can stop propagation. Specialized incremental operators and indexes can optimize local work. Transaction history, isolation and conflict policy remain separate database concerns.

=== Long-lived information workflow

Input facts, classifications, plans and reports become states. New information repairs only dependent results. Expensive independent analyses can run concurrently on available resources. Human approval, audit retention and nondeterministic tools remain explicit boundaries.

In each case DOC retains valid results, identifies the effects of an input change and finds independent work using the same dependency graph.

= Validation and measured performance <sec:validation>

== Runtime conformance

The model defines what implementations must preserve:

```text
model -> observable obligations -> runtime refinement
```

#definition([Finite interaction-trace conformance], [Let $eta$ be any finite admissible sequence of committed source batches, stable observations, and immutable graph-version commits beginning from $(G_0,Q_0)$. A physical realization $P$ conforms when

$ upright("Obs")_P(eta)=upright("Obs")_(upright("DOC"))(G_0,Q_0,eta). $

$eta$ is a mathematical test sequence, not retained application history and not a component of $G$ or $Q$. Internal schedules, materializations, cache states, reconstruction steps, placements, and reclamation events may differ.]) <def:trace-conformance>

The definition covers source updates, observations and graph replacement. Recurrent observations are ordinary observations of states indexed by their logical epoch. The sequence is only a way to compare behavior, not another component of the program.

=== Implementation evidence

Execution tests exercise the same observable semantics on CPU and supported physical GPU workloads, including independent work across resources. Execution choices must preserve the results, and a failed attempt must not expose incomplete results. The model does not prescribe a scheduler or a device-selection policy.

Tests cover compiler reproduction, typed inputs, repair and demand, numerical agreement, recurrence, graph replacement, resource failures and rejection of incomplete results. These tests cover bounded execution profiles, not every conditional realization contract or a production distributed system.

== Measured performance <sec:native-evidence>

The native realization is evaluated along three distinct dimensions: work avoided by dependency repair, execution time under different resource choices, and preservation of application behavior across those choices. The experiments below use DOC-emitted computations with independent numerical or replay checks. The timing comparisons are paired within each experiment; they do not equate different hosts, workload sizes or measurement boundaries.

=== Selective recomputation

A reduction graph with 2,048 input states and 4,095 derived states demonstrates how a retained valuation reduces repeated work. This experiment uses compiler-emitted definitions assembled into a finite graph. Updating only a few input values leaves most definitions outside the repair episode. The numbers count actual derived evaluations, not input writes or elapsed time.

#figure(
  table(
    columns: (1.7fr, 1.2fr, 1.4fr),
    table.header([*Changed inputs*], [*Derived evaluations*], [*Fewer evaluations*]),
    [Initial evaluation], [4,095], [—],
    [1], [12], [99.7%],
    [8], [23], [99.4%],
    [64], [132], [96.8%],
    [512], [1,007], [75.4%],
    [2,048], [4,038], [1.4%],
  ),
  caption: [Work selected during initial evaluation and subsequent input batches in the reduction graph. The last column is relative to complete evaluation of all 4,095 derived states.],
) <tab:native-repair>

For the one-input update only 12 of 4,095 definitions are evaluated, avoiding 99.7% of the evaluations in the cold baseline. This is a reduction in logical work, not an assertion of a proportional latency improvement. Equality cutoff can also stop propagation when a recomputed value is unchanged. Dense changes can approach the cost of full reevaluation.

=== Native CPU parallelism

The integrated prime-counting program evaluates forty overlapping, independently evaluated trial-division intervals of 25,000 candidates each and combines their counts through 39 reduction definitions. Its 119 states contain 79 derived definitions; the evaluated reduction has seven ready frontiers and yields 76,216. The program's numerical work is emitted by the native DOC compiler, and application definitions do not prescribe workers or synchronization.

#figure(
  table(
    columns: (1.1fr, 1.35fr, 1.15fr, 1.3fr),
    table.header([*Workers*], [*Mean time (ms)*], [*Speedup*], [*Efficiency*]),
    [1], [3151.59], [1.000$times$], [100.0%],
    [2], [1653.66], [1.906$times$], [95.3%],
    [3], [1213.66], [2.597$times$], [86.6%],
    [4], [935.75], [3.368$times$], [84.2%],
    [Auto (4)], [974.85], [3.233$times$], [80.8%],
  ),
  caption: [Integrated prime computation with one to four granted CPU workers, ten fresh executions per setting. Speedup is relative to one worker; efficiency divides speedup by the worker count.],
) <tab:native-prime>

Explicit four-worker execution achieves 3.368 times the serial throughput for fixed work, corresponding to 84.2% parallel efficiency. Automatic execution selects four workers and achieves 3.233 times speedup. A separate production experiment with two available CPU workers and ten repetitions per setting records median times of 2,083.876 ms (one worker), 1,196.414 ms (two workers), and 1,196.991 ms (automatic). Automatic selection thus achieves 1.741 times speedup and 87.0% efficiency in that environment, closely matching explicit two-worker execution. Means from the four-worker experiment and medians from the two-worker experiment are not combined.

Other large dependency graphs exercise different work densities. The reduction graph above and the following large-graph measurements use compiler-emitted numerical definitions assembled by a restricted experimental linker; they do not establish unrestricted monolithic compilation. Across 15 scenarios, 90 executions preserve the independently checked numerical results and evaluation counts.

#figure(
  table(
    columns: (1.9fr, 1.1fr, 1.1fr, 0.9fr),
    table.header([*Workload*], [*Serial (ms)*], [*Auto CPU (ms)*], [*Speedup*]),
    [Cold reduction], [3530.710], [912.320], [3.870$times$],
    [Reduction: 2,048 changes], [3511.245], [888.667], [3.951$times$],
    [Financial: 1,024 changes], [84.335], [25.720], [3.279$times$],
    [Dense inexpensive work], [72.046], [69.012], [1.044$times$],
    [Sorting: 512 changes], [5.012], [5.200], [0.964$times$],
    [Reduction: one change], [1.916], [1.927], [0.994$times$],
  ),
  caption: [Representative timings from the same partitioned-graph experiment. Each scenario and setting has three repetitions.],
) <tab:native-graphs>

The large reduction and financial graph benefit substantially from parallel execution. Dense inexpensive work, small sorting updates and sparse repair offer limited speedup or expose scheduling overhead. The number of actual workers is not specified for these particular timings, so no worker-efficiency percentage is assigned.

=== Comparative CPU evaluation

A separate CPU-only comparison uses HVM2 2.0.22 and Bend 0.2.38 against native DOC on the same runner with two granted affinity threads and two workers. Both generate native code. The integrated prime-counting workload evaluates forty shifted intervals and checks the exact count 76,216. Fresh-process medians are 24,990.120 ms for HVM2 and 1,207.203 ms for automatic DOC, a measured ratio of 20.70. All three HVM2 executions and nine DOC executions across worker settings passed the exact-count check. Source generation and compilation are excluded from these times. This is a workload- and implementation-specific comparison, not an asymptotic or language-wide advantage.

The recorded matrix contains 19 workload sizes and 198 successful processes (141 HVM2 and 57 DOC). Three repetitions per configuration were recorded. In that matrix the HVM2 median measures a fresh process, while the DOC median is process wall time amortized over repeated rounds. The arithmetic representations differ: HVM2 uses narrow integers and split arithmetic for exact modular and linear-congruential operations. Numerical checks use full vectors on smaller instances and all sorts, and two-limb checksums for larger instances and reductions. These do not constitute equal steady-state kernel timings or a controlled comparison of identical execution semantics. Peak resident memory is a per-process measure. DOC uses more resident memory on the smallest addition case shown, and negative scaling occurs in separate worker-count controls: the 262,144-member modular map records 82.696 ms with one DOC worker and 84.889 ms with two, a 0.974-fold speedup. The table gives representative recorded results, not newly reproduced experiments. No cross-runtime GPU performance comparison is claimed.

#block[
  #set text(size: 8.4pt)
  #set table(inset: 3pt)
  #figure(
    table(
      columns: (1.2fr, 1.15fr, 1fr, 1fr, 1.15fr, 1.15fr),
      table.header([*Workload*], [*Size*], [*HVM2 ms*], [*DOC ms*], [*HVM2 KiB*], [*DOC KiB*]),
    [Addition], [64], [6.143], [2.308], [2,484], [3,656],
    [Addition], [4,194,304], [4761.746], [326.120], [2,476,984], [190,580],
    [Polynomial], [65,536], [137.120], [8.323], [52,780], [6,252],
    [Modular map], [262,144], [7548.504], [118.106], [3,948,416], [21,432],
    [Sort], [65,536], [5340.957], [753.185], [2,609,718], [9,388],
    [Reduction], [65,536], [86.112], [7.005], [36,148], [5,940],
    ),
    caption: [Representative CPU comparison: HVM2 fresh-process median and DOC amortized process time per round (ms), with peak resident memory in KiB. These are different timing boundaries.],
  ) <tab:cpu-comparison>
]

=== Physical CPU and GPU execution

The physical experiment uses four available CPU workers and one selected NVIDIA Tesla T4. Addition and polynomial evaluation operate on runtime-sized integer families; the modular map performs 32 sequential modular steps within each independent member. Staged sorting and reduction use dependent stages of independent operations. Each configuration has three fresh processes. Warm epoch or epoch-sum medians include input ingress, evaluation and publication, but exclude initial rounds, device startup, independent numerical checking and separately measured host orchestration for staged algorithms. Automatic CPU uses available CPU workers; automatic backend can select eligible GPU work. A selected GPU does not imply that both device types execute every operation.

#block[
  #set text(size: 8.4pt)
  #set table(inset: 3pt)
  #figure(
    table(
      columns: (1.1fr, 0.95fr, 1fr, 1fr, 1fr, 1fr, 0.8fr),
      table.header([*Workload*], [*Lanes*], [*CPU 1*], [*Auto CPU*], [*GPU*], [*Auto*], [*Speedup*]),
      [Addition], [64], [0.00368], [0.13895], [0.21324], [0.21265], [0.017$times$],
      [Addition], [1,048,576], [41.66639], [33.40959], [36.03025], [36.97335], [1.13$times$],
      [Addition], [4,194,304], [235.52232], [190.95026], [229.16563], [226.49314], [1.04$times$],
      [Polynomial], [65,536], [4.79097], [3.16040], [1.69324], [1.62024], [2.96$times$],
      [Polynomial], [1,048,576], [83.49648], [52.04590], [28.26764], [28.46458], [2.93$times$],
      [Polynomial], [4,194,304], [382.01030], [249.54002], [194.51110], [197.44213], [1.93$times$],
      [Modular map], [262,144], [113.47645], [65.97702], [7.80232], [7.54800], [15.03$times$],
      [Sort], [65,536], [934.97618], [578.18701], [391.68411], [393.16476], [2.38$times$],
      [Reduction], [65,536], [3.91482], [4.29413], [5.83556], [4.39542], [0.89$times$],
    ),
    caption: [Physical Tesla T4 warm median times in milliseconds. Speedup compares automatic backend with one CPU worker. All entries are from one measurement campaign.],
  ) <tab:native-physical>
]

The 262,144-member modular map achieves 15.03 times speedup relative to one CPU worker and 8.74 times speedup relative to automatic CPU execution. A separate measurement campaign with the same computational implementation records 13.23 times automatic-backend speedup on that workload (102.50870 ms versus 7.74803 ms), and 2.30 times on the 65,536-member staged sort (932.42641 ms versus 405.17531 ms). Each campaign covers 19 workload sizes, 399 processes, 1,827 numerical observations, 114 physical device sessions and 4,374 physical scaling dispatches. The warm sample counts per setting are 15 for families, 12 for the modular map, and three for staged sorting or reduction. The largest admitted family has 4,194,304 logical members. Dispatch geometry is chosen from the available device limits: 65,535 workgroups of 64 invocations with grid-stride coverage. Logical members are not simultaneous hardware threads.

Increasing polynomial extent from 64 to 4,096 members increases measured end-to-end throughput by 40.26 times and dispatch-wall throughput by 47.65 times in the physical experiment summarized above. Relative to proportional 64-fold throughput growth, these are 62.9% and 74.5% scaling efficiency. This measures throughput scaling, not hardware occupancy or CPU-core efficiency. An additional physical family experiment covers 14,960 epoch observations and 6,120 dispatches across 11 extents from 1 to 4,096; it also exposes the overhead of accelerating cheap additions.

These observations show the benefit of coarse independent work and the limits of automatic placement. Small additions and staged reductions can be slower than serial CPU execution. Device initialization and transfers impose additional costs on short-lived programs.

=== Stateful application execution and resource lifetime

Two small DOC-authored games exercise changing state across epochs, movement, collision, scoring, entity creation and removal, and automatic placement of eligible independent computations. Separate graphics checks of the 3D application exercise DOC-generated vertex and fragment computations, physical offscreen rendering and depth and lighting checks; these are distinct from compute scheduling. The CPU-only and automatic modes use the same application definitions and yield matching typed replay observations.

#figure(
  table(
    columns: (2.05fr, 1fr, 1fr),
    table.header([*Measurement*], [*2D game*], [*3D game*]),
    [Verified replay epochs], [16], [17],
    [GPU-computed logical members], [876], [878],
    [Concurrent CPU/GPU frontiers], [5], [5],
    [Physical compute dispatches], [11], [11],
    [CPU replay (ms)], [7.086], [7.655],
    [Automatic replay (ms)], [492.304], [432.970],
    [Device opening (ms)], [383.996], [333.876],
    [Warm dispatch (ms)], [0.211], [0.220],
    [CPU/GPU replay agreement], [Pass], [Pass],
    [Failed-epoch rollback], [Pass], [Pass],
  ),
  caption: [Native game replays on physical Tesla T4 hardware. Replay and device-open values are fresh-process medians; warm dispatch values are medians of the process dispatch medians. These are compute/replay measurements, not frame-rate or isolated kernel measurements.],
) <tab:native-games>

Independent CPU and GPU work executes concurrently within the same ready frontier without application-authored placement instructions. For these small applications, the full automatic replay is slower because startup and dispatch costs dominate. Injected failure rejects an incomplete successor epoch rather than publishing a partially computed game state.

Resource tests additionally exercise million-element inputs, bounded allocation, allocation failures at 66 update and 33 snapshot ordinals, 128 graph replacements with stalled readers, device loss and completion-based retirement. The tested ownership paths finish with zero live owned regions; this is a bounded lifecycle result rather than a universal memory-use or safety guarantee. In a separate physical polynomial experiment with 4,194,304 members, the measured peak owned-region bytes are 167,772,400 for one CPU worker and 134,217,920 for automatic backend selection. Median process peak resident memory is respectively 176,968 and 507,852 KiB: the automatic process uses more resident memory despite lower peak owned-region bytes. Resident memory includes provider overhead and does not measure device memory.

The measured advantages concern dependency-local repair, resource-independent authorship and available parallel work. No experiment establishes universally profitable placement, optimal scheduling, multi-device scaling or distributed throughput.

= Limitations

1. *Finite acyclic theorem.* The central theorem covers finite acyclic programs. Versioned recurrence supplies temporal repetition and ordinary partial computation; finite generated versions require a terminating admitted generator and a well-formed candidate. Same-epoch cyclic equations require separately stated order, convergence, and observation semantics.
2. *Equality and function contracts.* Sound cutoff, total deterministic definitions, stable-name compatibility, and semantic keys are supplied by a compiler, builder, or application contract; the runtime cannot decide arbitrary function equivalence.
3. *Policy-dependent physical behavior.* The execution contracts of @sec:execution-contracts leave physical and external-effect policies explicit. Retention, compaction, checkpoints and quotas are also not determined by the logical kernel.
4. *No universal memory or performance bound.* Logically rooted recurrence or audit history may grow without bound. Direct or specialized incremental execution may outperform the generic runtime, especially for dense or fine-grained work.
5. *Evidence limits.* The finite metatheory is not proof-assistant mechanized. Native testing is bounded. Physical measurements cover small local CPU counts and one selected accelerator; they do not establish many-core, multi-accelerator or multi-host scaling. Conditional transport and recovery contracts are not a claim of production distributed execution.

= Related work <sec:related-work>

Dependency-oriented evaluation has several established lineages. Kahn process networks provide deterministic semantics for communicating processes @kahn1974. Attribute grammars attach semantic values to syntactic structure and expose dependency relations; Knuth established the framework @knuth1968 @knuth1971correction, and Demers, Reps, and Teitelbaum studied incremental reevaluation for syntax-directed editors @demers1981. INC is an early language explicitly designed for incremental computations @yellin1991. These works establish that dependency structure and incremental maintenance are not new ingredients of DOC.

The closest comparison is self-adjusting computation. Acar's model represents computations with dynamic dependence graphs and uses change propagation to adjust them after external changes @acar2005. Parallel self-adjusting computation develops additional machinery and work/span analysis for parallel change propagation @anderson2021. Adapton combines incremental computation with demand and introduces a demanded computation graph plus an explicit observer boundary @hammer2014adapton. DOC makes a different representational choice: the graph of logical state identities and definitions is declared as the persistent program for one graph version, while the transient repair state is represented separately by $A$; the finite repair relation then acts only on dependency-minimal active definitions. This is a distinction in factorization and proof boundary, not a claim that change propagation, memoization, demand, or parallel dependency processing originated here. The conditional generation construction in @sec:dynamic-generation preserves that boundary: it builds a next finite version from a settled snapshot, rather than asserting a general algorithm for discovering an execution's implicit dependencies.

Build systems provide another close comparison because they preserve results across repeated changes. *Build Systems à la Carte* factors build systems into tasks plus scheduling and rebuilding components and systematically compares static and dynamic dependency strategies @mokhov2020. DOC instead fixes a language-neutral state/definition representation for the finite theorem and derives its ready relation from the current active set. A build engine could implement DOC's finite kernel, but DOC does not replace build-specific questions such as dependency discovery, command execution, artifact hashing, or failure policy.

Incremental dataflow systems occupy a richer iteration/distribution point in the design space. Differential dataflow associates state and updates with partially ordered logical versions and retains indexed differences to support incremental iterative computation @mcsherry2013. Naiad's timely dataflow is a distributed cyclic dataflow model with logical timestamps and progress coordination @murray2013. DOC deliberately does not place those mechanisms in its finite acyclic kernel; recurrence is expressed by forward-linked finite epochs, while placement and transport are realization contracts. This choice simplifies the finite theorem but gives up the native cyclic/timestamp semantics supplied by those dataflow systems.

Recent work develops stronger incrementalization within particular computational representations. Incremental type-checking based on scope graphs derives reuse for name resolution and type-checking rather than requiring handwritten invalidation machinery @zwaan2022. DeCo develops a generic-data-type calculus for automatic incrementalization with a mechanized soundness argument @bohler2026. These are not interchangeable with DOC: its local definitions are opaque total transformations, so it repairs a selected definition as a unit, unless the compiler or programmer exposes a boundary-equivalent expansion. DOC proves schedule independence of repair over the declared state graph, not the correctness of a general automatic delta transformation. It has no mechanized proof or comparable type-checking evaluation.

DBSP uses a stream language and incrementalization of its primitive operations to derive incremental view maintenance for rich query languages @budiu2025. DOC instead retains values of named states and may recompute a whole local definition, propagating an obligation only when the result is not proven equal. This is a different granularity and proof boundary; it does not establish equal asymptotic work or superior query throughput.

Heterogeneous task runtimes provide a relevant systems comparison. Specx executes task graphs across CPU and GPU resources and integrates distributed communication into the graph @cardosi2025. DOC instead derives ready work from repair obligations in a persistent logical-state graph. A physical runtime can map that work to tasks, but the semantic rule is independent of placement. The present native experiments exercise local resources only; no comparison with Specx or demonstration of multi-host throughput is reported.

@tab:related-comparison makes the technical comparison explicit. The “DOC distinction” column should be read as a representational difference relevant to the finite proofs, not as an assertion that another system cannot emulate the behavior.

#block[
  #set text(size: 7.75pt)
  #set table(inset: 2.5pt)
  #figure(
    table(
      columns: (0.95fr, 1.45fr, 1.45fr, 1.55fr),
      table.header([*Approach*], [*Primary representation*], [*Repair / execution mechanism*], [*DOC distinction used here*]),
      [Self-adjusting computation @acar2005], [Dynamic dependence graph of an execution; dependence tracking is part of the self-adjusting mechanism.], [Change propagation adjusts computation and dependence structure after external change.], [One declared logical-state graph is fixed within a graph version; repair obligations are the separate set $A$, and the theorem ranges over frontier-subset schedules.],
      [Adapton @hammer2014adapton], [Demanded computation graph with explicit observer/inner-computation separation.], [Demand-driven incremental recomputation and reuse.], [Demand is a restriction of the same finite state graph; the proved whole-graph kernel does not require demand nodes or an observer calculus.],
      [Build Systems à la Carte @mokhov2020], [Keys/tasks plus parameterized scheduler and rebuilder; dependencies may be obtained by different strategies.], [Build-specific scheduling/rebuilding decides which tasks execute and whether results are current.], [DOC fixes one state/definition semantics and one repair relation; command effects and dependency discovery remain outside the pure theorem.],
      [Differential dataflow @mcsherry2013], [Collections of differences indexed by partially ordered logical versions.], [Incremental operators reuse updates across versions and nested iteration.], [Finite DOC has one retained valuation plus active set for the current epoch; recurrence is an additional forward-epoch construction rather than a partial-order timestamp algebra.],
      [Naiad / timely dataflow @murray2013], [Distributed cyclic dataflow with logical timestamps and progress tracking.], [Data-parallel cyclic execution with coordination based on timestamp progress.], [DOC's finite theorem is acyclic; transport, placement, and fail-stop reconstruction are separated as conditional realization contracts.],
      [DeCo @bohler2026], [Typed generic data and change structures.], [Automatic incrementalization of functions.], [Opaque total local definitions repaired as units; expansion and frontier scheduling are separate.],
      [DBSP @budiu2025], [Stream operations and delta programs.], [Automatic incremental view maintenance.], [Retained logical values and equality cutoff rather than a general delta query calculus.],
      [Specx @cardosi2025], [Task graph and resource/communication dependencies.], [Heterogeneous task scheduling.], [Logical repair graph independent of task placement; local physical evidence only.],
    ),
    caption: [Focused comparison with the closest incremental and dataflow models. The table identifies which representation or repair boundary differs from DOC's finite kernel.],
  ) <tab:related-comparison>
]

The experiments in @sec:validation test bounded behavior and a workload-specific CPU comparison, not superiority over specialized incremental systems.

= Conclusion

DOC makes dependencies, retained values and work that may need repair explicit. The finite model is

$ G=(S,Delta), #h(2em) Q=(nu,A). $

The graph defines inputs and their computed results. A source update marks direct dependents for repair. Ready definitions can run independently, reading the same settled values before publishing changed results together. Proven-equal results stop propagation along their own outgoing dependencies. The same rule supports initial evaluation, selective recomputation, reuse and implicit parallelism.

Recurrence, graph generation, changing graphs and physical execution extend the finite rule under additional assumptions. Memory management, communication, authority, recovery and external effects remain explicit contracts.

The programmer describes relationships; the runtime determines how to execute the independent work they expose. This supports autonomous parallelism without promising universal acceleration or treating distributed-system guarantees as consequences of dependency alone.

#set heading(numbering: none)

= Appendix A. Compact formal summary <app:formal>

== A.1 Program

$ G=(S,Delta) $

where $S$ is the finite typed state family and $Delta$ is the partial definition map. The domains, cutoff predicates, local transformations, source batches, and induced graph satisfy the standing finite-kernel assumptions in @sec:assumptions.

== A.2 Configuration

$ Q=(nu,A), #h(1em) A subset.eq upright("dom")(Delta). $

$nu$ is the persistent pointwise-typed logical valuation. $bot$ denotes unmaterialized state, not application-level absence, and may occur only at an active derived state in a repair-admissible configuration. Physical residency is not represented in $Q$. $A$ is the transient repair-obligation set for one stabilization episode; it is not an assertion that every retained active value is unequal.

== A.3 Satisfaction

For $Delta(d)=(P_d,f_d)$, write $upright("Sat")_nu(d)$ when all premises are materialized and

$ nu(d)=f_d(nu(P_d)). $

== A.4 Repair admissibility

$ upright("Adm")(nu,A) equiv (forall s in S_(upright("src")): nu(s) != bot) #h(0.4em) and #h(0.4em)
(forall d in D-A: upright("Sat")_nu(d)). $

=== A.4.1 Ready frontier

$ R(A)={d in A | exists.not e in A: e prec d}. $

=== A.4.2 Initialization

For a total typed source environment $I$,

$ nu_0(s)=cases(I(s) & s in S_(upright("src")), bot & s in D), #h(1em) A_0=D. $

== A.5 Source batch

For a validated finite typed partial function $U_b$ over sources, let

$ X={s in upright("dom")(U_b) | upright("same")_s #h(0.08em) (U_b(s),nu(s)) = upright("false")}, $

$ nu_0=nu[s arrow.r.bar U_b(s) #h(0.2em) upright("for") #h(0.2em) s in X], #h(1em)
A_0=A union union_(s in X) upright("users")(s). $

== A.6 Transition

Choose $emptyset != F subset.eq R(A)$. Evaluate $v_d=f_d(nu(P_d))$ privately for every $d in F$ from the same pre-state. Let

$ C_F={d in F | nu(d)=bot} union
  {d in F | nu(d) != bot #h(0.3em) upright("and") #h(0.3em) upright("same")_d #h(0.08em) (v_d,nu(d)) = upright("false")}. $

Then

$ nu' = nu[d arrow.r.bar v_d #h(0.3em) upright("for") #h(0.3em) d in C_F], $

$ A' = (A-F) union union_(d in C_F) upright("users")(d), $

$ (nu,A) arrow.r (nu',A'). $

== A.7 Stable observation

A requested state is observable after the whole graph has stabilized. A demand-restricted realization applies the same rule to the requested state's ancestor-closed induced subprogram with materialized boundary sources.

=== A.7.1 Versioned recurrence extension

For one acyclic epoch template $G^E$, a typed partial function $K:S_(upright("src"))^E arrow.r S^E$ maps each carried next-epoch source to at most one previous-epoch origin. Each carried value must inhabit the declared domain of its next-epoch source, and every uncarried source receives an explicit epoch-local fact or declared fixed default. Demanding epoch $n$ materializes and stabilizes only epochs $0$ through $n$. A retention root set determines which completed epoch materializations remain observable.

== A.8 Immutable graph-version extension

A successful commit $G_k arrow.r G_(k+1)$ privately validates and stabilizes a repair-admissible candidate. Direct reuse requires the same stable name, authority role, declared value domain, and semantic equality. A retained derived value additionally requires an equivalence-bearing semantic key, identical ordered premise identities, and every premise to be compatibly retained and unaffected. Domain changes, new states, source/derived authority changes, and descendants of affected premises are repaired before atomic generation advance. Results captured under an older or different runtime's graph-generation token cannot publish into the new version.

=== A.8.1 Conditional input-dependent generation

For a fixed settled input $x$, $Phi(x)=(G_x,sigma_x)$ constructs a finite well-formed candidate and typed source environment. Validate the candidate and initialize all derived states or seed only compatible justified materializations, treating changed source facts as explicit candidate assignments. By @thm:generated-version, stable observations equal complete reevaluation of the admitted candidate; only successful current-generation stabilization commits. This is not an additional frontier transition or unrestricted graph rewrite.

== A.9 Recoverable placement profile

A non-discarded derived candidate is admissible only when its conclusion is currently active and in $R(A)$, it was evaluated from the committed logical pre-valuation of its source epoch, and its expected role and placement generation remain current. Finite join, graceful drain, and fail-stop reconstruction preserve logical observations when authoritative source facts survive and remain fixed during the final recovery interval, sufficient resources eventually become available, required transport and admitted evaluations eventually complete, and that interval is free of further failures.

== A.10 Realization conformance

For every finite admissible interaction sequence $eta$,

$ upright("Obs")_P(eta)=upright("Obs")_(upright("DOC"))(G_0,Q_0,eta). $

The sequence is a meta-level conformance test, not stored history or logical configuration.

= Appendix B. Terminology <app:terminology>

@tab:terminology summarizes the technical terms used throughout the model.

#set text(size: 8.65pt)
#set table(inset: 2.8pt)
#figure(
  table(
  columns: (1.25fr, 3fr),
  table.header([*Term*], [*Meaning*]),
  [State], [Stable logical identity with a typed value domain.],
  [Source], [State without a local definition; receives environmental assignments.],
  [Derived state], [State in the domain of $Delta$.],
  [Definition], [Ordered premises and one local transformation whose conclusion is the map key.],
  [Valuation], [Current optional value at every logical state.],
  [Active set], [Temporary set of derived states that may need recomputation.],
  [Ready frontier], [Active definitions with no active dependency ancestor; independent work ready to run.],
  [Repair-admissible], [All sources are materialized and every inactive derived state is materialized and locally satisfied.],
  [Stabilization], [A maximal sequence of valid frontier-subset transitions from a repair-admissible seed; the theorem establishes a unique stable result.],
  [Cutoff predicate], [A decidable sound test that may prove two values equal; always-false is valid and causes conservative propagation.],
  [Expansion], [Splitting a definition into a finite subgraph with the same result for every valid boundary input.],
  [Logical availability], [A value remains obtainable when required, either directly or by reconstructing it from authoritative information.],
  [Physical residency], [Whether a complete representation is currently stored; not a component of $Q$.],
  [Placement generation], [Physical authority token changed by reassignment or drain; not a logical value revision.],
),
  caption: [Terminology used throughout the model.],
) <tab:terminology>

#set text(size: 10.2pt)
#set table(inset: 5.5pt)


= Appendix C. A finite typed expression instance <app:typed-instance>

This appendix gives a concrete example of the local transformations defined in @def:local-definition. It uses a small pure expression language to illustrate typing and evaluation without changing the DOC model or prescribing a complete programming language.

== C.1 Syntax, typing, and evaluation

Let the types be $T in {upright("Int"), upright("Bool")}$, interpreted as the mathematical integers and the two Boolean values. The finite expression grammar is:

```text
T ::= Int | Bool
e ::= n | true | false | x
    | add(e,e) | sub(e,e) | mul(e,e)
    | eq(e,e) | if(e,e,e)
```

Here `n` is an integer literal and `x` names a premise variable. A finite context $Gamma$ maps distinct premise-variable names to types. In a local definition with ordered premise sequence $P_d=(s_1,dots.h,s_k)$, let distinct formal names $x_1,dots.h,x_k$ have the types of the corresponding premise domains; these names denote argument positions, even when the same state occurs at multiple positions. A typed environment $rho$ assigns a value in the declared domain to every variable of $Gamma$. The judgment `Gamma |- e : T` means that expression `e` has type `T` under that context.

#figure(
  table(
    columns: (1.0fr, 2.5fr, 1.35fr),
    table.header([*Expression*], [*Typing premises in the same context*], [*Result type*]),
    [Integer literal], [The literal denotes a mathematical integer.], [`Int`],
    [Boolean literal], [The literal is `true` or `false`.], [`Bool`],
    [Variable `x`], [`Gamma(x) = T`.], [`T`],
    [`add`, `sub`, `mul`], [Both operands have type `Int`.], [`Int`],
    [`eq`], [Both operands have the same type `T`.], [`Bool`],
    [`if(g,a,b)`], [`g : Bool`; `a : T` and `b : T`.], [`T`],
  ),
  caption: [Syntax-directed typing rules for the illustrative finite expression instance. Each operand judgment uses the same premise context.],
) <tab:expression-typing>

The evaluation judgment `rho |- e ⇓ v` means that `e` evaluates to `v` in the typed premise environment. Its rules are structural: literals evaluate to themselves; a variable evaluates to its assigned value; the arithmetic operators evaluate both operands and apply ordinary integer addition, subtraction or multiplication; equality evaluates both operands and returns their semantic equality in the common type. A conditional evaluates its guard and then only the selected branch, returning that branch's value. Both branches must be well typed, even though only one is evaluated. No rule reads an undeclared variable, changes a premise or performs an external effect.

#lemma([Expression totality and type safety], [If `Gamma |- e : T` and $rho$ supplies a value of the declared type for every variable of $Gamma$, evaluation terminates with exactly one value of type `T`.]) <lem:expression-safety>

#proof([
Proceed by structural induction on the finite expression. Literals and variables have unique values in their declared domains by construction. For an arithmetic expression, both proper subexpressions terminate uniquely with integer values by the induction hypotheses; mathematical integer arithmetic is total, deterministic and closed. For equality, the hypotheses give two unique values in the same domain and semantic equality returns one Boolean. For a conditional, the guard terminates with exactly one Boolean; the selected proper subexpression terminates uniquely with the common branch type by induction. These cases exhaust the grammar. Purity follows from the rules, which only inspect the supplied environment and construct values.
])

The proof uses mathematical integers, not unchecked machine arithmetic. Fixed-width arithmetic may reject an out-of-range result. An implementation must admit operations proved total on its domain, represent failure as an explicit typed result, or reject the failed private attempt without publication. Machine exceptions are outside @lem:expression-safety. The expression fragment has no recursion, general iteration, hidden state or effects.

== C.2 Embedding in the finite DOC kernel

For each derived state, bind its ordered premise values to the formal variables of its well-typed expression and use the unique evaluated value as $f_d$. Require the expression's result type to agree with $V_d$. Sources have explicitly assigned typed values; every referenced state must exist; the induced declared dependency graph must be finite and acyclic. Even a premise used only in one branch remains a declared premise. A change of selected branch is not a graph-version change.

#corollary([Finite expression-instance agreement], [For an admitted graph of these definitions, every maximal legal repair schedule from a repair-admissible seed terminates at the same stable valuation as complete expression evaluation in topological order.]) <cor:expression-instance>

#proof([
By @lem:expression-safety each well-typed local expression denotes a pure total deterministic transformation of its ordered premise tuple. These functions and the admitted graph satisfy @sec:assumptions. Apply @thm:finite-stabilization directly; no additional frontier rule or language-specific scheduler is required.
])

The running example in @sec:core is an instance of this expression fragment. After the equal-sum update described there, a later update to `b=2` changes `sum` to 6 and activates `doubled`, which becomes 12. The existing source-batch and frontier relation suffices.

== C.3 Conditional finite-family elaboration

The finite input-dependent generation construction in @sec:dynamic-generation also admits this expression instance. Separately extend the value domains to finite ordered sequences `Seq(T)`. Let a settled snapshot contain `items : Seq(U)` with finite admitted length `n` and fixed typed premises in $Gamma$. A member expression `e` with typing judgment `Gamma, y : U |- e : T` determines a pointwise result sequence of type `Seq(T)`.

For that admitted snapshot, elaborate into typed element facts obtained from that snapshot, distinct fresh internal member-result identities indexed by position, one local definition per member using the element and fixed premises, and a pure total collector reading member results in index order. The element facts are not independent environmental inputs: admission binds them to the corresponding elements of the declared boundary collection. Equivalently, for a fixed extent use a sequence domain of exactly that length and total element projections from the boundary collection. A zero-length family has a collector with no member premises and returns the empty sequence. Member evaluation is total by @lem:expression-safety, and the collector yields precisely the pointwise result, independent of evaluation order. The elaboration is finite and acyclic and has the same boundary value as the pointwise transformation. In the fixed-length projection representation this is boundary equivalence for every typed boundary tuple of that length, as required by @thm:expansion. For the admitted snapshot representation, agreement is conditional on the bound element facts and follows from @thm:generated-version and @thm:finite-stabilization. Neither argument identifies a fixed graph with all possible collection lengths.

When input changes, a new candidate follows @def:dynamic-generation. Fresh member identities must be unique within a version; reuse between versions requires @def:graph-commit, not just equal indices. The construction does not guarantee arbitrary recursive generation, per-member caching, unbounded storage or general effect semantics.


#heading(level: 1, numbering: none, outlined: true)[Source code]

Source code: #link("https://github.com/everhush/DOC")[github.com/everhush/DOC].

#bibliography("references.bib", title: [References], style: "ieee")

#heading(level: 1, numbering: none)[Declarations]

*Funding.* This research received no specific grant.

*Competing interests.* The author declares no competing interests.

*Author contributions.* Rituraj Basak is the sole author and is responsible for the research and manuscript.

*Data availability.* The article reports the aggregate measurements used in its analysis. Implementation and benchmark programs are maintained in the DOC repository. Raw samples from earlier experiments are not deposited as a publicly available dataset.

*AI assistance.* Generative AI tools assisted with drafting and editing the manuscript, software development and analysis of recorded computational evidence. The author is responsible for the final content, research claims and submission.

