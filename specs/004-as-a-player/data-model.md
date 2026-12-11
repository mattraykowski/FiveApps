# Data Model: Crew Member Species Selection

**Feature**: 004-as-a-player
**Date**: 2026-01-22

## Entity Definitions

### Species

Reference data table containing the four main species types.

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID | Primary Key | Unique identifier |
| name | String | Required, Unique | Display name (e.g., "Baseline Human") |
| code | String | Required, Unique | Machine-readable code (e.g., "baseline_human") |
| has_subtypes | Boolean | Required, Default: false | Whether this species has subtypes |
| sort_order | Integer | Required | Display order in dropdowns |
| inserted_at | DateTime | Auto | Record creation timestamp |
| updated_at | DateTime | Auto | Record update timestamp |

**Initial Data**:
| name | code | has_subtypes | sort_order |
|------|------|--------------|------------|
| Baseline Human | baseline_human | false | 1 |
| Primary Alien | primary_alien | true | 2 |
| Bot | bot | false | 3 |
| Strange Character | strange_character | true | 4 |

### SpeciesSubtype

Reference data table containing subtypes for Primary Alien and Strange Character.

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID | Primary Key | Unique identifier |
| species_id | UUID | Required, FK → Species | Parent species |
| name | String | Required | Display name (e.g., "K'Erin") |
| code | String | Required | Machine-readable code (e.g., "kerin") |
| sort_order | Integer | Required | Display order within species |
| inserted_at | DateTime | Auto | Record creation timestamp |
| updated_at | DateTime | Auto | Record update timestamp |

**Unique Constraint**: (species_id, code)

**Initial Data - Primary Alien Subtypes**:
| name | code | sort_order |
|------|------|------------|
| Engineer | engineer | 1 |
| K'Erin | kerin | 2 |
| Soulless | soulless | 3 |
| Precursor | precursor | 4 |
| Feral | feral | 5 |
| Swift | swift | 6 |

**Initial Data - Strange Character Subtypes**:
| name | code | sort_order |
|------|------|------------|
| De-converted | de_converted | 1 |
| Unity Agent | unity_agent | 2 |
| Mysterious Past | mysterious_past | 3 |
| Hakshan | hakshan | 4 |
| Stalker | stalker | 5 |
| Hulker | hulker | 6 |
| Hopeful Rookie | hopeful_rookie | 7 |
| Genetic Uplift | genetic_uplift | 8 |
| Mutant | mutant | 9 |
| Assault Bot | assault_bot | 10 |
| Manipulator | manipulator | 11 |
| Primitive | primitive | 12 |
| Feeler | feeler | 13 |
| Emo-suppressed | emo_suppressed | 14 |
| Minor Alien | minor_alien | 15 |
| Traveler | traveler | 16 |
| Empath | empath | 17 |
| Bio-upgrade | bio_upgrade | 18 |

### CrewMember (Modified)

Existing resource with new relationships added.

**New Fields**:
| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| species_id | UUID | Optional, FK → Species | Selected species (null for legacy data) |
| species_subtype_id | UUID | Optional, FK → SpeciesSubtype | Selected subtype (null if species has no subtypes) |

**Deprecated Fields**:
| Field | Notes |
|-------|-------|
| species (string) | Keep for backward compatibility; prefer species_id relationship |

**New Relationships**:
- `belongs_to :species, Species` (optional)
- `belongs_to :species_subtype, SpeciesSubtype` (optional)

## Relationship Diagram

```
┌─────────────────┐
│    Species      │
├─────────────────┤
│ id (PK)         │
│ name            │
│ code            │
│ has_subtypes    │
│ sort_order      │
└────────┬────────┘
         │ 1
         │
         │ has_many
         │
         │ *
┌────────┴────────┐
│ SpeciesSubtype  │
├─────────────────┤
│ id (PK)         │
│ species_id (FK) │
│ name            │
│ code            │
│ sort_order      │
└────────┬────────┘
         │ 1
         │
         │ (optional)
         │
         │ *
┌────────┴────────────────┐
│      CrewMember         │
├─────────────────────────┤
│ id (PK)                 │
│ name                    │
│ species (string, legacy)│
│ species_id (FK)    ─────┼───► Species
│ species_subtype_id (FK) ┼───► SpeciesSubtype
│ campaign_id (FK)        │
│ ...other fields...      │
└─────────────────────────┘
```

## Validation Rules

### Species Validation
- `name` must be unique
- `code` must be unique
- `sort_order` must be positive integer

### SpeciesSubtype Validation
- `(species_id, code)` must be unique
- `species_id` must reference existing Species
- `sort_order` must be positive integer

### CrewMember Species Validation
- If `species_id` is set and species `has_subtypes` is true, then `species_subtype_id` is required
- If `species_id` is set and species `has_subtypes` is false, then `species_subtype_id` must be null
- If `species_subtype_id` is set, it must belong to the selected `species_id`
- Legacy: `species_id` can be null (backward compatibility)

## State Transitions

### Species Selection Flow

```
Initial State: species_id = null, species_subtype_id = null

User selects "Baseline Human" (has_subtypes = false):
  → species_id = <baseline_human_id>
  → species_subtype_id = null (remains null)
  → Subtype dropdown: HIDDEN

User selects "Primary Alien" (has_subtypes = true):
  → species_id = <primary_alien_id>
  → species_subtype_id = null (user must select)
  → Subtype dropdown: VISIBLE with Primary Alien subtypes

User selects "K'Erin" subtype:
  → species_subtype_id = <kerin_id>
  → VALID state: can save

User changes species to "Bot" (has_subtypes = false):
  → species_id = <bot_id>
  → species_subtype_id = null (cleared)
  → Subtype dropdown: HIDDEN
```

## Index Recommendations

```sql
-- Species lookups
CREATE INDEX idx_species_sort_order ON species(sort_order);

-- Subtype lookups by species
CREATE INDEX idx_species_subtypes_species_id ON species_subtypes(species_id, sort_order);

-- CrewMember species lookups
CREATE INDEX idx_crew_members_species_id ON crew_members(species_id);
CREATE INDEX idx_crew_members_species_subtype_id ON crew_members(species_subtype_id);
```
