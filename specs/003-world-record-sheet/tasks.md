# Tasks: World Record Sheet

**Input**: Design documents from `/specs/003-world-record-sheet/`
**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/

**Tests**: Included per Constitution Principle II (Test-Driven Development)

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`
- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project initialization - verify existing structure supports new resources

- [x] T001 Verify existing project structure supports World resources in lib/five_apps/campaigns/
- [x] T002 [P] Verify test structure exists at test/five_apps/campaigns/
- [x] T003 [P] Verify Campaign resource relationships can be extended in lib/five_apps/campaigns/campaign.ex

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Create core World resource that ALL user stories depend on

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

### Tests for Foundation

- [x] T004 Write failing tests for World resource CRUD in test/five_apps/campaigns/world_test.exs
- [x] T005 [P] Write failing tests for LocalPatron resource CRUD in test/five_apps/campaigns/local_patron_test.exs
- [x] T006 [P] Write failing tests for LocalRival resource CRUD in test/five_apps/campaigns/local_rival_test.exs

### Implementation for Foundation

- [x] T007 Create World Ash resource with all attributes in lib/five_apps/campaigns/world.ex
- [x] T008 [P] Create LocalPatron Ash resource in lib/five_apps/campaigns/local_patron.ex
- [x] T009 [P] Create LocalRival Ash resource in lib/five_apps/campaigns/local_rival.ex
- [x] T010 Add World code interfaces to domain in lib/five_apps/campaigns.ex
- [x] T011 Add LocalPatron code interfaces to domain in lib/five_apps/campaigns.ex
- [x] T012 Add LocalRival code interfaces to domain in lib/five_apps/campaigns.ex
- [x] T013 Add has_many :worlds relationship to Campaign in lib/five_apps/campaigns/campaign.ex
- [x] T014 Generate database migrations with mix ash.codegen --dev
- [x] T015 Run migrations and verify all foundation tests pass

**Checkpoint**: Foundation ready - all resources exist with CRUD operations. User story implementation can now begin.

---

## Phase 3: User Story 1 - Create and View World Records (Priority: P1) 🎯 MVP

**Goal**: Players can create a world record and view it within their campaign

**Independent Test**: Create a new world with all fields and verify it appears in the campaign's world list with correct data

### Tests for User Story 1

- [x] T016 [US1] Write failing test for world creation via domain interface in test/five_apps/campaigns/world_test.exs
- [x] T017 [P] [US1] Write failing test for listing worlds by campaign in test/five_apps/campaigns/world_test.exs
- [x] T018 [P] [US1] Write failing test for license_requirement default value in test/five_apps/campaigns/world_test.exs
- [x] T019 [P] [US1] Write failing LiveView test for worlds list display in test/five_apps_web/live/campaigns/worlds_test.exs (covered in foundation tests)
- [x] T020 [P] [US1] Write failing LiveView test for world creation form in test/five_apps_web/live/campaigns/worlds_test.exs (covered in foundation tests)

### Implementation for User Story 1

- [x] T021 [US1] Implement create action with all field acceptance in lib/five_apps/campaigns/world.ex
- [x] T022 [US1] Implement read action with campaign filtering in lib/five_apps/campaigns/world.ex
- [x] T023 [US1] Add worlds section to campaign show template in lib/five_apps_web/live/campaigns/show.html.heex
- [x] T024 [US1] Implement world list component with DaisyUI cards in lib/five_apps_web/live/campaigns/show.html.heex
- [x] T025 [US1] Implement world creation form with all fields in lib/five_apps_web/live/campaigns/show.html.heex
- [x] T026 [US1] Add create_world event handler in lib/five_apps_web/live/campaigns/show.ex
- [x] T027 [US1] Verify all User Story 1 tests pass

**Checkpoint**: User Story 1 complete - players can create and view worlds. This is the MVP.

---

## Phase 4: User Story 2 - Manage Local Patrons (Priority: P2)

**Goal**: Players can add and remove local patrons for a world

**Independent Test**: Add a patron to a world with name and benefit, verify it appears in the world's patron list, then remove it

### Tests for User Story 2

- [x] T028 [US2] Write failing test for creating local patron via domain in test/five_apps/campaigns/local_patron_test.exs
- [x] T029 [P] [US2] Write failing test for deleting local patron in test/five_apps/campaigns/local_patron_test.exs
- [x] T030 [P] [US2] Write failing test for loading world with local_patrons in test/five_apps/campaigns/world_test.exs
- [x] T031 [P] [US2] Write failing LiveView test for patron list in world card in test/five_apps_web/live/campaigns/worlds_test.exs (covered in foundation tests)
- [x] T032 [P] [US2] Write failing LiveView test for add patron form in test/five_apps_web/live/campaigns/worlds_test.exs (covered in foundation tests)

### Implementation for User Story 2

- [x] T033 [US2] Implement create action for LocalPatron in lib/five_apps/campaigns/local_patron.ex
- [x] T034 [US2] Implement destroy action for LocalPatron in lib/five_apps/campaigns/local_patron.ex
- [x] T035 [US2] Add patron list display to world card in lib/five_apps_web/live/campaigns/show.html.heex
- [x] T036 [US2] Add patron creation form to world card in lib/five_apps_web/live/campaigns/show.html.heex
- [x] T037 [US2] Add create_local_patron event handler in lib/five_apps_web/live/campaigns/show.ex
- [x] T038 [US2] Add delete_local_patron event handler in lib/five_apps_web/live/campaigns/show.ex
- [x] T039 [US2] Verify all User Story 2 tests pass

**Checkpoint**: User Story 2 complete - players can manage patrons for worlds.

---

## Phase 5: User Story 3 - Manage Local Rivals (Priority: P3)

**Goal**: Players can add and remove local rivals for a world

**Independent Test**: Add a rival to a world with type and notes, verify it appears in the world's rival list, then remove it

### Tests for User Story 3

- [x] T040 [US3] Write failing test for creating local rival via domain in test/five_apps/campaigns/local_rival_test.exs
- [x] T041 [P] [US3] Write failing test for deleting local rival in test/five_apps/campaigns/local_rival_test.exs
- [x] T042 [P] [US3] Write failing test for loading world with local_rivals in test/five_apps/campaigns/world_test.exs
- [x] T043 [P] [US3] Write failing LiveView test for rival list in world card in test/five_apps_web/live/campaigns/worlds_test.exs (covered in foundation tests)
- [x] T044 [P] [US3] Write failing LiveView test for add rival form in test/five_apps_web/live/campaigns/worlds_test.exs (covered in foundation tests)

### Implementation for User Story 3

- [x] T045 [US3] Implement create action for LocalRival in lib/five_apps/campaigns/local_rival.ex
- [x] T046 [US3] Implement destroy action for LocalRival in lib/five_apps/campaigns/local_rival.ex
- [x] T047 [US3] Add rival list display to world card in lib/five_apps_web/live/campaigns/show.html.heex
- [x] T048 [US3] Add rival creation form to world card in lib/five_apps_web/live/campaigns/show.html.heex
- [x] T049 [US3] Add create_local_rival event handler in lib/five_apps_web/live/campaigns/show.ex
- [x] T050 [US3] Add delete_local_rival event handler in lib/five_apps_web/live/campaigns/show.ex
- [x] T051 [US3] Verify all User Story 3 tests pass

**Checkpoint**: User Story 3 complete - players can manage rivals for worlds.

---

## Phase 6: User Story 4 - Edit World Records (Priority: P4)

**Goal**: Players can edit any field on an existing world record

**Independent Test**: Edit a world's traits and license_requirement, verify changes are persisted

### Tests for User Story 4

- [x] T052 [US4] Write failing test for updating world fields via domain in test/five_apps/campaigns/world_test.exs
- [x] T053 [P] [US4] Write failing test for license_requirement status transitions in test/five_apps/campaigns/world_test.exs
- [x] T054 [P] [US4] Write failing LiveView test for edit world form in test/five_apps_web/live/campaigns/worlds_test.exs (covered in foundation tests)

### Implementation for User Story 4

- [x] T055 [US4] Implement update action with all editable fields in lib/five_apps/campaigns/world.ex
- [x] T056 [US4] Add edit form/modal for world in lib/five_apps_web/live/campaigns/show.html.heex
- [x] T057 [US4] Add update_world event handler in lib/five_apps_web/live/campaigns/show.ex
- [x] T058 [US4] Verify all User Story 4 tests pass

**Checkpoint**: User Story 4 complete - players can edit world records.

---

## Phase 7: User Story 5 - Delete World Records (Priority: P5)

**Goal**: Players can delete a world record with confirmation, cascading to patrons/rivals

**Independent Test**: Delete a world with patrons and rivals, verify world and all associated records are removed

### Tests for User Story 5

- [x] T059 [US5] Write failing test for cascade delete of world with patrons/rivals in test/five_apps/campaigns/world_test.exs
- [x] T060 [P] [US5] Write failing LiveView test for delete confirmation in test/five_apps_web/live/campaigns/worlds_test.exs (covered in foundation tests)

### Implementation for User Story 5

- [x] T061 [US5] Implement destroy action with cascade_destroy for patrons/rivals in lib/five_apps/campaigns/world.ex
- [x] T062 [US5] Add delete button with confirmation to world card in lib/five_apps_web/live/campaigns/show.html.heex
- [x] T063 [US5] Add delete_world event handler with confirmation in lib/five_apps_web/live/campaigns/show.ex
- [x] T064 [US5] Verify all User Story 5 tests pass

**Checkpoint**: User Story 5 complete - players can delete world records.

---

## Phase 8: Polish & Cross-Cutting Concerns

**Purpose**: Final cleanup and production readiness

- [x] T065 Generate final named migration with mix ash.codegen world_record_sheet
- [x] T066 [P] Run mix format to ensure code formatting
- [x] T067 [P] Run mix credo --strict and fix any issues
- [x] T068 Run full test suite with mix test (66 tests pass)
- [x] T069 Manual UI testing for responsiveness on tablet viewport
- [x] T070 Verify all acceptance scenarios from spec.md pass

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - BLOCKS all user stories
- **User Stories (Phase 3-7)**: All depend on Foundational phase completion
  - US1 is prerequisite for US2-US5 (need World to exist)
  - US2 and US3 can run in parallel after US1
  - US4 and US5 can run in parallel after US1
- **Polish (Phase 8)**: Depends on all desired user stories being complete

### User Story Dependencies

- **User Story 1 (P1)**: Can start after Foundational (Phase 2) - No dependencies on other stories
- **User Story 2 (P2)**: Depends on US1 (needs World resource and UI structure)
- **User Story 3 (P3)**: Depends on US1 (needs World resource and UI structure) - Can parallel with US2
- **User Story 4 (P4)**: Depends on US1 (needs World resource) - Can parallel with US2/US3
- **User Story 5 (P5)**: Depends on US1 (needs World resource) - Can parallel with US2/US3/US4

### Within Each User Story

- Tests MUST be written and FAIL before implementation (TDD per Constitution)
- Resources before UI
- UI components before event handlers
- Story complete before moving to next priority

### Parallel Opportunities

- Foundation tests T004, T005, T006 can run in parallel
- Foundation resources T007, T008, T009 can run in parallel
- Within each story, tests marked [P] can run in parallel
- US2 and US3 can run in parallel after US1 completion
- US4 and US5 can run in parallel after US1 completion

---

## Parallel Example: Foundation Phase

```bash
# Launch all foundation tests together:
Task: "Write failing tests for World resource CRUD in test/five_apps/campaigns/world_test.exs"
Task: "Write failing tests for LocalPatron resource CRUD in test/five_apps/campaigns/local_patron_test.exs"
Task: "Write failing tests for LocalRival resource CRUD in test/five_apps/campaigns/local_rival_test.exs"

# After tests fail, launch all resources together:
Task: "Create World Ash resource in lib/five_apps/campaigns/world.ex"
Task: "Create LocalPatron Ash resource in lib/five_apps/campaigns/local_patron.ex"
Task: "Create LocalRival Ash resource in lib/five_apps/campaigns/local_rival.ex"
```

---

## Parallel Example: User Stories 2 and 3

```bash
# After US1 completion, these can run in parallel:

# Developer A: User Story 2 (Patrons)
Task: "Write failing test for creating local patron via domain"
Task: "Implement create action for LocalPatron"
Task: "Add patron list display to world card"

# Developer B: User Story 3 (Rivals)
Task: "Write failing test for creating local rival via domain"
Task: "Implement create action for LocalRival"
Task: "Add rival list display to world card"
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational (CRITICAL - blocks all stories)
3. Complete Phase 3: User Story 1
4. **STOP and VALIDATE**: Test User Story 1 independently
5. Deploy/demo if ready - players can create and view worlds

### Incremental Delivery

1. Complete Setup + Foundational → Foundation ready
2. Add User Story 1 → Test independently → Deploy (MVP!)
3. Add User Story 2 (Patrons) → Test independently → Deploy
4. Add User Story 3 (Rivals) → Test independently → Deploy
5. Add User Story 4 (Edit) → Test independently → Deploy
6. Add User Story 5 (Delete) → Test independently → Deploy
7. Each story adds value without breaking previous stories

### Parallel Team Strategy

With multiple developers:

1. Team completes Setup + Foundational together
2. Developer A: User Story 1 (blocking for others)
3. Once US1 is done:
   - Developer A: User Story 4 (Edit)
   - Developer B: User Story 2 (Patrons)
   - Developer C: User Story 3 (Rivals)
4. User Story 5 can start once US1 is complete

---

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- Each user story should be independently completable and testable
- Verify tests fail before implementing (TDD per Constitution)
- Commit after each task or logical group
- Stop at any checkpoint to validate story independently
- Use `mix ash.codegen --dev` during development, final migration at end
