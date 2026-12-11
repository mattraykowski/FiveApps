# Research & Technical Decisions: Crew Member Status Management

**Feature**: Crew Member Status Management (KIA and Sick Bay)
**Date**: 2025-11-11
**Phase**: 0 - Research & Analysis

## Overview

This document captures research findings and technical decisions for implementing status tracking (KIA and In Sick Bay) for crew members in the Five Apps campaign management system.

## Research Areas

### 1. Data Model Design

**Decision**: Use two independent boolean fields (`is_kia` and `is_sick_bay`) on the `CrewMember` resource

**Rationale**:
- Boolean fields provide simple, clear semantics: a crew member either has a status or doesn't
- Two independent booleans allow crew members to have both statuses simultaneously (as specified in spec requirements FR-015)
- Follows existing pattern in codebase: `is_leader` attribute is already implemented as a boolean
- No need for a status enum since the spec explicitly allows both statuses to coexist
- Database indexing on boolean columns is efficient for filtering operations

**Alternatives Considered**:

1. **Single enum field (`:status` with values: `:active`, `:kia`, `:sick_bay`, `:both`)**
   - Rejected: Doesn't naturally support dual status; requires awkward `:both` value
   - Rejected: Would require migration if additional statuses are added later
   - Rejected: Filtering logic becomes more complex (checking enum values vs simple boolean checks)

2. **String field with comma-separated values**
   - Rejected: Violates database normalization principles
   - Rejected: Complex querying and filtering
   - Rejected: No database-level constraints or validation

3. **Separate status table with has_many relationship**
   - Rejected: Over-engineered for two simple boolean flags
   - Rejected: Adds unnecessary joins for every crew member query
   - Rejected: Increases database complexity for marginal benefit

**Implementation Details**:
- Add `is_kia` and `is_sick_bay` as boolean attributes with `default: false` and `allow_nil?: false`
- Make both attributes `public? true` to support JSON API if needed
- Add both fields to the `:update` action's `accept` list
- No custom validations needed (boolean fields are self-validating)

### 2. UI Component Design

**Decision**: Use DaisyUI checkbox components for status input and DaisyUI badge components for status display

**Rationale**:
- Checkboxes are semantically correct for boolean flags (checked = true, unchecked = false)
- DaisyUI checkbox component already provides proper styling and accessibility features
- Badge component is already used in the codebase (for crew member class display)
- Checkboxes provide clear visual feedback (checked/unchecked state)
- Native checkbox behavior supports keyboard navigation (Space to toggle)

**Alternatives Considered**:

1. **Toggle switches (DaisyUI `.toggle` component)**
   - Rejected: User input specifies checkboxes in requirements
   - Note: Toggle switches ARE already used for filtering (per user requirements), which is appropriate for show/hide actions
   - Decision: Use checkboxes for status assignment, toggles for filtering

2. **Radio buttons**
   - Rejected: Radio buttons imply mutual exclusivity, but spec requires supporting both statuses simultaneously
   - Rejected: Would need complex grouping logic to support "both" state

3. **Dropdown/Select**
   - Rejected: Less intuitive for simple boolean flags
   - Rejected: Requires more interactions (click to open, click to select)

**Checkbox Placement**: Inside the edit crew member modal, after the notes field and before action buttons (per user input: "The checkboxes for the KIA and In Sick Bay attributes should be in the Edit Crew Member modal")

**Badge Design**:
- Use DaisyUI `.badge` component with semantic colors
- KIA badge: `color="error"` (red, indicates fatal status)
- Sick Bay badge: `color="warning"` (yellow/orange, indicates temporary condition)
- Position: In the crew member card header, near the crew member name and class badge
- Both badges shown when both statuses are true (FR-016)

### 3. Filtering Implementation

**Decision**: Client-side filtering using LiveView assigns and conditional rendering

**Rationale**:
- Campaign crew sizes are small (~10-50 members typical for tabletop games)
- All crew members are already loaded for display (no pagination needed)
- Client-side filtering provides instant response (<100ms per spec SC-003)
- No server round-trip required for filter changes
- Simpler implementation: just conditional rendering in template
- Filter state managed in LiveView socket assigns (already pattern used: `show_kia`, `show_sick_bay`)

**Alternatives Considered**:

1. **Server-side filtering with database queries**
   - Rejected: Overkill for small datasets
   - Rejected: Adds latency (network round-trip for every filter change)
   - Rejected: More complex (requires query parameter passing, URL state management)

2. **JavaScript-based filtering (Alpine.js or custom JS)**
   - Rejected: Adds client-side JavaScript complexity
   - Rejected: Duplicates filtering logic outside of LiveView
   - Rejected: LiveView already provides reactivity without custom JS

**Filter UI**: Pre-existing toggle buttons will be used (per user input: "There are pre-existing placeholder toggle buttons that can be used for the filtering")

**Filter Logic**:
```elixir
# Pseudocode for template filtering
for crew_member <- @campaign.crew_members,
    show_crew_member?(crew_member, @show_kia, @show_sick_bay) do
  # render crew member card
end

# Filter function logic:
# - If show_kia = false and crew_member.is_kia = true → hide
# - If show_sick_bay = false and crew_member.is_sick_bay = true → hide
# - Otherwise → show
```

**Filter State Persistence**: Session-based only (stored in LiveView socket assigns, SC-007). No persistence across browser sessions per spec assumptions.

### 4. Accessibility Considerations

**Decision**: Ensure WCAG 2.1 Level AA compliance for all new UI elements

**Required Implementations**:

1. **Checkbox Labels**
   - Each checkbox must have an associated `<label>` element
   - Label text: "KIA (Killed In Action)" and "In Sick Bay"
   - Phoenix form helpers automatically associate labels with inputs

2. **Badge ARIA Labels**
   - Add `aria-label` to badge elements for screen readers
   - Example: `<.badge aria-label="Crew member is killed in action">KIA</.badge>`

3. **Color Contrast**
   - Verify DaisyUI error badge (red) meets WCAG AA contrast ratio (4.5:1) against background
   - Verify DaisyUI warning badge (yellow/orange) meets WCAG AA contrast ratio
   - Test with contrast checker tool during implementation

4. **Keyboard Navigation**
   - Checkboxes: Native support (Tab to focus, Space to toggle)
   - Toggle filters: Verify existing toggle buttons support keyboard (Enter/Space)
   - Modal: Verify existing modal keyboard navigation (Esc to close)

5. **Focus Indicators**
   - Verify DaisyUI checkbox has visible focus ring
   - Verify DaisyUI toggle has visible focus ring
   - Test with keyboard-only navigation

### 5. Testing Strategy

**Decision**: Follow TDD approach with ExUnit and Phoenix.LiveViewTest

**Test Levels**:

1. **Resource Tests** (`test/five_apps/campaigns/crew_member_test.exs`)
   - Test attribute defaults (is_kia: false, is_sick_bay: false)
   - Test update action accepts new attributes
   - Test both statuses can be true simultaneously
   - Test status persistence after update

2. **LiveView Integration Tests** (`test/five_apps_web/live/campaigns/show_test.exs`)
   - Test checkbox rendering in edit modal
   - Test form submission with status changes
   - Test badge rendering for each status
   - Test badge rendering for both statuses
   - Test filter toggle behavior (show/hide crew members)
   - Test filter state persistence during tab navigation

**Test-First Workflow**:
1. Write failing test for resource attribute
2. Add attribute to resource → test passes
3. Write failing test for UI checkbox
4. Add checkbox to template → test passes
5. Write failing test for badge display
6. Add badge rendering logic → test passes
7. Write failing test for filtering
8. Implement filtering logic → test passes

### 6. Migration Strategy

**Decision**: Use Ash Framework's iterative migration workflow

**Workflow**:
1. Add `is_kia` and `is_sick_bay` attributes to `CrewMember` resource
2. Run `mix ash.codegen --dev` to generate and apply dev migration
3. Test in development environment
4. Iterate if needed with `mix ash.codegen --dev` (dev migrations are squashed)
5. When feature is complete, run `mix ash.codegen crew_member_status` for final migration
6. Dev migrations are automatically rolled back and squashed into final migration

**Migration Content**:
```sql
ALTER TABLE crew_members
  ADD COLUMN is_kia BOOLEAN NOT NULL DEFAULT FALSE,
  ADD COLUMN is_sick_bay BOOLEAN NOT NULL DEFAULT FALSE;
```

**Rollback Strategy**:
- Migration is reversible: drop columns in `down` function
- No data migration needed (all existing crew members default to false for both statuses)
- No breaking changes to existing data model

### 7. Performance Considerations

**Decision**: No performance optimizations needed for initial implementation

**Analysis**:
- Crew member lists are small (<50 members typical)
- Two additional boolean columns add minimal storage (2 bytes per row)
- Boolean columns are efficiently indexed by PostgreSQL if needed later
- Client-side filtering is instant for datasets of this size
- LiveView rendering performance is excellent for small lists

**Future Optimization Opportunities** (not needed now):
- Add database index on `is_kia` and `is_sick_bay` if campaigns grow to 100+ crew members
- Implement virtual scrolling if crew lists exceed 100 members
- Consider pagination if datasets grow significantly

## Summary of Technical Decisions

| Area | Decision | Key Rationale |
|------|----------|---------------|
| Data Model | Two independent boolean fields | Simple, flexible, follows existing patterns |
| Status Input | DaisyUI checkbox components | Semantically correct, accessible, user-specified |
| Status Display | DaisyUI badge components | Existing pattern, semantic colors, accessible |
| Filtering | Client-side with LiveView assigns | Instant response, simple implementation, small datasets |
| Filter Controls | Existing toggle buttons | User-specified, already implemented |
| Testing | TDD with ExUnit + LiveViewTest | Constitutional requirement, best practice |
| Migration | Ash iterative workflow | Constitutional requirement, allows iteration |
| Accessibility | WCAG 2.1 AA compliance | Constitutional requirement, good UX |

## Dependencies & Integration Points

**Existing Code**:
- `FiveApps.Campaigns.CrewMember` resource (extend with new attributes)
- `FiveAppsWeb.Campaigns.Show` LiveView (add filtering logic)
- `show.html.heex` template (add checkboxes and badges)
- DaisyUI components (`.checkbox`, `.badge`, `.toggle`)

**No New Dependencies Required**:
- All necessary libraries already in project
- All UI components already available
- No external API calls needed
- No new Ash extensions required

## Risk Assessment

**Low Risk Areas**:
- Data model changes (simple boolean additions)
- Filtering logic (straightforward conditional rendering)
- UI components (using existing, tested components)

**Medium Risk Areas**:
- Accessibility compliance (requires manual testing and verification)
- Color contrast (DaisyUI default colors may need adjustment)

**Mitigation Strategies**:
- Manual accessibility testing with keyboard navigation
- Color contrast verification with automated tools
- Screen reader testing (if available)
- Cross-browser testing (Chrome, Firefox, Safari)

## Open Questions

None - all technical decisions resolved during research phase. User input clarified implementation details:
- ✅ Checkboxes in edit modal (not separate UI)
- ✅ Use existing toggle buttons for filtering (not new controls)
