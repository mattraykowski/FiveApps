defmodule FiveApps.Campaigns.WorldTest do
  use FiveApps.DataCase, async: true

  alias FiveApps.Campaigns

  describe "World CRUD operations" do
    setup do
      user = generate(user())

      {:ok, campaign} =
        Campaigns.create_campaign(%{name: "Test Campaign"}, actor: user)

      %{user: user, campaign: campaign}
    end

    test "creates a world with required fields", %{user: user, campaign: campaign} do
      attrs = %{
        name: "Arcturus Prime",
        campaign_id: campaign.id
      }

      assert {:ok, world} = Campaigns.create_world(attrs, actor: user)
      assert world.name == "Arcturus Prime"
      assert world.campaign_id == campaign.id
    end

    test "creates a world with all fields", %{user: user, campaign: campaign} do
      attrs = %{
        name: "Beta Centauri",
        traits: "Arid, Mining colony",
        license_requirement: :yes,
        invading_force: "Converted",
        war_progress: "Stage 2 - Contested",
        notes: "Dangerous but profitable",
        campaign_id: campaign.id
      }

      assert {:ok, world} = Campaigns.create_world(attrs, actor: user)
      assert world.name == "Beta Centauri"
      assert world.traits == "Arid, Mining colony"
      assert world.license_requirement == :yes
      assert world.invading_force == "Converted"
      assert world.war_progress == "Stage 2 - Contested"
      assert world.notes == "Dangerous but profitable"
    end

    test "license_requirement defaults to :no", %{user: user, campaign: campaign} do
      attrs = %{name: "Default World", campaign_id: campaign.id}

      assert {:ok, world} = Campaigns.create_world(attrs, actor: user)
      assert world.license_requirement == :no
    end

    test "license_requirement only accepts valid values", %{user: user, campaign: campaign} do
      # Valid values should work
      for status <- [:no, :yes, :yes_and_obtained] do
        attrs = %{
          name: "World #{status}",
          campaign_id: campaign.id,
          license_requirement: status
        }

        assert {:ok, world} = Campaigns.create_world(attrs, actor: user)
        assert world.license_requirement == status
      end
    end

    test "requires a name", %{user: user, campaign: campaign} do
      attrs = %{campaign_id: campaign.id}

      assert {:error, _} = Campaigns.create_world(attrs, actor: user)
    end

    test "lists worlds by campaign", %{user: user, campaign: campaign} do
      {:ok, _world1} =
        Campaigns.create_world(%{name: "World 1", campaign_id: campaign.id}, actor: user)

      {:ok, _world2} =
        Campaigns.create_world(%{name: "World 2", campaign_id: campaign.id}, actor: user)

      {:ok, worlds} = Campaigns.list_worlds(actor: user)
      campaign_worlds = Enum.filter(worlds, &(&1.campaign_id == campaign.id))

      assert length(campaign_worlds) == 2
    end

    test "gets a world by id", %{user: user, campaign: campaign} do
      {:ok, created} =
        Campaigns.create_world(%{name: "Findable World", campaign_id: campaign.id}, actor: user)

      assert {:ok, found} = Campaigns.get_world(created.id, actor: user)
      assert found.id == created.id
      assert found.name == "Findable World"
    end

    test "updates a world", %{user: user, campaign: campaign} do
      {:ok, world} =
        Campaigns.create_world(%{name: "Original Name", campaign_id: campaign.id}, actor: user)

      assert {:ok, updated} =
               Campaigns.update_world(
                 world,
                 %{name: "New Name", license_requirement: :yes_and_obtained},
                 actor: user
               )

      assert updated.name == "New Name"
      assert updated.license_requirement == :yes_and_obtained
    end

    test "deletes a world", %{user: user, campaign: campaign} do
      {:ok, world} =
        Campaigns.create_world(%{name: "Deletable World", campaign_id: campaign.id}, actor: user)

      assert :ok = Campaigns.delete_world(world, actor: user)

      assert {:error, _} = Campaigns.get_world(world.id, actor: user)
    end
  end

  describe "World with relationships" do
    setup do
      user = generate(user())

      {:ok, campaign} =
        Campaigns.create_campaign(%{name: "Test Campaign"}, actor: user)

      {:ok, world} =
        Campaigns.create_world(%{name: "Relationship World", campaign_id: campaign.id},
          actor: user
        )

      %{user: user, campaign: campaign, world: world}
    end

    test "can load local_patrons", %{user: user, world: world} do
      {:ok, _patron} =
        Campaigns.create_local_patron(
          %{name: "Mayor Chen", benefit: "Free repairs", world_id: world.id},
          actor: user
        )

      {:ok, loaded} = Campaigns.get_world(world.id, actor: user, load: [:local_patrons])
      assert length(loaded.local_patrons) == 1
      assert hd(loaded.local_patrons).name == "Mayor Chen"
    end

    test "can load local_rivals", %{user: user, world: world} do
      {:ok, _rival} =
        Campaigns.create_local_rival(
          %{rival_type: "Criminal Gang", notes: "Hostile", world_id: world.id},
          actor: user
        )

      {:ok, loaded} = Campaigns.get_world(world.id, actor: user, load: [:local_rivals])
      assert length(loaded.local_rivals) == 1
      assert hd(loaded.local_rivals).rival_type == "Criminal Gang"
    end

    test "cascade deletes patrons and rivals when world is deleted", %{user: user, world: world} do
      {:ok, patron} =
        Campaigns.create_local_patron(
          %{name: "Patron", benefit: "Help", world_id: world.id},
          actor: user
        )

      {:ok, rival} =
        Campaigns.create_local_rival(
          %{rival_type: "Enemy", notes: "Bad", world_id: world.id},
          actor: user
        )

      # Delete the world
      assert :ok = Campaigns.delete_world(world, actor: user)

      # Verify patrons and rivals are also deleted
      # They should not be findable anymore
      all_patrons = FiveApps.Repo.all(FiveApps.Campaigns.LocalPatron)
      all_rivals = FiveApps.Repo.all(FiveApps.Campaigns.LocalRival)

      refute Enum.any?(all_patrons, &(&1.id == patron.id))
      refute Enum.any?(all_rivals, &(&1.id == rival.id))
    end
  end
end
