---
name: atdd
description: Acceptance-test-driven development using Dave Farley's four-layer model (executable specification, DSL, protocol driver, system under test). Use when adding a user-visible behaviour, writing or changing an acceptance test, or deciding whether a test belongs at acceptance or unit level.
---

# ATDD, Farley style

Every user-visible behaviour starts life as a failing **executable specification**. The spec states *what* the user gets, in the language of the domain (the project's `GLOSSARY.md`, if it has one), and knows nothing about *how* the system delivers it. The acceptance layers are the human's contract: a person approves every change to them before the system under test is touched.

Sources: Humble & Farley, *Continuous Delivery* (2010), ch. 8 "Automated Acceptance Testing"; Farley, *Modern Software Engineering* (2021); Farley's talk "Acceptance Testing for Continuous Delivery".

## The four layers

Each layer talks only to the one directly below it. Give each layer its own folder under the acceptance test root (e.g. `spec/acceptance/`, `dsl/`, `drivers/`), following the project's test conventions.

1. **Executable specification.** One spec per behaviour, shaped as given / when / then, written only in domain words. Prefer Gherkin (`.feature` files, e.g. Cucumber), with step definitions as thin glue where each step makes one DSL call and holds no logic. A product owner should be able to read it aloud. The test: if the delivery channel changed tomorrow (CLI to web, web to API), this file would not change.
2. **DSL.** A small vocabulary of domain verbs (`place_order`, `confirm_order_shipped`). Parameters are optional with sensible defaults, so each spec states only the values that matter to it. The DSL translates domain intent into driver calls and owns no knowledge of the channel. When specs share state that must stay isolated (accounts, orders), the DSL aliases names so each test run gets unique real identifiers.
3. **Protocol driver.** The only layer that knows the channel: it drives the real system the way a user or client would (a subprocess for a CLI, HTTP for an API, a browser for a UI) and parses what comes back. One driver per channel; adding a channel means adding a driver, and every existing spec runs against it unchanged.
4. **System under test.** Exercised as a black box through its real entry point, deployed or run exactly as shipped.

## The loop

1. Write the executable spec for one behaviour. Extend the DSL and driver only as far as that spec needs.
2. Run it and watch it go **red for the right reason**: the behaviour is missing, not a typo, load error or broken driver.
3. **Review gate.** Commit the acceptance change (spec, DSL, driver) on its own branch (e.g. `test(acceptance): …`) and open a pull request containing only that change, with the red output in its description. Stop. Proceed only once the human has approved and merged it.
4. On a new branch, change the system under test until the spec is **green**. Use unit-level TDD (the `tdd` skill) where the logic warrants it. Commit (e.g. `feat: …`), open a separate pull request, and merge it yourself once CI is green.

Every change reaches the main branch through a pull request. Only acceptance pull requests wait for the human; the agent merges the rest (`feat`, `fix`, `chore`, `docs`) once CI is green.

**Acceptance and system changes never share a commit or a pull request.** Each one touches either the acceptance layers or the system under test, so every change to the contract is visible and reviewed in isolation. Refactoring the acceptance layers is itself an acceptance change: it passes the review gate like any other.

## Which level a test belongs at

- **Acceptance**: behaviours a user would name. Published examples, the shape of the output, how errors are reported to the user.
- **Unit**: the combinatorics. Boundaries, rounding, every input variant. Fast, many, close to the code.

When a case is only interesting to the implementation, it is a unit test. Keep the acceptance suite small enough to read as documentation.
