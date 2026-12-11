# Developer Quickstart: Crew Member Status Management

**Feature**: Crew Member Status Management (KIA and Sick Bay)
**Branch**: `002-as-a-player`
**Estimated Implementation Time**: 2-4 hours

## Prerequisites

Before starting implementation, ensure you have:

- [x] Read the [feature specification](spec.md)
- [x] Reviewed the [data model](data-model.md)
- [x] Reviewed the [API contract](contracts/crew_member_update.md)
- [x] Reviewed the [research findings](research.md)
- [x] Development environment set up with Elixir 1.18 and Phoenix
- [x] Database running (PostgreSQL)
- [x] Branch `002-as-a-player` checked out

## Implementation Overview

This feature adds status tracking (KIA and Sick Bay) for crew members through:

1. **Data Layer**: Add two boolean fields to CrewMember resource
2. **UI Layer**: Add checkboxes to edit modal and badges to crew cards
3. **Filter Layer**: Implement client-side filtering using existing toggles
4. **Tests**: Write tests following TDD approach

**Implementation Order** (Test-Driven Development):
- Write tests FIRST (they should fail)
- Implement minimum code to pass tests
- Refactor while keeping tests green

## Step-by-Step Implementation

### Phase 1: Data Model & Migration (30 min)

#### 1.1 Add Attributes to CrewMember Resource

**File**: `lib/five_apps/campaigns/crew_member.ex`

**Test First** - Create test file `test/five_apps/campaigns/crew_member_test.exs`:

```elixir
defmodule FiveApps.Campaigns.CrewMemberTest do
  use FiveApps.DataCase
  alias FiveApps.Campaigns

  describe "crew member status attributes" do
    test "new crew member has default status values" do
      campaign = create_campaign()

      {:ok, crew_member} = Campaigns.create_crew_member(%{
        name: "Test Member",
        species: "Human",
        campaign_id: campaign.id
      }, actor: campaign.owner)

      assert crew_member.is_kia == false
      assert crew_member.is_sick_bay == false
    end

    test "can update crew member to KIA status" do
      crew_member = create_crew_member()

      {:ok, updated} = Campaigns.update_crew_member(
        crew_member,
        %{is_kia: true},
        actor: crew_member.campaign.owner
      )

      assert updated.is_kia == true
    end

    test "can update crew member to sick bay status" do
      crew_member = create_crew_member()

      {:ok, updated} = Campaigns.update_crew_member(
        crew_member,
        %{is_sick_bay: true},
        actor: crew_member.campaign.owner
      )

      assert updated.is_sick_bay == true
    end

    test "crew member can have both statuses simultaneously" do
      crew_member = create_crew_member()

      {:ok, updated} = Campaigns.update_crew_member(
        crew_member,
        %{is_kia: true, is_sick_bay: true},
        actor: crew_member.campaign.owner
      )

      assert updated.is_kia == true
      assert updated.is_sick_bay == true
    end
  end
end
```

**Run Tests** (should fail):
```bash
mix test test/five_apps/campaigns/crew_member_test.exs
```

**Implement** - Add attributes to `lib/five_apps/campaigns/crew_member.ex`:

```elixir
# In attributes block, after is_leader
attribute :is_kia, :boolean do
  default false
  allow_nil? false
  public? true
end

attribute :is_sick_bay, :boolean do
  default false
  allow_nil? false
  public? true
end
```

**Add to update action**:

```elixir
update :update do
  accept [
    # ... existing fields
    :is_leader,
    :is_kia,        # ADD
    :is_sick_bay    # ADD
  ]
  # ... rest unchanged
end
```

**Run Tests** (should still fail - no migration):
```bash
mix test test/five_apps/campaigns/crew_member_test.exs
```

#### 1.2 Generate and Apply Migration

**Generate Dev Migration**:
```bash
mix ash.codegen --dev
```

**Review Migration** (should be in `priv/repo/migrations/`):
- Should add `is_kia` column (boolean, not null, default false)
- Should add `is_sick_bay` column (boolean, not null, default false)

**Run Tests** (should now pass):
```bash
mix test test/five_apps/campaigns/crew_member_test.exs
```

### Phase 2: UI - Edit Modal Checkboxes (30 min)

#### 2.1 Add Checkboxes to Edit Modal

**Test First** - Add to `test/five_apps_web/live/campaigns/show_test.exs`:

```elixir
describe "crew member status editing" do
  test "edit modal shows status checkboxes", %{conn: conn} do
    campaign = create_campaign_with_crew()
    crew_member = List.first(campaign.crew_members)

    {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")

    # Open edit modal
    view
    |> element("button[phx-click='open_edit_modal'][phx-value-crew_member_id='#{crew_member.id}']")
    |> render_click()

    # Assert checkboxes are present
    assert view
           |> element("input[type='checkbox'][name='form[is_kia]']")
           |> has_element?()

    assert view
           |> element("input[type='checkbox'][name='form[is_sick_bay]']")
           |> has_element?()
  end

  test "can mark crew member as KIA via edit form", %{conn: conn} do
    campaign = create_campaign_with_crew()
    crew_member = List.first(campaign.crew_members)

    {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")

    # Open edit modal and submit with KIA checked
    view
    |> element("button[phx-click='open_edit_modal'][phx-value-crew_member_id='#{crew_member.id}']")
    |> render_click()

    view
    |> element("form[phx-submit='save_edit_crew_member']")
    |> render_submit(%{form: %{is_kia: "true"}})

    # Verify crew member was updated
    updated_crew_member = Campaigns.get_crew_member!(crew_member.id)
    assert updated_crew_member.is_kia == true
  end
end
```

**Run Tests** (should fail):
```bash
mix test test/five_apps_web/live/campaigns/show_test.exs
```

**Implement** - Add checkboxes to `lib/five_apps_web/live/campaigns/show.html.heex`:

In the edit modal form (around line 419, after the notes field):

```heex
<.input field={@edit_crew_member_form[:notes]} type="textarea" label="Notes" rows="3" />

<%!-- NEW: Status Checkboxes --%>
<div class="divider">Status</div>

<div class="grid grid-cols-2 gap-4">
  <.input
    field={@edit_crew_member_form[:is_kia]}
    type="checkbox"
    label="KIA (Killed In Action)"
  />
  <.input
    field={@edit_crew_member_form[:is_sick_bay]}
    type="checkbox"
    label="In Sick Bay"
  />
</div>

<div class="flex gap-2 justify-end mt-4">
```

**Run Tests** (should now pass):
```bash
mix test test/five_apps_web/live/campaigns/show_test.exs
```

### Phase 3: UI - Status Badges (30 min)

#### 3.1 Add Badge Display to Crew Cards

**Test First** - Add to `test/five_apps_web/live/campaigns/show_test.exs`:

```elixir
describe "crew member status badges" do
  test "shows KIA badge for KIA crew member", %{conn: conn} do
    campaign = create_campaign_with_crew()
    crew_member = List.first(campaign.crew_members)

    # Mark crew member as KIA
    Campaigns.update_crew_member(
      crew_member,
      %{is_kia: true},
      actor: campaign.owner
    )

    {:ok, _view, html} = live(conn, ~p"/campaigns/#{campaign.id}")

    # Click crew tab
    # ... (navigate to crew tab)

    assert html =~ "KIA"
  end

  test "shows Sick Bay badge for sick crew member", %{conn: conn} do
    campaign = create_campaign_with_crew()
    crew_member = List.first(campaign.crew_members)

    # Mark crew member as in sick bay
    Campaigns.update_crew_member(
      crew_member,
      %{is_sick_bay: true},
      actor: campaign.owner
    )

    {:ok, _view, html} = live(conn, ~p"/campaigns/#{campaign.id}")

    assert html =~ "Sick Bay"
  end

  test "shows both badges when crew member has both statuses", %{conn: conn} do
    campaign = create_campaign_with_crew()
    crew_member = List.first(campaign.crew_members)

    Campaigns.update_crew_member(
      crew_member,
      %{is_kia: true, is_sick_bay: true},
      actor: campaign.owner
    )

    {:ok, _view, html} = live(conn, ~p"/campaigns/#{campaign.id}")

    assert html =~ "KIA"
    assert html =~ "Sick Bay"
  end
end
```

**Run Tests** (should fail):
```bash
mix test test/five_apps_web/live/campaigns/show_test.exs
```

**Implement** - Add badges to `lib/five_apps_web/live/campaigns/show.html.heex`:

In the crew member card header (around line 167-175):

```heex
<div class="flex gap-2 items-center">
  <h3 class="text-lg font-bold">{crew_member.name}</h3>
  <.badge color="primary">{crew_member.class || "No Class"}</.badge>
</div>
<div class="flex gap-2 items-center">
  <%= if crew_member.is_leader do %>
    <.badge color="warning">Leader</.badge>
  <% end %>
  <%!-- NEW: Status Badges --%>
  <%= if crew_member.is_kia do %>
    <.badge color="error" aria-label="Crew member is killed in action">KIA</.badge>
  <% end %>
  <%= if crew_member.is_sick_bay do %>
    <.badge color="warning" aria-label="Crew member is in sick bay">Sick Bay</.badge>
  <% end %>
  <.button
    color="info"
```

**Run Tests** (should now pass):
```bash
mix test test/five_apps_web/live/campaigns/show_test.exs
```

### Phase 4: Filtering Logic (30 min)

#### 4.1 Implement Client-Side Filtering

**Test First** - Add to `test/five_apps_web/live/campaigns/show_test.exs`:

```elixir
describe "crew member filtering" do
  test "hides KIA crew members when KIA filter is disabled", %{conn: conn} do
    campaign = create_campaign_with_mixed_status_crew()
    kia_member = find_kia_member(campaign)
    active_member = find_active_member(campaign)

    {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")

    # Navigate to crew tab
    view |> element("button[phx-value-tab='crew']") |> render_click()

    # Initially both should be visible (filters default to enabled)
    assert view |> has_element?("h3", kia_member.name)
    assert view |> has_element?("h3", active_member.name)

    # Disable KIA filter
    view |> element("input[value='show-kia']") |> render_click()

    # KIA member should be hidden, active member still visible
    refute view |> has_element?("h3", kia_member.name)
    assert view |> has_element?("h3", active_member.name)
  end

  test "hides sick bay crew members when sick bay filter is disabled", %{conn: conn} do
    campaign = create_campaign_with_mixed_status_crew()
    sick_member = find_sick_bay_member(campaign)
    active_member = find_active_member(campaign)

    {:ok, view, _html} = live(conn, ~p"/campaigns/#{campaign.id}")

    view |> element("button[phx-value-tab='crew']") |> render_click()

    # Disable sick bay filter
    view |> element("input[value='show-sick-bay']") |> render_click()

    # Sick bay member should be hidden, active member still visible
    refute view |> has_element?("h3", sick_member.name)
    assert view |> has_element?("h3", active_member.name)
  end
end
```

**Run Tests** (should fail):
```bash
mix test test/five_apps_web/live/campaigns/show_test.exs
```

**Implement** - Update filtering in `lib/five_apps_web/live/campaigns/show.html.heex`:

Change the crew member rendering loop (around line 164):

```heex
<div class="grid grid-cols-1 md:grid-cols-2 gap-4 mb-4">
  <%= for crew_member <- filter_crew_members(@campaign.crew_members, @show_kia, @show_sick_bay) do %>
    <%!-- crew member card ... --%>
  <% end %>
</div>
```

**Add helper function** to `lib/five_apps_web/live/campaigns/show.ex`:

```elixir
defp filter_crew_members(crew_members, show_kia, show_sick_bay) do
  Enum.filter(crew_members, fn member ->
    cond do
      member.is_kia and not show_kia -> false
      member.is_sick_bay and not show_sick_bay -> false
      true -> true
    end
  end)
end
```

**Update mount defaults** in `lib/five_apps_web/live/campaigns/show.ex` (around line 39):

```elixir
socket =
  socket
  |> assign(:active_tab, "general")
  |> assign(:show_kia, false)     # Default: hide KIA members (as shipped)
  |> assign(:show_sick_bay, true) # Default: show sick bay members
  # ... rest unchanged
```

**Run Tests** (should now pass):
```bash
mix test test/five_apps_web/live/campaigns/show_test.exs
```

### Phase 5: Final Migration & Cleanup (30 min)

#### 5.1 Generate Final Named Migration

**Squash dev migrations into final migration**:
```bash
mix ash.codegen crew_member_status
```

This will:
- Roll back all dev migrations
- Generate a single named migration: `[timestamp]_crew_member_status.exs`
- Apply the final migration

#### 5.2 Run Full Test Suite

```bash
mix test
```

All tests should pass.

#### 5.3 Manual Testing Checklist

Start the server:
```bash
mix phx.server
```

Navigate to `http://localhost:4000` and test:

- [ ] Create a new crew member (should have no status badges)
- [ ] Edit crew member and check "KIA" → Save → Verify KIA badge appears
- [ ] Edit crew member and check "In Sick Bay" → Save → Verify badge appears
- [ ] Edit crew member and check both → Save → Verify both badges appear
- [ ] Edit crew member and uncheck statuses → Save → Verify badges disappear
- [ ] Toggle "KIA" filter off → Verify KIA crew members are hidden
- [ ] Toggle "KIA" filter on → Verify KIA crew members reappear
- [ ] Toggle "Sick Bay" filter off → Verify sick bay crew members are hidden
- [ ] Toggle "Sick Bay" filter on → Verify sick bay crew members reappear
- [ ] Navigate to different tab and back → Verify filter state persists
- [ ] Keyboard navigation: Tab to checkboxes, Space to toggle
- [ ] Screen reader: Verify badge ARIA labels are announced

#### 5.4 Accessibility Testing

**Color Contrast**:
```bash
# Use browser DevTools or online tool to verify:
# - Error badge (red) has ≥4.5:1 contrast ratio
# - Warning badge (yellow/orange) has ≥4.5:1 contrast ratio
```

**Keyboard Navigation**:
- Tab through edit form to checkboxes
- Space to toggle checkboxes
- Verify visible focus rings

#### 5.5 Code Quality

```bash
# Format code
mix format

# Run Credo
mix credo --strict

# Fix any warnings or errors
```

## Common Issues & Solutions

### Issue: Tests fail with "column does not exist"
**Solution**: Run `mix ash.codegen --dev` to generate and apply migrations

### Issue: Checkboxes don't show in modal
**Solution**: Verify form field names match resource attributes exactly (`is_kia`, `is_sick_bay`)

### Issue: Badges don't appear after save
**Solution**: Ensure campaign is reloaded with crew members after update:
```elixir
campaign = fetch_campaign(socket.assigns.campaign.id)
{:noreply, assign(socket, :campaign, campaign)}
```

### Issue: Filter doesn't work
**Solution**: Check filter helper function logic and that socket assigns are updated correctly

### Issue: Both filters disabled shows nothing
**Solution**: Expected behavior - both filters disabled means "hide KIA AND hide sick bay" = show only active crew

## Verification Checklist

Before marking feature complete:

- [ ] All tests pass (`mix test`)
- [ ] Code formatted (`mix format --check-formatted`)
- [ ] No Credo warnings (`mix credo --strict`)
- [ ] Manual testing completed (all scenarios above)
- [ ] Accessibility verified (keyboard, contrast, ARIA)
- [ ] Database migration is reversible
- [ ] Feature matches specification requirements
- [ ] Documentation updated (if needed)

## Next Steps

After completing implementation:

1. Commit changes with descriptive message
2. Push branch to remote
3. Create pull request
4. Request code review
5. Address review feedback
6. Merge to main after approval

## Estimated Time Breakdown

| Phase | Task | Time |
|-------|------|------|
| 1 | Data model & migration | 30 min |
| 2 | Edit modal checkboxes | 30 min |
| 3 | Status badges | 30 min |
| 4 | Filtering logic | 30 min |
| 5 | Final migration & testing | 30 min |
| **Total** | | **2.5 hours** |

Add 1-1.5 hours for accessibility testing, code review fixes, and documentation updates.

**Total Estimated Time**: 3.5-4 hours

## Resources

- [Feature Specification](spec.md)
- [Data Model Documentation](data-model.md)
- [API Contract](contracts/crew_member_update.md)
- [Research Findings](research.md)
- [Ash Framework Docs](https://hexdocs.pm/ash/Ash.html)
- [Phoenix LiveView Docs](https://hexdocs.pm/phoenix_live_view/Phoenix.LiveView.html)
- [DaisyUI Components](https://daisyui.com/)
