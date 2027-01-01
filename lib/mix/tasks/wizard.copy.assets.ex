# SPDX-FileCopyrightText: 2025 Josh Kalderimis
#
# SPDX-License-Identifier: Apache-2.0
#
defmodule Mix.Tasks.Wizard.Copy.Assets do
  @shortdoc "Copies templates and static files for easy customization"

  @moduledoc """
  Copies the wizard's templates and static files so that you can customize them.

  To copy them to `priv/vintage_net_wizard`:

      $ mix wizard.copy.assets

  To copy them to another directory in `priv`, such as `priv/wizard`:

      $ mix wizard.copy.assets wizard

  Running the task again overwrites your changes to the copied files.

  To use the copies, pass `:templates_path` and `:static_files_path` to
  `VintageNetWizard.run_wizard/1`.

  ## Templates

  Keep all of the templates, even if you only change one. Pages with a missing
  template return an error.

  | Template | Page | Variables |
  | --- | --- | --- |
  | `index.html.eex` | Saved networks | `configs`, `configuration_status`, `format_security`, `get_key_mgmt` |
  | `networks.html.eex` | Available networks | `configuration_status` |
  | `network_new.html.eex` | Add a network manually | |
  | `configure_password.html.eex` | Password entry | `ssid`, `password`, `error`, `user` |
  | `configure_enterprise.html.eex` | Username and password entry | `ssid`, `password`, `error`, `user` |
  | `apply.html.eex` | Connection progress | `ssid` (of the device's access point) |
  | `complete.html.eex` | Setup complete | |
  | `apple_captive_portal.html.eex` | Redirect that opens the wizard on Apple devices | `dns_name` |

  All templates can also use `ui` (`ui.title`, `ui.title_color`, and
  `ui.button_color`) and `device_info`. Write variables without an `@`, such as
  `<%= ui.title %>`. The copied templates show how to use each one.

  When changing a form, keep its action and field names, including `key_mgmt`.
  When changing other markup, check the scripts in the template and in
  `static/js` for the classes, IDs, and `data-` attributes that they use.
  """

  use Mix.Task

  @impl Mix.Task
  def run(args) do
    dir =
      case args do
        [] -> Path.expand("./priv/vintage_net_wizard")
        [path] -> Path.expand("./priv/#{path}")
        [_ | _] -> Mix.raise("Only one argument is supported for the path to use")
      end

    :ok = File.mkdir_p(dir)

    Mix.shell().info("\n")
    Mix.shell().info("Copying EEx templates to #{dir}/templates")

    {:ok, _} =
      Application.app_dir(:vintage_net_wizard, ["priv", "templates"])
      |> File.cp_r(dir <> "/templates")

    Mix.shell().info("Copying JS and CSS files to #{dir}/static")

    {:ok, _} =
      Application.app_dir(:vintage_net_wizard, ["priv", "static"])
      |> File.cp_r(dir <> "/static")

    Mix.shell().info("""

    Web templates and static files copied to #{dir}.

    To use these in your project please specify `templates_path` and `static_files_path`
    when calling `VintageNetWizard.run_wizard/1`.

    If you are copying the files to the default path, you can use the following config:

        opts = [
          templates_path: Application.app_dir(:my_app, ["priv", "vintage_net_wizard", "templates"]),
          static_files_path: Application.app_dir(:my_app, ["priv", "vintage_net_wizard", "static"])
        ]

        VintageNetWizard.run_wizard(opts)
    """)
  end
end
