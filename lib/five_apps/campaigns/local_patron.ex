defmodule FiveApps.Campaigns.LocalPatron do
  @moduledoc """
  A patron recorded on a world's record sheet.
  """

  use Ash.Resource,
    otp_app: :five_apps,
    domain: FiveApps.Campaigns,
    data_layer: AshPostgres.DataLayer

  postgres do
    table "local_patrons"
    repo FiveApps.Repo
  end

  actions do
    defaults [:read]

    create :create do
      accept [:name, :benefit, :world_id]
    end

    update :update do
      accept [:name, :benefit]
      require_atomic? false
    end

    destroy :destroy do
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :name, :string do
      public? true
      allow_nil? false
    end

    attribute :benefit, :string do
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
