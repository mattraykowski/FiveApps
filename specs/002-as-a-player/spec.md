# Feature Specification: Crew Member Status Management (KIA and Sick Bay)

**Feature Branch**: `002-as-a-player`
**Created**: 2025-11-11
**Status**: Implemented (PR #2)
**Input**: User description: "As a player I want to be able to flag Crew Members in a Campaign as being KIA (killed in action) or In Sick Bay when editing a specific Crew Member. I want to be able to see these conditions as badges on the top of their Crew Member card and to be able to filter the Campaign's Crew Member list by these two conditions so that I can easily manage the status of my Crew Members."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Mark Crew Member Status (Priority: P1)

As a player managing a campaign, I need to mark crew members as KIA or In Sick Bay when they are incapacitated during gameplay, so that I can accurately track which crew members are available for missions.

**Why this priority**: This is the core functionality that enables players to record game state changes. Without this, players cannot track crew member availability, which is fundamental to campaign management.

**Independent Test**: Can be fully tested by opening the crew member edit form, selecting a status (KIA or Sick Bay), saving, and verifying the status is persisted. Delivers immediate value by allowing players to record crew member conditions.

**Acceptance Scenarios**:

1. **Given** I am viewing a campaign's crew members, **When** I click to edit a specific crew member, **Then** I see options to mark them as KIA or In Sick Bay
2. **Given** I am editing a crew member, **When** I select "KIA" status and save, **Then** the crew member is marked as KIA and the form closes
3. **Given** I am editing a crew member, **When** I select "In Sick Bay" status and save, **Then** the crew member is marked as In Sick Bay and the form closes
4. **Given** I am editing a crew member with KIA status, **When** I change their status to "Active" and save, **Then** the crew member is no longer marked as KIA
5. **Given** I am editing a crew member, **When** I mark them as both KIA and In Sick Bay simultaneously, **Then** the system handles this according to defined precedence rules

---

### User Story 2 - Visual Status Indicators (Priority: P1)

As a player reviewing my crew roster, I need to see clear visual indicators (badges) on crew member cards showing KIA and Sick Bay status, so that I can quickly identify which crew members are unavailable without opening individual records.

**Why this priority**: Visual indicators are essential for usability. Without them, players must open each crew member to check status, making the feature impractical for quick reference during gameplay.

**Independent Test**: Can be fully tested by marking crew members with different statuses and verifying that appropriate badges appear on their cards. Delivers immediate value by providing at-a-glance status visibility.

**Acceptance Scenarios**:

1. **Given** a crew member is marked as KIA, **When** I view the crew roster, **Then** I see a "KIA" badge on their crew member card
2. **Given** a crew member is marked as In Sick Bay, **When** I view the crew roster, **Then** I see a "Sick Bay" badge on their crew member card
3. **Given** a crew member has no status flags, **When** I view the crew roster, **Then** I see no status badges on their card
4. **Given** a crew member is marked with both KIA and Sick Bay, **When** I view the crew roster, **Then** I see both badges displayed appropriately on their card

---

### User Story 3 - Filter Crew by Status (Priority: P2)

As a player with a large crew roster, I need to filter the crew list to show or hide KIA and Sick Bay members, so that I can focus on available crew members when planning missions or review only incapacitated members when managing recovery.

**Why this priority**: While valuable for crew management, filtering is a convenience feature that enhances usability but isn't required for basic status tracking. Players can still manage their crew without it, though less efficiently.

**Independent Test**: Can be fully tested by toggling filter controls and verifying that crew members with matching statuses are shown or hidden. Delivers value by reducing visual clutter and enabling focused crew management.

**Acceptance Scenarios**:

1. **Given** I am viewing the crew roster with the "Show KIA" filter disabled, **When** I toggle the filter on, **Then** KIA crew members become visible in the list
2. **Given** I am viewing the crew roster with the "Show KIA" filter enabled, **When** I toggle the filter off, **Then** KIA crew members are hidden from the list
3. **Given** I am viewing the crew roster with the "Show Sick Bay" filter disabled, **When** I toggle the filter on, **Then** Sick Bay crew members become visible in the list
4. **Given** I am viewing the crew roster with the "Show Sick Bay" filter enabled, **When** I toggle the filter off, **Then** Sick Bay crew members are hidden from the list
5. **Given** both filters are disabled, **When** I view the crew roster, **Then** I see only crew members who are neither KIA nor In Sick Bay
6. **Given** both filters are enabled, **When** I view the crew roster, **Then** I see all crew members regardless of status
7. **Given** I have applied filters, **When** I switch to another campaign tab and return to the crew roster, **Then** my filter preferences are preserved

---

### Edge Cases

- What happens when a crew member is marked as both KIA and In Sick Bay simultaneously? Does one take precedence, or are both statuses shown?
- How does the system handle crew members with KIA status when the player needs to edit other attributes (e.g., should dead characters be editable)?
- What happens if all crew members are marked as KIA or In Sick Bay? The roster shows an empty state: "No crew members match the current filters."
- How are filter states preserved when navigating between different tabs in the campaign view? They are kept in the campaign page's LiveView state; tab changes patch the URL (`?tab=`) without remounting.
- What happens when a player toggles filters rapidly while the crew list is still loading?

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST allow players to mark a crew member as "KIA" (Killed In Action) when editing that crew member
- **FR-002**: System MUST allow players to mark a crew member as "In Sick Bay" when editing that crew member
- **FR-003**: System MUST allow players to clear KIA status from a crew member (marking them as active again)
- **FR-004**: System MUST allow players to clear Sick Bay status from a crew member (marking them as recovered)
- **FR-005**: System MUST display a visual badge labeled "KIA" on crew member cards when that crew member has KIA status
- **FR-006**: System MUST display a visual badge labeled "Sick Bay" on crew member cards when that crew member has Sick Bay status
- **FR-007**: System MUST provide a filter control for "KIA" status on the crew roster page
- **FR-008**: System MUST provide a filter control for "Sick Bay" status on the crew roster page
- **FR-009**: System MUST hide crew members with KIA status when the KIA filter is disabled
- **FR-010**: System MUST hide crew members with Sick Bay status when the Sick Bay filter is disabled
- **FR-011**: System MUST show crew members with KIA status when the KIA filter is enabled
- **FR-012**: System MUST show crew members with Sick Bay status when the Sick Bay filter is enabled
- **FR-013**: System MUST persist crew member status flags (KIA and Sick Bay) when saved
- **FR-014**: System MUST keep filter preferences while the player switches between campaign tabs. Leaving the campaign page or reloading it resets them to the defaults
- **FR-015**: System MUST support crew members having both KIA and Sick Bay status simultaneously
- **FR-016**: System MUST display both badges when a crew member has both KIA and Sick Bay status

### Key Entities

- **Crew Member**: Represents an individual member of a player's campaign crew. Now includes status flags for KIA and Sick Bay conditions. Key attributes include name, species, stats (reactions, speed, combat, toughness, savvy), and status conditions.
- **Campaign**: The parent entity that contains multiple crew members. Provides the context for crew management and filtering.
- **Status Filter State**: Represents the current filter settings for viewing crew members (whether KIA and Sick Bay filters are enabled or disabled).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Players can mark a crew member as KIA or In Sick Bay in under 5 seconds from opening the edit form
- **SC-002**: Status badges are immediately visible on crew member cards without requiring page refresh
- **SC-003**: Filter controls respond to user interaction within 100 milliseconds
- **SC-004**: Filter state changes update the crew roster view within 200 milliseconds
- **SC-005**: 100% of crew member status changes are persisted and survive page reloads
- **SC-006**: Players can identify crew member status at a glance without opening individual records
- **SC-007**: Filter preferences remain consistent while navigating between campaign tabs and returning to crew roster

## Assumptions & Constraints *(optional)*

### Assumptions

- Players will primarily use these status flags during or immediately after game sessions to record events
- KIA and Sick Bay are distinct states that can coexist (a crew member can be both)
- Filter states are session-based and don't need to persist across browser sessions
- The default view hides KIA crew members and shows everyone else (Sick Bay filter enabled, KIA filter disabled), so the roster opens on crew who can still play
- Status badges should be positioned prominently on crew member cards for easy scanning

### Constraints

- Status changes must follow the same authorization rules as other crew member edits (only campaign owner can modify)
- Filter controls must be accessible and not interfere with other crew roster actions (like adding new crew members)
- Badge styling should be consistent with existing UI design patterns in the application

## Dependencies *(optional)*

- Existing crew member edit functionality must be accessible
- Existing crew member card display must support additional badge elements
- Campaign crew roster view must support dynamic filtering of displayed crew members

## Out of Scope

- Automatic status changes based on game rules or calculations
- Notifications or alerts when crew members are marked as KIA or In Sick Bay
- Historical tracking of when status changes occurred or who made them
- Recovery mechanics or timers for Sick Bay status
- Export or reporting features for crew member status
- Mobile-specific optimizations for filter controls
- Bulk status update operations (marking multiple crew members at once)

## Implementation Notes

How the shipped app meets this spec:

- **Setting statuses (US1):** the Edit Crew Member dialog has a Status section with **Crew Leader**, **Sick Bay** and **KIA (Killed In Action)** checkboxes.
- **Badges (US2):** crew cards show **KIA** and **Sick Bay** status badges (`role="status"`). Sick Bay cards get an error border; KIA cards are dashed with a struck-through name. The Overview tab's crew manifest shows the same badges.
- **Filters (US3):** the crew roster header has **Sick Bay (n)** and **KIA (n)** filter chips with counts (`aria-pressed` reflects state). Defaults: Sick Bay shown, KIA hidden. A crew member with both statuses is hidden whenever either of its filters is off.
- **Filter persistence:** kept across campaign tabs (covered by the T049 test); reset on a fresh page load.
