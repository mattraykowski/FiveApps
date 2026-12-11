# Research: World Record Sheet

**Feature**: 003-world-record-sheet
**Date**: 2026-01-16

## Research Summary

All technical context items have been resolved through analysis of the existing codebase. No external research was required as the implementation follows established patterns.

## Decisions

### 1. Resource Organization

**Decision**: World, LocalPatron, and LocalRival will be Ash resources in the FiveApps.Campaigns domain

**Rationale**:
- Worlds are campaign-specific data, belonging to the same domain as Campaign, CrewMember, Ship, Stash
- Existing pattern shows all campaign-related resources use `domain: FiveApps.Campaigns`
- Follows Constitution Principle I (Ash Framework Domain-Driven Design)

**Alternatives Considered**:
- Separate `FiveApps.Worlds` domain - rejected because worlds are intrinsically part of campaign gameplay, not a separate bounded context

### 2. Relationship Structure

**Decision**:
- World `belongs_to` Campaign (many-to-one)
- LocalPatron `belongs_to` World (many-to-one)
- LocalRival `belongs_to` World (many-to-one)

**Rationale**:
- Matches established pattern (CrewMember belongs_to Campaign, Weapon belongs_to CrewMember)
- Enables cascade deletion when parent is destroyed
- Allows loading associated entities through Ash relationships

**Alternatives Considered**:
- Embedded schema for patrons/rivals - rejected because they need individual CRUD operations and may grow in complexity

### 3. License Requirement Implementation

**Decision**: Use Ash atom constraint with `:one_of` validation for the three allowed values

**Rationale**:
- Matches existing pattern in Campaign resource for `status` and `difficulty` attributes
- Provides database-level constraint and Elixir-level validation
- Values: `:no`, `:yes`, `:yes_and_obtained` (atom format following Elixir conventions)

**Alternatives Considered**:
- String field with validation - rejected because atoms provide better type safety and pattern matching
- Boolean + boolean pattern - rejected because three states don't map well to two booleans

### 4. Cascade Deletion Strategy

**Decision**: Use `cascade_destroy` change pattern from Campaign resource

**Rationale**:
- When a World is deleted, its LocalPatrons and LocalRivals should be automatically deleted
- Existing pattern in Campaign.destroy action shows `change cascade_destroy(:stash, action: :destroy, after_action?: false)`
- Maintains referential integrity without orphaned records

**Alternatives Considered**:
- Database-level cascade via foreign key - rejected because Ash changes provide better control and hooks
- Manual deletion in application code - rejected because it's error-prone

### 5. Code Interface Naming

**Decision**: Follow existing naming convention from FiveApps.Campaigns module

**Rationale**:
- Existing patterns: `list_campaigns`, `get_campaign`, `create_campaign`, `update_campaign`, `delete_campaign`
- New interfaces: `list_worlds`, `get_world`, `create_world`, `update_world`, `delete_world`
- Patron/Rival interfaces: `create_local_patron`, `delete_local_patron`, etc.

**Alternatives Considered**:
- Nested module interfaces - rejected because flat structure matches existing pattern

### 6. UI Integration

**Decision**: Add worlds section to existing Campaign show page with expandable world cards

**Rationale**:
- Worlds are part of campaign context, not a separate top-level navigation
- Matches how crew members and ship are displayed in campaign view
- Users should see all campaign data in one place

**Alternatives Considered**:
- Separate worlds page with navigation - rejected because it fragments the campaign view experience
- Tab-based interface - possible future enhancement but not required for MVP

## Outstanding Items

None - all technical decisions resolved. Ready for Phase 1 design.
