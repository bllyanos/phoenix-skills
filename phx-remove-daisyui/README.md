# phx-remove-daisyui

A skill to remove DaisyUI from Phoenix projects while keeping Tailwind CSS intact.

## What This Skill Does

This skill systematically removes all DaisyUI dependencies from a Phoenix project:

1. Deletes DaisyUI vendor JavaScript files
2. Removes DaisyUI Tailwind plugin imports from CSS
3. Strips DaisyUI component classes from Elixir components and HEEx templates
4. Preserves all component structure, logic, and Tailwind utilities
5. Verifies the project still compiles with `mix precommit`

## When to Use

Use this skill when:
- You want to migrate away from DaisyUI to build your own custom theme
- DaisyUI classes aren't working after a dependency update
- You prefer pure Tailwind CSS utilities over DaisyUI components
- You need to reduce dependencies or bundle size
- The user mentions wanting to "remove DaisyUI" or "switch to pure Tailwind"

## How to Use

### Automatic Mode

Just tell the skill to run:

```
Remove DaisyUI from this Phoenix project
```

The skill will automatically:
1. Discover all DaisyUI references
2. Present a summary of what will be changed
3. Ask for confirmation
4. Execute the removal
5. Run verification

### Manual Mode with Discovery Script

You can first run the discovery script to see what will be affected:

```bash
python .agents/skills/phx-remove-daisyui/scripts/discover_daisyui.py /path/to/project
```

This outputs a detailed report of all DaisyUI references found.

## What Gets Removed

### Vendor Files
- `assets/vendor/daisyui.js`
- `assets/vendor/daisyui-theme.js`

### CSS Plugin Imports
- `@plugin "../vendor/daisyui"` directives
- `@plugin "../vendor/daisyui-theme"` directives
- DaisyUI theme variable definitions

### Component Classes

**Buttons:** `btn`, `btn-primary`, `btn-ghost`, `btn-soft`, etc.

**Alerts:** `alert`, `alert-info`, `toast`, `toast-top`, etc.

**Forms:** `input`, `select`, `checkbox`, `textarea`, `fieldset`, `label`, etc.

**Layout:** `card`, `navbar`, `modal`, `dropdown`, `drawer`, `menu`, `tabs`, etc.

**Data Display:** `table`, `badge`, `list`, `stat`, `steps`, etc.

**Theme Colors:** `bg-base-*`, `border-base-*`, `text-base-content*`, etc.

## What Stays

- ✅ Tailwind CSS utilities (`flex`, `grid`, `px-4`, `py-2`, `rounded`, etc.)
- ✅ Heroicons (if using the heroicons plugin)
- ✅ Component structure and logic
- ✅ Form handling code
- ✅ Error message rendering
- ✅ LiveView JS commands
- ✅ Slot rendering

## After Removal

The project will have unstyled components that serve as structural examples. You can now:

1. **Build your own theme system** using CSS variables in `app.css`
2. **Apply Tailwind utilities** directly to components
3. **Use component libraries** like Headless UI, Radix, etc.
4. **Write custom CSS** for your design system

## Verification

After removal, the skill runs:

```bash
mix precommit
```

This ensures:
- All Elixir code compiles
- All tests pass
- No broken references remain

## Example Output

Before:
```elixir
<div class="card border-base-200 bg-base-100 rounded-box">
  <button class="btn btn-primary">Click me</button>
</div>
```

After:
```elixir
<div>
  <button>Click me</button>
</div>
```

The structure remains; styling is removed for you to rebuild.

## Troubleshooting

**Q: The theme toggle doesn't work anymore**

A: The `data-theme` attribute JavaScript still works, but without DaisyUI CSS variables, theme switching has no visual effect. You'll need to build your own theme system or convert to Tailwind's `dark:` class system.

**Q: Some icons aren't showing**

A: Make sure the heroicons plugin is still in `app.css`:
```css
@plugin "../vendor/heroicons";
```

**Q: My custom classes got removed**

A: The skill targets known DaisyUI classes. If you have custom classes that follow similar naming, they might need to be restored manually.

## Related Skills

- **Tailwind CSS upgrade** - For migrating to newer Tailwind versions
- **Custom theme builder** - For creating your own design system
