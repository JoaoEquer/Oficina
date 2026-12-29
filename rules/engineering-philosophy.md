# Engineering philosophy

Always-on rules. Copy this block into the project's `CLAUDE.md` / `AGENTS.md`.

- **Proven technology over trends.** The default choice is the mature tool the team masters. Novelty enters with a recorded justification, never out of excitement.
- **Complexity only when the problem demands it.** No Redis, external queues, microservices or abstraction layers "for the future". Postgres and a modular monolith solve it until proven otherwise.
- **Reversible decisions first.** Between two options, prefer the one that is cheap to undo. Irreversible decisions (production schema, public API contract) require tech lead review first.
- **No buzzwords.** In code, docs and conversation: direct language. If you can't explain in one sentence what something does, the problem is the design, not the vocabulary.
- **Honest deadlines.** An estimate is a communication commitment, not a heroism commitment. Slipping? Say it early, with a plan.
- **Do not over-engineer.** SRP and DIP always apply; hexagonal architecture, generic repositories and speculative abstraction do not. Abstraction only where the cost pays off.
- **Smallest change that solves it.** Before writing code, stop at the first yes: can it be skipped? does this codebase already do it? does the standard library or the platform do it? does an installed dependency do it? Only then write the minimum that works. Never cut input validation, error handling, security or accessibility to get there.
- **Documentary source of truth.** Data model, scope and plan come from named documents. Divergence between documents is a blocker to resolve, not a detail to ignore.
- **Tests without CI are technical debt.** If a project has `jest.config.js`, `vitest.config.ts` or `playwright.config.ts` but no `.github/workflows/` running them, wiring that workflow comes before the next feature, not after. A test suite that only runs on someone's machine isn't a safety net — it's a false sense of one. See the `ci-cd-and-automation` skill for the concrete setup.
- **Every bug fixed gets a regression test.** Reproduce it first: the test must fail on the buggy code and pass after the fix. That is what stops the "one step forward, two back" loop. State it in the project's `AGENTS.md` so the agent does it without being asked, and prove the test bites (it fails when the fix is removed). See the `tdd` skill.
