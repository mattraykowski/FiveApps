# API Contract: Crew Member Update (Status Management)

**Feature**: Crew Member Status Management (KIA and Sick Bay)
**Resource**: `FiveApps.Campaigns.CrewMember`
**Action**: `:update`
**Date**: 2025-11-11

## Overview

This document defines the API contract for updating crew member status fields (`is_kia` and `is_sick_bay`) through the Campaigns domain interface and JSON API.

## Domain Code Interface

### Function Signature

```elixir
@spec update_crew_member(
  crew_member :: CrewMember.t(),
  attrs :: map(),
  opts :: keyword()
) :: {:ok, CrewMember.t()} | {:error, Ash.Changeset.t()}
```

### Input Parameters

**Required**:
- `crew_member` - The CrewMember resource struct to update
- `attrs` - Map of attributes to update
- `opts` - Keyword list of options

**Options**:
- `:actor` (required) - The current user performing the update (for authorization)

**Attributes** (all optional in update):

| Field | Type | Required | Validation | Description |
|-------|------|----------|------------|-------------|
| `is_kia` | boolean | No | Must be `true` or `false` | Mark crew member as KIA |
| `is_sick_bay` | boolean | No | Must be `true` or `false` | Mark crew member in sick bay |

### Example Usage

```elixir
# Mark crew member as KIA
{:ok, updated_crew_member} =
  Campaigns.update_crew_member(
    crew_member,
    %{is_kia: true},
    actor: current_user
  )

# Mark crew member in sick bay
{:ok, updated_crew_member} =
  Campaigns.update_crew_member(
    crew_member,
    %{is_sick_bay: true},
    actor: current_user
  )

# Mark both statuses
{:ok, updated_crew_member} =
  Campaigns.update_crew_member(
    crew_member,
    %{is_kia: true, is_sick_bay: true},
    actor: current_user
  )

# Clear KIA status
{:ok, updated_crew_member} =
  Campaigns.update_crew_member(
    crew_member,
    %{is_kia: false},
    actor: current_user
  )

# Update status along with other attributes
{:ok, updated_crew_member} =
  Campaigns.update_crew_member(
    crew_member,
    %{
      is_kia: false,
      is_sick_bay: true,
      notes: "Recovering from injuries sustained in combat"
    },
    actor: current_user
  )
```

### Response

**Success** (`{:ok, CrewMember.t()}`):
```elixir
{:ok, %FiveApps.Campaigns.CrewMember{
  id: "123e4567-e89b-12d3-a456-426614174000",
  name: "John Doe",
  species: "Human",
  is_leader: false,
  is_kia: true,
  is_sick_bay: false,
  # ... other attributes
}}
```

**Error** (`{:error, Ash.Changeset.t()}`):
```elixir
{:error, %Ash.Changeset{
  errors: [
    %Ash.Error.Invalid.InvalidType{
      field: :is_kia,
      type: :boolean,
      value: "invalid"
    }
  ]
}}
```

### Authorization

**Required**: User must be the campaign owner (enforced by Ash policies)

**Authorization Failure**:
```elixir
{:error, %Ash.Error.Forbidden{
  message: "Forbidden"
}}
```

## JSON API Contract

### Endpoint

**PATCH** `/api/json/crew_members/:id`

### Headers

```
Content-Type: application/vnd.api+json
Authorization: Bearer {token}
```

### Request Body

**Update KIA Status**:
```json
{
  "data": {
    "type": "crew_member",
    "id": "123e4567-e89b-12d3-a456-426614174000",
    "attributes": {
      "is_kia": true
    }
  }
}
```

**Update Sick Bay Status**:
```json
{
  "data": {
    "type": "crew_member",
    "id": "123e4567-e89b-12d3-a456-426614174000",
    "attributes": {
      "is_sick_bay": true
    }
  }
}
```

**Update Both Statuses**:
```json
{
  "data": {
    "type": "crew_member",
    "id": "123e4567-e89b-12d3-a456-426614174000",
    "attributes": {
      "is_kia": true,
      "is_sick_bay": true
    }
  }
}
```

**Clear Status**:
```json
{
  "data": {
    "type": "crew_member",
    "id": "123e4567-e89b-12d3-a456-426614174000",
    "attributes": {
      "is_kia": false,
      "is_sick_bay": false
    }
  }
}
```

### Response

**Success** (200 OK):
```json
{
  "data": {
    "type": "crew_member",
    "id": "123e4567-e89b-12d3-a456-426614174000",
    "attributes": {
      "name": "John Doe",
      "species": "Human",
      "class": "Soldier",
      "background": "Military",
      "motivation": "Glory",
      "gear": "Armor, Rifle",
      "notes": "Veteran of many battles",
      "reactions": 2,
      "speed": 5,
      "combat": 3,
      "toughness": 4,
      "savvy": 2,
      "luck": 1,
      "experience": 10,
      "is_leader": false,
      "is_kia": true,
      "is_sick_bay": false,
      "inserted_at": "2025-11-11T10:00:00Z",
      "updated_at": "2025-11-11T14:30:00Z"
    },
    "relationships": {
      "campaign": {
        "data": {
          "type": "campaign",
          "id": "987fcdeb-51a2-43d7-8765-123456789abc"
        }
      },
      "weapons": {
        "data": [
          {
            "type": "weapon",
            "id": "456def78-90ab-12cd-3456-789abcdef012"
          }
        ]
      }
    }
  }
}
```

**Validation Error** (422 Unprocessable Entity):
```json
{
  "errors": [
    {
      "status": "422",
      "title": "Invalid type",
      "detail": "is_kia must be a boolean",
      "source": {
        "pointer": "/data/attributes/is_kia"
      }
    }
  ]
}
```

**Authorization Error** (403 Forbidden):
```json
{
  "errors": [
    {
      "status": "403",
      "title": "Forbidden",
      "detail": "You do not have permission to update this crew member"
    }
  ]
}
```

**Not Found** (404 Not Found):
```json
{
  "errors": [
    {
      "status": "404",
      "title": "Not Found",
      "detail": "Crew member not found"
    }
  ]
}
```

## LiveView Form Contract

### Form Structure

The LiveView form uses `AshPhoenix.Form` to generate form data:

```elixir
edit_form = AshPhoenix.Form.for_update(
  crew_member,
  :update,
  actor: current_user
)
```

### Form Parameters

**Phoenix Form Params** (from form submission):
```elixir
%{
  "form" => %{
    "name" => "John Doe",
    "species" => "Human",
    # ... other fields
    "is_kia" => "true",        # Checkbox value (string "true" or "false")
    "is_sick_bay" => "false"   # Checkbox value
  }
}
```

**AshPhoenix.Form Handling**:
- Automatically converts string "true"/"false" to boolean
- Unchecked checkboxes send "false" (Phoenix form helper behavior)
- Form validation happens on `validate` event
- Form submission happens on `save` event

### LiveView Events

**Validate Event**:
```elixir
def handle_event("validate_edit_crew_member", %{"form" => form_data}, socket) do
  edit_form = AshPhoenix.Form.validate(socket.assigns.edit_crew_member_form, form_data)
  {:noreply, assign(socket, edit_crew_member_form: edit_form)}
end
```

**Submit Event**:
```elixir
def handle_event("save_edit_crew_member", %{"form" => form_data}, socket) do
  case AshPhoenix.Form.submit(socket.assigns.edit_crew_member_form, params: form_data) do
    {:ok, _crew_member} ->
      campaign = fetch_campaign(socket.assigns.campaign.id)
      {:noreply,
       socket
       |> assign(:campaign, campaign)
       |> assign(:show_edit_modal, false)
       |> put_flash(:info, "Crew member updated successfully")}

    {:error, form} ->
      {:noreply,
       socket
       |> assign(:edit_crew_member_form, form)
       |> put_flash(:error, "Failed to update crew member")}
  end
end
```

## Read Contract (GET)

### Domain Code Interface

```elixir
# Get single crew member (includes new attributes automatically)
crew_member = Campaigns.get_crew_member!(id)

# Get campaign with crew members (includes new attributes)
campaign = Campaigns.get_campaign!(id, load: [:crew_members])
```

### JSON API Endpoint

**GET** `/api/json/crew_members/:id`

**Response** (200 OK):
```json
{
  "data": {
    "type": "crew_member",
    "id": "123e4567-e89b-12d3-a456-426614174000",
    "attributes": {
      "name": "John Doe",
      "is_kia": false,
      "is_sick_bay": true,
      // ... other attributes
    }
  }
}
```

**Note**: New attributes are automatically included in all read operations. No special inclusion parameters needed.

## Filtering (Client-Side Only)

**Note**: Filtering is implemented client-side in the LiveView. No server-side filtering API is needed for this feature.

**LiveView Filter State**:
```elixir
# Socket assigns for filter state
%{
  show_kia: boolean(),      # true = show KIA crew members, false = hide
  show_sick_bay: boolean()  # true = show sick bay crew members, false = hide
}

# Default state (show all)
%{show_kia: true, show_sick_bay: true}
```

**Filter Toggle Event**:
```elixir
def handle_event("toggle_crew_filter", %{"crew" => "kia"}, socket) do
  {:noreply, assign(socket, show_kia: not socket.assigns.show_kia)}
end

def handle_event("toggle_crew_filter", %{"crew" => "sick_bay"}, socket) do
  {:noreply, assign(socket, show_sick_bay: not socket.assigns.show_sick_bay)}
end
```

## Validation Rules

### Type Validation

| Field | Type | Valid Values | Invalid Examples |
|-------|------|--------------|------------------|
| `is_kia` | boolean | `true`, `false` | `"yes"`, `1`, `nil`, `"true"` (as string in domain interface) |
| `is_sick_bay` | boolean | `true`, `false` | `"no"`, `0`, `nil`, `"false"` (as string in domain interface) |

**Note**: Phoenix form helpers automatically convert checkbox values to appropriate types for AshPhoenix.Form.

### Business Rule Validation

**No mutual exclusivity**: Both `is_kia` and `is_sick_bay` can be `true` simultaneously.

**No state machine**: Any combination of values is valid. No validation errors for status combinations.

## Error Scenarios

| Scenario | HTTP Status | Error Type | Handling |
|----------|-------------|------------|----------|
| Invalid type (non-boolean) | 422 | Validation | Show error message, keep form open |
| Unauthorized user | 403 | Authorization | Redirect to login or show error |
| Crew member not found | 404 | Not Found | Show error message |
| Campaign not owned by user | 403 | Authorization | Show error message |
| Network error | 500 | Server | Show retry option |

## Backwards Compatibility

**Migration Impact**: Additive only, fully backward compatible

**Existing API Clients**:
- Can continue to use update API without sending new fields
- Will receive new fields in responses (clients should ignore unknown fields per JSON API spec)
- No breaking changes to existing functionality

**Database**:
- Existing records get default values (`false` for both statuses)
- No data migration required
- Rollback removes columns without data loss

## Summary

**Contract Completeness**:
- ✅ Domain code interface contract defined
- ✅ JSON API contract defined
- ✅ LiveView form contract defined
- ✅ Read operations contract defined
- ✅ Validation rules specified
- ✅ Error handling defined
- ✅ Backwards compatibility ensured

**Implementation Complexity**: Low
- Uses existing Ash update action pattern
- Standard boolean attribute handling
- No custom validation logic
- No breaking changes
