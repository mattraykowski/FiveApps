# Tasks: Crew Member Status Management (KIA and Sick Bay)

**Feature Branch**: `002-as-a-player`
**Input**: Design documents from `/specs/002-as-a-player/`
**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/

**Tests**: Following TDD approach as specified in project constitution - tests are written FIRST before implementation.

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

**Implementation status**: All tasks were completed in PR #2. As shipped, the KIA filter defaults to off (KIA crew hidden) rather than on (T055 updated to match), and filter choices persist across campaign tabs but reset on a fresh page load. T049's test is "filter choices are kept when switching to another tab and back" in `test/five_apps_web/live/campaigns/show_test.exs`.

## Format: `[ID] [P?] [Story] Description`
- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

## Path Conventions
- Phoenix/Elixir project structure
- `lib/five_apps/` - Domain logic (Ash resources)
- `lib/five_apps_web/` - Web layer (LiveViews, templates)
- `test/` - Test files mirroring source structure
- `priv/repo/migrations/` - Database migrations

---

## Phase 1: Setup (No User Story Work Yet)

**Purpose**: Project structure verification - no new setup needed, existing project

- [x] T001 Verify current branch is `002-as-a-player`
- [x] T002 Verify Elixir 1.18 and Phoenix dependencies are installed
- [x] T003 Verify PostgreSQL database is running and accessible
- [x] T004 Run existing test suite to ensure baseline passes (`mix test`)

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core data model changes that ALL user stories depend on

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

### Resource Definition Changes

- [x] T005 Add `is_kia` boolean attribute to CrewMember resource in `lib/five_apps/campaigns/crew_member.ex`
- [x] T006 Add `is_sick_bay` boolean attribute to CrewMember resource in `lib/five_apps/campaigns/crew_member.ex`
- [x] T007 Add `is_kia` and `is_sick_bay` to update action accept list in `lib/five_apps/campaigns/crew_member.ex`

### Database Migration

- [x] T008 Generate dev migration with `mix ash.codegen --dev` for new attributes
- [x] T009 Review generated migration to verify boolean columns with NOT NULL and DEFAULT false
- [x] T010 Run dev migration and verify database schema updated

**Checkpoint**: Foundation ready - CrewMember resource has status attributes, user story implementation can now begin

---

## Phase 3: User Story 1 - Mark Crew Member Status (Priority: P1) 🎯 MVP

**Goal**: Allow players to mark crew members as KIA or In Sick Bay when editing a crew member

**Independent Test**: Open crew member edit form, check status checkboxes, save, verify status is persisted and survives page reload

### Tests for User Story 1 (TDD - Write FIRST)

**NOTE: Write these tests FIRST, ensure they FAIL before implementation**

- [x] T011 [P] [US1] Create test file `test/five_apps/campaigns/crew_member_test.exs` if not exists
- [x] T012 [P] [US1] Write test: new crew member has default status values (is_kia: false, is_sick_bay: false) in `test/five_apps/campaigns/crew_member_test.exs`
- [x] T013 [P] [US1] Write test: can update crew member to KIA status in `test/five_apps/campaigns/crew_member_test.exs`
- [x] T014 [P] [US1] Write test: can update crew member to sick bay status in `test/five_apps/campaigns/crew_member_test.exs`
- [x] T015 [P] [US1] Write test: crew member can have both statuses simultaneously in `test/five_apps/campaigns/crew_member_test.exs`
- [x] T016 [US1] Run resource tests and verify they FAIL (`mix test test/five_apps/campaigns/crew_member_test.exs`)

### LiveView Tests for User Story 1 (TDD - Write FIRST)

- [x] T017 [P] [US1] Write test: edit modal shows is_kia checkbox in `test/five_apps_web/live/campaigns/show_test.exs`
- [x] T018 [P] [US1] Write test: edit modal shows is_sick_bay checkbox in `test/five_apps_web/live/campaigns/show_test.exs`
- [x] T019 [P] [US1] Write test: can mark crew member as KIA via edit form in `test/five_apps_web/live/campaigns/show_test.exs`
- [x] T020 [P] [US1] Write test: can mark crew member as In Sick Bay via edit form in `test/five_apps_web/live/campaigns/show_test.exs`
- [x] T021 [P] [US1] Write test: can mark crew member with both statuses via edit form in `test/five_apps_web/live/campaigns/show_test.exs`
- [x] T022 [US1] Run LiveView tests and verify they FAIL (`mix test test/five_apps_web/live/campaigns/show_test.exs`)

### Implementation for User Story 1

- [x] T023 [US1] Add KIA checkbox input field to edit crew member modal in `lib/five_apps_web/live/campaigns/show.html.heex` (after notes field, around line 419)
- [x] T024 [US1] Add Sick Bay checkbox input field to edit crew member modal in `lib/five_apps_web/live/campaigns/show.html.heex` (after KIA checkbox)
- [x] T025 [US1] Add section divider "Status" before checkboxes in `lib/five_apps_web/live/campaigns/show.html.heex`
- [x] T026 [US1] Run resource tests and verify they PASS (`mix test test/five_apps/campaigns/crew_member_test.exs`)
- [x] T027 [US1] Run LiveView tests and verify they PASS (`mix test test/five_apps_web/live/campaigns/show_test.exs`)
- [x] T028 [US1] Manual test: Open edit modal, check/uncheck statuses, save, verify persistence

**Checkpoint**: User Story 1 complete - Players can mark crew member status via edit form, all tests pass

---

## Phase 4: User Story 2 - Visual Status Indicators (Priority: P1) 🎯 MVP

**Goal**: Display visual badges on crew member cards showing KIA and Sick Bay status for quick identification

**Independent Test**: Mark crew member with status, view crew roster, verify appropriate badge appears on card without page refresh

### Tests for User Story 2 (TDD - Write FIRST)

- [x] T029 [P] [US2] Write test: KIA badge appears for crew member with is_kia=true in `test/five_apps_web/live/campaigns/show_test.exs`
- [x] T030 [P] [US2] Write test: Sick Bay badge appears for crew member with is_sick_bay=true in `test/five_apps_web/live/campaigns/show_test.exs`
- [x] T031 [P] [US2] Write test: no status badges appear for crew member with both statuses false in `test/five_apps_web/live/campaigns/show_test.exs`
- [x] T032 [P] [US2] Write test: both badges appear when crew member has both statuses true in `test/five_apps_web/live/campaigns/show_test.exs`
- [x] T033 [US2] Run badge tests and verify they FAIL (`mix test test/five_apps_web/live/campaigns/show_test.exs`)

### Implementation for User Story 2

- [x] T034 [US2] Add conditional KIA badge rendering in crew member card header in `lib/five_apps_web/live/campaigns/show.html.heex` (around line 173-175)
- [x] T035 [US2] Add conditional Sick Bay badge rendering in crew member card header in `lib/five_apps_web/live/campaigns/show.html.heex` (after KIA badge)
- [x] T036 [US2] Add ARIA label to KIA badge: `aria-label="Crew member is killed in action"` in `lib/five_apps_web/live/campaigns/show.html.heex`
- [x] T037 [US2] Add ARIA label to Sick Bay badge: `aria-label="Crew member is in sick bay"` in `lib/five_apps_web/live/campaigns/show.html.heex`
- [x] T038 [US2] Set KIA badge color to `error` (red) in `lib/five_apps_web/live/campaigns/show.html.heex`
- [x] T039 [US2] Set Sick Bay badge color to `warning` (yellow/orange) in `lib/five_apps_web/live/campaigns/show.html.heex`
- [x] T040 [US2] Run badge tests and verify they PASS (`mix test test/five_apps_web/live/campaigns/show_test.exs`)
- [x] T041 [US2] Manual test: Verify badge colors meet WCAG AA contrast ratio (4.5:1) using browser DevTools or contrast checker
- [x] T042 [US2] Manual test: Create crew members with different status combinations, verify correct badges appear

**Checkpoint**: User Story 2 complete - Visual badges display crew member status, all tests pass, accessibility verified

---

## Phase 5: User Story 3 - Filter Crew by Status (Priority: P2)

**Goal**: Allow players to filter crew roster to show/hide KIA and Sick Bay members using existing toggle controls

**Independent Test**: Toggle filter controls, verify crew members with matching statuses are shown or hidden appropriately

### Tests for User Story 3 (TDD - Write FIRST)

- [x] T043 [P] [US3] Write test: KIA crew members hidden when show_kia filter disabled in `test/five_apps_web/live/campaigns/show_test.exs`
- [x] T044 [P] [US3] Write test: KIA crew members visible when show_kia filter enabled in `test/five_apps_web/live/campaigns/show_test.exs`
- [x] T045 [P] [US3] Write test: Sick Bay crew members hidden when show_sick_bay filter disabled in `test/five_apps_web/live/campaigns/show_test.exs`
- [x] T046 [P] [US3] Write test: Sick Bay crew members visible when show_sick_bay filter enabled in `test/five_apps_web/live/campaigns/show_test.exs`
- [x] T047 [P] [US3] Write test: both filters disabled shows only active crew members in `test/five_apps_web/live/campaigns/show_test.exs`
- [x] T048 [P] [US3] Write test: both filters enabled shows all crew members in `test/five_apps_web/live/campaigns/show_test.exs`
- [x] T049 [P] [US3] Write test: filter state persists when navigating between tabs in `test/five_apps_web/live/campaigns/show_test.exs`
- [x] T050 [US3] Run filter tests and verify they FAIL (`mix test test/five_apps_web/live/campaigns/show_test.exs`)

### Implementation for User Story 3

- [x] T051 [US3] Add filter_crew_members/3 helper function to `lib/five_apps_web/live/campaigns/show.ex`
- [x] T052 [US3] Implement filtering logic: hide crew member if is_kia=true and show_kia=false in `lib/five_apps_web/live/campaigns/show.ex`
- [x] T053 [US3] Implement filtering logic: hide crew member if is_sick_bay=true and show_sick_bay=false in `lib/five_apps_web/live/campaigns/show.ex`
- [x] T054 [US3] Update crew member rendering loop to use filter_crew_members/3 in `lib/five_apps_web/live/campaigns/show.html.heex` (around line 164)
- [x] T055 [US3] Update mount/3 to set default show_kia to false (KIA hidden by default) in `lib/five_apps_web/live/campaigns/show.ex` (around line 39)
- [x] T056 [US3] Update mount/3 to set default show_sick_bay to true in `lib/five_apps_web/live/campaigns/show.ex` (around line 40)
- [x] T057 [US3] Verify existing toggle_crew_filter event handler works with "kia" and "sick-bay" values in `lib/five_apps_web/live/campaigns/show.ex` (around line 85-96)
- [x] T058 [US3] Run filter tests and verify they PASS (`mix test test/five_apps_web/live/campaigns/show_test.exs`)
- [x] T059 [US3] Manual test: Toggle KIA filter, verify KIA crew members show/hide
- [x] T060 [US3] Manual test: Toggle Sick Bay filter, verify sick bay crew members show/hide
- [x] T061 [US3] Manual test: Navigate to different tab and back, verify filter state persists

**Checkpoint**: User Story 3 complete - Filtering works correctly, all tests pass, filter state persists during navigation

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Final migration, cleanup, and validation across all user stories

### Final Migration

- [x] T062 Generate final named migration with `mix ash.codegen crew_member_status`
- [x] T063 Verify dev migrations were rolled back and squashed into final migration
- [x] T064 Review final migration file in `priv/repo/migrations/[timestamp]_crew_member_status.exs`
- [x] T065 Verify migration has proper down/0 function for rollback

### Full Test Suite

- [x] T066 Run complete test suite and verify all tests pass (`mix test`)
- [x] T067 Run tests with coverage to verify adequate coverage (`mix test --cover`)
- [x] T068 Fix any failing tests or warnings

### Code Quality

- [x] T069 [P] Run code formatter and verify formatting (`mix format`)
- [x] T070 [P] Run Credo strict mode and address critical issues (`mix credo --strict`)
- [x] T071 [P] Review all new code for proper function documentation (`@doc` and `@spec`)

### Accessibility Validation

- [x] T072 Manual test: Verify keyboard navigation works for all checkboxes (Tab to focus, Space to toggle)
- [x] T073 Manual test: Verify visible focus indicators on checkboxes and toggles
- [x] T074 Manual test: Test with screen reader (if available) to verify ARIA labels are announced
- [x] T075 Manual test: Verify KIA badge (error color) meets WCAG AA contrast ratio
- [x] T076 Manual test: Verify Sick Bay badge (warning color) meets WCAG AA contrast ratio

### Browser Testing

- [x] T077 [P] Test feature in Chrome browser (create, edit, filter crew member status)
- [x] T078 [P] Test feature in Firefox browser (create, edit, filter crew member status)
- [x] T079 [P] Test feature in Safari browser (create, edit, filter crew member status)

### End-to-End Validation

- [x] T080 Run through quickstart.md manual testing checklist
- [x] T081 Verify all acceptance scenarios from spec.md are met
- [x] T082 Verify all success criteria from spec.md are met (timing, persistence, visibility)

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - BLOCKS all user stories
- **User Story 1 (Phase 3)**: Depends on Foundational (Phase 2) - Can start after T010
- **User Story 2 (Phase 4)**: Depends on Foundational (Phase 2) - Can start after T010, technically independent of US1 but logically builds on it
- **User Story 3 (Phase 5)**: Depends on Foundational (Phase 2) and User Story 2 (Phase 4) - Requires badges to filter by
- **Polish (Phase 6)**: Depends on all user stories being complete

### User Story Dependencies

- **User Story 1 (P1)**: Can start after Foundational (Phase 2) - Independent
- **User Story 2 (P1)**: Can start after Foundational (Phase 2) - Logically depends on US1 for status data but technically independent
- **User Story 3 (P2)**: Depends on User Story 2 (needs badges to exist) - Not independent, requires US1 and US2

**Note**: While US1 and US2 are both P1, they should be implemented sequentially (US1 then US2) as US2 displays the status set by US1.

### Within Each User Story

**TDD Workflow** (Constitutional Requirement):
1. Write all tests for the story FIRST (marked with [P] can be written in parallel)
2. Run tests and verify they FAIL (Red phase)
3. Implement minimum code to pass tests (Green phase)
4. Refactor while keeping tests green (Refactor phase)
5. Move to next story

### Parallel Opportunities

**Setup Phase**:
- T002, T003, T004 can run in parallel

**Foundational Phase**:
- T005 and T006 can run in parallel (different attributes)

**User Story 1 - Test Writing**:
- T011-T015 (resource tests) can be written in parallel
- T017-T021 (LiveView tests) can be written in parallel

**User Story 2 - Test Writing**:
- T029-T032 (badge tests) can be written in parallel

**User Story 2 - Implementation**:
- T034-T039 (badge rendering) can be done in parallel if working on same template section

**User Story 3 - Test Writing**:
- T043-T049 (filter tests) can be written in parallel

**User Story 3 - Implementation**:
- T051-T053 (filter logic) must be sequential (same function)

**Polish Phase**:
- T069-T071 (code quality) can run in parallel
- T077-T079 (browser testing) can run in parallel

---

## Parallel Example: User Story 1

```bash
# Write all resource tests in parallel:
Task: "Write test: new crew member has default status values in test/five_apps/campaigns/crew_member_test.exs"
Task: "Write test: can update crew member to KIA status in test/five_apps/campaigns/crew_member_test.exs"
Task: "Write test: can update crew member to sick bay status in test/five_apps/campaigns/crew_member_test.exs"
Task: "Write test: crew member can have both statuses simultaneously in test/five_apps/campaigns/crew_member_test.exs"

# Write all LiveView tests in parallel:
Task: "Write test: edit modal shows is_kia checkbox in test/five_apps_web/live/campaigns/show_test.exs"
Task: "Write test: edit modal shows is_sick_bay checkbox in test/five_apps_web/live/campaigns/show_test.exs"
Task: "Write test: can mark crew member as KIA via edit form in test/five_apps_web/live/campaigns/show_test.exs"
Task: "Write test: can mark crew member as In Sick Bay via edit form in test/five_apps_web/live/campaigns/show_test.exs"
```

---

## Implementation Strategy

### MVP First (User Stories 1 & 2 Only)

Both User Story 1 and 2 are marked P1 (highest priority) and together form the MVP:

1. Complete Phase 1: Setup (T001-T004)
2. Complete Phase 2: Foundational (T005-T010) - **CRITICAL BLOCKER**
3. Complete Phase 3: User Story 1 (T011-T028) - Status editing capability
4. Complete Phase 4: User Story 2 (T029-T042) - Visual indicators
5. **STOP and VALIDATE**: Test US1 and US2 together independently
6. Deploy/demo if ready - Players can now mark and see crew member status

**MVP Delivers**:
- Players can mark crew members as KIA or In Sick Bay
- Visual badges show status at a glance
- All core functionality for status tracking

### Incremental Delivery

1. **Foundation** (T001-T010): Data model ready → No user-facing changes yet
2. **US1 Complete** (T011-T028): Status editing works → Players can set status but no visual feedback yet
3. **US2 Complete** (T029-T042): Visual badges added → MVP COMPLETE - Full status tracking with visual feedback
4. **US3 Complete** (T043-T061): Filtering added → Enhanced UX for large rosters
5. **Polish** (T062-T082): Production ready → Code quality, accessibility, cross-browser tested

### Sequential Implementation (Recommended)

**Single Developer**:
1. Setup + Foundational (T001-T010)
2. User Story 1 tests → implementation (T011-T028)
3. User Story 2 tests → implementation (T029-T042)
4. User Story 3 tests → implementation (T043-T061)
5. Polish (T062-T082)

**Estimated Time**: 3.5-4 hours total
- Phase 1-2: 30 min
- Phase 3 (US1): 60 min (30 min tests + 30 min implementation)
- Phase 4 (US2): 60 min (30 min tests + 30 min implementation)
- Phase 5 (US3): 60 min (30 min tests + 30 min implementation)
- Phase 6 (Polish): 30 min

### Parallel Team Strategy

**Two Developers**:
1. Both complete Setup + Foundational together (T001-T010)
2. Once T010 complete:
   - Developer A: User Story 1 (T011-T028)
   - Developer B: User Story 2 tests only (T029-T033)
3. After Developer A completes US1:
   - Developer A: User Story 3 (T043-T061)
   - Developer B: User Story 2 implementation (T034-T042)
4. Both: Polish together (T062-T082)

**Note**: US3 depends on US2 (needs badges), so cannot start until US2 implementation is complete.

---

## Task Validation

### Format Validation ✅

All tasks follow required format:
- ✅ All tasks start with `- [ ]` checkbox
- ✅ All tasks have sequential IDs (T001-T082)
- ✅ Parallelizable tasks marked with [P]
- ✅ User story tasks marked with [US1], [US2], or [US3]
- ✅ All tasks include file paths or commands
- ✅ Setup/Foundational/Polish tasks have no [US] label

### Task Count Summary

- **Total Tasks**: 82
- **Setup Phase**: 4 tasks
- **Foundational Phase**: 6 tasks (CRITICAL BLOCKER)
- **User Story 1 (P1)**: 18 tasks (12 tests + 6 implementation)
- **User Story 2 (P1)**: 14 tasks (5 tests + 9 implementation)
- **User Story 3 (P2)**: 19 tasks (8 tests + 11 implementation)
- **Polish Phase**: 21 tasks

### Parallel Opportunities Identified

- **Setup**: 3 parallel tasks
- **Foundational**: 2 parallel tasks
- **US1 Tests**: 5+5 parallel tasks (resource + LiveView)
- **US2 Tests**: 4 parallel tasks
- **US3 Tests**: 7 parallel tasks
- **Polish**: 6 parallel tasks (code quality + browser testing)

**Total Parallel Groups**: 8 opportunities for parallel execution

### Independent Test Criteria Per Story

**User Story 1**: Open edit form, check status boxes, save, reload page → Status persists
**User Story 2**: Set status on crew member → Badge appears on card immediately
**User Story 3**: Toggle filter controls → Crew members show/hide based on status

### Suggested MVP Scope

**MVP = User Stories 1 + 2** (both marked P1 in spec.md)
- Complete status tracking with visual feedback
- 32 total tasks (Setup + Foundational + US1 + US2)
- Estimated 2.5 hours implementation time
- Delivers complete, usable feature for players

**Enhanced = MVP + User Story 3** (P2 in spec.md)
- Adds filtering for large rosters
- 51 total tasks (Setup + Foundational + US1 + US2 + US3)
- Estimated 3.5 hours implementation time
- Full feature as specified

---

## Notes

- [P] tasks = different files or independent sections, can execute in parallel
- [Story] label maps task to specific user story from spec.md for traceability
- Each user story has independent test criteria and can be validated separately
- TDD approach: Write tests FIRST, verify they FAIL, then implement
- Follow Red-Green-Refactor cycle per constitution requirements
- Commit after completing each user story phase
- Stop at any checkpoint to validate story independently before proceeding
- US3 depends on US2 completion (needs badges to filter)
