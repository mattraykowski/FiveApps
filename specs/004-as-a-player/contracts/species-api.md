# API Contract: Species Selection

**Feature**: 004-as-a-player
**Date**: 2026-01-22

## Domain Code Interfaces

The following code interfaces will be added to `FiveApps.Campaigns` domain module.

### Species Operations

```elixir
# List all species ordered by sort_order
FiveApps.Campaigns.list_species(opts \\ [])
# Returns: {:ok, [%Species{}]} | {:error, term()}

# Get a species by ID
FiveApps.Campaigns.get_species(id, opts \\ [])
# Returns: {:ok, %Species{}} | {:error, term()}
```

### Species Subtype Operations

```elixir
# List subtypes for a specific species
FiveApps.Campaigns.list_species_subtypes(species_id, opts \\ [])
# Returns: {:ok, [%SpeciesSubtype{}]} | {:error, term()}

# List all subtypes (for admin purposes)
FiveApps.Campaigns.list_all_species_subtypes(opts \\ [])
# Returns: {:ok, [%SpeciesSubtype{}]} | {:error, term()}
```

### CrewMember Species Operations

```elixir
# Create crew member with species (existing interface, updated)
FiveApps.Campaigns.create_crew_member(%{
  name: "John",
  species_id: species_uuid,
  species_subtype_id: subtype_uuid,  # optional, required if species has_subtypes
  campaign_id: campaign_uuid
}, actor: user)

# Update crew member species (existing interface)
FiveApps.Campaigns.update_crew_member(crew_member, %{
  species_id: new_species_uuid,
  species_subtype_id: new_subtype_uuid
}, actor: user)
```

## Data Structures

### Species Response

```elixir
%FiveApps.Campaigns.Species{
  id: "uuid",
  name: "Primary Alien",
  code: "primary_alien",
  has_subtypes: true,
  sort_order: 2,
  inserted_at: ~U[2026-01-22 00:00:00Z],
  updated_at: ~U[2026-01-22 00:00:00Z]
}
```

### SpeciesSubtype Response

```elixir
%FiveApps.Campaigns.SpeciesSubtype{
  id: "uuid",
  species_id: "species_uuid",
  name: "K'Erin",
  code: "kerin",
  sort_order: 2,
  inserted_at: ~U[2026-01-22 00:00:00Z],
  updated_at: ~U[2026-01-22 00:00:00Z]
}
```

### CrewMember with Species (Updated)

```elixir
%FiveApps.Campaigns.CrewMember{
  id: "uuid",
  name: "Zara",
  species: "Primary Alien",           # Legacy field (may be nil)
  species_id: "species_uuid",         # NEW: FK to Species
  species_subtype_id: "subtype_uuid", # NEW: FK to SpeciesSubtype
  # ... other existing fields
}

# With relationships loaded
FiveApps.Campaigns.get_crew_member!(id, actor: user, load: [:species, :species_subtype])
# Returns crew_member with:
#   crew_member.species      => %Species{name: "Primary Alien", ...}
#   crew_member.species_subtype => %SpeciesSubtype{name: "K'Erin", ...}
```

## LiveView Event Handlers

### Form Events

```elixir
# When species dropdown changes
handle_event("validate_crew_member", %{"form" => %{"species_id" => species_id, ...}}, socket)
# Side effect: Updates @subtype_options assign based on species_id

# When form is submitted
handle_event("save_crew_member", %{"form" => form_data}, socket)
# Validates species/subtype combination before saving
```

### Expected Form Data

```elixir
# Create Crew Member Form
%{
  "name" => "Zara",
  "species_id" => "uuid-of-primary-alien",
  "species_subtype_id" => "uuid-of-kerin",
  "campaign_id" => "uuid-of-campaign"
}

# Edit Crew Member Form (species fields only)
%{
  "species_id" => "uuid-of-bot",
  "species_subtype_id" => ""  # Empty when species has no subtypes
}
```

## Validation Rules

### Create/Update CrewMember

| Condition | Validation |
|-----------|------------|
| species_id is nil | ALLOW (legacy support) |
| species has_subtypes = false | species_subtype_id MUST be nil/empty |
| species has_subtypes = true | species_subtype_id MUST be present |
| species_subtype_id is set | MUST belong to selected species_id |

### Error Messages

```elixir
# Missing required subtype
{:species_subtype_id, {"is required for this species", []}}

# Invalid subtype for species
{:species_subtype_id, {"does not belong to selected species", []}}
```

## UI Component Contract

### Species Dropdown

```html
<!-- Always visible -->
<.input
  field={@form[:species_id]}
  type="select"
  label="Species"
  options={@species_options}
  prompt="Select a species..."
/>
```

### Subtype Dropdown

```html
<!-- Conditionally visible when species has_subtypes -->
<.input
  :if={@show_subtype_dropdown}
  field={@form[:species_subtype_id]}
  type="select"
  label="Subtype"
  options={@subtype_options}
  prompt="Select a subtype..."
  required
/>
```

### Display Format

```elixir
# Species without subtype
"Baseline Human"

# Species with subtype
"Primary Alien (K'Erin)"

# Legacy data (no species_id)
crew_member.species || "Unknown"
```
