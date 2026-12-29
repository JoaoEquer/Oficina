---
name: pick-ui-library
description: Pick the library (or, in no-build apps, the pattern) for a frontend task from a curated list — primitives, toasts, drawers, command menus, OTP, animated numbers, charts, virtualization, drag and drop, state, styling. Use before hand-rolling any of these or before borrowing from a showcase gallery (Magic UI, Aceternity, 21st.dev).
---

# Picking The Right Library

> Provenance: adopted 2026-11-20 from `emilkowalski/skills` (MIT), skills/pick-ui-library, copied unchanged except this block, the removal of its scripted first reply (Oficina style: no greeting) and of `disable-model-invocation` (so agents consult it on their own) and the "Oficina additions" section at the end. Read in full before adoption: markdown only, no scripts, no network calls. Why: house UI work kept hand-rolling toasts, drawers and command menus; this gives one curated answer per task.
>
> **Oficina rules that override the workflow below:**
> - Read "Oficina additions" first when the project has no bundler or no React (plain HTML/JS, Electron with a strict CSP, no build step). There the pick is a *pattern*, not a dependency.
> - Never add a dependency to a team or client repo without saying so in the plan.

A lookup skill. When invoked with a task ("I need toasts", "what should I use for drag and drop?"), match the task to the curated list below and recommend the library. These are deliberate, taste-driven picks — don't substitute alternatives outside this list unless the user asks for one or the task genuinely isn't covered.

## How to use this

1. **Identify the task**, not the library the user named. "I need to show a dropdown" is a UI-primitives task (base-ui), even if they asked about something else.
2. **Check what's already installed.** Look at `package.json` first. If the project already uses a listed library, use it. If it uses a competitor (e.g. react-window instead of Virtuoso), flag the recommendation but don't churn the dependency without being asked.
3. **Recommend one library**, state what it's for in one sentence, and install/wire it up if that's part of the request. Don't present a menu of options when the list has a clear answer.
4. If the task isn't covered by the list, say so explicitly and recommend from your own knowledge — but be clear you've left the curated list.

## The list

### UI components & primitives

| Task | Library |
| --- | --- |
| Unstyled, accessible UI components (dialogs, popovers, menus, selects…) | [base-ui](https://base-ui.com) |
| Command menus (⌘K palettes) | [cmdk](https://cmdk.paco.me) |
| Toasts / notifications | [Sonner](https://sonner.emilkowal.ski) |
| Drawers / bottom sheets | [Vaul](https://vaul.emilkowal.ski) |
| One-time password / verification code inputs | [input-otp](https://input-otp.rodz.dev) |
| Customizable GUIs / control panels | [Leva](https://github.com/pmndrs/leva) |

### Motion & visuals

| Task | Library |
| --- | --- |
| General-purpose animation (springs, layout animations, enter/exit) | [motion](https://motion.dev) (Framer Motion) |
| Animating numbers (counters, prices, stats) | [NumberFlow](https://number-flow.barvian.me) |
| Animated text components | [torph](https://torph.lochie.me/) |
| 3D globes | [Cobe](https://cobe.vercel.app) |
| Dynamic OG images (HTML/CSS → SVG) | [Satori](https://github.com/vercel/satori) |
| Syntax highlighting | [shiki](https://shiki.style) |

Reach for motion when you need springs, layout animations, exit animations, or gesture-driven values. A simple hover or fade doesn't need it — plain CSS transitions are the right tool there.

### Charts

| Task | Library |
| --- | --- |
| Real-time / streaming charts | [Liveline](https://github.com/benjitaylor/liveline) |
| General charts (static or interactive dashboards) | [recharts](https://recharts.org) |

The split: if data points arrive live and the chart scrolls with time, use Liveline. Everything else is recharts.

### Interaction & performance

| Task | Library |
| --- | --- |
| Drag and drop | [dnd kit](https://dndkit.com) |
| Virtualization (long lists, large tables) | [Virtuoso](https://virtuoso.dev) |

### State & styling

| Task | Library |
| --- | --- |
| State management | [zustand](https://zustand.docs.pmnd.rs) |
| Constructing `className` strings conditionally | [clsx](https://github.com/lukeed/clsx) |
| Type-safe, variant-driven styling for Tailwind | [cva](https://cva.style) |
| Theme switching / dark mode (no flash on load) | [next-themes](https://github.com/pacocoursey/next-themes) |

The styling split: clsx for ad-hoc conditional classes; cva when a component has real variants (size, intent, state) that deserve a typed API. They compose — cva uses clsx-style inputs internally.

## Common mismatches to catch

- **Toasts built by hand or with a modal library** → Sonner exists for exactly this.
- **A `<div>`-based dropdown/dialog with manual focus handling** → base-ui, which handles accessibility, focus trapping, and dismissal.
- **Animating a number by re-rendering text** → NumberFlow handles digit transitions properly.
- **Rendering a 1,000+ row list directly** → Virtuoso before reaching for pagination hacks.
- **A `useState`-per-component web of props for shared state** → zustand.
- **Template-literal className ternaries three conditions deep** → clsx (or cva if it's variant-shaped).

## Oficina additions

### More libraries worth knowing (React)

| Task | Library | Note |
| --- | --- | --- |
| Accessible primitives, older and widely used | [Radix](https://www.radix-ui.com) | Fine if the repo already has it; base-ui is the pick for new work |
| Copy-in components on top of primitives + Tailwind | [shadcn/ui](https://ui.shadcn.com) | You own the code. Restyle tokens first, or it reads as the default shadcn look |

### Showcase galleries: inspiration only, never a dependency

[Magic UI](https://magicui.design), [Aceternity UI](https://ui.aceternity.com), [21st.dev](https://21st.dev), [RareUI](https://rareui.in), [Beautiful UI](https://beautifului.dev).

Use them to see an interaction idea, then build it with the picks above or plain CSS. Most of their pieces are gradients, glows, beams and marquee effects. That is the generated-UI look `design-audit` flags, so check every borrowed idea against the project's brief before shipping it.

### No-build projects (plain JS, Electron with strict CSP)

Copy the behavior, not the package. What makes each library good, as a pattern:

| Library | Pattern to reproduce |
| --- | --- |
| Sonner | Toasts stack bottom-right, newest on top, older ones scale down and peek; hover expands the stack; auto-dismiss pauses on hover and when the window loses focus; one `aria-live="polite"` region |
| cmdk | Ctrl/Cmd+K opens one input over a list; fuzzy filter on every keystroke; arrows move, Enter runs, Esc closes; group results by type; recent actions on top when the input is empty |
| Vaul | Side or bottom panel that follows the pointer while dragged and snaps open/closed by velocity; background dims and scales slightly; Esc and backdrop click close it; focus returns to the trigger |
| NumberFlow | Changed digits roll vertically (each digit is a column of 0–9 shifted by `translateY`), unchanged digits stay still; `tabular-nums`; respect `prefers-reduced-motion` |
| base-ui / Radix | Focus trap in dialogs, roving tabindex in menus, `aria-expanded`/`aria-controls` on triggers, dismiss on outside click and Esc |

Small rules from the same author's ui-cheatsheet: `tabular-nums` on changing numbers, `scale(0.97)` on `:active`, `ease-out` under 300 ms for dropdowns, `transform-origin` at the trigger for popovers, absolute dates after a week.
