defmodule FiveApps.Campaigns.Stash do
  @moduledoc """
  The campaign's stash of credits and other resources.
  """

  use Ash.Resource,
    otp_app: :five_apps,
    domain: FiveApps.Campaigns,
    extensions: [AshJsonApi.Resource],
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer]

  postgres do
    table "stashes"
    repo FiveApps.Repo
  end

  json_api do
    type "stash"
  end

  actions do
    defaults [:read, :destroy]

    create :create do
      accept [:notes, :credits, :patrons, :rivals, :campaign_id]
      primary? true
    end

    update :update do
      accept [:notes, :credits, :patrons, :rivals]
      primary? true
    end
  end

  policies do
    policy action_type(:create) do
      authorize_if {FiveApps.Campaigns.Checks.ActorOwnsParent, attribute: :campaign_id}
    end

    policy action_type([:read, :update, :destroy]) do
      authorize_if relates_to_actor_via([:campaign, :owner])
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :notes, :string

    attribute :credits, :integer do
      default 0
    end

    attribute :patrons, :integer do
      default 0
    end

    attribute :rivals, :integer do
      default 0
    end

    attribute :campaign_id, :uuid

    timestamps()
  end

  relationships do
    belongs_to :campaign, FiveApps.Campaigns.Campaign
  end
end
