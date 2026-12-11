# Feature Specification: Crew Member Species Selection

**Feature Branch**: `004-as-a-player`
**Created**: 2026-01-22
**Status**: Draft
**Input**: User description: "As a player when creating a new crew member I want to be able to choose a species for my crew member. Crew Members can have four different species: Baseline Human, Primary Alien, Bot, or Strange Character. If I choose Primary Alien or Strange Character the species will have a subtype. The Primary Alien species sub types are: Engineer, K'Erin, Soulless, Precursor, Feral, and Swift. The Strange Character species subtypes are: De-converted, Unity Agent, Mysterious Past, Hakshan, Stalker, Hulker, Hopeful Rookie, Genetic Uplift, Mutant, Assault Bot, Manipulator, Primitive, Feeler, Emo-suppressed, Minor Alien, Traveler, Empath, and Bio-upgrade."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Select Species When Creating Crew Member (Priority: P1)

As a player creating a new crew member, I want to select a species from a dropdown so that my crew member is properly categorized for game mechanics.

**Why this priority**: This is the core functionality - without species selection, the feature has no value. It enables players to create diverse crew members with different species.

**Independent Test**: Can be fully tested by creating a new crew member and selecting "Baseline Human" or "Bot" species, verifying the species is saved correctly.

**Acceptance Scenarios**:

1. **Given** I am on the create crew member form, **When** I click the species dropdown, **Then** I see four options: "Baseline Human", "Primary Alien", "Bot", and "Strange Character"
2. **Given** I select "Baseline Human" as the species, **When** I save the crew member, **Then** the crew member is created with species "Baseline Human" and no subtype
3. **Given** I select "Bot" as the species, **When** I save the crew member, **Then** the crew member is created with species "Bot" and no subtype

---

### User Story 2 - Select Primary Alien Subtype (Priority: P2)

As a player creating a Primary Alien crew member, I want to select a subtype so that I can specify the exact alien race for my crew member.

**Why this priority**: Primary Alien is one of the species requiring subtypes. This builds on the core species selection to provide the full experience for alien characters.

**Independent Test**: Can be fully tested by creating a crew member, selecting "Primary Alien", then selecting a subtype like "K'Erin" and verifying both are saved.

**Acceptance Scenarios**:

1. **Given** I am on the create crew member form, **When** I select "Primary Alien" as the species, **Then** a subtype dropdown appears with options: "Engineer", "K'Erin", "Soulless", "Precursor", "Feral", and "Swift"
2. **Given** I have selected "Primary Alien" and the subtype dropdown is visible, **When** I select "K'Erin" as the subtype, **Then** the subtype selection is captured
3. **Given** I have selected "Primary Alien" and "K'Erin" subtype, **When** I save the crew member, **Then** the crew member is created with species "Primary Alien" and subtype "K'Erin"
4. **Given** I have selected "Primary Alien", **When** I change the species to "Baseline Human", **Then** the subtype dropdown disappears and any selected subtype is cleared

---

### User Story 3 - Select Strange Character Subtype (Priority: P3)

As a player creating a Strange Character crew member, I want to select a subtype so that I can specify the exact character type.

**Why this priority**: Strange Character is the other species requiring subtypes. This completes the full species selection capability.

**Independent Test**: Can be fully tested by creating a crew member, selecting "Strange Character", then selecting a subtype like "Mutant" and verifying both are saved.

**Acceptance Scenarios**:

1. **Given** I am on the create crew member form, **When** I select "Strange Character" as the species, **Then** a subtype dropdown appears with options: "De-converted", "Unity Agent", "Mysterious Past", "Hakshan", "Stalker", "Hulker", "Hopeful Rookie", "Genetic Uplift", "Mutant", "Assault Bot", "Manipulator", "Primitive", "Feeler", "Emo-suppressed", "Minor Alien", "Traveler", "Empath", and "Bio-upgrade"
2. **Given** I have selected "Strange Character" and "Empath" subtype, **When** I save the crew member, **Then** the crew member is created with species "Strange Character" and subtype "Empath"

---

### User Story 4 - Edit Existing Crew Member Species (Priority: P4)

As a player editing an existing crew member, I want to change their species and subtype so that I can correct mistakes or update my crew.

**Why this priority**: Editing is secondary to creation but necessary for complete functionality.

**Independent Test**: Can be fully tested by editing an existing crew member, changing their species from "Baseline Human" to "Primary Alien" with subtype "Swift", and verifying the changes are saved.

**Acceptance Scenarios**:

1. **Given** I am editing a crew member with species "Baseline Human", **When** I change the species to "Primary Alien", **Then** the subtype dropdown appears
2. **Given** I am editing a crew member with species "Primary Alien" and subtype "K'Erin", **When** I change the species to "Bot", **Then** the subtype is cleared and the subtype dropdown disappears
3. **Given** I am editing a crew member with species "Primary Alien" and subtype "K'Erin", **When** I change the subtype to "Swift" and save, **Then** the crew member's subtype is updated to "Swift"

---

### User Story 5 - Display Species and Subtype in Crew List (Priority: P5)

As a player viewing my crew, I want to see each crew member's species and subtype displayed so that I can quickly identify their backgrounds.

**Why this priority**: Display is essential for usability but depends on species data being saved correctly first.

**Independent Test**: Can be fully tested by creating crew members with different species/subtypes and verifying they display correctly in the crew list.

**Acceptance Scenarios**:

1. **Given** I have a crew member with species "Baseline Human", **When** I view the crew list, **Then** I see "Baseline Human" displayed as the species
2. **Given** I have a crew member with species "Primary Alien" and subtype "K'Erin", **When** I view the crew list, **Then** I see "Primary Alien (K'Erin)" or similar format showing both species and subtype
3. **Given** I have a crew member with species "Bot", **When** I view the crew list, **Then** I see "Bot" displayed without a subtype

---

### Edge Cases

- What happens when a user saves a Primary Alien without selecting a subtype? System should require subtype selection before allowing save.
- What happens when a user saves a Strange Character without selecting a subtype? System should require subtype selection before allowing save.
- How does the system handle existing crew members that have free-text species values from before this feature? Existing data should remain unchanged; they can be updated through the edit flow.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST provide a species selection dropdown with exactly four options: "Baseline Human", "Primary Alien", "Bot", and "Strange Character"
- **FR-002**: System MUST display a subtype dropdown when "Primary Alien" is selected, containing exactly six options: "Engineer", "K'Erin", "Soulless", "Precursor", "Feral", and "Swift"
- **FR-003**: System MUST display a subtype dropdown when "Strange Character" is selected, containing exactly eighteen options: "De-converted", "Unity Agent", "Mysterious Past", "Hakshan", "Stalker", "Hulker", "Hopeful Rookie", "Genetic Uplift", "Mutant", "Assault Bot", "Manipulator", "Primitive", "Feeler", "Emo-suppressed", "Minor Alien", "Traveler", "Empath", and "Bio-upgrade"
- **FR-004**: System MUST hide the subtype dropdown and clear any selected subtype when "Baseline Human" or "Bot" is selected
- **FR-005**: System MUST require a subtype selection when species is "Primary Alien" before allowing crew member creation/update
- **FR-006**: System MUST require a subtype selection when species is "Strange Character" before allowing crew member creation/update
- **FR-007**: System MUST persist both species and subtype when saving a crew member
- **FR-008**: System MUST display the species in the crew member card/list view
- **FR-009**: System MUST display the subtype alongside the species (when applicable) in the crew member card/list view
- **FR-010**: System MUST pre-populate species and subtype dropdowns when editing an existing crew member

### Key Entities

- **Species**: The primary species category for a crew member. One of four values: Baseline Human, Primary Alien, Bot, or Strange Character
- **Species Subtype**: A more specific classification within certain species. Required for Primary Alien (6 options) and Strange Character (18 options). Not applicable for Baseline Human or Bot

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Players can select any of the four species types and save a crew member in under 30 seconds
- **SC-002**: 100% of crew members have valid species values (one of the four defined species)
- **SC-003**: 100% of Primary Alien and Strange Character crew members have valid subtype values
- **SC-004**: Species and subtype display correctly for all crew members in the crew list view
- **SC-005**: Players can edit species and subtype for existing crew members without data loss

## Assumptions

- The existing free-text species field will be replaced with the structured species/subtype system
- Existing crew members with free-text species values will retain their data and can be updated to use the new structured format through the edit flow
- The species and subtype selections use predefined lists that do not change during gameplay
- All species and subtypes are available for selection regardless of game state or campaign progress
