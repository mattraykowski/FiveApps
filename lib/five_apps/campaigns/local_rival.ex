defmodule FiveApps.Campaigns.LocalRival do
  @moduledoc """
  A rival recorded on a world's record sheet.
  """

  use Ash.Resource,
    otp_app: :five_apps,
    domain: FiveApps.Campaigns,
    data_layer: AshPostgres.DataLayer,
    authorizers: [Ash.Policy.Authorizer]

  postgres do
    table "local_rivals"
    repo FiveApps.Repo
  end

  actions do
    defaults [:read]

    create :create do
      accept [:rival_type, :notes, :world_id]
    end

    update :update do
      accept [:rival_type, :notes]
      require_atomic? false
    end

    destroy :destroy do
    end
  end

  policies do
    policy action_type(:create) do
      authorize_if {FiveApps.Campaigns.Checks.ActorOwnsParent, attribute: :world_id}
    end

    policy action_type([:read, :update, :destroy]) do
      authorize_if relates_to_actor_via([:world, :campaign, :owner])
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :rival_type, :string do
      public? true
      allow_nil? false
    end

    attribute :notes, :string do
      public? true
    end

    timestamps()
  end

  relationships do
    belongs_to :world, FiveApps.Campaigns.World do
      allow_nil? false
    end
  end
end
