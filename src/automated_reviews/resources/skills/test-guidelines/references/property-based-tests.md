# Property-based tests

A property-based test states a law of the owned behavior, and a library generates the inputs: Hypothesis (Python), fast-check (TypeScript and JavaScript), proptest (Rust).
Use it as a normal practice in every repository, together with the rules of [test-guidelines](../SKILL.md).

Before you write a second example test for the same rule, ask: does the rule hold for every input of a domain?
If it does, write the rule as one property.

| The owned behavior has | Property |
| :--- | :--- |
| a quantity that an owned operation preserves | `reduce(L).discriminant() == L.discriminant()` |
| an algebraic law | `dual(dual(L)) == L`, `normalize(normalize(x)) == normalize(x)` |
| a second, independent implementation | `fast_path(x) == reference(x)` |
| a relation between two runs (metamorphic) | `merge(sort(xs), sort(ys)) == sort(xs + ys)` |

- **The law comes from an independent source.**
  A theorem, the specification, or a second implementation gives the law.
  A property that restates the implementation, or that compares two views of one computation (`group.order() == len(group.list())`), is a tautology.
  A property that checks only type, shape, or non-emptiness is a banned shape.

- **The generator makes the inputs that callers pass.**
  Restrict it to the owned domain.
  The Nontrivial Witnesses rule and the Representative-Input Rule of the skill govern example tests; for a property, this restriction takes their place.
  An empty or zero input is a correct generated input when callers pass it.

- **Keep the example tests of known values.**
  A published example, the value that a theorem gives, and a regression input stay as example tests (`L.discriminant() == -23`).
  A property does not replace a known truth.

- **A failing generated input gets one of two actions.**

  | The input | Action |
  | :--- | :--- |
  | A caller can produce it | It is a counterexample. Pin it so that the failure occurs on every run: `@example(...)` in Hypothesis, the committed `proptest-regressions/` file in proptest, the `examples` parameter in fast-check. Then follow the bug procedure. |
  | No caller can produce it | Narrow the generator. Do not add product code for that input. |

  A property that fails for a generated input on one run and passes on the next is in one of these two cases. It is not a flaky test to replace.
