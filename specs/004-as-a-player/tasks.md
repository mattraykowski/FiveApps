# Tasks: Crew Member Species Selection

**Input**: Design documents from `/specs/004-as-a-player/`
**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/

**Tests**: Included per Constitution Principle II (Test-Driven Development)

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`
- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project verification and structure preparation

- [x] T001 Verify existing project structure supports new resources in lib/five_apps/campaigns/
- [x] T002 [P] Verify test structure exists at test/five_apps/campaigns/
- [x] T003 [P] Verify Campaigns domain module at lib/five_apps/campaigns.ex supports new resources

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Create Species and SpeciesSubtype resources that ALL user stories depend on

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

### Tests for Foundation

- [x] T004 Write failing tests for Species resource CRUD in test/five_apps/campaigns/species_test.exs
- [x] T005 [P] Write failing tests for SpeciesSubtype resource CRUD in test/five_apps/campaigns/species_subtype_test.exs

### Implementation for Foundation

- [x] T006 Create Species Ash resource with all attributes in lib/five_apps/campaigns/species.ex
- [x] T007 [P] Create SpeciesSubtype Ash resource with species relationship in lib/five_apps/campaigns/species_subtype.ex
- [x] T008 Add Species code interfaces to domain in lib/five_apps/campaigns.ex
- [x] T009 Add SpeciesSubtype code interfaces to domain in lib/five_apps/campaigns.ex
- [x] T010 Generate database migrations with mix ash.codegen --dev
- [x] T011 Run migrations and verify all foundation tests pass
- [x] T012 Create seed data file with all species and subtypes in priv/repo/seeds/species_seeds.exs
- [x] T013 Run seeds and verify data exists in database

**Checkpoint**: Foundation ready - Species and SpeciesSubtype resources exist with seed data. User story implementation can now begin.

---

## Phase 3: User Story 1 - Select Species When Creating Crew Member (Priority: P1) 🎯 MVP

**Goal**: Players can select a species from a dropdown when creating a new crew member

**Independent Test**: Create a new crew member, select "Baseline Human" or "Bot" species, verify the species is saved correctly

### Tests for User Story 1

- [x] T014 [US1] Write failing tests for CrewMember species_id relationship in test/five_apps/campaigns/crew_member_test.exs
- [x] T015 [P] [US1] Write failing tests for species validation (species without subtypes) in test/five_apps/campaigns/crew_member_test.exs
- [x] T016 [P] [US1] Write failing LiveView test for species dropdown display in test/five_apps_web/live/campaigns/crew_member_species_test.exs

### Implementation for User Story 1

- [x] T017 [US1] Add species_id attribute and belongs_to relationship to CrewMember resource in lib/five_apps/campaigns/crew_member.ex
- [x] T018 [US1] Update CrewMember create action to accept species_id in lib/five_apps/campaigns/crew_member.ex
- [x] T019 [US1] Update CrewMember update action to accept species_id in lib/five_apps/campaigns/crew_member.ex
- [x] T020 [US1] Add @species_options assign to show.ex mount function in lib/five_apps_web/live/campaigns/show.ex
- [x] T021 [US1] Add species dropdown to create crew member modal in lib/five_apps_web/live/campaigns/show.html.heex
- [x] T022 [US1] Update validate_crew_member event handler to load species in lib/five_apps_web/live/campaigns/show.ex
- [x] T023 [US1] Update save_crew_member event handler to include species_id in lib/five_apps_web/live/campaigns/show.ex
- [x] T024 [US1] Generate dev migration for species_id field with mix ash.codegen --dev
- [x] T025 [US1] Verify all User Story 1 tests pass

**Checkpoint**: User Story 1 complete - players can select species (without subtypes) when creating crew members. This is the MVP.

---

## Phase 4: User Story 2 - Select Primary Alien Subtype (Priority: P2)

**Goal**: Players can select a subtype when creating a Primary Alien crew member

**Independent Test**: Create a crew member, select "Primary Alien", then select "K'Erin" subtype, verify both are saved

### Tests for User Story 2

- [x] T026 [US2] Write failing tests for CrewMember species_subtype_id relationship in test/five_apps/campaigns/crew_member_test.exs
- [x] T027 [P] [US2] Write failing tests for subtype validation (required when species has_subtypes) in test/five_apps/campaigns/crew_member_test.exs
- [x] T028 [P] [US2] Write failing tests for subtype must belong to species validation in test/five_apps/campaigns/crew_member_test.exs
- [x] T029 [P] [US2] Write failing LiveView test for subtype dropdown visibility in test/five_apps_web/live/campaigns/crew_member_species_test.exs

### Implementation for User Story 2

- [x] T030 [US2] Add species_subtype_id attribute and belongs_to relationship to CrewMember in lib/five_apps/campaigns/crew_member.ex
- [x] T031 [US2] Create custom validation change for species/subtype consistency in lib/five_apps/campaigns/changes/validate_species_subtype.ex
- [x] T032 [US2] Add validation change to CrewMember create and update actions in lib/five_apps/campaigns/crew_member.ex
- [x] T033 [US2] Add @subtype_options and @show_subtype_dropdown assigns to show.ex in lib/five_apps_web/live/campaigns/show.ex
- [x] T034 [US2] Add subtype dropdown (conditionally visible) to create crew member modal in lib/five_apps_web/live/campaigns/show.html.heex
- [x] T035 [US2] Update validate_crew_member to filter subtypes by species_id in lib/five_apps_web/live/campaigns/show.ex
- [x] T036 [US2] Clear subtype when species changes to one without subtypes in lib/five_apps_web/live/campaigns/show.ex
- [x] T037 [US2] Generate dev migration for species_subtype_id field with mix ash.codegen --dev
- [x] T038 [US2] Verify all User Story 2 tests pass

**Checkpoint**: User Story 2 complete - players can select Primary Alien with subtype.

---

## Phase 5: User Story 3 - Select Strange Character Subtype (Priority: P3)

**Goal**: Players can select a subtype when creating a Strange Character crew member

**Independent Test**: Create a crew member, select "Strange Character", then select "Mutant" subtype, verify both are saved

### Tests for User Story 3

- [x] T039 [US3] Write failing tests for Strange Character subtype validation in test/five_apps/campaigns/crew_member_test.exs
- [x] T040 [P] [US3] Write failing LiveView test for Strange Character subtype dropdown options in test/five_apps_web/live/campaigns/crew_member_species_test.exs

### Implementation for User Story 3

- [x] T041 [US3] Verify subtype dropdown shows all 18 Strange Character subtypes in lib/five_apps_web/live/campaigns/show.html.heex
- [x] T042 [US3] Verify subtype validation works for Strange Character species in lib/five_apps/campaigns/changes/validate_species_subtype.ex
- [x] T043 [US3] Verify all User Story 3 tests pass

**Checkpoint**: User Story 3 complete - players can select Strange Character with subtype.

---

## Phase 6: User Story 4 - Edit Existing Crew Member Species (Priority: P4)

**Goal**: Players can change species and subtype when editing an existing crew member

**Independent Test**: Edit an existing crew member, change species from "Baseline Human" to "Primary Alien" with subtype "Swift", verify changes are saved

### Tests for User Story 4

- [x] T044 [US4] Write failing tests for updating crew member species in test/five_apps/campaigns/crew_member_test.exs
- [x] T045 [P] [US4] Write failing tests for clearing subtype when changing to species without subtypes in test/five_apps/campaigns/crew_member_test.exs
- [x] T046 [P] [US4] Write failing LiveView test for edit modal species pre-population in test/five_apps_web/live/campaigns/crew_member_species_test.exs

### Implementation for User Story 4

- [x] T047 [US4] Add species dropdown to edit crew member modal in lib/five_apps_web/live/campaigns/show.html.heex
- [x] T048 [US4] Add subtype dropdown to edit crew member modal in lib/five_apps_web/live/campaigns/show.html.heex
- [x] T049 [US4] Pre-populate species and subtype in edit form in lib/five_apps_web/live/campaigns/show.ex
- [x] T050 [US4] Update validate_edit_crew_member event handler for species changes in lib/five_apps_web/live/campaigns/show.ex
- [x] T051 [US4] Update save_edit_crew_member event handler to include species fields in lib/five_apps_web/live/campaigns/show.ex
- [x] T052 [US4] Verify all User Story 4 tests pass

**Checkpoint**: User Story 4 complete - players can edit species and subtype on existing crew members.

---

## Phase 7: User Story 5 - Display Species and Subtype in Crew List (Priority: P5)

**Goal**: Display species and subtype in the crew member card/list view

**Independent Test**: Create crew members with different species/subtypes, verify they display correctly in the crew list

### Tests for User Story 5

- [x] T053 [US5] Write failing LiveView test for species display in crew card in test/five_apps_web/live/campaigns/crew_member_species_test.exs
- [x] T054 [P] [US5] Write failing LiveView test for species with subtype display format in test/five_apps_web/live/campaigns/crew_member_species_test.exs

### Implementation for User Story 5

- [x] T055 [US5] Update fetch_campaign to load species and species_subtype relationships in lib/five_apps_web/live/campaigns/show.ex
- [x] T056 [US5] Create helper function to format species display (with/without subtype) in lib/five_apps_web/live/campaigns/show.ex
- [x] T057 [US5] Update crew member card to display formatted species in lib/five_apps_web/live/campaigns/show.html.heex
- [x] T058 [US5] Handle legacy crew members (null species_id) with fallback to string field in lib/five_apps_web/live/campaigns/show.html.heex
- [x] T059 [US5] Verify all User Story 5 tests pass

**Checkpoint**: User Story 5 complete - species and subtype display correctly in crew list.

---

## Phase 8: Polish & Cross-Cutting Concerns

**Purpose**: Final cleanup, migration, and validation

- [x] T060 Generate final named migration with mix ash.codegen crew_member_species
- [x] T061 [P] Run mix format to ensure code formatting
- [x] T062 [P] Run mix credo --strict and fix any issues
- [x] T063 Run full test suite with mix test
- [x] T064 Manual UI testing for all species/subtype combinations
- [x] T065 Verify all acceptance scenarios from spec.md pass

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - BLOCKS all user stories
- **User Stories (Phase 3-7)**: All depend on Foundational phase completion
  - US1 is prerequisite for US2-US5 (need species_id infrastructure)
  - US2 is prerequisite for US3 (subtype infrastructure)
  - US4 depends on US2 (edit needs subtype handling)
  - US5 can start after US2 (needs species/subtype relationships)
- **Polish (Phase 8)**: Depends on all desired user stories being complete

### User Story Dependencies

- **User Story 1 (P1)**: Can start after Foundational (Phase 2) - No dependencies on other stories
- **User Story 2 (P2)**: Depends on US1 (needs species_id field and validation infrastructure)
- **User Story 3 (P3)**: Depends on US2 (uses same subtype infrastructure, just verifies Strange Character works)
- **User Story 4 (P4)**: Depends on US2 (edit modal needs subtype handling)
- **User Story 5 (P5)**: Depends on US2 (display needs species relationships loaded)

### Within Each User Story

- Tests MUST be written and FAIL before implementation (TDD per Constitution)
- Resources before UI
- UI components before event handlers
- Story complete before moving to next priority

### Parallel Opportunities

- Foundation tests T004, T005 can run in parallel
- Foundation resources T006, T007 can run in parallel
- Within each story, tests marked [P] can run in parallel
- US3 and US5 can potentially run in parallel after US2 completion

---

## Parallel Example: Foundation Phase

```bash
# Launch all foundation tests together:
Task: "Write failing tests for Species resource CRUD in test/five_apps/campaigns/species_test.exs"
Task: "Write failing tests for SpeciesSubtype resource CRUD in test/five_apps/campaigns/species_subtype_test.exs"

# After tests fail, launch both resources together:
Task: "Create Species Ash resource with all attributes in lib/five_apps/campaigns/species.ex"
Task: "Create SpeciesSubtype Ash resource with species relationship in lib/five_apps/campaigns/species_subtype.ex"
```

---

## Parallel Example: User Story 1

```bash
# Launch all US1 tests together:
Task: "Write failing tests for CrewMember species_id relationship"
Task: "Write failing tests for species validation"
Task: "Write failing LiveView test for species dropdown display"

# After tests fail, implement in order:
# Models/Resources first, then UI components, then event handlers
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational (CRITICAL - blocks all stories)
3. Complete Phase 3: User Story 1
4. **STOP and VALIDATE**: Test User Story 1 independently
5. Deploy/demo if ready - players can create crew members with species (no subtypes)

### Incremental Delivery

1. Complete Setup + Foundational → Foundation ready
2. Add User Story 1 → Test independently → Deploy (MVP!)
3. Add User Story 2 → Test independently → Primary Alien subtypes work
4. Add User Story 3 → Test independently → Strange Character subtypes work
5. Add User Story 4 → Test independently → Edit functionality complete
6. Add User Story 5 → Test independently → Display complete
7. Each story adds value without breaking previous stories

### Parallel Team Strategy

With multiple developers after Foundational phase:

1. Developer A: User Story 1
2. After US1: Developer A continues US2, Developer B starts US3 tests (will block on US2 infrastructure)
3. After US2: Developer A does US4, Developer B completes US3, Developer C starts US5
4. Stories complete and integrate independently

---

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- Each user story should be independently completable and testable
- Verify tests fail before implementing (TDD per Constitution)
- Commit after each task or logical group
- Stop at any checkpoint to validate story independently
- Use `mix ash.codegen --dev` during development, final migration at end
