defmodule FiveApps.Campaigns.LocalRivalTest do
  use FiveApps.DataCase, async: true

  alias FiveApps.Campaigns

  describe "LocalRival CRUD operations" do
    setup do
      user = generate(user())

      {:ok, campaign} =
        Campaigns.create_campaign(%{name: "Test Campaign"}, actor: user)

      {:ok, world} =
        Campaigns.create_world(%{name: "Test World", campaign_id: campaign.id}, actor: user)

      %{user: user, campaign: campaign, world: world}
    end

    test "creates a local rival with required fields", %{user: user, world: world} do
      attrs = %{
        rival_type: "Criminal Gang",
        world_id: world.id
      }

      assert {:ok, rival} = Campaigns.create_local_rival(attrs, actor: user)
      assert rival.rival_type == "Criminal Gang"
      assert rival.world_id == world.id
    end

    test "creates a local rival with all fields", %{user: user, world: world} do
      attrs = %{
        rival_type: "Corporate Enemy",
        notes: "Hostile after job #3 - The Red Fangs syndicate",
        world_id: world.id
      }

      assert {:ok, rival} = Campaigns.create_local_rival(attrs, actor: user)
      assert rival.rival_type == "Corporate Enemy"
      assert rival.notes == "Hostile after job #3 - The Red Fangs syndicate"
    end

    test "requires a rival_type", %{user: user, world: world} do
      attrs = %{world_id: world.id}

      assert {:error, _} = Campaigns.create_local_rival(attrs, actor: user)
    end

    test "requires a world_id", %{user: user} do
      attrs = %{rival_type: "Orphan Rival"}

      assert {:error, _} = Campaigns.create_local_rival(attrs, actor: user)
    end

    test "updates a local rival", %{user: user, world: world} do
      {:ok, rival} =
        Campaigns.create_local_rival(
          %{rival_type: "Original Type", world_id: world.id},
          actor: user
        )

      assert {:ok, updated} =
               Campaigns.update_local_rival(
                 rival,
                 %{rival_type: "New Type", notes: "Added notes"},
                 actor: user
               )

      assert updated.rival_type == "New Type"
      assert updated.notes == "Added notes"
    end

    test "deletes a local rival", %{user: user, world: world} do
      {:ok, rival} =
        Campaigns.create_local_rival(
          %{rival_type: "Deletable Rival", world_id: world.id},
          actor: user
        )

      assert :ok = Campaigns.delete_local_rival(rival, actor: user)

      # Verify it's deleted by checking the world's rivals
      {:ok, loaded_world} = Campaigns.get_world(world.id, actor: user, load: [:local_rivals])
      assert Enum.empty?(loaded_world.local_rivals)
    end
  end

  describe "multiple rivals per world" do
    setup do
      user = generate(user())

      {:ok, campaign} =
        Campaigns.create_campaign(%{name: "Test Campaign"}, actor: user)

      {:ok, world} =
        Campaigns.create_world(%{name: "Test World", campaign_id: campaign.id}, actor: user)

      %{user: user, world: world}
    end

    test "a world can have multiple rivals", %{user: user, world: world} do
      {:ok, _rival1} =
        Campaigns.create_local_rival(
          %{rival_type: "Gang", notes: "Notes 1", world_id: world.id},
          actor: user
        )

      {:ok, _rival2} =
        Campaigns.create_local_rival(
          %{rival_type: "Corporation", notes: "Notes 2", world_id: world.id},
          actor: user
        )

      {:ok, _rival3} =
        Campaigns.create_local_rival(
          %{rival_type: "Government", notes: "Notes 3", world_id: world.id},
          actor: user
        )

      {:ok, loaded_world} = Campaigns.get_world(world.id, actor: user, load: [:local_rivals])
      assert length(loaded_world.local_rivals) == 3
    end
  end
end
