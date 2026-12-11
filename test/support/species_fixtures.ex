defmodule FiveApps.SpeciesFixtures do
  @moduledoc """
  Test fixtures for Species and SpeciesSubtype.
  """

  alias FiveApps.Campaigns.Species
  alias FiveApps.Campaigns.SpeciesSubtype
  alias FiveApps.Repo

  def seed_species do
    # Create species
    baseline_human = create_species("Baseline Human", "baseline_human", false, 1)
    primary_alien = create_species("Primary Alien", "primary_alien", true, 2)
    bot = create_species("Bot", "bot", false, 3)
    strange_character = create_species("Strange Character", "strange_character", true, 4)

    # Primary Alien Subtypes
    primary_alien_subtypes = [
      {"Engineer", "engineer", 1},
      {"K'Erin", "kerin", 2},
      {"Soulless", "soulless", 3},
      {"Precursor", "precursor", 4},
      {"Feral", "feral", 5},
      {"Swift", "swift", 6}
    ]

    for {name, code, order} <- primary_alien_subtypes do
      create_subtype(primary_alien.id, name, code, order)
    end

    # Strange Character Subtypes
    strange_character_subtypes = [
      {"De-converted", "de_converted", 1},
      {"Unity Agent", "unity_agent", 2},
      {"Mysterious Past", "mysterious_past", 3},
      {"Hakshan", "hakshan", 4},
      {"Stalker", "stalker", 5},
      {"Hulker", "hulker", 6},
      {"Hopeful Rookie", "hopeful_rookie", 7},
      {"Genetic Uplift", "genetic_uplift", 8},
      {"Mutant", "mutant", 9},
      {"Assault Bot", "assault_bot", 10},
      {"Manipulator", "manipulator", 11},
      {"Primitive", "primitive", 12},
      {"Feeler", "feeler", 13},
      {"Emo-suppressed", "emo_suppressed", 14},
      {"Minor Alien", "minor_alien", 15},
      {"Traveler", "traveler", 16},
      {"Empath", "empath", 17},
      {"Bio-upgrade", "bio_upgrade", 18}
    ]

    for {name, code, order} <- strange_character_subtypes do
      create_subtype(strange_character.id, name, code, order)
    end

    %{
      baseline_human: baseline_human,
      primary_alien: primary_alien,
      bot: bot,
      strange_character: strange_character
    }
  end

  defp create_species(name, code, has_subtypes, sort_order) do
    case Repo.get_by(Species, code: code) do
      nil ->
        Repo.insert!(%Species{
          id: Ash.UUID.generate(),
          name: name,
          code: code,
          has_subtypes: has_subtypes,
          sort_order: sort_order
        })

      existing ->
        existing
    end
  end

  defp create_subtype(species_id, name, code, sort_order) do
    case Repo.get_by(SpeciesSubtype, species_id: species_id, code: code) do
      nil ->
        Repo.insert!(%SpeciesSubtype{
          id: Ash.UUID.generate(),
          species_id: species_id,
          name: name,
          code: code,
          sort_order: sort_order
        })

      existing ->
        existing
    end
  end
end
