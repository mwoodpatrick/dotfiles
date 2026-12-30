---
type: BigQuery Table
title: Typeclass
description: Explanation of Lean's Typeclass
resource: https://gemini.google.com/app/8fcce9f3d807f5b2
tags: []
status: stable
generated: { by: human:mwoodpatrick, at: 2026-12-30T12:50:27Z }
---

Despite sharing the word "class," **Lean type classes** and **OOP classes**
(like in Java, C++, or Python) solve fundamentally different problems and work
in opposite ways.

In short: an **OOP class** is a blueprint for creating *data objects* that
bundle state and methods together. A **Lean type class** is a
*contract (interface)* that you attach to *existing* types externally, letting
the compiler automatically pass the right implementation behind the scenes.

## Key Differences at a Glance

| Feature | OOP Class (Java, C++, Python) | Lean 4 Type Class |
|-----------------------------|-------------------------------|-------------------|
| **Core Purpose** | Blueprint for objects holding state and behavior | Interface/contract describing operations (and proofs) on a type |
| **What it creates** | New types and object instances in memory | Rules/instances registered in a compile-time lookup table |
| **Where behavior lives** | **Inside** the class definition (coupled to the data) | **Outside** the type, via separate `instance` declarations |
| **Dispatch** | **Runtime** dynamic dispatch (via vtables / pointers) | **Compile-time** static resolution (type class synthesis) |
| **Retroactive extension** | Usually no (you can't add an interface to `String` later) | **Yes**—anyone can add a new `instance` for existing types |
| **State & Mutability** | Mutable fields / object identity (`this` / `self`) | Pure, immutable values (no hidden object state) |
| **Mathematical Laws** | Cannot be enforced by the type system | Can include **formal proof fields** (axioms) checked by the kernel |

______________________________________________________________________

### 1. Coupling vs. Retroactive Implementation

In OOP, if you want a class `MyData` to support printing or sorting, you
typically have to declare `class MyData implements Printable, Comparable` when
you define `MyData`. You cannot easily take a built-in type you don't own (like
`Int` or `String`) and make it implement a brand-new interface.

In Lean, types (`inductive` and `structure`) are completely separate from
behavior (`class` and `instance`):

```lean
-- 1. Define a contract (the type class)
class Addable (α : Type) where
  add : α → α → α

-- 2. Retroactively attach behavior to existing types
instance : Addable Nat where
  add a b := a + b

instance : Addable String where
  add a b := a ++ b

```

You can define `Addable` today and implement it for types that were written
years ago, without touching their original definitions.

### 2. Compile-Time Resolution vs. Runtime Dispatch

In OOP, calling `obj.draw()` typically happens at **runtime**: the object
carries a hidden pointer (like a vtable in C++) so the program can look up which
`draw` method belongs to that specific object.

In Lean, when you write a function with instance-implicit brackets
`[Addable α]`:

```lean
def combine {α : Type} [Addable α] (x y : α) : α :=
  Addable.add x y

```

Lean resolves the `instance` **at compile time**. When you call `combine 2 3`,
Lean searches its global instance table, finds `Addable Nat`, and effectively
rewrites the call to pass that dictionary explicitly behind the scenes. There is
no `this` object carrying a vtable at runtime.

### 3. Multiparameter & Return-Type Polymorphism

In OOP, method dispatch is almost always tied to the single receiver object on
the left of the dot (`a.add(b)`).

Because Lean type classes aren't owned by a single object, they can relate
**multiple types at once**—for example, `HAdd α β γ` (heterogeneous addition,
allowing you to add a `Nat` to a `Float` and return a `Float`)—or dispatch
purely on a **return type**, like `Inhabited α` (a default value) or `OfNat α n`
(knowing how to interpret the literal `0` as a `Nat`, `Int`, or `Real`).

### 4. Proofs as Fields

This is where Lean leaves even Haskell typeclasses and Rust traits behind.
Because Lean is a proof assistant, a `class` can require not just functions, but
**formal proofs** that those functions obey mathematical laws:

```lean
class Semigroup (α : Type) where
  mul : α → α → α
  mul_assoc : ∀ a b c : α, mul (mul a b) c = mul a (mul b c)

```

In OOP, you might write in a docstring that
*"implementations of `merge` must be associative,"* hoping other developers
follow the rule. In Lean, you literally **cannot** create an `instance` unless
you supply a kernel-verified proof that the law holds.

(Note: If you're looking for the closest Lean equivalent to an OOP class that
just bundles data fields together, that's a **`structure`**—and in fact, Lean
implements `class` under the hood as a special kind of `structure` marked for
automatic synthesis.)

In Lean 4, algebraic structures like **Group**, **Ring**, and **Field** showcase
how type classes combine **inheritance (`extends`)**, **operations**, and
**machine-checked mathematical laws**—something standard OOP classes cannot
enforce.

Below is a self-contained Lean 4 hierarchy (modeled in the style of Mathlib)
building from `Semigroup` all the way up to `Field`, followed by a concrete
`instance` and a generic theorem that works on *any* `Group`.

```lean
-- 1. Semigroup: associative binary operation
class Semigroup (α : Type) where
  mul : α → α → α
  mul_assoc : ∀ a b c : α, mul (mul a b) c = mul a (mul b c)

-- 2. Monoid: adds an identity element (1)
class Monoid (α : Type) extends Semigroup α where
  one : α
  one_mul : ∀ a : α, mul one a = a
  mul_one : ∀ a : α, mul a one = a

-- 3. Group: adds inverses (inv)
class Group (α : Type) extends Monoid α where
  inv : α → α
  inv_mul_cancel : ∀ a : α, mul (inv a) a = one

-- Additive versions used to build Rings and Fields
class AddGroup (α : Type) where
  add : α → α → α
  zero : α
  neg : α → α
  add_assoc : ∀ a b c : α, add (add a b) c = add a (add b c)
  zero_add : ∀ a : α, add zero a = a
  add_zero : ∀ a : α, add a zero = a
  neg_add_cancel : ∀ a : α, add (neg a) a = zero

class CommAddGroup (α : Type) extends AddGroup α where
  add_comm : ∀ a b : α, add a b = add b a

-- 4. Ring: combines a commutative additive group with a multiplicative monoid
--    plus left/right distributivity laws.
class Ring (α : Type) extends CommAddGroup α, Monoid α where
  left_distrib : ∀ a b c : α, mul a (add b c) = add (mul a b) (mul a c)
  right_distrib : ∀ a b c : α, mul (add a b) c = add (mul a c) (mul b c)

-- 5. Field: a commutative Ring where every non-zero element has a multiplicative inverse
class Field (α : Type) extends Ring α where
  inv : α → α
  mul_comm : ∀ a b : α, mul a b = mul b a
  exists_pair_ne : ∃ x y : α, x ≠ y  -- ensures 0 ≠ 1 (non-trivial)
  mul_inv_cancel : ∀ a : α, a ≠ zero → mul a (inv a) = one

```

______________________________________________________________________

### Why This Differs from OOP in Practice

#### 1. Writing Proofs Against the Interface (Zero Runtime Cost)

In OOP, you might write a generic method on an `IGroup` interface, hoping every
implementer obeys the axioms. In Lean, you write a **theorem** taking
`[Group α]` and Lean proves it once for *all* current and future groups:

```lean
-- Every element in ANY Group has a unique left-inverse cancellation property
theorem left_cancel {α : Type} [Group α] (a b c : α)
    (h : Group.mul a b = Group.mul a c) : b = c := by
  calc
    b = Group.mul Group.one b := (Group.one_mul b).symm
    _ = Group.mul (Group.mul (Group.inv a) a) b := by rw [Group.inv_mul_cancel]
    _ = Group.mul (Group.inv a) (Group.mul a b) := Group.mul_assoc _ _ _
    _ = Group.mul (Group.inv a) (Group.mul a c) := by rw [h]
    _ = Group.mul (Group.mul (Group.inv a) a) c := (Group.mul_assoc _ _ _).symm
    _ = Group.mul Group.one c := by rw [Group.inv_mul_cancel]
    _ = c := Group.one_mul c

```

#### 2. Retroactively Instantiating Existing Types

Because `Int` already exists in Lean's core library without any knowledge of
`Ring`, you can register an `instance` for it externally—and the Lean kernel
checks every single axiom proof (`add_assoc`, `left_distrib`, etc.) at compile
time:

```lean
instance : Ring Int where
  add := Int.add
  zero := 0
  neg := Int.neg
  mul := Int.mul
  one := 1
  add_assoc := Int.add_assoc
  zero_add := Int.zero_add
  add_zero := Int.add_zero
  neg_add_cancel := Int.add_left_neg
  add_comm := Int.add_comm
  mul_assoc := Int.mul_assoc
  one_mul := Int.one_mul
  mul_one := Int.mul_one
  left_distrib := Int.mul_add
  right_distrib := Int.add_mul

```

*(Note: Because `Int` is not a field—`2` has no integer multiplicative
inverse—you **cannot** write a valid `instance : Field Int` without leaving
`sorry`.)*

#### 3. Diamond Inheritance Without Duplication

Notice how `Ring` extends both `CommAddGroup` and `Monoid`. In OOP languages
like C++, multiple inheritance can create ambiguous "diamond" state. In Lean,
type classes are compiled to `structure` records with flat projections, and
**proof irrelevance** plus **canonical instance synthesis** ensure that when you
ask for `[Field α]`, Lean seamlessly supplies `[Ring α]`, `[CommAddGroup α]`,
`[Monoid α]`, and `[Semigroup α]` automatically in the same scope.

Yes—that is a very accurate correspondence. In fact, thinking of a Lean type
class as a **signature + theory** from model theory is one of the cleanest ways
to understand how Mathlib's algebraic hierarchy is built.

Here is how the mapping lines up, along with one subtle distinction where Lean
goes a bit further than classical first-order model theory:

### 1. Direct Mapping (Model‑Theory analogy)

| Model Theory | Lean 4 Type Classes | Example |
|---------------------------------|--------------------------------|--------------------------------------------|
| **Signature** (symbols & arities) | The **data fields** of a `class` | `mul`, `one`, `inv` in `Group` |
| **Theory** (axioms) | The **`Prop` fields** of a `class` | `mul_assoc`, `one_mul`, `inv_mul_cancel` |
| **Model / Structure** (carrier + interpretations) | An **`instance`** declaration on a type | `instance : Ring Int where …` |
| **Sub‑theory / Extension** | `class … extends …` | `Field extends Ring` |
| **Syntactic consequence** ($T \\vdash \\phi$) | A **theorem** taking `[Class α]` | `theorem left_cancel [Group α] …` |

Because `theorem left_cancel [Group α]` only uses the fields of `Group` (the
signature and axioms), it is proved once purely from the theory—so it holds in
*every* model `α` for which an `instance : Group α` exists.

### 2. Where Lean Differs from Classical First-Order Model Theory

While the analogy holds closely in spirit, there are a few technical
differences:

- **Higher-Order Logic vs. First-Order Logic:** Classical model theory usually
  focuses on first-order theories (where axioms only quantify over elements of
  the carrier set). Lean's type theory is higher-order, so a `class` can easily
  express axioms that quantify over *sets*, *functions*, or *subsets*—like
  `TopologicalSpace` (axioms over open sets) or `CompleteLattice` (axioms over
  arbitrary collections).

- **Constructive Data & Choice of Witness:** In model theory, a model simply
  *satisfies* an axiom like $\\forall a,\\exists b,, a \\cdot b = 1$. In Lean's
  `Group`, `inv` is explicitly part of the **signature** (a function `α → α`),
  not just an existential claim—and the same goes for `Decidable` or
  `Inhabited`, where the instance provides an actual term/algorithm alongside
  the proof.

- **Canonical Models (Coherence):** In model theory, the same carrier set (say
  $\\mathbb{Z}$) can be given many different group structures (e.g.,
  $(\\mathbb{Z}, +)$ vs. a twisted operation). In Lean, type class synthesis
  expects roughly **one canonical `instance` per type**, which is why Mathlib
  uses separate classes (`AddGroup` vs. `Group`) or type synonyms
  (`Multiplicative Int`) when a single type has multiple models of the same
  theory.

In short: a Lean `class` behaves like a **higher-order, proof-carrying theory**,
and an `instance` is a **chosen model** of that theory registered for automatic
lookup.

##

## Examples
