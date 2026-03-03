#!/usr/bin/env elixir

# Run with: elixir discover_daisyui.exs [project_root]
# Example: elixir discover_daisyui.exs /path/to/phoenix/project

Mix.install([
  {:jason, "~> 1.4"}
])

defmodule DaisyUIDiscovery do
  @moduledoc """
  Discover DaisyUI usage in a Phoenix project.
  """

  # DaisyUI component classes organized by category
  @daisyui_classes %{
    buttons: [
      "btn",
      "btn-primary",
      "btn-secondary",
      "btn-accent",
      "btn-neutral",
      "btn-info",
      "btn-success",
      "btn-warning",
      "btn-error",
      "btn-ghost",
      "btn-outline",
      "btn-active",
      "btn-disabled",
      "btn-sm",
      "btn-md",
      "btn-lg",
      "btn-xl",
      "btn-wide",
      "btn-block",
      "btn-soft",
      "btn-link"
    ],
    alerts: [
      "alert",
      "alert-info",
      "alert-success",
      "alert-warning",
      "alert-error",
      "alert-outline",
      "alert-dash",
      "alert-soft",
      "toast",
      "toast-top",
      "toast-bottom",
      "toast-start",
      "toast-end",
      "toast-center"
    ],
    forms: [
      "input",
      "input-error",
      "input-ghost",
      "input-sm",
      "input-md",
      "input-lg",
      "input-xl",
      "select",
      "select-error",
      "select-sm",
      "select-md",
      "select-lg",
      "textarea",
      "textarea-error",
      "textarea-ghost",
      "checkbox",
      "checkbox-sm",
      "checkbox-md",
      "checkbox-lg",
      "checkbox-xs",
      "radio",
      "radio-sm",
      "radio-md",
      "radio-lg",
      "radio-xs",
      "toggle",
      "toggle-sm",
      "toggle-md",
      "toggle-lg",
      "toggle-xs",
      "range",
      "range-sm",
      "range-md",
      "range-lg",
      "range-xs",
      "kbd",
      "kbd-sm",
      "kbd-md",
      "kbd-lg",
      "kbd-xs",
      "file-input",
      "file-input-ghost",
      "file-input-sm",
      "file-input-md",
      "file-input-lg",
      "fieldset",
      "label",
      "form-control"
    ],
    layout: [
      "card",
      "card-title",
      "card-body",
      "card-actions",
      "card-side",
      "card-normal",
      "card-compact",
      "navbar",
      "navbar-start",
      "navbar-center",
      "navbar-end",
      "footer",
      "footer-center",
      "drawer",
      "drawer-open",
      "drawer-start",
      "drawer-end",
      "drawer-toggle",
      "drawer-content",
      "drawer-side",
      "drawer-overlay",
      "modal",
      "modal-open",
      "modal-top",
      "modal-middle",
      "modal-bottom",
      "modal-start",
      "modal-end",
      "modal-box",
      "modal-action",
      "modal-toggle",
      "modal-backdrop",
      "dropdown",
      "dropdown-open",
      "dropdown-content",
      "dropdown-end",
      "dropdown-left",
      "dropdown-right",
      "dropdown-top",
      "dropdown-bottom",
      "dropdown-hover",
      "menu",
      "menu-sm",
      "menu-md",
      "menu-lg",
      "menu-horizontal",
      "menu-vertical",
      "menu-title",
      "menu-dropdown",
      "menu-dropdown-toggle",
      "tabs",
      "tabs-box",
      "tabs-lifted",
      "tabs-bordered",
      "tabs-lg",
      "tab",
      "tab-active",
      "tab-disabled",
      "tab-content",
      "hero",
      "hero-overlay",
      "hero-content",
      "hero-title",
      "hero-subtitle",
      "hero-action"
    ],
    data_display: [
      "table",
      "table-zebra",
      "table-pin-rows",
      "table-pin-cols",
      "table-sm",
      "table-md",
      "table-lg",
      "badge",
      "badge-neutral",
      "badge-primary",
      "badge-secondary",
      "badge-accent",
      "badge-info",
      "badge-success",
      "badge-warning",
      "badge-error",
      "badge-outline",
      "badge-dash",
      "badge-ghost",
      "badge-sm",
      "badge-md",
      "badge-lg",
      "badge-xs",
      "list",
      "list-row",
      "list-col-grow",
      "list-col-wrap",
      "stat",
      "stat-title",
      "stat-value",
      "stat-desc",
      "stat-figure",
      "stat-actions",
      "steps",
      "step",
      "step-primary",
      "step-secondary",
      "step-accent",
      "step-info",
      "step-success",
      "step-warning",
      "step-error",
      "step-neutral"
    ],
    media: [
      "avatar",
      "avatar-online",
      "avatar-offline",
      "avatar-placeholder",
      "avatar-group",
      "mask",
      "mask-squircle",
      "mask-heart",
      "mask-hexagon",
      "mask-hexagon-2",
      "mask-triangle",
      "mask-triangle-2",
      "mask-triangle-3",
      "mask-triangle-4",
      "carousel",
      "carousel-item",
      "carousel-center",
      "carousel-start",
      "carousel-end",
      "divider",
      "divider-start",
      "divider-end"
    ],
    misc: [
      "rounded-box",
      "rounded-field",
      "rounded-selector",
      "progress",
      "progress-primary",
      "progress-secondary",
      "progress-accent",
      "progress-neutral",
      "progress-info",
      "progress-success",
      "progress-warning",
      "progress-error",
      "loading",
      "loading-spinner",
      "loading-dots",
      "loading-ring",
      "loading-ball",
      "loading-bars",
      "loading-infinity",
      "skeleton",
      "chat",
      "chat-bubble",
      "chat-image",
      "chat-header",
      "chat-footer",
      "chat-start",
      "chat-end",
      "diff",
      "diff-resizer",
      "diff-item-1",
      "diff-item-2",
      "collapse",
      "collapse-arrow",
      "collapse-plus",
      "collapse-open",
      "collapse-close",
      "timeline",
      "timeline-box",
      "timeline-start",
      "timeline-middle",
      "timeline-end",
      "code",
      "mockup-code",
      "mockup-window",
      "mockup-phone",
      "mockup-browser",
      "tooltip",
      "tooltip-open",
      "tooltip-top",
      "tooltip-bottom",
      "tooltip-left",
      "tooltip-right"
    ]
  }

  @daisyui_colors [
    "text-base-content",
    "bg-base",
    "bg-base-100",
    "bg-base-200",
    "bg-base-300",
    "border-base",
    "border-base-100",
    "border-base-200",
    "border-base-300",
    "text-primary",
    "text-secondary",
    "text-accent",
    "text-neutral",
    "text-info",
    "text-success",
    "text-warning",
    "text-error",
    "bg-primary",
    "bg-secondary",
    "bg-accent",
    "bg-neutral",
    "fill-base-content",
    "stroke-base-content"
  ]

  @daisyui_css_vars [
    "--color-base",
    "--color-primary",
    "--color-secondary",
    "--color-accent",
    "--color-neutral",
    "--color-info",
    "--color-success",
    "--color-warning",
    "--color-error",
    "--radius-selector",
    "--radius-field",
    "--radius-box",
    "prefersdark",
    "color-scheme"
  ]

  defmodule FileMatch do
    defstruct [:file, :matches]
  end

  defmodule Match do
    defstruct [:line_num, :content]
  end

  defmodule ScanResults do
    defstruct [
      :vendor_files,
      :css_imports,
      :elixir_files,
      :heex_files,
      :js_files,
      :summary
    ]
  end

  def find_files(root, patterns) do
    patterns
    |> Enum.flat_map(fn pattern ->
      Path.wildcard(Path.join(root, pattern))
    end)
    |> Enum.uniq()
    |> Enum.sort()
  end

  def search_content(file_path, patterns) do
    try do
      content = File.read!(file_path)

      content
      |> String.split("\n")
      |> Enum.with_index(1)
      |> Enum.reduce([], fn {line, line_num}, acc ->
        if Enum.any?(patterns, fn pattern ->
             Regex.match?(pattern, line, [:caseless])
           end) do
          [%Match{line_num: line_num, content: String.trim_trailing(line)} | acc]
        else
          acc
        end
      end)
      |> Enum.reverse()
    rescue
      _ -> []
    end
  end

  def find_daisyui_classes(line) do
    class_attr_matches =
      Regex.scan(~r/class[="]([^"\'>}]+)/i, line)

    class_attr_matches
    |> Enum.flat_map(fn match ->
      [_full, class_str | _] = match
      class_str |> String.split(~r/\s+/) |> Enum.map(&String.trim/1)
    end)
    |> Enum.flat_map(fn cls ->
      cls = Regex.replace(~r/["'{},]/, cls, "")

      Enum.flat_map(@daisyui_classes, fn {category, classes} ->
        cond do
          cls in classes ->
            [{category, cls}]

          String.starts_with?(cls, "btn-") or String.starts_with?(cls, "alert-") ->
            [{category, cls}]

          true ->
            []
        end
      end)
    end)
  end

  def scan_project(root) do
    results = %ScanResults{
      vendor_files: [],
      css_imports: [],
      elixir_files: [],
      heex_files: [],
      js_files: [],
      summary: %{
        total_vendor: 0,
        total_css: 0,
        total_elixir: 0,
        total_heex: 0,
        total_js: 0
      }
    }

    vendor_patterns = ["assets/vendor/daisyui*.js"]

    vendor_files =
      vendor_patterns
      |> Enum.flat_map(fn pattern ->
        root |> Path.join(pattern) |> Path.wildcard()
      end)
      |> Enum.map(fn file ->
        Path.relative_to(file, root) |> to_string()
      end)

    results = %{
      results
      | vendor_files: vendor_files,
        summary: %{results.summary | total_vendor: length(vendor_files)}
    }

    css_patterns = ["assets/css/*.css"]

    css_files =
      for file <- find_files(root, css_patterns) do
        matches =
          search_content(
            file,
            [
              ~r/@plugin.*daisyui/i,
              ~r/daisyui-theme/i,
              ~r/--color-base/i,
              ~r/prefersdark/i
            ]
          )

        if length(matches) > 0 do
          %FileMatch{
            file: Path.relative_to(file, root) |> to_string(),
            matches: matches
          }
        end
      end
      |> Enum.reject(&is_nil/1)

    results = %{
      results
      | css_imports: css_files,
        summary: %{results.summary | total_css: length(css_files)}
    }

    elixir_patterns = ["lib/**/core_components.ex", "lib/**/layouts.ex"]

    elixir_files =
      for file <- find_files(root, elixir_patterns) do
        matches =
          search_content(
            file,
            [
              ~r/class="[^"]*btn/i,
              ~r/class="[^"]*alert/i,
              ~r/class="[^"]*toast/i,
              ~r/class="[^"]*badge/i,
              ~r/class="[^"]*card/i,
              ~r/class="[^"]*table/i,
              ~r/class="[^"]*input/i,
              ~r/class="[^"]*select/i,
              ~r/class="[^"]*checkbox/i,
              ~r/class="[^"]*navbar/i,
              ~r/class="[^"]*modal/i,
              ~r/class="[^"]*dropdown/i,
              ~r/bg-base-/,
              ~r/border-base-/,
              ~r/text-base-content/
            ]
          )

        if length(matches) > 0 do
          %FileMatch{
            file: Path.relative_to(file, root) |> to_string(),
            matches: matches
          }
        end
      end
      |> Enum.reject(&is_nil/1)

    results = %{
      results
      | elixir_files: elixir_files,
        summary: %{results.summary | total_elixir: length(elixir_files)}
    }

    heex_patterns = ["lib/**/*.html.heex"]

    heex_files =
      for file <- find_files(root, heex_patterns) do
        matches =
          search_content(
            file,
            [
              ~r/class="[^"]*btn/i,
              ~r/class="[^"]*alert/i,
              ~r/class="[^"]*badge/i,
              ~r/class="[^"]*card/i,
              ~r/class="[^"]*table/i,
              ~r/class="[^"]*navbar/i,
              ~r/class="[^"]*modal/i,
              ~r/bg-base-/,
              ~r/border-base-/,
              ~r/text-base-content/,
              ~r/rounded-box/
            ]
          )

        if length(matches) > 0 do
          %FileMatch{
            file: Path.relative_to(file, root) |> to_string(),
            matches: matches
          }
        end
      end
      |> Enum.reject(&is_nil/1)

    results = %{
      results
      | heex_files: heex_files,
        summary: %{results.summary | total_heex: length(heex_files)}
    }

    js_patterns = ["assets/js/*.js"]

    js_files =
      for file <- find_files(root, js_patterns) do
        matches =
          search_content(
            file,
            [~r/daisyui/i, ~r/data-theme/i, ~r/phx:set-theme/i]
          )

        if length(matches) > 0 do
          %FileMatch{
            file: Path.relative_to(file, root) |> to_string(),
            matches: matches
          }
        end
      end
      |> Enum.reject(&is_nil/1)

    %{
      results
      | js_files: js_files,
        summary: %{results.summary | total_js: length(js_files)}
    }
  end

  def print_report(%ScanResults{} = results) do
    IO.puts("\n" <> String.duplicate("=", 60))
    IO.puts("DAISYUI DISCOVERY REPORT")
    IO.puts(String.duplicate("=", 60))

    IO.puts("\n📦 VENDOR FILES")
    IO.puts(String.duplicate("-", 40))

    if length(results.vendor_files) > 0 do
      Enum.each(results.vendor_files, fn f ->
        IO.puts("  ✓ #{f}")
      end)
    else
      IO.puts("  (none found)")
    end

    IO.puts("\n  Total: #{results.summary.total_vendor} file(s)")

    IO.puts("\n🎨 CSS IMPORTS")
    IO.puts(String.duplicate("-", 40))

    if length(results.css_imports) > 0 do
      Enum.each(results.css_imports, fn item ->
        IO.puts("  📄 #{item.file}")

        item.matches
        |> Enum.take(5)
        |> Enum.each(fn match ->
          truncated = String.slice(match.content, 0, 80) <> "..."
          IO.puts("     L#{match.line_num}: #{truncated}")
        end)

        if length(item.matches) > 5 do
          IO.puts("     ... and #{length(item.matches) - 5} more")
        end
      end)
    else
      IO.puts("  (none found)")
    end

    IO.puts("\n  Total: #{results.summary.total_css} file(s)")

    IO.puts("\n💎 ELIXIR COMPONENTS")
    IO.puts(String.duplicate("-", 40))

    if length(results.elixir_files) > 0 do
      Enum.each(results.elixir_files, fn item ->
        IO.puts("  📄 #{item.file}")

        item.matches
        |> Enum.take(5)
        |> Enum.each(fn match ->
          truncated = String.slice(match.content, 0, 80) <> "..."
          IO.puts("     L#{match.line_num}: #{truncated}")
        end)

        if length(item.matches) > 5 do
          IO.puts("     ... and #{length(item.matches) - 5} more")
        end
      end)
    else
      IO.puts("  (none found)")
    end

    IO.puts("\n  Total: #{results.summary.total_elixir} file(s)")

    IO.puts("\n🔥 HEEX TEMPLATES")
    IO.puts(String.duplicate("-", 40))

    if length(results.heex_files) > 0 do
      Enum.each(results.heex_files, fn item ->
        IO.puts("  📄 #{item.file}")

        item.matches
        |> Enum.take(5)
        |> Enum.each(fn match ->
          truncated = String.slice(match.content, 0, 80) <> "..."
          IO.puts("     L#{match.line_num}: #{truncated}")
        end)

        if length(item.matches) > 5 do
          IO.puts("     ... and #{length(item.matches) - 5} more")
        end
      end)
    else
      IO.puts("  (none found)")
    end

    IO.puts("\n  Total: #{results.summary.total_heex} file(s)")

    IO.puts("\n📜 JAVASCRIPT")
    IO.puts(String.duplicate("-", 40))

    if length(results.js_files) > 0 do
      Enum.each(results.js_files, fn item ->
        IO.puts("  📄 #{item.file}")

        item.matches
        |> Enum.take(5)
        |> Enum.each(fn match ->
          truncated = String.slice(match.content, 0, 80) <> "..."
          IO.puts("     L#{match.line_num}: #{truncated}")
        end)
      end)
    else
      IO.puts("  (none found)")
    end

    IO.puts("\n  Total: #{results.summary.total_js} file(s)")

    IO.puts("\n" <> String.duplicate("=", 60))
    IO.puts("SUMMARY")
    IO.puts(String.duplicate("=", 60))

    total =
      results.summary.total_vendor +
        results.summary.total_css +
        results.summary.total_elixir +
        results.summary.total_heex +
        results.summary.total_js

    IO.puts("Total files with DaisyUI references: #{total}")

    if total > 0 do
      IO.puts("\n✅ Recommended next steps:")
      IO.puts("  1. Delete vendor files: daisyui.js, daisyui-theme.js")
      IO.puts("  2. Remove DaisyUI @plugin directives from app.css")
      IO.puts("  3. Strip DaisyUI classes from components and templates")
      IO.puts("  4. Run 'mix precommit' to verify")
    else
      IO.puts("\n✨ No DaisyUI references found - already clean!")
    end

    IO.puts("")
  end

  def main(args) do
    root =
      case args do
        [path | _] -> Path.expand(path)
        _ -> File.cwd!()
      end

    if not File.exists?(root) do
      IO.puts("Error: #{root} does not exist")
      System.halt(1)
    end

    IO.puts("Scanning #{root} for DaisyUI references...\n")

    results = scan_project(root)
    print_report(results)
  end
end

DaisyUIDiscovery.main(System.argv())
