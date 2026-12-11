defmodule FiveApps.Campaigns.AuthorizationTest do
  @moduledoc """
  A campaign and everything in it (ship, stash, crew, weapons, worlds,
  patrons, rivals) belongs to the campaign's owner. Other users, and callers
  with no actor, can't see or change any of it.
  """
  use FiveApps.DataCase, async: true

  alias FiveApps.Campaigns
  alias FiveApps.Campaigns.{Ship, Stash, Weapon}

  setup do
    owner = generate(user())
    intruder = generate(user())

    {:ok, campaign} =
      Campaigns.create_campaign(%{name: "Owner's Run"}, actor: owner, load: [:ship, :stash])

    {:ok, crew_member} =
      Campaigns.create_crew_member(
        %{name: "Mira", campaign_id: campaign.id, weapons: [%{name: "Blade"}]},
        actor: owner,
        load: [:weapons]
      )

    [weapon] = crew_member.weapons

    {:ok, world} =
      Campaigns.create_world(%{name: "Dustfall", campaign_id: campaign.id}, actor: owner)

    {:ok, patron} =
      Campaigns.create_local_patron(%{name: "Fixer", world_id: world.id}, actor: owner)

    {:ok, rival} =
      Campaigns.create_local_rival(%{rival_type: "Gang", world_id: world.id}, actor: owner)

    %{
      owner: owner,
      intruder: intruder,
      campaign: campaign,
      crew_member: crew_member,
      weapon: weapon,
      world: world,
      patron: patron,
      rival: rival
    }
  end

  describe "campaigns" do
    test "are created for, and owned by, the actor", %{owner: owner, campaign: campaign} do
      assert campaign.owner_id == owner.id
    end

    test "can't be created without an actor" do
      assert {:error, _} = Campaigns.create_campaign(%{name: "Orphan"})

      refute Enum.any?(
               Campaigns.list_campaigns!(authorize?: false),
               &(&1.name == "Orphan")
             )
    end

    test "are listed only for their owner", %{
      owner: owner,
      intruder: intruder,
      campaign: campaign
    } do
      {:ok, _} = Campaigns.create_campaign(%{name: "Intruder's Run"}, actor: intruder)

      assert [%{id: id}] = Campaigns.list_campaigns!(actor: owner)
      assert id == campaign.id
      assert [%{name: "Intruder's Run"}] = Campaigns.list_campaigns!(actor: intruder)
      assert Campaigns.list_campaigns!() == []
    end

    test "can't be read, updated or deleted by another user", %{
      intruder: intruder,
      campaign: campaign
    } do
      assert {:error, _} = Campaigns.get_campaign(campaign.id, actor: intruder)
      assert {:error, _} = Campaigns.get_campaign(campaign.id)

      assert {:error, %Ash.Error.Forbidden{}} =
               Campaigns.update_campaign(campaign, %{name: "Mine now"}, actor: intruder)

      assert {:error, %Ash.Error.Forbidden{}} =
               Campaigns.delete_campaign(campaign, actor: intruder)

      assert {:ok, %{name: "Owner's Run"}} =
               Campaigns.get_campaign(campaign.id, authorize?: false)
    end

    test "the owner can update the campaign with its ship and stash", %{
      owner: owner,
      campaign: campaign
    } do
      assert {:ok, updated} =
               Campaigns.update_campaign(
                 campaign,
                 %{
                   turn_number: 3,
                   ship: %{id: campaign.ship.id, hull: 18},
                   stash: %{id: campaign.stash.id, credits: 40}
                 },
                 actor: owner,
                 load: [:ship, :stash]
               )

      assert updated.turn_number == 3
      assert updated.ship.hull == 18
      assert updated.stash.credits == 40
    end

    test "the owner can delete the campaign", %{owner: owner, campaign: campaign} do
      assert :ok = Campaigns.delete_campaign(campaign, actor: owner)
    end
  end

  describe "ship and stash" do
    test "are visible only to the campaign's owner", %{owner: owner, intruder: intruder} do
      assert [_] = Ash.read!(Ship, actor: owner)
      assert [_] = Ash.read!(Stash, actor: owner)
      assert Ash.read!(Ship, actor: intruder) == []
      assert Ash.read!(Stash, actor: intruder) == []
    end
  end

  describe "crew members and weapons" do
    test "can't be read by another user", %{intruder: intruder, crew_member: crew_member} do
      assert {:error, _} = Campaigns.get_crew_member(crew_member.id, actor: intruder)
      assert Ash.read!(Weapon, actor: intruder) == []
    end

    test "can't be added to another user's campaign", %{
      intruder: intruder,
      campaign: campaign,
      crew_member: crew_member
    } do
      assert {:error, %Ash.Error.Forbidden{}} =
               Campaigns.create_crew_member(%{name: "Spy", campaign_id: campaign.id},
                 actor: intruder
               )

      assert {:error, %Ash.Error.Forbidden{}} =
               Campaigns.create_weapon(%{name: "Planted Gun", crew_member_id: crew_member.id},
                 actor: intruder
               )
    end

    test "can't be changed or deleted by another user", %{
      intruder: intruder,
      crew_member: crew_member,
      weapon: weapon
    } do
      assert {:error, %Ash.Error.Forbidden{}} =
               Campaigns.update_crew_member(crew_member, %{name: "Renamed"}, actor: intruder)

      assert {:error, %Ash.Error.Forbidden{}} =
               Campaigns.delete_crew_member(crew_member, actor: intruder)

      assert {:error, %Ash.Error.Forbidden{}} =
               Campaigns.update_weapon(weapon, %{name: "Renamed"}, actor: intruder)

      assert {:error, %Ash.Error.Forbidden{}} = Campaigns.delete_weapon(weapon, actor: intruder)
    end

    test "the owner can manage crew and weapons", %{
      owner: owner,
      crew_member: crew_member,
      weapon: weapon
    } do
      assert {:ok, _} = Campaigns.update_crew_member(crew_member, %{luck: 1}, actor: owner)
      assert {:ok, _} = Campaigns.update_weapon(weapon, %{range: "12"}, actor: owner)

      assert {:ok, _} =
               Campaigns.create_weapon(%{name: "Pistol", crew_member_id: crew_member.id},
                 actor: owner
               )

      assert :ok = Campaigns.delete_weapon(weapon, actor: owner)
      assert :ok = Campaigns.delete_crew_member(crew_member, actor: owner)
    end
  end

  describe "worlds, patrons and rivals" do
    test "can't be read by another user", %{intruder: intruder, world: world} do
      assert {:error, _} = Campaigns.get_world(world.id, actor: intruder)
      assert Campaigns.list_worlds!(actor: intruder) == []
      assert Ash.read!(FiveApps.Campaigns.LocalPatron, actor: intruder) == []
      assert Ash.read!(FiveApps.Campaigns.LocalRival, actor: intruder) == []
    end

    test "can't be added to another user's campaign", %{
      intruder: intruder,
      campaign: campaign,
      world: world
    } do
      assert {:error, %Ash.Error.Forbidden{}} =
               Campaigns.create_world(%{name: "Claimed", campaign_id: campaign.id},
                 actor: intruder
               )

      assert {:error, %Ash.Error.Forbidden{}} =
               Campaigns.create_local_patron(%{name: "Mole", world_id: world.id},
                 actor: intruder
               )

      assert {:error, %Ash.Error.Forbidden{}} =
               Campaigns.create_local_rival(%{rival_type: "Plant", world_id: world.id},
                 actor: intruder
               )
    end

    test "can't be changed or deleted by another user", %{
      intruder: intruder,
      world: world,
      patron: patron,
      rival: rival
    } do
      assert {:error, %Ash.Error.Forbidden{}} =
               Campaigns.update_world(world, %{name: "Renamed"}, actor: intruder)

      assert {:error, %Ash.Error.Forbidden{}} =
               Campaigns.update_local_patron(patron, %{name: "Renamed"}, actor: intruder)

      assert {:error, %Ash.Error.Forbidden{}} =
               Campaigns.update_local_rival(rival, %{notes: "Renamed"}, actor: intruder)

      assert {:error, %Ash.Error.Forbidden{}} =
               Campaigns.delete_local_patron(patron, actor: intruder)

      assert {:error, %Ash.Error.Forbidden{}} =
               Campaigns.delete_local_rival(rival, actor: intruder)

      assert {:error, %Ash.Error.Forbidden{}} = Campaigns.delete_world(world, actor: intruder)
    end

    test "the owner can manage worlds, patrons and rivals", %{
      owner: owner,
      world: world,
      patron: patron,
      rival: rival
    } do
      assert {:ok, _} = Campaigns.update_world(world, %{traits: "Arid"}, actor: owner)
      assert {:ok, _} = Campaigns.update_local_patron(patron, %{benefit: "+1"}, actor: owner)
      assert {:ok, _} = Campaigns.update_local_rival(rival, %{notes: "Hunting"}, actor: owner)
      assert :ok = Campaigns.delete_local_patron(patron, actor: owner)
      assert :ok = Campaigns.delete_local_rival(rival, actor: owner)
      assert :ok = Campaigns.delete_world(world, actor: owner)
    end
  end

  describe "species reference data" do
    test "stays readable by anyone" do
      assert {:ok, _} = Campaigns.list_species()
    end
  end
end
