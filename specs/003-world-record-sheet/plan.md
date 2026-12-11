# Implementation Plan: World Record Sheet

**Branch**: `003-world-record-sheet` | **Date**: 2026-01-16 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/003-world-record-sheet/spec.md`

## Summary

Implement a World Record Sheet feature that allows players to log and track worlds encountered during their Five Parsecs campaign. Each world has core attributes (name, traits, license requirement, invasion status, notes) and associated entities (Local Patrons and Local Rivals). The implementation follows the existing Ash Framework patterns established for Campaign, CrewMember, and other resources.

## Technical Context

**Language/Version**: Elixir 1.18
**Primary Dependencies**: Ash 3.0, AshPostgres 2.0, AshPhoenix 2.0, Phoenix LiveView 1.0.9, DaisyUI
**Storage**: PostgreSQL via AshPostgres
**Testing**: ExUnit with Ash.Test helpers, Phoenix.LiveViewTest
**Target Platform**: Web application (Phoenix LiveView)
**Project Type**: Web application (Elixir/Phoenix monolith)
**Performance Goals**: Standard web application responsiveness (<500ms page loads)
**Constraints**: Must integrate with existing Campaign resource structure
**Scale/Scope**: Up to 20+ worlds per campaign, unlimited patrons/rivals per world

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

### Pre-Design Check (Phase 0)

| Principle | Status | Notes |
|-----------|--------|-------|
| I. Ash Framework Domain-Driven Design | ✅ PASS | Will implement World, LocalPatron, LocalRival as Ash resources in FiveApps.Campaigns domain |
| II. Test-Driven Development (TDD) | ✅ PASS | Tests will be written first following Red-Green-Refactor cycle |
| III. Domain Code Interface Pattern | ✅ PASS | Will define code interfaces in FiveApps.Campaigns for all World operations |
| IV. Responsive & Accessible UI | ✅ PASS | LiveView templates will use DaisyUI components and semantic HTML |
| V. Iterative Migration Workflow | ✅ PASS | Will use `mix ash.codegen --dev` for development, then final named migration |

### Post-Design Check (Phase 1)

| Principle | Status | Verification |
|-----------|--------|--------------|
| I. Ash Framework Domain-Driven Design | ✅ PASS | Data model defines World, LocalPatron, LocalRival as Ash resources with proper relationships and actions |
| II. Test-Driven Development (TDD) | ✅ PASS | Quickstart documents TDD workflow with Red-Green-Refactor cycle |
| III. Domain Code Interface Pattern | ✅ PASS | Contracts document defines all domain functions (list_worlds, get_world, create_world, etc.) |
| IV. Responsive & Accessible UI | ✅ PASS | Plan specifies DaisyUI components for worlds section in campaign view |
| V. Iterative Migration Workflow | ✅ PASS | Quickstart documents `mix ash.codegen --dev` workflow with final named migration |

## Project Structure

### Documentation (this feature)

```
specs/003-world-record-sheet/
├── plan.md              # This file
├── research.md          # Phase 0 output
├── data-model.md        # Phase 1 output
├── quickstart.md        # Phase 1 output
├── contracts/           # Phase 1 output
└── tasks.md             # Phase 2 output (created by /speckit.tasks)
```

### Source Code (repository root)

```
lib/five_apps/
├── campaigns/
│   ├── world.ex              # NEW: World resource
│   ├── local_patron.ex       # NEW: LocalPatron resource
│   └── local_rival.ex        # NEW: LocalRival resource
└── campaigns.ex              # UPDATE: Add code interfaces for World

lib/five_apps_web/
└── live/
    └── campaigns/
        └── show.html.heex    # UPDATE: Add worlds section

test/five_apps/
└── campaigns/
    ├── world_test.exs        # NEW: World resource tests
    ├── local_patron_test.exs # NEW: LocalPatron resource tests
    └── local_rival_test.exs  # NEW: LocalRival resource tests

test/five_apps_web/
└── live/
    └── campaigns/
        └── worlds_test.exs   # NEW: LiveView tests for worlds UI
```

**Structure Decision**: Following existing project structure - resources in `lib/five_apps/campaigns/`, LiveView templates in `lib/five_apps_web/live/campaigns/`, tests mirroring source structure.

## Complexity Tracking

*No Constitution Check violations - no entries required.*
