#!/usr/bin/env python3
"""
Discover DaisyUI usage in a Phoenix project.

Usage: python discover_daisyui.py [project_root]

Outputs a structured report of all DaisyUI references found.
"""

import os
import re
import sys
from pathlib import Path

# DaisyUI component classes
DAISYUI_CLASSES = {
    "buttons": [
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
        "btn-link",
    ],
    "alerts": [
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
        "toast-center",
    ],
    "forms": [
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
        "form-control",
    ],
    "layout": [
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
        "hero-action",
    ],
    "data_display": [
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
        "step-neutral",
    ],
    "media": [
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
        "divider-end",
    ],
    "misc": [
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
        "tooltip-right",
    ],
}

# DaisyUI color utilities
DAISYUI_COLORS = [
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
    "stroke-base-content",
]

# DaisyUI theme CSS variables
DAISYUI_CSS_VARS = [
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
    "color-scheme",
]


def find_files(root: Path, patterns: list[str]) -> list[Path]:
    """Find files matching glob patterns."""
    files = []
    for pattern in patterns:
        files.extend(root.glob(pattern))
    return sorted(set(files))


def search_content(file_path: Path, patterns: list[str]) -> list[tuple[int, str]]:
    """Search file content for regex patterns, return matching lines."""
    matches = []
    try:
        with open(file_path, "r", encoding="utf-8", errors="ignore") as f:
            for line_num, line in enumerate(f, 1):
                for pattern in patterns:
                    if re.search(pattern, line, re.IGNORECASE):
                        matches.append((line_num, line.rstrip()))
                        break
    except (IOError, OSError):
        pass
    return matches


def find_daisyui_classes(line: str) -> list[str]:
    """Extract DaisyUI class names from a line of code."""
    found = []

    # Match class="..." or class={...} patterns
    class_matches = re.findall(r'class[="]([^"\'>}]+)', line)

    for class_str in class_matches:
        # Split by whitespace and check each class
        classes = class_str.split()
        for cls in classes:
            # Remove any trailing quotes or special chars
            cls = cls.strip("\"'{},")
            for category, daisy_classes in DAISYUI_CLASSES.items():
                if (
                    cls in daisy_classes
                    or cls.startswith("btn-")
                    or cls.startswith("alert-")
                ):
                    found.append(cls)

    return found


def scan_project(root: Path) -> dict:
    """Scan a Phoenix project for DaisyUI usage."""
    results = {
        "vendor_files": [],
        "css_imports": [],
        "elixir_files": [],
        "heex_files": [],
        "js_files": [],
        "summary": {
            "total_vendor": 0,
            "total_css": 0,
            "total_elixir": 0,
            "total_heex": 0,
            "total_js": 0,
        },
    }

    # Find vendor files
    vendor_patterns = ["assets/vendor/daisyui*.js"]
    for pattern in vendor_patterns:
        for file_path in root.glob(pattern):
            results["vendor_files"].append(str(file_path.relative_to(root)))
            results["summary"]["total_vendor"] += 1

    # Scan CSS files for DaisyUI imports
    css_patterns = ["assets/css/*.css"]
    for file_path in find_files(root, css_patterns):
        matches = search_content(
            file_path,
            [r"@plugin.*daisyui", r"daisyui-theme", r"--color-base", r"prefersdark"],
        )
        if matches:
            results["css_imports"].append(
                {"file": str(file_path.relative_to(root)), "matches": matches}
            )
            results["summary"]["total_css"] += 1

    # Scan Elixir files for DaisyUI classes
    elixir_patterns = ["lib/**/core_components.ex", "lib/**/layouts.ex"]
    for file_path in find_files(root, elixir_patterns):
        matches = search_content(
            file_path,
            [
                r'class="[^"]*btn',
                r'class="[^"]*alert',
                r'class="[^"]*toast',
                r'class="[^"]*badge',
                r'class="[^"]*card',
                r'class="[^"]*table',
                r'class="[^"]*input',
                r'class="[^"]*select',
                r'class="[^"]*checkbox',
                r'class="[^"]*navbar',
                r'class="[^"]*modal',
                r'class="[^"]*dropdown',
                r"bg-base-",
                r"border-base-",
                r"text-base-content",
            ],
        )
        if matches:
            results["elixir_files"].append(
                {"file": str(file_path.relative_to(root)), "matches": matches}
            )
            results["summary"]["total_elixir"] += 1

    # Scan HEEx templates
    heex_patterns = ["lib/**/*.html.heex"]
    for file_path in find_files(root, heex_patterns):
        matches = search_content(
            file_path,
            [
                r'class="[^"]*btn',
                r'class="[^"]*alert',
                r'class="[^"]*badge',
                r'class="[^"]*card',
                r'class="[^"]*table',
                r'class="[^"]*navbar',
                r'class="[^"]*modal',
                r"bg-base-",
                r"border-base-",
                r"text-base-content",
                r"rounded-box",
            ],
        )
        if matches:
            results["heex_files"].append(
                {"file": str(file_path.relative_to(root)), "matches": matches}
            )
            results["summary"]["total_heex"] += 1

    # Scan JS files
    js_patterns = ["assets/js/*.js"]
    for file_path in find_files(root, js_patterns):
        matches = search_content(
            file_path, [r"daisyui", r"data-theme", r"phx:set-theme"]
        )
        if matches:
            results["js_files"].append(
                {"file": str(file_path.relative_to(root)), "matches": matches}
            )
            results["summary"]["total_js"] += 1

    return results


def print_report(results: dict) -> None:
    """Print a formatted report of findings."""
    print("\n" + "=" * 60)
    print("DAISYUI DISCOVERY REPORT")
    print("=" * 60)

    print("\n📦 VENDOR FILES")
    print("-" * 40)
    if results["vendor_files"]:
        for f in results["vendor_files"]:
            print(f"  ✓ {f}")
    else:
        print("  (none found)")

    print(f"\n  Total: {results['summary']['total_vendor']} file(s)")

    print("\n🎨 CSS IMPORTS")
    print("-" * 40)
    if results["css_imports"]:
        for item in results["css_imports"]:
            print(f"  📄 {item['file']}")
            for line_num, line in item["matches"][:5]:  # Show first 5 matches
                print(f"     L{line_num}: {line[:80]}...")
            if len(item["matches"]) > 5:
                print(f"     ... and {len(item['matches']) - 5} more")
    else:
        print("  (none found)")

    print(f"\n  Total: {results['summary']['total_css']} file(s)")

    print("\n💎 ELIXIR COMPONENTS")
    print("-" * 40)
    if results["elixir_files"]:
        for item in results["elixir_files"]:
            print(f"  📄 {item['file']}")
            for line_num, line in item["matches"][:5]:
                print(f"     L{line_num}: {line[:80]}...")
            if len(item["matches"]) > 5:
                print(f"     ... and {len(item['matches']) - 5} more")
    else:
        print("  (none found)")

    print(f"\n  Total: {results['summary']['total_elixir']} file(s)")

    print("\n🔥 HEEX TEMPLATES")
    print("-" * 40)
    if results["heex_files"]:
        for item in results["heex_files"]:
            print(f"  📄 {item['file']}")
            for line_num, line in item["matches"][:5]:
                print(f"     L{line_num}: {line[:80]}...")
            if len(item["matches"]) > 5:
                print(f"     ... and {len(item['matches']) - 5} more")
    else:
        print("  (none found)")

    print(f"\n  Total: {results['summary']['total_heex']} file(s)")

    print("\n📜 JAVASCRIPT")
    print("-" * 40)
    if results["js_files"]:
        for item in results["js_files"]:
            print(f"  📄 {item['file']}")
            for line_num, line in item["matches"][:5]:
                print(f"     L{line_num}: {line[:80]}...")
    else:
        print("  (none found)")

    print(f"\n  Total: {results['summary']['total_js']} file(s)")

    print("\n" + "=" * 60)
    print("SUMMARY")
    print("=" * 60)
    total = sum(results["summary"].values())
    print(f"Total files with DaisyUI references: {total}")

    if total > 0:
        print("\n✅ Recommended next steps:")
        print("  1. Delete vendor files: daisyui.js, daisyui-theme.js")
        print("  2. Remove DaisyUI @plugin directives from app.css")
        print("  3. Strip DaisyUI classes from components and templates")
        print("  4. Run 'mix precommit' to verify")
    else:
        print("\n✨ No DaisyUI references found - already clean!")

    print()


def main():
    if len(sys.argv) > 1:
        root = Path(sys.argv[1])
    else:
        root = Path.cwd()

    if not root.exists():
        print(f"Error: {root} does not exist")
        sys.exit(1)

    results = scan_project(root)
    print_report(results)


if __name__ == "__main__":
    main()
