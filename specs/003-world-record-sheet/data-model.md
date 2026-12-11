# Data Model: World Record Sheet

**Feature**: 003-world-record-sheet
**Date**: 2026-01-16

## Entity Relationship Diagram

```
┌─────────────────┐
│    Campaign     │
│  (existing)     │
└────────┬────────┘
         │ 1
         │
         │ *
┌────────▼────────┐
│      World      │
│                 │
│ - id (uuid)     │
│ - name (string) │
│ - traits (text) │
│ - license_req   │
│ - invading_force│
│ - war_progress  │
│ - notes (text)  │
│ - campaign_id   │
│ - timestamps    │
└────────┬────────┘
         │ 1
    ┌────┴────┐
    │         │
    │ *       │ *
┌───▼────┐ ┌──▼─────────┐
│ Local  │ │   Local    │
│ Patron │ │   Rival    │
│        │ │            │
│ - id   │ │ - id       │
│ - name │ │ - rival_type│
│ - benefit│ │ - notes    │
│ - world_id│ │ - world_id │
│ - timestamps│ │ - timestamps│
└────────┘ └────────────┘
```

## Entities

### World

A location record within a campaign representing a planet or world the player has encountered.

| Attribute | Type | Constraints | Notes |
|-----------|------|-------------|-------|
| id | uuid | Primary key | Auto-generated |
| name | string | Required, not null | World name |
| traits | text | Optional | Free-text description of world traits |
| license_requirement | atom | Required, default: `:no`, one_of: [:no, :yes, :yes_and_obtained] | License status |
| invading_force | string | Optional | Name of invading force (if any) |
| war_progress | string | Optional | Free-text war progress description |
| notes | text | Optional | Detailed notes about the world |
| campaign_id | uuid | Required, foreign key | References Campaign |
| inserted_at | utc_datetime_usec | Auto | Creation timestamp |
| updated_at | utc_datetime_usec | Auto | Update timestamp |

**Relationships**:
- `belongs_to :campaign, FiveApps.Campaigns.Campaign`
- `has_many :local_patrons, FiveApps.Campaigns.LocalPatron`
- `has_many :local_rivals, FiveApps.Campaigns.LocalRival`

**Actions**:
- `create` - Accept: name, traits, license_requirement, invading_force, war_progress, notes, campaign_id
- `update` - Accept: name, traits, license_requirement, invading_force, war_progress, notes
- `read` - Default read action
- `destroy` - Cascade delete local_patrons and local_rivals

### LocalPatron

A beneficial contact associated with a specific world.

| Attribute | Type | Constraints | Notes |
|-----------|------|-------------|-------|
| id | uuid | Primary key | Auto-generated |
| name | string | Required, not null | Patron name |
| benefit | text | Optional | Description of benefit provided |
| world_id | uuid | Required, foreign key | References World |
| inserted_at | utc_datetime_usec | Auto | Creation timestamp |
| updated_at | utc_datetime_usec | Auto | Update timestamp |

**Relationships**:
- `belongs_to :world, FiveApps.Campaigns.World`

**Actions**:
- `create` - Accept: name, benefit, world_id
- `update` - Accept: name, benefit
- `read` - Default read action
- `destroy` - Standard destroy

### LocalRival

An adversary associated with a specific world.

| Attribute | Type | Constraints | Notes |
|-----------|------|-------------|-------|
| id | uuid | Primary key | Auto-generated |
| rival_type | string | Required, not null | Type/category of rival |
| notes | text | Optional | Additional notes about the rival |
| world_id | uuid | Required, foreign key | References World |
| inserted_at | utc_datetime_usec | Auto | Creation timestamp |
| updated_at | utc_datetime_usec | Auto | Update timestamp |

**Relationships**:
- `belongs_to :world, FiveApps.Campaigns.World`

**Actions**:
- `create` - Accept: rival_type, notes, world_id
- `update` - Accept: rival_type, notes
- `read` - Default read action
- `destroy` - Standard destroy

## Database Tables

### worlds

```sql
CREATE TABLE worlds (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(255) NOT NULL,
  traits TEXT,
  license_requirement VARCHAR(50) NOT NULL DEFAULT 'no',
  invading_force VARCHAR(255),
  war_progress TEXT,
  notes TEXT,
  campaign_id UUID NOT NULL REFERENCES campaigns(id) ON DELETE CASCADE,
  inserted_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

CREATE INDEX worlds_campaign_id_index ON worlds(campaign_id);
```

### local_patrons

```sql
CREATE TABLE local_patrons (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(255) NOT NULL,
  benefit TEXT,
  world_id UUID NOT NULL REFERENCES worlds(id) ON DELETE CASCADE,
  inserted_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

CREATE INDEX local_patrons_world_id_index ON local_patrons(world_id);
```

### local_rivals

```sql
CREATE TABLE local_rivals (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  rival_type VARCHAR(255) NOT NULL,
  notes TEXT,
  world_id UUID NOT NULL REFERENCES worlds(id) ON DELETE CASCADE,
  inserted_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

CREATE INDEX local_rivals_world_id_index ON local_rivals(world_id);
```

## Domain Code Interfaces

To be added to `FiveApps.Campaigns`:

```elixir
resource FiveApps.Campaigns.World do
  define :list_worlds, action: :read
  define :get_world, action: :read, get_by: [:id]
  define :create_world, action: :create
  define :update_world, action: :update
  define :delete_world, action: :destroy
end

resource FiveApps.Campaigns.LocalPatron do
  define :create_local_patron, action: :create
  define :update_local_patron, action: :update
  define :delete_local_patron, action: :destroy
end

resource FiveApps.Campaigns.LocalRival do
  define :create_local_rival, action: :create
  define :update_local_rival, action: :update
  define :delete_local_rival, action: :destroy
end
```

## Validation Rules

### World
- `name` is required and cannot be empty
- `license_requirement` must be one of: `:no`, `:yes`, `:yes_and_obtained`
- `campaign_id` must reference an existing campaign

### LocalPatron
- `name` is required and cannot be empty
- `world_id` must reference an existing world

### LocalRival
- `rival_type` is required and cannot be empty
- `world_id` must reference an existing world

## State Transitions

### License Requirement Status
The license_requirement field can transition between any of its three states:
- `:no` → `:yes` (license became required)
- `:no` → `:yes_and_obtained` (license became required and was obtained)
- `:yes` → `:no` (license no longer required)
- `:yes` → `:yes_and_obtained` (license obtained)
- `:yes_and_obtained` → `:yes` (license lost/revoked)
- `:yes_and_obtained` → `:no` (license no longer required)

No business logic restrictions on transitions - all are user-controlled.
