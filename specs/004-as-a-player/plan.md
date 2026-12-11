# Implementation Plan: Crew Member Species Selection

**Branch**: `004-as-a-player` | **Date**: 2026-01-22 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/004-as-a-player/spec.md`

## Summary

Implement structured species selection for crew members, replacing the existing free-text species field with database-driven species and subtype lookups. Species (Baseline Human, Primary Alien, Bot, Strange Character) and their subtypes are stored in database tables for future extensibility. The UI will be updated to include species/subtype dropdowns in both the create and edit crew member modals.

## Technical Context

**Language/Version**: Elixir 1.18
**Primary Dependencies**: Ash Framework 3.0, AshPostgres 2.0, Phoenix LiveView 1.0.9, AshPhoenix.Form
**Storage**: PostgreSQL via AshPostgres
**Testing**: ExUnit with Ash.Test helpers, Phoenix.LiveViewTest
**Target Platform**: Web application (Phoenix)
**Project Type**: Web (monolithic Phoenix application)
**Performance Goals**: Species lookups should be instant (< 100ms); dropdown population on form load
**Constraints**: Must maintain backward compatibility with existing crew member data
**Scale/Scope**: Small reference data tables (4 species, ~24 subtypes total)

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Status | Notes |
|-----------|--------|-------|
| I. Ash Framework Domain-Driven Design | ✅ PASS | New Species and SpeciesSubtype resources in Campaigns domain |
| II. Test-Driven Development (TDD) | ✅ PASS | Tests written first for all new resources and UI changes |
| III. Domain Code Interface Pattern | ✅ PASS | Code interfaces added to FiveApps.Campaigns for species operations |
| IV. Responsive & Accessible UI | ✅ PASS | Dropdowns use DaisyUI components with proper labels |
| V. Iterative Migration Workflow | ✅ PASS | Use `mix ash.codegen --dev` then final named migration |

## Project Structure

### Documentation (this feature)

```
specs/004-as-a-player/
├── plan.md              # This file
├── research.md          # Technical decisions
├── data-model.md        # Entity definitions
├── quickstart.md        # Development workflow
├── contracts/           # API contracts
│   └── species-api.md   # Species lookup endpoints
├── checklists/          # Quality validation
│   └── requirements.md  # Spec quality checklist
└── tasks.md             # Implementation tasks (created by /speckit.tasks)
```

### Source Code (repository root)

```
lib/
├── five_apps/
│   ├── campaigns/
│   │   ├── species.ex           # NEW: Species Ash resource
│   │   ├── species_subtype.ex   # NEW: SpeciesSubtype Ash resource
│   │   ├── crew_member.ex       # MODIFIED: Add species_id, species_subtype_id relationships
│   │   └── ...
│   └── campaigns.ex             # MODIFIED: Add species code interfaces
└── five_apps_web/
    └── live/
        └── campaigns/
            ├── show.ex          # MODIFIED: Species/subtype form handling
            └── show.html.heex   # MODIFIED: Species/subtype dropdowns

test/
├── five_apps/
│   └── campaigns/
│       ├── species_test.exs         # NEW: Species resource tests
│       └── species_subtype_test.exs # NEW: Subtype resource tests
└── five_apps_web/
    └── live/
        └── campaigns/
            └── crew_member_species_test.exs # NEW: UI integration tests

priv/
└── repo/
    └── migrations/
        └── YYYYMMDDHHMMSS_crew_member_species.exs # NEW: Migration
```

**Structure Decision**: Web application structure using existing Phoenix/Ash patterns. New resources added to the Campaigns domain following established conventions.

## Complexity Tracking

*No Constitution violations - standard Ash resource pattern applies.*

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| N/A | N/A | N/A |
