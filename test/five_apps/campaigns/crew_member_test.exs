defmodule FiveApps.Campaigns.CrewMemberTest do
  use FiveApps.DataCase, async: true

  alias FiveApps.Campaigns
  import FiveApps.SpeciesFixtures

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
            species_name: "Human",
            campaign_id: campaign.id
          },
          actor: user
        )

      {:ok, crew_b} =
        Campaigns.create_crew_member(
          %{
            name: "Bob",
            species_name: "Alien",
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
      reloaded_a = Campaigns.get_crew_member!(crew_a.id, actor: user)
      reloaded_b = Campaigns.get_crew_member!(crew_b.id, actor: user)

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
            species_name: "Human",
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

  describe "species_id relationship" do
    setup do
      species_data = seed_species()
      user = generate(user())

      {:ok, campaign} =
        Campaigns.create_campaign(%{name: "Test Campaign"}, actor: user)

      Map.merge(species_data, %{user: user, campaign: campaign})
    end

    test "can create crew member with species_id", %{
      user: user,
      campaign: campaign,
      baseline_human: baseline_human
    } do
      {:ok, crew_member} =
        Campaigns.create_crew_member(
          %{
            name: "Test Member",
            species_id: baseline_human.id,
            campaign_id: campaign.id
          },
          actor: user
        )

      assert crew_member.species_id == baseline_human.id
    end

    test "can create crew member without species_id (legacy support)", %{
      user: user,
      campaign: campaign
    } do
      {:ok, crew_member} =
        Campaigns.create_crew_member(
          %{
            name: "Legacy Member",
            species_name: "Some Species",
            campaign_id: campaign.id
          },
          actor: user
        )

      assert crew_member.species_id == nil
    end

    test "can load species relationship on crew member", %{
      user: user,
      campaign: campaign,
      bot: bot
    } do
      {:ok, crew_member} =
        Campaigns.create_crew_member(
          %{
            name: "Bot Crew",
            species_id: bot.id,
            campaign_id: campaign.id
          },
          actor: user
        )

      loaded = Ash.load!(crew_member, :species, domain: Campaigns)
      assert loaded.species.name == "Bot"
      assert loaded.species.code == "bot"
    end

    test "species without subtypes does not require species_subtype_id", %{
      user: user,
      campaign: campaign,
      baseline_human: baseline_human
    } do
      {:ok, crew_member} =
        Campaigns.create_crew_member(
          %{
            name: "Human Crew",
            species_id: baseline_human.id,
            campaign_id: campaign.id
          },
          actor: user
        )

      assert crew_member.species_id == baseline_human.id
      assert crew_member.species_subtype_id == nil
    end
  end

  describe "species subtype consistency" do
    setup do
      species_data = seed_species()
      user = generate(user())

      {:ok, campaign} =
        Campaigns.create_campaign(%{name: "Test Campaign"}, actor: user)

      subtypes = Campaigns.list_all_species_subtypes!()
      subtype = fn code -> Enum.find(subtypes, &(&1.code == code)) end

      Map.merge(species_data, %{user: user, campaign: campaign, subtype: subtype})
    end

    defp create_member(attrs, %{user: user, campaign: campaign}) do
      Campaigns.create_crew_member(
        Map.merge(%{name: "Crew", campaign_id: campaign.id}, attrs),
        actor: user
      )
    end

    test "species with subtypes requires a subtype on create", ctx do
      assert {:error, _} = create_member(%{species_id: ctx.primary_alien.id}, ctx)
    end

    test "subtype must belong to the selected species", ctx do
      assert {:error, _} =
               create_member(
                 %{
                   species_id: ctx.primary_alien.id,
                   species_subtype_id: ctx.subtype.("empath").id
                 },
                 ctx
               )
    end

    test "species without subtypes rejects a subtype", ctx do
      assert {:error, _} =
               create_member(
                 %{species_id: ctx.bot.id, species_subtype_id: ctx.subtype.("kerin").id},
                 ctx
               )
    end

    test "changing to a species without subtypes clears the subtype", ctx do
      {:ok, member} =
        create_member(
          %{species_id: ctx.primary_alien.id, species_subtype_id: ctx.subtype.("kerin").id},
          ctx
        )

      {:ok, updated} =
        Campaigns.update_crew_member(member, %{species_id: ctx.bot.id}, actor: ctx.user)

      assert updated.species_id == ctx.bot.id
      assert updated.species_subtype_id == nil
    end

    test "changing between species with subtypes requires a new subtype", ctx do
      {:ok, member} =
        create_member(
          %{species_id: ctx.primary_alien.id, species_subtype_id: ctx.subtype.("kerin").id},
          ctx
        )

      assert {:error, _} =
               Campaigns.update_crew_member(
                 member,
                 %{species_id: ctx.strange_character.id},
                 actor: ctx.user
               )
    end

    test "removing the subtype from a species that needs one is rejected", ctx do
      {:ok, member} =
        create_member(
          %{species_id: ctx.primary_alien.id, species_subtype_id: ctx.subtype.("kerin").id},
          ctx
        )

      assert {:error, _} =
               Campaigns.update_crew_member(member, %{species_subtype_id: nil}, actor: ctx.user)
    end

    test "changing the subtype within the same species is allowed", ctx do
      {:ok, member} =
        create_member(
          %{species_id: ctx.primary_alien.id, species_subtype_id: ctx.subtype.("kerin").id},
          ctx
        )

      {:ok, updated} =
        Campaigns.update_crew_member(
          member,
          %{species_subtype_id: ctx.subtype.("swift").id},
          actor: ctx.user
        )

      assert updated.species_subtype_id == ctx.subtype.("swift").id
    end

    test "updating unrelated fields keeps the subtype", ctx do
      {:ok, member} =
        create_member(
          %{species_id: ctx.primary_alien.id, species_subtype_id: ctx.subtype.("kerin").id},
          ctx
        )

      {:ok, updated} = Campaigns.update_crew_member(member, %{name: "Renamed"}, actor: ctx.user)

      assert updated.species_subtype_id == ctx.subtype.("kerin").id
    end

    test "legacy crew members without a species still update", ctx do
      {:ok, member} = create_member(%{species_name: "Old"}, ctx)

      assert {:ok, _} =
               Campaigns.update_crew_member(member, %{name: "Renamed"}, actor: ctx.user)
    end
  end
end
