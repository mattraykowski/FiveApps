# Implementation Plan: Crew Member Status Management (KIA and Sick Bay)

**Branch**: `002-as-a-player` | **Date**: 2025-11-11 | **Spec**: [spec.md](spec.md)
**Input**: Feature specification from `/specs/002-as-a-player/spec.md`

**Note**: This template is filled in by the `/speckit.plan` command. See `.specify/templates/commands/plan.md` for the execution workflow.

## Summary

This feature adds status tracking for crew members in campaigns, allowing players to mark crew members as KIA (Killed In Action) or In Sick Bay. Players will see visual badges on crew member cards and can filter the crew roster to show/hide crew members based on their status. The implementation extends the existing `CrewMember` Ash resource with two boolean fields, updates the edit modal UI to include checkboxes for these statuses, adds conditional badge rendering in the crew roster view, and implements client-side filtering using existing toggle controls in the LiveView.

## Technical Context

**Language/Version**: Elixir 1.18
**Primary Dependencies**: Phoenix 1.8, LiveView 1.0.9, Ash Framework, AshPostgres, AshPhoenix
**Storage**: PostgreSQL (via AshPostgres)
**Testing**: ExUnit with Phoenix.LiveViewTest helpers
**Target Platform**: Web application (server-rendered with LiveView)
**Project Type**: Phoenix web application with Ash Framework
**Performance Goals**: Real-time UI updates (<200ms), instant filter responses (<100ms)
**Constraints**: Session-based filter state (no persistence across browser sessions), authorization through existing campaign ownership rules
**Scale/Scope**: Single campaign with up to ~50 crew members (typical tabletop game size)

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

### Pre-Implementation Review

**I. Ash Framework Domain-Driven Design** ✅ PASS
- [x] Resources organized into Ash domains: `FiveApps.Campaigns.CrewMember` exists
- [x] Business logic via Ash actions: Will extend existing `:update` action
- [x] Database changes via `mix ash.codegen`: Will use iterative workflow for new fields
- [x] Relationships use Ash DSL: `CrewMember` already properly structured

**II. Test-Driven Development (TDD)** ✅ PASS (with plan)
- [ ] Tests written FIRST: Will create tests before implementation
- [ ] Red-Green-Refactor cycle: Plan includes test-first workflow
- [ ] ExUnit framework: Standard for project
- [ ] LiveView tests with Phoenix.LiveViewTest: Required for UI changes

**III. Domain Code Interface Pattern** ✅ PASS
- [x] Domain code interfaces: `FiveApps.Campaigns` module exists
- [x] Web layer uses domain functions: Current `Show` LiveView follows pattern
- [x] No direct Ash calls: Existing code demonstrates compliance
- [x] Actor context handled: Current implementation passes `actor: socket.assigns.current_user`

**IV. Responsive & Accessible UI** ⚠️ REQUIRES ATTENTION
- [ ] Semantic HTML5: Checkboxes must have proper labels
- [x] Tailwind CSS + DaisyUI: Already in use
- [x] Responsive layout: Existing modal structure is responsive
- [ ] ARIA labels: Must add for checkboxes and badge elements
- [ ] Keyboard navigation: Checkboxes naturally support this
- [x] Form labels and validation: Will follow existing patterns
- [ ] Color contrast: Must verify badge colors meet WCAG AA

**V. Iterative Migration Workflow** ✅ PASS (with plan)
- [ ] Use `mix ash.codegen --dev` for iteration: Planned workflow
- [ ] Generate final migration with `mix ash.codegen crew_member_status`: Final step
- [ ] Test migrations in development: Standard practice

**Summary**: Constitution check passes with action items for accessibility (ARIA labels, color contrast verification) and TDD compliance (tests first). No violations requiring Complexity Tracking.

### Post-Design Review

After completing Phase 0 (Research) and Phase 1 (Design), re-evaluating constitution compliance:

**I. Ash Framework Domain-Driven Design** ✅ PASS
- [x] Data model uses Ash resource attributes (boolean fields on CrewMember)
- [x] Update action accepts new attributes
- [x] No new resources or relationships needed
- [x] Migration via `mix ash.codegen` workflow documented

**II. Test-Driven Development (TDD)** ✅ PASS
- [x] Quickstart guide specifies test-first approach for all phases
- [x] Test examples provided for resource, LiveView, and UI testing
- [x] Red-Green-Refactor cycle documented in implementation steps

**III. Domain Code Interface Pattern** ✅ PASS
- [x] No new domain interfaces needed (existing `update_crew_member` handles new attributes)
- [x] LiveView continues to use domain functions, not direct Ash calls
- [x] Actor context maintained in all operations

**IV. Responsive & Accessible UI** ✅ PASS (with implementation requirements)
- [x] ARIA labels specified for badges in implementation
- [x] Semantic checkbox inputs with proper labels
- [x] Color contrast verification included in manual testing checklist
- [x] Keyboard navigation naturally supported by checkboxes
- [x] DaisyUI components provide responsive, accessible defaults

**V. Iterative Migration Workflow** ✅ PASS
- [x] Quickstart documents `mix ash.codegen --dev` for iteration
- [x] Final named migration with `mix ash.codegen crew_member_status` documented
- [x] Migration is reversible (down function drops columns)

**Final Assessment**: All constitution principles satisfied. Design is ready for implementation.

## Project Structure

### Documentation (this feature)

```
specs/002-as-a-player/
├── spec.md              # Feature specification (complete)
├── plan.md              # This file (/speckit.plan command output)
├── research.md          # Phase 0 output (/speckit.plan command)
├── data-model.md        # Phase 1 output (/speckit.plan command)
├── quickstart.md        # Phase 1 output (/speckit.plan command)
├── contracts/           # Phase 1 output (/speckit.plan command)
│   └── crew_member_update.md  # Update action contract
├── checklists/
│   └── requirements.md  # Specification quality checklist (complete)
└── tasks.md             # Phase 2 output (/speckit.tasks command - NOT created by /speckit.plan)
```

### Source Code (repository root)

```
lib/
├── five_apps/
│   ├── campaigns/
│   │   ├── crew_member.ex           # [MODIFY] Add is_kia and is_sick_bay attributes
│   │   └── changes/
│   │       └── ensure_single_leader.ex  # [REFERENCE] Pattern for custom changes
│   └── campaigns.ex                  # [REFERENCE] Domain code interfaces
│
└── five_apps_web/
    ├── live/
    │   └── campaigns/
    │       ├── show.ex               # [MODIFY] Add filtering logic
    │       └── show.html.heex        # [MODIFY] Add checkboxes and badges
    └── components/
        └── daisy_ui_components.ex    # [REFERENCE] Badge component already available

test/
├── five_apps/
│   └── campaigns/
│       └── crew_member_test.exs      # [CREATE] Tests for status attributes
└── five_apps_web/
    └── live/
        └── campaigns/
            └── show_test.exs         # [MODIFY] Add tests for status and filtering

priv/repo/migrations/
└── [timestamp]_add_crew_member_status_fields.exs  # [GENERATE via ash.codegen]
```

**Structure Decision**: This is a Phoenix/LiveView web application using the Ash Framework. The codebase follows a standard Phoenix structure with domain logic in `lib/five_apps/` (Ash resources and domains) and web layer in `lib/five_apps_web/` (LiveViews, controllers, components). Tests mirror the source structure. Database migrations are generated via `mix ash.codegen` based on resource changes.

**Key Files**:
- **Resource definition**: `lib/five_apps/campaigns/crew_member.ex` - Ash resource with attributes, actions, relationships
- **Domain interface**: `lib/five_apps/campaigns.ex` - Code interfaces for web layer
- **LiveView controller**: `lib/five_apps_web/live/campaigns/show.ex` - Handles events, manages state
- **LiveView template**: `lib/five_apps_web/live/campaigns/show.html.heex` - UI rendering
- **Tests**: `test/five_apps_web/live/campaigns/show_test.exs` - LiveView integration tests

## Complexity Tracking

*Fill ONLY if Constitution Check has violations that must be justified*

No constitutional violations. All constitution principles can be followed without exceptions.
