defmodule FiveAppsWeb.AshJsonApiRouter do
  @moduledoc """
  Router for the AshJsonApi endpoints mounted at `/api/json`.
  """

  use AshJsonApi.Router,
    domains: [FiveApps.Accounts, FiveApps.Campaigns],
    open_api: "/open_api"
end
