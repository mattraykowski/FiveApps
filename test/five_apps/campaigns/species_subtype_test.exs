defmodule FiveApps.Campaigns.SpeciesSubtypeTest do
  use FiveApps.DataCase, async: true

  alias FiveApps.Campaigns
  import FiveApps.SpeciesFixtures

  describe "SpeciesSubtype" do
    setup do
      seed_species()
      :ok
    end

    test "list_species_subtypes/1 returns subtypes for a specific species" do
      {:ok, species} = Campaigns.list_species()
      primary_alien = Enum.find(species, &(&1.code == "primary_alien"))

      {:ok, subtypes} = Campaigns.list_species_subtypes(primary_alien.id)

      assert length(subtypes) == 6

      assert Enum.map(subtypes, & &1.name) == [
               "Engineer",
               "K'Erin",
               "Soulless",
               "Precursor",
               "Feral",
               "Swift"
             ]
    end

    test "list_species_subtypes/1 returns Strange Character subtypes" do
      {:ok, species} = Campaigns.list_species()
      strange_character = Enum.find(species, &(&1.code == "strange_character"))

      {:ok, subtypes} = Campaigns.list_species_subtypes(strange_character.id)

      assert length(subtypes) == 18
      codes = Enum.map(subtypes, & &1.code)

      assert "de_converted" in codes
      assert "unity_agent" in codes
      assert "mutant" in codes
      assert "bio_upgrade" in codes
    end

    test "list_species_subtypes/1 returns empty list for species without subtypes" do
      {:ok, species} = Campaigns.list_species()
      baseline_human = Enum.find(species, &(&1.code == "baseline_human"))

      {:ok, subtypes} = Campaigns.list_species_subtypes(baseline_human.id)

      assert subtypes == []
    end

    test "subtypes are ordered by sort_order" do
      {:ok, species} = Campaigns.list_species()
      primary_alien = Enum.find(species, &(&1.code == "primary_alien"))

      {:ok, subtypes} = Campaigns.list_species_subtypes(primary_alien.id)

      sort_orders = Enum.map(subtypes, & &1.sort_order)
      assert sort_orders == Enum.sort(sort_orders)
    end

    test "subtype belongs to correct species" do
      {:ok, species} = Campaigns.list_species()
      primary_alien = Enum.find(species, &(&1.code == "primary_alien"))
      strange_character = Enum.find(species, &(&1.code == "strange_character"))

      {:ok, primary_subtypes} = Campaigns.list_species_subtypes(primary_alien.id)
      {:ok, strange_subtypes} = Campaigns.list_species_subtypes(strange_character.id)

      # Verify all primary alien subtypes belong to primary alien
      for subtype <- primary_subtypes do
        assert subtype.species_id == primary_alien.id
      end

      # Verify all strange character subtypes belong to strange character
      for subtype <- strange_subtypes do
        assert subtype.species_id == strange_character.id
      end

      # Verify no overlap in subtypes
      primary_codes = Enum.map(primary_subtypes, & &1.code)
      strange_codes = Enum.map(strange_subtypes, & &1.code)

      assert Enum.all?(primary_codes, fn code -> code not in strange_codes end)
    end

    test "list_all_species_subtypes/0 returns all subtypes" do
      {:ok, all_subtypes} = Campaigns.list_all_species_subtypes()

      # 6 Primary Alien + 18 Strange Character = 24 total
      assert length(all_subtypes) == 24
    end

    test "subtype has correct attributes" do
      {:ok, species} = Campaigns.list_species()
      primary_alien = Enum.find(species, &(&1.code == "primary_alien"))

      {:ok, subtypes} = Campaigns.list_species_subtypes(primary_alien.id)
      kerin = Enum.find(subtypes, &(&1.code == "kerin"))

      assert kerin.name == "K'Erin"
      assert kerin.code == "kerin"
      assert kerin.sort_order == 2
      assert kerin.species_id == primary_alien.id
    end
  end
end
