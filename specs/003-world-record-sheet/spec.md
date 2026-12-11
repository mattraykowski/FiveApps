# Feature Specification: World Record Sheet

**Feature Branch**: `003-world-record-sheet`
**Created**: 2026-01-15
**Status**: Draft
**Input**: User description: "As a player I want to be able to log the worlds that I encounter. Each world has a Name field, a Traits field to describe its traits, and a License Requirement status where the values can be "No", "Yes", or "Yes and Obtained". Additionally the world will have an invasion status section which has an Invading Force field and a War Progress field. I will also want a Notes field to keep detailed notes about the world. Each world also contains a list of Known Local Patrons and Known Local Rivals. Local Patrons have a Patron Name and Benefit field. Local Rivals have a Rival Type and Notes field."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Create and View World Records (Priority: P1)

As a player, I want to create a world record to log a world I've encountered so that I can track important information about locations in my campaign.

**Why this priority**: This is the core functionality - without the ability to create and view world records, no other features are meaningful. This delivers the primary value of the feature.

**Independent Test**: Can be fully tested by creating a new world with all basic fields (name, traits, license requirement, invasion status, notes) and verifying the world record appears with all entered information.

**Acceptance Scenarios**:

1. **Given** I am viewing my campaign, **When** I create a new world record with a name, traits, license requirement status, and notes, **Then** the world record is saved and displayed with all entered information
2. **Given** I have created world records for my campaign, **When** I view my campaign, **Then** I can see a list of all world records associated with my campaign
3. **Given** I am creating a world record, **When** I select a license requirement status, **Then** I can choose from "No", "Yes", or "Yes and Obtained"

---

### User Story 2 - Manage Local Patrons (Priority: P2)

As a player, I want to add and manage known local patrons for a world so that I can track beneficial contacts I've established on that world.

**Why this priority**: Patrons are key gameplay elements that provide benefits to the player. After basic world tracking, patron management is the next most valuable feature.

**Independent Test**: Can be fully tested by adding a local patron to a world record with a patron name and benefit description, then verifying the patron appears in the world's patron list.

**Acceptance Scenarios**:

1. **Given** I am viewing a world record, **When** I add a new local patron with a name and benefit description, **Then** the patron is saved and appears in the world's Known Local Patrons list
2. **Given** a world has multiple local patrons, **When** I view the world record, **Then** I can see all patrons with their names and benefits
3. **Given** a world has a local patron, **When** I remove that patron, **Then** the patron no longer appears in the Known Local Patrons list

---

### User Story 3 - Manage Local Rivals (Priority: P3)

As a player, I want to add and manage known local rivals for a world so that I can track adversaries I've encountered on that world.

**Why this priority**: Rivals complement patrons as the other key relationship type. Tracking rivals helps players remember threats and antagonists.

**Independent Test**: Can be fully tested by adding a local rival to a world record with a rival type and notes, then verifying the rival appears in the world's rival list.

**Acceptance Scenarios**:

1. **Given** I am viewing a world record, **When** I add a new local rival with a rival type and notes, **Then** the rival is saved and appears in the world's Known Local Rivals list
2. **Given** a world has multiple local rivals, **When** I view the world record, **Then** I can see all rivals with their types and notes
3. **Given** a world has a local rival, **When** I remove that rival, **Then** the rival no longer appears in the Known Local Rivals list

---

### User Story 4 - Edit World Records (Priority: P4)

As a player, I want to edit world record information so that I can update details as my campaign progresses.

**Why this priority**: Updates are important for maintaining accurate records, but creating records must work first.

**Independent Test**: Can be fully tested by editing an existing world record's fields and verifying the changes are persisted.

**Acceptance Scenarios**:

1. **Given** I have an existing world record, **When** I edit the world's traits or notes, **Then** the updated information is saved and displayed
2. **Given** a world has a license requirement status of "Yes", **When** I change it to "Yes and Obtained", **Then** the updated status is saved and displayed
3. **Given** a world has invasion status information, **When** I update the invading force or war progress, **Then** the updated information is saved and displayed

---

### User Story 5 - Delete World Records (Priority: P5)

As a player, I want to delete a world record so that I can remove worlds that are no longer relevant to my campaign.

**Why this priority**: Deletion is a necessary but less frequently used feature. Most records will be kept for reference.

**Independent Test**: Can be fully tested by deleting a world record and verifying it no longer appears in the world list.

**Acceptance Scenarios**:

1. **Given** I have an existing world record, **When** I delete the world record, **Then** the world and all its associated patrons and rivals are removed
2. **Given** I am about to delete a world record, **When** I initiate the delete action, **Then** I am asked to confirm before the deletion occurs

---

### Edge Cases

- What happens when a user tries to create a world with no name? System should require a name field.
- What happens when a user creates a world with only a name and no other fields? System should allow partial records with only required fields filled.
- How does the system handle very long notes or trait descriptions? System should accept text of reasonable length without truncation.
- What happens when a world's patrons or rivals list becomes empty? System should display the world normally with empty patron/rival sections.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST allow users to create world records associated with their campaign
- **FR-002**: System MUST require a name for each world record
- **FR-003**: System MUST allow users to enter traits as free-text description for each world
- **FR-004**: System MUST provide a license requirement status field with exactly three options: "No", "Yes", and "Yes and Obtained". This field is required and defaults to "No"
- **FR-005**: System MUST allow users to enter an invading force name as free-text
- **FR-006**: System MUST allow users to enter war progress as free-text
- **FR-007**: System MUST allow users to enter notes as free-text for detailed world information
- **FR-008**: System MUST allow users to add local patrons to a world with a patron name and benefit description
- **FR-009**: System MUST allow users to add local rivals to a world with a rival type and notes
- **FR-010**: System MUST allow users to edit all world record fields after creation
- **FR-011**: System MUST allow users to remove local patrons from a world
- **FR-012**: System MUST allow users to remove local rivals from a world
- **FR-013**: System MUST allow users to delete world records with confirmation
- **FR-014**: System MUST cascade delete all associated patrons and rivals when a world is deleted
- **FR-015**: System MUST display world records only to the campaign owner
- **FR-016**: System MUST persist all world record data between sessions

### Key Entities

- **World**: A location record within a campaign containing name (required), traits, license requirement status (required, defaults to "No"), invasion status (invading force, war progress), and notes. Associated with exactly one campaign.
- **Local Patron**: A beneficial contact on a world, with patron name and benefit description. Associated with exactly one world.
- **Local Rival**: An adversary on a world, with rival type and notes. Associated with exactly one world.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Users can create a complete world record with all fields in under 2 minutes
- **SC-002**: Users can add a local patron or rival to a world in under 30 seconds
- **SC-003**: Users can find and view any world record in their campaign within 3 clicks from the campaign page
- **SC-004**: All world record data entered by users is accurately preserved and displayed on subsequent views
- **SC-005**: Users can successfully manage 20+ world records per campaign without usability degradation

## Clarifications

### Session 2026-01-16

- Q: Is License Requirement field required? What is the default? → A: Required field, defaults to "No"

## Assumptions

- World records are associated with a single campaign (a world cannot belong to multiple campaigns)
- The traits field is free-text rather than a structured list of predefined traits
- War progress is tracked as free-text rather than a numeric value or predefined stages
- Local patrons and rivals are simple records without complex relationships to other game entities
- The feature will be accessed through the existing campaign detail view
- Users are authenticated campaign owners when accessing world records
