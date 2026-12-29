# Roadmap

Last updated: 2026-12-29. Items 3 to 6 and 11 to 13 are done (marked below). This is a direction, not a promise: `docs/NORTE.md` says what counts as better and how a piece matures; `docs/HOW-TO-GROW.md` says what may enter.

## Now: close what is half-done

1. **Validate the two experimental game skills.** `game-design-doc` and `game-assets` are marked experimental because each has been used in one project only. Use each in a second real game, fill the *Validation* table, then drop the experimental flag or remove the skill.
2. **Confirm the Roblox exporter against the real API.** It is only tested against a mock. First real upload: check in Studio that `rbxassetid://<id>` works for `ImageLabel.Image` and record the result.
3. **Done: integration branches.** Both were already merged into `origin/main`; local `main` fast-forwarded. Stale remote branches can be deleted. Was: merge `chore/integra-branches-abertas` and `feat/audit-skills` into `main` (or close them), so `main` is the single source. Local `main` is behind `origin/main` by 2 commits.
4. **Done: public-safe check.** `scripts/check.mjs` fails if a tracked file contains a term from a private deny-list (`.oficina/forbidden-terms.txt` locally, `FORBIDDEN_TERMS` secret in CI). The list is not in the repo because the repo is public. Gap found 2026-12-11: the `FORBIDDEN_TERMS` secret was never set, so CI skipped this check, and the pre-commit hook only blocked `.oficina/`; a private term reached `main` in two skills on 2026-11-24 and `main` was red from that day (a description over 1024 chars). The pre-commit hook now runs `scripts/check.mjs`.

11. **Done: updates reach the machines.** `plugin.json` pinned `version` at 1.5.0 since 2026-07-16, so an installed plugin never updated. Verified on 2026-12-29 in an isolated config: with the pin, a new skill did not arrive; without it, it did, and a removed skill left. `scripts/sync.*` now also removes what it installed and the repo dropped.
12. **Done: one step to level two machines.** `scripts/atualizar-maquina.cmd` saves unpushed work to GitHub and fast-forwards the rest.
13. **Done: `check.mjs` reads folded descriptions and caps `SKILL.md` at 500 lines.** 14 of 48 descriptions were not being measured, and one was over the limit. `emil-design-eng` (686 lines) was split into `references/`.
14. **Split the pack into three plugins** (core, channel and video, games). Always-on cost measured on 2026-12-29 with `claude plugin details`: 7.7k tokens for everything, 5.0k for the core alone. The skills split cleanly through `marketplace.json`; the eight commands leaked into all three plugins, so each plugin needs its own folder. Do it after both machines are level, because it moves files.

## Next: make it verifiable

5. **Done: CI for the pack itself.** `.github/workflows/ci.yml` runs `scripts/check.mjs`: frontmatter name matches folder, description present and under 1024 chars, every skill listed in `AGENTS.md`, README skill count matches `skills/`, relative links resolve.
6. **Done: installer smoke tests.** `scripts/smoke-install.mjs` runs the installer for the current OS in a temp HOME (stub `rtk`, no network) and asserts skills, commands and Gemini files land. CI runs it on Ubuntu and Windows. `install.ps1` verified locally; `install.sh` is only exercised in CI.
7. **Skills radar pass.** Re-read the research log of external skills, adopt only what closes a confirmed gap, dated and justified. Skills nobody triggered in 2–3 months get a rewritten `description` or are removed (the quarterly 30-minute review). Pending from 2026-12-11: `design-audit`'s catalog was adapted from Impeccable's `antipatterns.json`, which upstream has since replaced with a Rust detector (62 checks; 63 on 2026-12-29, `npx impeccable detect`); diff its rule list against `references/slop-catalog.md` and port what is missing.

## Later: only if the rule is met

8. **Testing patterns for the house stack.** Jest + Supertest layout (unit vs integration config) is repeated across backends; extract it once it is the same in a third place.
9. **Frontend and mobile house patterns** (data fetching, forms, RN performance). Today these come from curated skills, not house patterns. Extract only what keeps repeating.
10. **Skill triggering evaluation.** A small set of prompts per skill to check it fires when it should, to catch bad `description` fields before they cost a session. Started: seven skills have a `tests.md` (`tdd` since 2026-09-01, six more on 2026-11-24) with prompts and pass criteria, run by hand; nothing runs them automatically and no result is recorded yet.

## Not planned

- Counts for their own sake (hundreds of skills, many languages).
- Auto-installers that clone third-party skills without review.
- A bespoke agent or runtime: Oficina stays a context pack.
