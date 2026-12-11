# Research: Crew Member Species Selection

**Feature**: 004-as-a-player
**Date**: 2026-01-22

## Technical Decisions

### Decision 1: Database-Driven Species vs Hard-Coded Enum

**Decision**: Store species and subtypes in database tables (Species, SpeciesSubtype)

**Rationale**:
- User explicitly requested species not be hard-coded
- Enables future extensibility without code changes
- Allows for potential admin interface to manage species
- Follows normalized database design principles
- Maintains data integrity through foreign key relationships

**Alternatives Considered**:
1. **Elixir Atoms/Enums**: Simpler but requires code deployment for changes. Rejected per user requirement.
2. **JSON configuration file**: Easy to edit but no referential integrity. Rejected for data integrity concerns.
3. **Hybrid (enum + database)**: Unnecessary complexity. Rejected.

### Decision 2: Species-Subtype Relationship Model

**Decision**: Two separate tables with one-to-many relationship (Species has_many SpeciesSubtypes)

**Rationale**:
- Clear parent-child relationship
- Subtypes only make sense in context of their parent species
- Enables validation: subtype must belong to selected species
- Allows species without subtypes (Baseline Human, Bot)

**Alternatives Considered**:
1. **Single table with type column**: Less normalized, harder to query subtypes for a species. Rejected.
2. **Many-to-many**: Overkill, subtypes don't belong to multiple species. Rejected.

### Decision 3: CrewMember Species Storage

**Decision**: Replace existing `species` string field with `species_id` foreign key. Add optional `species_subtype_id` foreign key.

**Rationale**:
- Maintains referential integrity
- Enables efficient joins and lookups
- Allows validation at database level
- Supports existing data migration (null species_id indicates legacy data)

**Alternatives Considered**:
1. **Keep string field alongside FK**: Redundant data, sync issues. Rejected.
2. **Store species name as string with subtype FK only**: Inconsistent model. Rejected.

### Decision 4: Seed Data Strategy

**Decision**: Create database seed file with initial species and subtypes. Run on migration or setup.

**Rationale**:
- Species data is static reference data
- Ensures consistent data across environments
- Seed file serves as documentation of valid values

**Implementation**:
- Create `priv/repo/seeds/species_seeds.exs`
- Call from main `seeds.exs` or migration
- Idempotent inserts (create if not exists)

### Decision 5: UI Component Pattern

**Decision**: Use cascading select dropdowns with LiveView phx-change events

**Rationale**:
- Species dropdown always visible
- Subtype dropdown shows/hides based on species selection
- LiveView handles state without page reload
- Consistent with existing form patterns in the codebase

**Implementation**:
- Add `@species_options` and `@subtype_options` assigns
- Filter subtypes based on selected species_id
- Clear subtype when species changes to one without subtypes

### Decision 6: Backward Compatibility

**Decision**: Allow null `species_id` for existing crew members; migrate data via edit flow

**Rationale**:
- Non-destructive migration preserves existing data
- Users update species when editing crew members
- Avoids data loss or guessing during migration
- Simple migration with just schema changes

**Alternatives Considered**:
1. **Forced migration with default species**: May assign incorrect species. Rejected.
2. **Migration script to parse existing species strings**: Complex, error-prone. Rejected.

## Best Practices Applied

### Ash Framework Patterns

1. **Read-only reference data**: Species and SpeciesSubtype resources with only `:read` actions (seeded data)
2. **Relationship loading**: Use `load: [:species, :species_subtype]` when fetching crew members
3. **Validation**: Custom validation to ensure subtype belongs to selected species
4. **Code interfaces**: Add `list_species/1`, `list_species_subtypes/2` to domain

### LiveView Form Patterns

1. **Dynamic form fields**: Show/hide subtype dropdown based on species selection
2. **Form validation**: Server-side validation with AshPhoenix.Form
3. **Optimistic UI**: Show immediate feedback on species selection

### Testing Patterns

1. **Seed data in tests**: Create species/subtypes in test setup
2. **Factory pattern**: Add species generators to test helpers
3. **Integration tests**: Test full create/edit flow with species selection
