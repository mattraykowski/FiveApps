defmodule FiveApps.CampaignsTest do
  use FiveApps.DataCase, async: true

  alias FiveApps.Campaigns

  describe "FiveApps.Campaigns.list_campaigns!" do
    test "when there are no campaigns, nothing is returned" do
      assert Campaigns.list_campaigns!(actor: generate(user())) == []
    end
  end

  describe "FiveApps.Campaigns.create_campaign" do
    test "stores the actor that created the campaign" do
      actor = generate(user())

      {:ok, campaign} = Campaigns.create_campaign(%{name: "Test Campaign"}, actor: actor)

      assert campaign.owner_id == actor.id
    end

    test "creates an empty ship and stash" do
      actor = generate(user())

      {:ok, campaign} =
        Campaigns.create_campaign(%{name: "Test Campaign"}, actor: actor, load: [:stash, :ship])

      assert campaign.stash.id != nil
      assert campaign.ship.id != nil
      assert campaign.ship.name == nil
      assert campaign.stash.notes == nil
    end

    test "creates a campaign with a stash" do
      actor = generate(user())

      {:ok, campaign} =
        Campaigns.create_campaign(
          %{
            name: "Test Campaign",
            stash: %{notes: "test notes", credits: 1, patrons: 1, rivals: 1}
          },
          actor: actor,
          load: [:stash]
        )

      assert campaign.stash.id != nil
      assert campaign.stash.notes == "test notes"
      assert campaign.stash.credits == 1
      assert campaign.stash.patrons == 1
      assert campaign.stash.rivals == 1
    end

    test "creates a campaign with a ship" do
      actor = generate(user())

      {:ok, campaign} =
        Campaigns.create_campaign(
          %{
            name: "Test Campaign",
            ship: %{name: "test ship"}
          },
          actor: actor,
          load: [:ship]
        )

      assert campaign.ship.id != nil
      assert campaign.ship.name == "test ship"
    end
  end

  describe "FiveApps.Campaigns.delete_campaign" do
    test "deletes the campaign" do
      actor = generate(user())
      campaign = generate(campaign(actor: actor))

      assert :ok = Campaigns.delete_campaign(campaign.id, actor: actor)
      assert {:error, _} = Campaigns.get_campaign(campaign.id, authorize?: false)
    end
  end

  describe "FiveApps.Campaigns.create_crew_member" do
    test "creates a crew member for a campaign" do
      actor = generate(user())
      campaign = generate(campaign(actor: actor))

      {:ok, crew_member} =
        Campaigns.create_crew_member(
          %{name: "Test Crew Member", species_name: "Human", campaign_id: campaign.id},
          actor: actor
        )

      assert crew_member.name == "Test Crew Member"
      assert crew_member.species_name == "Human"
      assert crew_member.campaign_id == campaign.id
      assert crew_member.luck == 0
      assert crew_member.experience == 0
    end

    test "creates a crew member with weapons" do
      actor = generate(user())
      campaign = generate(campaign(actor: actor))

      {:ok, crew_member} =
        Campaigns.create_crew_member(
          %{
            name: "Armed Crew Member",
            species_name: "Human",
            campaign_id: campaign.id,
            weapons: [
              %{name: "Pistol", range: "12\"", shot: 2, damage: 1},
              %{name: "Knife", range: "Melee", shot: 1, damage: 1, traits: "Melee"}
            ]
          },
          actor: actor,
          load: [:weapons]
        )

      assert crew_member.name == "Armed Crew Member"
      assert length(crew_member.weapons) == 2
      weapon_names = Enum.map(crew_member.weapons, & &1.name)
      assert "Pistol" in weapon_names
      assert "Knife" in weapon_names
    end
  end

  describe "FiveApps.Campaigns.update_crew_member" do
    test "updates crew member luck and experience" do
      actor = generate(user())
      campaign = generate(campaign(actor: actor))

      {:ok, crew_member} =
        Campaigns.create_crew_member(
          %{name: "Veteran Crew Member", species_name: "Human", campaign_id: campaign.id},
          actor: actor
        )

      assert crew_member.luck == 0
      assert crew_member.experience == 0

      {:ok, updated_crew_member} =
        Campaigns.update_crew_member(crew_member, %{luck: 3, experience: 15}, actor: actor)

      assert updated_crew_member.luck == 3
      assert updated_crew_member.experience == 15
    end
  end

  describe "FiveApps.Campaigns.delete_crew_member" do
    test "deletes crew member and cascades to weapons" do
      actor = generate(user())
      campaign = generate(campaign(actor: actor))

      {:ok, crew_member} =
        Campaigns.create_crew_member(
          %{
            name: "Test Crew Member",
            species_name: "Human",
            campaign_id: campaign.id,
            weapons: [
              %{name: "Pistol", range: "12\"", shot: 2, damage: 1}
            ]
          },
          actor: actor,
          load: [:weapons]
        )

      weapon_id = hd(crew_member.weapons).id

      assert :ok = Campaigns.delete_crew_member(crew_member, actor: actor)

      # Verify the weapon was also deleted
      assert {:error, %Ash.Error.Invalid{}} =
               Ash.get(FiveApps.Campaigns.Weapon, weapon_id, actor: actor)
    end
  end

  describe "Weapon resource" do
    test "creates a weapon for a crew member" do
      actor = generate(user())
      campaign = generate(campaign(actor: actor))

      {:ok, crew_member} =
        Campaigns.create_crew_member(
          %{name: "Test Crew Member", species_name: "Human", campaign_id: campaign.id},
          actor: actor
        )

      weapon =
        FiveApps.Campaigns.Weapon
        |> Ash.Changeset.for_create(
          :create,
          %{
            name: "Plasma Rifle",
            range: "24\"",
            shot: 3,
            damage: 2,
            traits: "Energy, Precise",
            crew_member_id: crew_member.id
          },
          actor: actor
        )
        |> Ash.create!()

      assert weapon.name == "Plasma Rifle"
      assert weapon.range == "24\""
      assert weapon.shot == 3
      assert weapon.damage == 2
      assert weapon.traits == "Energy, Precise"
      assert weapon.crew_member_id == crew_member.id
    end

    test "crew member can have multiple weapons" do
      actor = generate(user())
      campaign = generate(campaign(actor: actor))

      {:ok, crew_member} =
        Campaigns.create_crew_member(
          %{name: "Test Crew Member", species_name: "Human", campaign_id: campaign.id},
          actor: actor
        )

      FiveApps.Campaigns.Weapon
      |> Ash.Changeset.for_create(
        :create,
        %{
          name: "Pistol",
          range: "12\"",
          shot: 2,
          damage: 1,
          crew_member_id: crew_member.id
        },
        actor: actor
      )
      |> Ash.create!()

      FiveApps.Campaigns.Weapon
      |> Ash.Changeset.for_create(
        :create,
        %{
          name: "Knife",
          range: "Melee",
          shot: 1,
          damage: 1,
          traits: "Melee",
          crew_member_id: crew_member.id
        },
        actor: actor
      )
      |> Ash.create!()

      crew_member_with_weapons =
        FiveApps.Campaigns.CrewMember
        |> Ash.get!(crew_member.id, actor: actor, load: [:weapons])

      assert length(crew_member_with_weapons.weapons) == 2
      weapon_names = Enum.map(crew_member_with_weapons.weapons, & &1.name)
      assert "Pistol" in weapon_names
      assert "Knife" in weapon_names
    end
  end

  describe "campaign relationship ordering" do
    setup do
      actor = generate(user())
      {:ok, campaign} = Campaigns.create_campaign(%{name: "Test Campaign"}, actor: actor)
      %{actor: actor, campaign: campaign}
    end

    test "crew members stay in creation order after one is edited", %{
      actor: actor,
      campaign: campaign
    } do
      [first | _] =
        for name <- ["Alpha", "Bravo", "Charlie"] do
          {:ok, member} =
            Campaigns.create_crew_member(%{name: name, campaign_id: campaign.id}, actor: actor)

          member
        end

      {:ok, _} = Campaigns.update_crew_member(first, %{notes: "edited"}, actor: actor)

      loaded = Campaigns.get_campaign!(campaign.id, actor: actor, load: [:crew_members])
      assert Enum.map(loaded.crew_members, & &1.name) == ["Alpha", "Bravo", "Charlie"]
    end

    test "worlds stay in creation order after one is edited", %{
      actor: actor,
      campaign: campaign
    } do
      [first | _] =
        for name <- ["Dustfall", "Verdance", "Hollow"] do
          {:ok, world} =
            Campaigns.create_world(%{name: name, campaign_id: campaign.id}, actor: actor)

          world
        end

      {:ok, _} = Campaigns.update_world(first, %{traits: "Arid"}, actor: actor)

      loaded = Campaigns.get_campaign!(campaign.id, actor: actor, load: [:worlds])
      assert Enum.map(loaded.worlds, & &1.name) == ["Dustfall", "Verdance", "Hollow"]
    end
  end
end
