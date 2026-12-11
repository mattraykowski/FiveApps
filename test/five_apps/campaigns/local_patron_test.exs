defmodule FiveApps.Campaigns.LocalPatronTest do
  use FiveApps.DataCase, async: true

  alias FiveApps.Campaigns

  describe "LocalPatron CRUD operations" do
    setup do
      user = generate(user())

      {:ok, campaign} =
        Campaigns.create_campaign(%{name: "Test Campaign"}, actor: user)

      {:ok, world} =
        Campaigns.create_world(%{name: "Test World", campaign_id: campaign.id}, actor: user)

      %{user: user, campaign: campaign, world: world}
    end

    test "creates a local patron with required fields", %{user: user, world: world} do
      attrs = %{
        name: "Mayor Chen",
        world_id: world.id
      }

      assert {:ok, patron} = Campaigns.create_local_patron(attrs, actor: user)
      assert patron.name == "Mayor Chen"
      assert patron.world_id == world.id
    end

    test "creates a local patron with all fields", %{user: user, world: world} do
      attrs = %{
        name: "Guild Master",
        benefit: "20% discount on guild services",
        world_id: world.id
      }

      assert {:ok, patron} = Campaigns.create_local_patron(attrs, actor: user)
      assert patron.name == "Guild Master"
      assert patron.benefit == "20% discount on guild services"
    end

    test "requires a name", %{user: user, world: world} do
      attrs = %{world_id: world.id}

      assert {:error, _} = Campaigns.create_local_patron(attrs, actor: user)
    end

    test "requires a world_id", %{user: user} do
      attrs = %{name: "Orphan Patron"}

      assert {:error, _} = Campaigns.create_local_patron(attrs, actor: user)
    end

    test "updates a local patron", %{user: user, world: world} do
      {:ok, patron} =
        Campaigns.create_local_patron(
          %{name: "Original Name", world_id: world.id},
          actor: user
        )

      assert {:ok, updated} =
               Campaigns.update_local_patron(
                 patron,
                 %{name: "New Name", benefit: "Added benefit"},
                 actor: user
               )

      assert updated.name == "New Name"
      assert updated.benefit == "Added benefit"
    end

    test "deletes a local patron", %{user: user, world: world} do
      {:ok, patron} =
        Campaigns.create_local_patron(
          %{name: "Deletable Patron", world_id: world.id},
          actor: user
        )

      assert :ok = Campaigns.delete_local_patron(patron, actor: user)

      # Verify it's deleted by checking the world's patrons
      {:ok, loaded_world} = Campaigns.get_world(world.id, actor: user, load: [:local_patrons])
      assert Enum.empty?(loaded_world.local_patrons)
    end
  end

  describe "multiple patrons per world" do
    setup do
      user = generate(user())

      {:ok, campaign} =
        Campaigns.create_campaign(%{name: "Test Campaign"}, actor: user)

      {:ok, world} =
        Campaigns.create_world(%{name: "Test World", campaign_id: campaign.id}, actor: user)

      %{user: user, world: world}
    end

    test "a world can have multiple patrons", %{user: user, world: world} do
      {:ok, _patron1} =
        Campaigns.create_local_patron(
          %{name: "Patron 1", benefit: "Benefit 1", world_id: world.id},
          actor: user
        )

      {:ok, _patron2} =
        Campaigns.create_local_patron(
          %{name: "Patron 2", benefit: "Benefit 2", world_id: world.id},
          actor: user
        )

      {:ok, _patron3} =
        Campaigns.create_local_patron(
          %{name: "Patron 3", benefit: "Benefit 3", world_id: world.id},
          actor: user
        )

      {:ok, loaded_world} = Campaigns.get_world(world.id, actor: user, load: [:local_patrons])
      assert length(loaded_world.local_patrons) == 3
    end
  end
end
