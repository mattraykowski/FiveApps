# Quickstart: Crew Member Species Selection

**Feature**: 004-as-a-player
**Date**: 2026-01-22

## Development Workflow

### Prerequisites

- Elixir 1.18 installed
- PostgreSQL running
- Project dependencies installed (`mix deps.get`)
- Database created (`mix ecto.create`)

### Phase 1: Foundation Resources (TDD)

#### Step 1: Write Species Tests (Red)

```bash
# Create test file
touch test/five_apps/campaigns/species_test.exs

# Run tests - should fail
mix test test/five_apps/campaigns/species_test.exs
```

Test cases to write:
- List all species returns ordered results
- Species has correct attributes (name, code, has_subtypes, sort_order)

#### Step 2: Create Species Resource (Green)

```bash
# Create resource file
touch lib/five_apps/campaigns/species.ex

# Add resource to domain
# Edit lib/five_apps/campaigns.ex

# Generate migration
mix ash.codegen --dev

# Run tests - should pass
mix test test/five_apps/campaigns/species_test.exs
```

#### Step 3: Write SpeciesSubtype Tests (Red)

```bash
# Create test file
touch test/five_apps/campaigns/species_subtype_test.exs

# Run tests - should fail
mix test test/five_apps/campaigns/species_subtype_test.exs
```

Test cases to write:
- List subtypes for a species
- Subtype belongs to correct species
- Subtypes ordered by sort_order

#### Step 4: Create SpeciesSubtype Resource (Green)

```bash
# Create resource file
touch lib/five_apps/campaigns/species_subtype.ex

# Generate migration
mix ash.codegen --dev

# Run tests - should pass
mix test test/five_apps/campaigns/species_subtype_test.exs
```

### Phase 2: Seed Data

#### Step 5: Create Seed File

```bash
# Create seeds file
touch priv/repo/seeds/species_seeds.exs
```

Add species and subtype data as defined in data-model.md.

#### Step 6: Run Seeds

```bash
# Seed the database
mix run priv/repo/seeds/species_seeds.exs

# Verify in IEx
iex -S mix
FiveApps.Campaigns.list_species()
```

### Phase 3: CrewMember Integration (TDD)

#### Step 7: Write CrewMember Species Tests (Red)

Add test cases to `test/five_apps/campaigns/crew_member_test.exs`:
- Create crew member with species_id
- Create crew member with species_id and species_subtype_id
- Validation: subtype required when species has_subtypes
- Validation: subtype must belong to selected species

#### Step 8: Update CrewMember Resource (Green)

```bash
# Edit lib/five_apps/campaigns/crew_member.ex
# Add species_id and species_subtype_id attributes
# Add relationships
# Add validations

# Generate migration
mix ash.codegen --dev

# Run tests
mix test test/five_apps/campaigns/
```

### Phase 4: UI Integration (TDD)

#### Step 9: Write LiveView Tests (Red)

```bash
# Create test file
touch test/five_apps_web/live/campaigns/crew_member_species_test.exs
```

Test cases:
- Species dropdown shows all species
- Selecting species with subtypes shows subtype dropdown
- Selecting species without subtypes hides subtype dropdown
- Form validation for missing subtype

#### Step 10: Update LiveView and Template (Green)

Edit files:
- `lib/five_apps_web/live/campaigns/show.ex` - Add species form handling
- `lib/five_apps_web/live/campaigns/show.html.heex` - Add dropdowns to modals

```bash
# Run LiveView tests
mix test test/five_apps_web/live/campaigns/crew_member_species_test.exs

# Manual testing
mix phx.server
# Navigate to campaign page, test create/edit crew member
```

### Phase 5: Finalize

#### Step 11: Generate Final Migration

```bash
# Generate named migration (rolls back dev migrations)
mix ash.codegen crew_member_species

# Run migration
mix ash.migrate
```

#### Step 12: Run Full Test Suite

```bash
# All tests
mix test

# Format code
mix format

# Check for issues
mix credo --strict
```

## Quick Reference Commands

```bash
# Run all tests
mix test

# Run specific test file
mix test test/five_apps/campaigns/species_test.exs

# Run tests matching pattern
mix test --only species

# Interactive shell
iex -S mix

# Start dev server
mix phx.server

# Generate dev migration
mix ash.codegen --dev

# Generate named migration
mix ash.codegen crew_member_species

# Run migrations
mix ash.migrate

# Reset database (careful!)
mix ash.reset
```

## Common Issues

### Migration Conflicts

If you encounter migration conflicts:

```bash
# Roll back all dev migrations
mix ash.migrate --down

# Re-run codegen
mix ash.codegen --dev
```

### Seed Data Errors

If seeds fail due to existing data:

```bash
# Check existing data in IEx
iex -S mix
FiveApps.Repo.all(FiveApps.Campaigns.Species)

# Clear and re-seed if needed (development only!)
FiveApps.Repo.delete_all(FiveApps.Campaigns.SpeciesSubtype)
FiveApps.Repo.delete_all(FiveApps.Campaigns.Species)
```

### Form Validation Issues

If species validation isn't working:

1. Check that the Species resource is loaded with `has_subtypes` field
2. Verify the custom validation change is applied to create/update actions
3. Check browser console for JavaScript errors
