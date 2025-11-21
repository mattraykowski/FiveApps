defmodule FiveApps.Campaigns.CrewMemberTest do
  use FiveApps.DataCase, async: true

  alias FiveApps.Campaigns

  describe "is_leader attribute" do
    setup do
      # Create a user using the generator
      user = generate(user())

      # Create a campaign
      {:ok, campaign} =
        Campaigns.create_campaign(%{name: "Test Campaign"}, actor: user)

      # Create crew members
      {:ok, crew_a} =
        Campaigns.create_crew_member(
          %{
            name: "Alice",
            species: "Human",
            campaign_id: campaign.id
          },
          actor: user
        )

      {:ok, crew_b} =
        Campaigns.create_crew_member(
          %{
            name: "Bob",
            species: "Alien",
            campaign_id: campaign.id
          },
          actor: user
        )

      %{user: user, campaign: campaign, crew_a: crew_a, crew_b: crew_b}
    end

    # T006: Test is_leader defaults to false
    test "defaults to false", %{crew_a: crew} do
      assert crew.is_leader == false
    end

    # T007: Test is_leader can be set to true
    test "can be set to true", %{user: user, crew_a: crew} do
      {:ok, updated} =
        Campaigns.update_crew_member(crew, %{is_leader: true}, actor: user)

      assert updated.is_leader == true
    end

    # T008: Test one-leader-per-campaign constraint
    test "enforces one leader per campaign", %{
      user: user,
      crew_a: crew_a,
      crew_b: crew_b
    } do
      # Set crew_a as leader
      {:ok, _} =
        Campaigns.update_crew_member(crew_a, %{is_leader: true}, actor: user)

      # Set crew_b as leader
      {:ok, _} =
        Campaigns.update_crew_member(crew_b, %{is_leader: true}, actor: user)

      # Verify only crew_b is leader
      reloaded_a = Campaigns.get_crew_member!(crew_a.id)
      reloaded_b = Campaigns.get_crew_member!(crew_b.id)

      assert reloaded_a.is_leader == false
      assert reloaded_b.is_leader == true
    end

    # T009: Test removing leader designation
    test "allows removing leader", %{user: user, crew_a: crew} do
      {:ok, updated} =
        Campaigns.update_crew_member(crew, %{is_leader: true}, actor: user)

      assert updated.is_leader == true

      {:ok, updated} =
        Campaigns.update_crew_member(updated, %{is_leader: false}, actor: user)

      assert updated.is_leader == false
    end
  end

  describe "status attributes (is_kia and is_sick_bay)" do
    setup do
      user = generate(user())

      {:ok, campaign} =
        Campaigns.create_campaign(%{name: "Test Campaign"}, actor: user)

      {:ok, crew_member} =
        Campaigns.create_crew_member(
          %{
            name: "Test Member",
            species: "Human",
            campaign_id: campaign.id
          },
          actor: user
        )

      %{user: user, campaign: campaign, crew_member: crew_member}
    end

    # T012: Test new crew member has default status values
    test "new crew member has default status values (is_kia: false, is_sick_bay: false)", %{
      crew_member: crew_member
    } do
      assert crew_member.is_kia == false
      assert crew_member.is_sick_bay == false
    end

    # T013: Test can update crew member to KIA status
    test "can update crew member to KIA status", %{user: user, crew_member: crew_member} do
      {:ok, updated} =
        Campaigns.update_crew_member(crew_member, %{is_kia: true}, actor: user)

      assert updated.is_kia == true
    end

    # T014: Test can update crew member to sick bay status
    test "can update crew member to sick bay status", %{user: user, crew_member: crew_member} do
      {:ok, updated} =
        Campaigns.update_crew_member(crew_member, %{is_sick_bay: true}, actor: user)

      assert updated.is_sick_bay == true
    end

    # T015: Test crew member can have both statuses simultaneously
    test "crew member can have both statuses simultaneously", %{
      user: user,
      crew_member: crew_member
    } do
      {:ok, updated} =
        Campaigns.update_crew_member(
          crew_member,
          %{is_kia: true, is_sick_bay: true},
          actor: user
        )

      assert updated.is_kia == true
      assert updated.is_sick_bay == true
    end
  end
end
