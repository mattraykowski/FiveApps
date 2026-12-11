# World API Contract

**Feature**: 003-world-record-sheet
**Date**: 2026-01-16

## Overview

This document defines the domain code interface contracts for World, LocalPatron, and LocalRival resources. These are internal Elixir function contracts, not external HTTP APIs (though AshJsonApi can generate those from the resources).

## World Functions

### FiveApps.Campaigns.list_worlds/1

List all worlds for a given campaign.

**Signature**:
```elixir
@spec list_worlds(keyword()) :: {:ok, [World.t()]} | {:error, Ash.Error.t()}
```

**Options**:
- `actor:` - Required. The user performing the action
- `filter:` - Optional. Filter criteria (e.g., `[campaign_id: campaign_id]`)
- `load:` - Optional. Relationships to load (e.g., `[:local_patrons, :local_rivals]`)

**Example**:
```elixir
FiveApps.Campaigns.list_worlds(
  actor: current_user,
  filter: [campaign_id: campaign.id],
  load: [:local_patrons, :local_rivals]
)
```

### FiveApps.Campaigns.get_world/2

Get a single world by ID.

**Signature**:
```elixir
@spec get_world(Ash.UUID.t(), keyword()) :: {:ok, World.t()} | {:error, Ash.Error.t()}
```

**Options**:
- `actor:` - Required. The user performing the action
- `load:` - Optional. Relationships to load

**Example**:
```elixir
FiveApps.Campaigns.get_world(world_id, actor: current_user, load: [:local_patrons, :local_rivals])
```

### FiveApps.Campaigns.create_world/2

Create a new world.

**Signature**:
```elixir
@spec create_world(map(), keyword()) :: {:ok, World.t()} | {:error, Ash.Error.t()}
```

**Params** (map):
- `name` - Required. String.
- `campaign_id` - Required. UUID.
- `traits` - Optional. String.
- `license_requirement` - Optional. Atom (:no, :yes, :yes_and_obtained). Defaults to :no.
- `invading_force` - Optional. String.
- `war_progress` - Optional. String.
- `notes` - Optional. String.

**Options**:
- `actor:` - Required. The user performing the action

**Example**:
```elixir
FiveApps.Campaigns.create_world(
  %{
    name: "Arcturus Prime",
    campaign_id: campaign.id,
    traits: "Arid, Mining colony",
    license_requirement: :yes
  },
  actor: current_user
)
```

### FiveApps.Campaigns.update_world/3

Update an existing world.

**Signature**:
```elixir
@spec update_world(World.t(), map(), keyword()) :: {:ok, World.t()} | {:error, Ash.Error.t()}
```

**Params** (map):
- `name` - Optional. String.
- `traits` - Optional. String.
- `license_requirement` - Optional. Atom.
- `invading_force` - Optional. String.
- `war_progress` - Optional. String.
- `notes` - Optional. String.

**Options**:
- `actor:` - Required. The user performing the action

**Example**:
```elixir
FiveApps.Campaigns.update_world(
  world,
  %{license_requirement: :yes_and_obtained},
  actor: current_user
)
```

### FiveApps.Campaigns.delete_world/2

Delete a world and its associated patrons/rivals.

**Signature**:
```elixir
@spec delete_world(World.t(), keyword()) :: {:ok, World.t()} | {:error, Ash.Error.t()}
```

**Options**:
- `actor:` - Required. The user performing the action

**Example**:
```elixir
FiveApps.Campaigns.delete_world(world, actor: current_user)
```

## LocalPatron Functions

### FiveApps.Campaigns.create_local_patron/2

Create a new local patron for a world.

**Signature**:
```elixir
@spec create_local_patron(map(), keyword()) :: {:ok, LocalPatron.t()} | {:error, Ash.Error.t()}
```

**Params** (map):
- `name` - Required. String.
- `world_id` - Required. UUID.
- `benefit` - Optional. String.

**Options**:
- `actor:` - Required. The user performing the action

**Example**:
```elixir
FiveApps.Campaigns.create_local_patron(
  %{
    name: "Mayor Chen",
    world_id: world.id,
    benefit: "Free repairs at local garage"
  },
  actor: current_user
)
```

### FiveApps.Campaigns.update_local_patron/3

Update an existing local patron.

**Signature**:
```elixir
@spec update_local_patron(LocalPatron.t(), map(), keyword()) :: {:ok, LocalPatron.t()} | {:error, Ash.Error.t()}
```

**Params** (map):
- `name` - Optional. String.
- `benefit` - Optional. String.

### FiveApps.Campaigns.delete_local_patron/2

Delete a local patron.

**Signature**:
```elixir
@spec delete_local_patron(LocalPatron.t(), keyword()) :: {:ok, LocalPatron.t()} | {:error, Ash.Error.t()}
```

## LocalRival Functions

### FiveApps.Campaigns.create_local_rival/2

Create a new local rival for a world.

**Signature**:
```elixir
@spec create_local_rival(map(), keyword()) :: {:ok, LocalRival.t()} | {:error, Ash.Error.t()}
```

**Params** (map):
- `rival_type` - Required. String.
- `world_id` - Required. UUID.
- `notes` - Optional. String.

**Options**:
- `actor:` - Required. The user performing the action

**Example**:
```elixir
FiveApps.Campaigns.create_local_rival(
  %{
    rival_type: "Criminal Gang",
    world_id: world.id,
    notes: "The Red Fangs - hostile after job #3"
  },
  actor: current_user
)
```

### FiveApps.Campaigns.update_local_rival/3

Update an existing local rival.

**Signature**:
```elixir
@spec update_local_rival(LocalRival.t(), map(), keyword()) :: {:ok, LocalRival.t()} | {:error, Ash.Error.t()}
```

**Params** (map):
- `rival_type` - Optional. String.
- `notes` - Optional. String.

### FiveApps.Campaigns.delete_local_rival/2

Delete a local rival.

**Signature**:
```elixir
@spec delete_local_rival(LocalRival.t(), keyword()) :: {:ok, LocalRival.t()} | {:error, Ash.Error.t()}
```

## Error Handling

All functions return `{:ok, result}` on success or `{:error, Ash.Error.t()}` on failure.

Common error types:
- `Ash.Error.Invalid` - Validation errors (missing required fields, invalid values)
- `Ash.Error.Forbidden` - Authorization errors (user not allowed to perform action)
- `Ash.Error.Query.NotFound` - Resource not found

## Authorization

All operations require an `actor` option. The actor must be the campaign owner to perform any world operations. This is enforced through the campaign relationship and Ash policies.
