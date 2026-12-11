defmodule FiveAppsWeb.Dev.DesignLiveTest do
  use FiveAppsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  test "renders the design system reference sections", %{conn: conn} do
    {:ok, view, html} = live_isolated(conn, FiveAppsWeb.Dev.DesignLive)

    assert html =~ "Design System"
    assert html =~ "Surface Container Low"
    assert html =~ "headline-lg"

    for status <- ["Leader", "Sick Bay", "KIA", "Permit Held"] do
      assert html =~ status
    end

    assert has_element?(view, "section.chamfer-tr")
    assert has_element?(view, "input[type=number][name='crew[reactions]']")
  end

  test "filter chips toggle", %{conn: conn} do
    {:ok, view, _html} = live_isolated(conn, FiveAppsWeb.Dev.DesignLive)

    assert has_element?(view, "button[aria-pressed=true]", "All")

    view |> element("button", "Sick Bay") |> render_click()

    assert has_element?(view, "button[aria-pressed=true]", "Sick Bay")
    refute has_element?(view, "button[aria-pressed=true]", "All")
  end
end
