defmodule FiveApps.Campaigns.SpeciesTest do
  use FiveApps.DataCase, async: true

  alias FiveApps.Campaigns
  import FiveApps.SpeciesFixtures

  describe "Species" do
    setup do
      seed_species()
      :ok
    end

    test "list_species/0 returns all species ordered by sort_order" do
      {:ok, species} = Campaigns.list_species()

      assert length(species) == 4

      assert Enum.map(species, & &1.name) == [
               "Baseline Human",
               "Primary Alien",
               "Bot",
               "Strange Character"
             ]
    end

    test "get_species/1 returns a specific species by ID" do
      {:ok, [first_species | _]} = Campaigns.list_species()

      {:ok, species} = Campaigns.get_species(first_species.id)

      assert species.id == first_species.id
      assert species.name == "Baseline Human"
    end

    test "species has correct attributes" do
      {:ok, species} = Campaigns.list_species()

      baseline_human = Enum.find(species, &(&1.code == "baseline_human"))
      assert baseline_human.name == "Baseline Human"
      assert baseline_human.has_subtypes == false
      assert baseline_human.sort_order == 1

      primary_alien = Enum.find(species, &(&1.code == "primary_alien"))
      assert primary_alien.name == "Primary Alien"
      assert primary_alien.has_subtypes == true
      assert primary_alien.sort_order == 2
    end

    test "species with has_subtypes=false includes Baseline Human and Bot" do
      {:ok, species} = Campaigns.list_species()

      no_subtype_species = Enum.filter(species, &(&1.has_subtypes == false))
      codes = Enum.map(no_subtype_species, & &1.code)

      assert "baseline_human" in codes
      assert "bot" in codes
      refute "primary_alien" in codes
      refute "strange_character" in codes
    end

    test "species with has_subtypes=true includes Primary Alien and Strange Character" do
      {:ok, species} = Campaigns.list_species()

      with_subtype_species = Enum.filter(species, &(&1.has_subtypes == true))
      codes = Enum.map(with_subtype_species, & &1.code)

      assert "primary_alien" in codes
      assert "strange_character" in codes
      refute "baseline_human" in codes
      refute "bot" in codes
    end
  end
end
