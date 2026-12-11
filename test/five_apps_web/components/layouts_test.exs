defmodule FiveAppsWeb.LayoutsTest do
  use ExUnit.Case, async: true

  import Phoenix.Component
  import Phoenix.LiveViewTest

  alias FiveAppsWeb.Layouts

  defp user, do: %{email: Ash.CiString.new("mira@example.com")}

  test "renders the command bar shell without the Phoenix boilerplate" do
    assigns = %{user: user()}

    html =
      rendered_to_string(~H"""
      <Layouts.app flash={%{}} current_user={@user}>
        <p>Body</p>
      </Layouts.app>
      """)

    assert html =~ "Five Apps"
    assert html =~ ~s(href="/campaigns")
    assert html =~ "Sign Out"
    assert html =~ "mira@example.com"
    assert html =~ "<p>Body</p>"
    assert html =~ "max-w-7xl"
    refute html =~ "Phoenix Framework"
    refute html =~ "phoenixframework.org"
    refute html =~ "Campaign navigation"
  end

  test "signed-out visitors get sign-in links instead of the user menu" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Layouts.app flash={%{}}>Body</Layouts.app>
      """)

    assert html =~ ~s(href="/sign-in")
    refute html =~ "Sign Out"
  end

  test "shows the campaign name and campaign nav with the active item marked" do
    assigns = %{user: user(), campaign: %{name: "The Kestrel Syndicate"}}

    html =
      rendered_to_string(~H"""
      <Layouts.app flash={%{}} current_user={@user} campaign={@campaign}>
        <:nav patch="/campaigns/1?tab=general">Overview</:nav>
        <:nav patch="/campaigns/1?tab=crew" active>Crew Roster</:nav>
        Body
      </Layouts.app>
      """)

    assert html =~ "The Kestrel Syndicate"
    assert html =~ ~s(aria-label="Campaign navigation")
    assert html =~ ~s(aria-label="Mobile campaign navigation")
    assert html =~ ~s(href="/campaigns/1?tab=crew")
    # desktop + mobile copies of the active item
    assert length(Regex.scan(~r/aria-current="page"/, html)) == 2
  end
end
