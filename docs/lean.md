---
type: Concept
description: ""
---

The **Curry–Howard–Lambek correspondence** (often called the **computational trinitarianism** or the **propositions-as-types-as-objects** correspondence) is a remarkable structural isomorphism linking three seemingly separate fields: **intuitionistic logic**, **typed lambda calculus (programming)**, and **category theory**.

It shows that these three domains are not merely analogous—they are mathematically the exact same structure written in three different notations.

---

### The Three-Way Dictionary

In its classic form, the correspondence links **intuitionistic propositional logic** (specifically the $\{\top, \land, \to\}$ fragment), the **simply typed lambda calculus**, and **Cartesian Closed Categories (CCCs)**:

| Logic (Proof Theory) | Type Theory / Programming | Category Theory (CCCs) |
| --- | --- | --- |
| **Proposition** $A$ | **Type** `A` | **Object** $A$ |
| **Proof** of $A$ | **Program / Term** $t : A$ | **Morphism** $1 \to A$ (global element) |
| **Implication** $A \to B$ | **Function type** `A → B` | **Exponential object** $B^A$ |
| **Proof of** $A \to B$ | **Function / Lambda** $\lambda x:A.\, e$ | **Morphism** $f : A \to B$ |
| **Conjunction** $A \land B$ | **Product / Pair type** `A × B` | **Binary product** $A \times B$ |
| **Truth** $\top$ | **Unit type** `Unit` | **Terminal object** $1$ |
| **Disjunction** $A \lor B$ | **Sum / Either type** `A ⊕ B` | **Coproduct** $A + B$ |
| **Falsity** $\bot$ | **Empty type** `Empty` | **Initial object** $0$ |
| **Modus ponens** ($A \to B, A \vdash B$) | **Function application** `f a` | **Evaluation morphism** $\text{ev}: B^A \times A \to B$ |
| **Hypothetical proof** ($A \vdash B$) | **Open term** with variable $x : A$ | **Morphism** $A \to B$ |
| **Proof normalization** (cut elimination) | **Program evaluation** ($\beta$-reduction) | **Commuting diagrams / equality of morphisms** |

*(When you add **sum types** $A \lor B$ and **falsity** $\bot$, the category becomes a **bicartesian closed category**.)*

---

### How Each Pair Works

1. **Curry–Howard (Logic $\leftrightarrow$ Programming):**
* Originally observed by Haskell Curry and William Alvin Howard.
* **Propositions as types:** A theorem statement is a type signature.
* **Proofs as programs:** Writing a proof is writing a term that type-checks against that signature.
* **Simplification as evaluation:** Removing redundant detours in a proof (cut elimination) is literally running the program ($\beta$-reduction).
* *In Lean 4:* This is why `theorem` and `def` are essentially the same construct under the hood, and why `Prop` behaves like a specialized universe of types.


2. **Curry–Lambek (Programming $\leftrightarrow$ Category Theory):**
* Developed by Joachim Lambek.
* Any simply typed lambda calculus generates a free **Cartesian Closed Category** (the syntactic category of types and terms modulo $\beta\eta$-equivalence).
* Conversely, any Cartesian Closed Category has an **internal language**—which is a simply typed lambda calculus.


3. **Howard–Lambek (Logic $\leftrightarrow$ Category Theory):**
* Logical deduction rules become universal properties in a category.
* For example, the equivalence between deriving $B$ from $A \land C$ and deriving $C \to B$ from $A$ (currying) is literally the **tensor–hom adjunction** in a CCC:

$$\text{Hom}(A \times C, B) \cong \text{Hom}(A, B^C)$$





---

### Going Deeper: Dependent Types & Lean

The classic Curry–Howard–Lambek correspondence extends directly to the **dependent type theory** used in Lean 4:

* **Universal quantifier** ($\forall x : A.\, B(x)$) $\leftrightarrow$ **Dependent function type** (`(x : A) → B x`, or $\Pi$-type) $\leftrightarrow$ **Right adjoint to pullback** ($\Pi_f$).
* **Existential quantifier** ($\exists x : A.\, B(x)$) $\leftrightarrow$ **Dependent pair type** (`(x : A) × B x`, or $\Sigma$-type) $\leftrightarrow$ **Left adjoint to pullback** ($\Sigma_f$).
* **Equality** ($a = b$) $\leftrightarrow$ **Identity type** (`Eq a b`) $\leftrightarrow$ **Path spaces / diagonal objects** (the starting point of Homotopy Type Theory, where categories generalize to $\infty$-groupoids).

The practical takeaway for working in Lean is that when you write a proof, you are simultaneously constructing a term in a typed functional language and building a morphism in a structured category. Would you like to see a concrete Lean 4 example illustrating how proof simplification matches $\beta$-reduction, or explore how this extends to monads and adjunctions?

### 1. Proof Simplification = $\beta$-Reduction in Lean 4

In the Curry–Howard–Lambek correspondence, proving a theorem with a detour (proving a lemma or implication and immediately applying it) is literally constructing a $\lambda$-term applied to an argument: $(\lambda x.\, b)\, a$. Simplifying the proof is just **$\beta$-reduction** ($b[x := a]$).

Here is a concrete Lean 4 example proving $P \to Q \to P$:

```lean
-- 1. A direct proof (normal form / already simplified)
theorem direct_proof {P Q : Prop} (hp : P) (hq : Q) : P :=
  hp

-- 2. A proof with an unnecessary detour (introducing a lambda and immediately applying it)
theorem detour_proof {P Q : Prop} (hp : P) (hq : Q) : P :=
  (fun (h : P ∧ Q) => h.left) ⟨hp, hq⟩

-- In Lean's kernel, `detour_proof` reduces directly to `direct_proof` via β- and ι-reduction.
-- We can ask Lean to verify they are definitionally equal:
example {P Q : Prop} (hp : P) (hq : Q) :
    detour_proof hp hq = direct_proof hp hq :=
  rfl

```

You can also watch the reduction happen directly with `#reduce`:

```lean
-- A simple function application (λ x => x + 1) 5
#reduce (fun x : Nat => x + 1) 5
-- Output: 6

```

In tactic mode, every time you use `have h := ...` and immediately pass `h` to `exact`, you are introducing a **cut** (a $\beta$-redex) in the proof term. In Lean's kernel, proof irrelevance collapses proofs of `Prop` anyway, so the real payoff shows up with `Type` (where `def` and `theorem` share the exact same reduction rules in the kernel).

---

### 2. Extending to Adjunctions & Monads

When you move from Cartesian Closed Categories (CCCs) to richer categorical structures, the correspondence gives you **monads**—one of the most heavily used patterns in Lean 4 (`IO`, `Option`, `Except`, `MetaM`, `TacticM`).

#### Adjunctions ($F \dashv G$)

An **adjunction** between two functors $F : \mathcal{C} \to \mathcal{D}$ and $G : \mathcal{D} \to \mathcal{C}$ means there is a natural isomorphism:


$$\text{Hom}_{\mathcal{D}}(F(A), B) \cong \text{Hom}_{\mathcal{C}}(A, G(B))$$

You already saw the classic example of this in a CCC: **currying**!

* $F(A) = A \times C$ (taking a pair)
* $G(B) = B^C$ (returning a function)
* The bijection is literally `Function.curry` and `Function.uncurry` in Lean:
`(A × C → B) ≃ (A → C → B)`.

#### Monads ($T = G \circ F$)

**Every adjunction generates a monad** by composing the two functors as $T = G \circ F$:

* **Unit** ($\eta : A \to T(A)$) $\leftrightarrow$ `pure : A → M A`
* **Join / Multiplication** ($\mu : T(T(A)) \to T(A)$) $\leftrightarrow$ `join : M (M A) → M A` (equivalently, `bind` / `>>= : M A → (A → M B) → M B`)

In **logic** (specifically *lax logic* or *modal intuitionistic logic*), a monad corresponds to a **modality** $\bigcirc A$ meaning *"true up to some computational effect or context"*:

* `pure` says: if $A$ is true, then $\bigcirc A$ is true ($A \vdash \bigcirc A$).
* `bind` says: if $\bigcirc A$ is true and assuming $A$ lets you prove $\bigcirc B$, then $\bigcirc B$ is true ($\bigcirc A, (A \to \bigcirc B) \vdash \bigcirc B$).

In **Lean 4**, every `do` block is syntactic sugar for chaining `bind` (`>>=`) morphisms inside the **Kleisli category** of that monad—where objects are types `A`, and morphisms $A \to B$ are effectful functions `A → M B`.

### Lean 4 Documentation, Books & Communities

* ***[Curry–Howard correspondence](https://en.wikipedia.org/wiki/Curry%E2%80%93Howard_correspondence)
* ***[Type Theory](https://en.wikipedia.org/wiki/Type_theory)
* ***[Typed lambda calculus](https://en.wikipedia.org/wiki/Typed_lambda_calculus)***
* ***[Dependent type](https://en.wikipedia.org/wiki/Dependent_type)
* ***[Syntax (logic)](https://en.wikipedia.org/wiki/Syntax_(logic))
* ***[The programming language behind AI’s biggest math breakthroughs](https://www.msn.com/en-us/science/general/the-programming-language-behind-ai-s-biggest-math-breakthroughs/ar-AA2kcC2L?uxmode=ruby&cvid=6b2d30e62dca41d8a47d474cd264cc09&ocid=edgntpruby&pc=W147&cvpid=6b2d36ecddb44805beb136b990eefe68&ei=63)***
* ***[My Lean Notes](https://gemini.google.com/app/3c3b2aa2c5f7d573)
* ***[Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/index.html#)
* ***[Mathematics in Lean - GitHub](https://github.com/leanprover-community/mathematics_in_lean)***
* ***[Lean 4 Programming in Practice: Build Reliable Software with Functional Programming, Formal Verification, Theorem Proving, and AI-Assisted Development](https://read.amazon.com/?asin=B0HVXTMLMP&ref_=kwl_kr_iv_rec_1)*** teach an AI assistant to propose & verify proofs for software components.
* ***[MASTERING LEAN FOR FORMAL VERIFICATION](https://read.amazon.com/?asin=B0HG3RZ397&ref_=kwl_kr_sea_2) creating and verifying formal proofs
* ***[Lean](https://lean-lang.org/)***
* ***[Theorem Proving in Lean](https://lean-lang.org/theorem_proving_in_lean4/)
* ***[Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/)
* ***[The Lean Language Reference](https://lean-lang.org/doc/reference/latest/)*** precise description of Lean: a reference work in which Lean users can look up detailed information
* ***Lean 4 Mathematics Handbook***
* ***[Functional Programming in Lean](https://lean-lang.org/functional_programming_in_lean/)*** (by David Thrane Christiansen): Widely regarded as the best introduction to Lean 4 as a practical, everyday functional programming language, with a 4.20/5 rating on Goodreads and strong praise from Lean contributors.
* ***[Lean 4: Programming, Proof, and Formal Verification](https://leanpub.com/lean4programmingproofandformalverification)*** (by Steve Publications on Leanpub): Updated in December 2026, this book specifically bridges functional programming, dependent types, proof automation (including `simp`, `grind`, and `aesop`), metaprogramming, and formal verification of algorithms and data structures. It currently has one featured review (4.0/5), noting it is a *"good book but a lot of mathematical symbols is broken"*.
* ***[The Hitchhiker's Guide to Logical Verification](https://github.com/lean-forward/logical_verification_2025/blob/main/hitchhikers_guide_2025_desktop.pdf)*** (by Anne Baanen, Alexander Bentkamp, Jasmin Blanchette, Johannes Hölzl, and Jannis Limperg): Praised by Lean educators as a readable, theory-informed guide bridging type theory, functional programming, and formal verification proofs.
* ***[Metaprogramming in Lean](https://leanprover-community.github.io/lean4-metaprogramming-book/)*** (by Arthur Paulino et al.): The go-to community resource if you want to build custom tactics, macros, or domain-specific languages in Lean 4—useful when integrating external tools or AI-assisted workflows.
* **Mathematics in Lean (HTML):** [https://leanprover-community.github.io/mathematics_in_lean/](https://leanprover-community.github.io/mathematics_in_lean/)
* **Mathematics in Lean (GitHub):** [https://github.com/leanprover-community/mathematics_in_lean](https://github.com/leanprover-community/mathematics_in_lean)
* **The Mechanics of Proof (HTML):** [https://hrmacbeth.github.io/math2001/](https://hrmacbeth.github.io/math2001/)
* **The Mechanics of Proof (GitHub):** [https://github.com/hrmacbeth/math2001](https://github.com/hrmacbeth/math2001)
* **exlean blog:** [https://exlean.org/blog](https://exlean.org/blog)
* **Lean theorem prover:** [https://leanprover.github.io](https://leanprover.github.io)
* **Lean prover community:** [https://leanprover-community.github.io](https://leanprover-community.github.io)

### Verso, Lean FRO & API Docs

* **Verso (Main Site & Examples):** [https://verso.lean-lang.org/](https://verso.lean-lang.org/)
* **Verso User Manual / Documentation:** [https://verso.lean-lang.org/doc/latest/](https://verso.lean-lang.org/doc/latest/)
* **Lean FRO About & Milestones:** [https://lean-lang.org/fro/about/](https://lean-lang.org/fro/about/)
* **Lean Project Blog (Verso-Backed Publishing):** [https://lean-lang.org/blog/2024-1-11-the-lean-project-blog/](https://lean-lang.org/blog/2024-1-11-the-lean-project-blog/)
* **doc-gen4 (API Reference Generator):** [https://github.com/leanprover/doc-gen4](https://github.com/leanprover/doc-gen4)
* **Lean 4 API Docs Hub:** [https://github.com/leanprover/lean4-api-docs](https://github.com/leanprover/lean4-api-docs)



### Literate Programming

* **Donald Knuth — *Literate Programming* (1984 Paper, `knuthweb.pdf`):** [http://www.literateprogramming.com/knuthweb.pdf](http://www.literateprogramming.com/knuthweb.pdf)


* **Donald Knuth — *Literate Programming* (CSLI Lecture Notes #27):** [https://web.stanford.edu/group/cslipublications/cslipublications/site/0937073806.shtml](https://web.stanford.edu/group/cslipublications/cslipublications/site/0937073806.shtml)


* **Stanford Lecture — *Mathematical Writing: Literate Programming* (Video):** [https://www.youtube.com/watch?v=U8LttJ1rvWI](https://www.youtube.com/watch?v=U8LttJ1rvWI)


* **noweb Homepage:** [https://www.cs.tufts.edu/~nr/noweb/](https://www.cs.tufts.edu/~nr/noweb/)


* **noweb GitHub Repository:** [https://github.com/nrnrnr/noweb](https://github.com/nrnrnr/noweb)


* **Entangled Homepage & Docs:** [https://entangled.github.io/](https://entangled.github.io/)


* **Entangled GitHub Repository:** [https://github.com/entangled/entangled](https://github.com/entangled/entangled)


* **Entangled + MkDocs Guide:** [https://entangled.github.io/mkdocs/](https://entangled.github.io/mkdocs/)


* **Emacs Org-mode Babel Introduction:** [https://orgmode.org/worg/org-contrib/babel/intro.html](https://orgmode.org/worg/org-contrib/babel/intro.html)


* **Org-Babel for R:** [https://orgmode.org/worg/org-contrib/babel/how-to-use-Org-Babel-for-R.html](https://orgmode.org/worg/org-contrib/babel/how-to-use-Org-Babel-for-R.html)
