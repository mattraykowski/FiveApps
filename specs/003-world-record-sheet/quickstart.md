# Quickstart: World Record Sheet

**Feature**: 003-world-record-sheet
**Date**: 2026-01-16

## Prerequisites

- Elixir 1.18 installed
- PostgreSQL running
- Project dependencies installed (`mix deps.get`)
- Database created (`mix ash.setup`)

## Development Workflow

### 1. Create Resources (TDD Approach)

First, write failing tests for the World resource:

```bash
# Create test file
touch test/five_apps/campaigns/world_test.exs
```

```elixir
# test/five_apps/campaigns/world_test.exs
defmodule FiveApps.Campaigns.WorldTest do
  use FiveApps.DataCase, async: true

  describe "create_world/2" do
    test "creates a world with valid attributes" do
      user = create_user()
      campaign = create_campaign(user)

      attrs = %{
        name: "Arcturus Prime",
        campaign_id: campaign.id
      }

      assert {:ok, world} = FiveApps.Campaigns.create_world(attrs, actor: user)
      assert world.name == "Arcturus Prime"
      assert world.license_requirement == :no  # default value
    end
  end
end
```

Run test (should fail - Red phase):
```bash
mix test test/five_apps/campaigns/world_test.exs
```

### 2. Implement World Resource

Create the resource file:

```elixir
# lib/five_apps/campaigns/world.ex
defmodule FiveApps.Campaigns.World do
  use Ash.Resource,
    otp_app: :five_apps,
    domain: FiveApps.Campaigns,
    data_layer: AshPostgres.DataLayer

  postgres do
    table "worlds"
    repo FiveApps.Repo
  end

  actions do
    defaults [:read]

    create :create do
      accept [:name, :traits, :license_requirement, :invading_force, :war_progress, :notes, :campaign_id]
    end

    update :update do
      accept [:name, :traits, :license_requirement, :invading_force, :war_progress, :notes]
    end

    destroy :destroy do
      change cascade_destroy(:local_patrons, action: :destroy, after_action?: false)
      change cascade_destroy(:local_rivals, action: :destroy, after_action?: false)
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :name, :string do
      public? true
      allow_nil? false
    end

    attribute :traits, :string do
      public? true
    end

    attribute :license_requirement, :atom do
      public? true
      default :no
      allow_nil? false
      constraints one_of: [:no, :yes, :yes_and_obtained]
    end

    attribute :invading_force, :string do
      public? true
    end

    attribute :war_progress, :string do
      public? true
    end

    attribute :notes, :string do
      public? true
    end

    timestamps()
  end

  relationships do
    belongs_to :campaign, FiveApps.Campaigns.Campaign
    has_many :local_patrons, FiveApps.Campaigns.LocalPatron
    has_many :local_rivals, FiveApps.Campaigns.LocalRival
  end
end
```

### 3. Add Code Interfaces

Update the domain module:

```elixir
# In lib/five_apps/campaigns.ex, add to resources block:

resource FiveApps.Campaigns.World do
  define :list_worlds, action: :read
  define :get_world, action: :read, get_by: [:id]
  define :create_world, action: :create
  define :update_world, action: :update
  define :delete_world, action: :destroy
end
```

### 4. Generate Migration

```bash
# Generate dev migration for iteration
mix ash.codegen --dev

# Run migration
mix ash.migrate
```

### 5. Run Tests (Green Phase)

```bash
mix test test/five_apps/campaigns/world_test.exs
```

### 6. Repeat for LocalPatron and LocalRival

Follow the same TDD cycle:
1. Write failing tests
2. Implement resource
3. Add code interfaces
4. Generate/run migrations
5. Verify tests pass

### 7. Final Migration

When feature is complete:

```bash
# Generate final named migration (squashes dev migrations)
mix ash.codegen world_record_sheet
```

## Common Commands

```bash
# Run all tests
mix test

# Run specific test file
mix test test/five_apps/campaigns/world_test.exs

# Run test at specific line
mix test test/five_apps/campaigns/world_test.exs:15

# Format code
mix format

# Run Credo
mix credo --strict

# Generate migrations
mix ash.codegen --dev           # Development iteration
mix ash.codegen feature_name    # Final named migration

# Start server
mix phx.server

# Interactive console
iex -S mix phx.server
```

## Useful IEx Commands

```elixir
# Create a world in IEx
user = FiveApps.Accounts.User |> Ash.Query.limit(1) |> Ash.read_one!()
campaign = FiveApps.Campaigns.list_campaigns!(actor: user) |> List.first()

FiveApps.Campaigns.create_world(
  %{name: "Test World", campaign_id: campaign.id},
  actor: user
)

# List worlds for a campaign
FiveApps.Campaigns.list_worlds(
  actor: user,
  filter: [campaign_id: campaign.id],
  load: [:local_patrons, :local_rivals]
)
```

## File Checklist

After implementation, these files should exist:

- [ ] `lib/five_apps/campaigns/world.ex`
- [ ] `lib/five_apps/campaigns/local_patron.ex`
- [ ] `lib/five_apps/campaigns/local_rival.ex`
- [ ] `lib/five_apps/campaigns.ex` (updated with code interfaces)
- [ ] `test/five_apps/campaigns/world_test.exs`
- [ ] `test/five_apps/campaigns/local_patron_test.exs`
- [ ] `test/five_apps/campaigns/local_rival_test.exs`
- [ ] `priv/repo/migrations/*_world_record_sheet.exs`
