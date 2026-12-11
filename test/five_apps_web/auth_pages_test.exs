defmodule FiveAppsWeb.AuthPagesTest do
  use FiveAppsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  for path <- ["/sign-in", "/register", "/reset"] do
    test "#{path} uses the Five Apps design instead of the stock Ash styling", %{conn: conn} do
      {:ok, _view, html} = live(conn, unquote(path))

      assert html =~ "Five Apps"
      assert html =~ "chamfer-tr"
      assert html =~ "bg-primary"
      refute html =~ "ash-hq.org"
      refute html =~ "bg-blue-500"
    end
  end
end
