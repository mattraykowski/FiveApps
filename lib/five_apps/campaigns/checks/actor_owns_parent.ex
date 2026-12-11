defmodule FiveApps.Campaigns.Checks.ActorOwnsParent do
  @moduledoc """
  Authorizes a create only when the record's parent belongs to a campaign the
  actor owns.

  A create has no stored record to filter on, so this check looks up the parent
  named by the changeset's foreign key instead:

      authorize_if {FiveApps.Campaigns.Checks.ActorOwnsParent, attribute: :campaign_id}

  Supported attributes: `:campaign_id`, `:crew_member_id`, `:world_id`.
  """

  use Ash.Policy.SimpleCheck

  require Ash.Query

  alias FiveApps.Campaigns.{Campaign, CrewMember, World}

  @impl true
  def describe(opts), do: "actor owns the campaign of the record's #{opts[:attribute]}"

  @impl true
  def match?(%{id: actor_id}, %{changeset: %Ash.Changeset{} = changeset}, opts) do
    attribute = Keyword.fetch!(opts, :attribute)

    case Ash.Changeset.get_attribute(changeset, attribute) do
      nil -> false
      parent_id -> owned?(attribute, parent_id, actor_id)
    end
  end

  def match?(_actor, _context, _opts), do: false

  defp owned?(:campaign_id, id, actor_id),
    do: exists?(Ash.Query.filter(Campaign, id == ^id and owner_id == ^actor_id))

  defp owned?(:crew_member_id, id, actor_id),
    do: exists?(Ash.Query.filter(CrewMember, id == ^id and campaign.owner_id == ^actor_id))

  defp owned?(:world_id, id, actor_id),
    do: exists?(Ash.Query.filter(World, id == ^id and campaign.owner_id == ^actor_id))

  # The parent lookup is itself the authorization decision, so it reads
  # without policies.
  defp exists?(query), do: Ash.exists?(query, authorize?: false)
end
