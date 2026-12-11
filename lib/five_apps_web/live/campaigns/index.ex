defmodule FiveAppsWeb.Campaigns.Index do
  @moduledoc """
  Lists the current user's campaigns and creates new ones.
  """

  use FiveAppsWeb, :live_view

  on_mount {FiveAppsWeb.LiveUserAuth, :live_user_required}

  alias FiveApps.Campaigns

  def mount(_params, _session, socket) do
    socket =
      socket
      |> assign(campaigns: list_campaigns(socket.assigns.current_user))
      |> assign(page_title: "Campaigns")
      |> assign(show_create_modal: false, campaign_to_delete: nil)
      |> assign(form: new_campaign_form(socket.assigns.current_user))

    {:ok, socket}
  end

  def handle_event("open_create_modal", _params, socket) do
    {:noreply,
     assign(socket,
       show_create_modal: true,
       form: new_campaign_form(socket.assigns.current_user)
     )}
  end

  def handle_event("close_create_modal", _params, socket) do
    {:noreply, assign(socket, show_create_modal: false)}
  end

  def handle_event("open_delete_campaign_modal", %{"id" => id}, socket) do
    campaign = Enum.find(socket.assigns.campaigns, &(&1.id == id))
    {:noreply, assign(socket, campaign_to_delete: campaign)}
  end

  def handle_event("close_delete_campaign_modal", _params, socket) do
    {:noreply, assign(socket, campaign_to_delete: nil)}
  end

  def handle_event("validate", %{"form" => form_data}, socket) do
    socket =
      update(socket, :form, fn form ->
        AshPhoenix.Form.validate(form, form_data)
      end)

    {:noreply, socket}
  end

  def handle_event("save", %{"form" => form_data}, socket) do
    case AshPhoenix.Form.submit(socket.assigns.form, params: form_data) do
      {:ok, campaign} ->
        {:noreply,
         socket
         |> put_flash(:info, "Campaign created successfully")
         |> push_navigate(to: ~p"/campaigns/#{campaign.id}")}

      {:error, form} ->
        {:noreply,
         socket |> assign(:form, form) |> put_flash(:error, "Failed to create campaign")}
    end
  end

  def handle_event("confirm_delete_campaign", _params, socket) do
    case socket.assigns.campaign_to_delete do
      nil ->
        {:noreply, socket}

      campaign ->
        Campaigns.delete_campaign!(campaign, actor: socket.assigns.current_user)

        {:noreply,
         socket
         |> assign(
           campaigns: list_campaigns(socket.assigns.current_user),
           campaign_to_delete: nil
         )
         |> put_flash(:info, "Campaign deleted successfully")}
    end
  end

  defp list_campaigns(actor) do
    Campaigns.list_campaigns!(
      actor: actor,
      query: [sort: [updated_at: :desc, name: :asc]],
      load: [:crew_members, :worlds]
    )
  end

  defp new_campaign_form(actor) do
    Campaigns.form_to_create_campaign(actor: actor)
    |> AshPhoenix.Form.ensure_can_submit!()
    |> to_form()
  end
end
