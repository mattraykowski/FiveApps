defmodule FiveAppsWeb.Home.IndexTest do
  use FiveAppsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest
  import FiveApps.Generator

  describe "signed out" do
    test "introduces the app and offers sign in and registration", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/")

      assert has_element?(view, "h1", "Built for the Gaming Table")
      assert has_element?(view, "#access-panel a[href='/sign-in']", "Sign In")
      assert has_element?(view, "#access-panel a[href='/register']", "Create Account")
      assert page_title(view) =~ "Five Apps"
    end

    test "lists the supported game systems", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/")

      assert has_element?(view, "#game-systems a[href='/register']", "Five Parsecs From Home")
      assert has_element?(view, "#game-systems [role=status]", "Available")

      for planned <- [
            "Five Parsecs: Planetfall",
            "Five Parsecs: Tactics",
            "Five Leagues From the Borderlands",
            "Forgotten Ruin"
          ] do
        assert has_element?(view, "#game-systems article", planned)
      end

      assert has_element?(view, "#game-systems article [role=status]", "Planned")
    end

    test "says the app is an unofficial fan companion", %{conn: conn} do
      {:ok, _view, html} = live(conn, ~p"/")
      assert html =~ "unofficial, fan-made campaign companion"
    end
  end

  describe "signed in" do
    test "goes straight to the campaign list", %{conn: conn} do
      conn = log_in_user(conn, generate(user()))
      assert {:error, {:redirect, %{to: "/campaigns"}}} = live(conn, ~p"/")
    end
  end
end
