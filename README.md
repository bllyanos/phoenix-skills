# Phoenix Skills

A collection of Agent Skills for Phoenix Framework projects.

## About

Skills are folders of instructions, scripts, and resources that Claude loads dynamically to improve performance on specialized tasks. This repository contains skills specifically for Phoenix Framework development workflows.

## Available Skills

| Skill | Description |
|-------|-------------|
| [phx-remove-daisyui](./phx-remove-daisyui) | Remove DaisyUI from a Phoenix project while keeping Tailwind CSS intact |

### phx-remove-daisyui

**Use when:**
- Migrating away from DaisyUI to build custom themes
- DaisyUI classes aren't working after dependency updates
- Preferring pure Tailwind CSS utilities over DaisyUI components
- Reducing dependencies or bundle size

**Usage:**
```
Remove DaisyUI from this Phoenix project
```

The skill will:
1. Discover all DaisyUI references in your project
2. Delete vendor files (`daisyui.js`, `daisyui-theme.js`)
3. Remove DaisyUI Tailwind plugin imports from CSS
4. Strip DaisyUI classes from components and templates
5. Preserve component structure, logic, and Tailwind utilities
6. Verify with `mix precommit`

## Usage

### Claude Code

Register this repository as a plugin:
```bash
/plugin marketplace add <your-username>/phoenix-skills
```

Then install specific skills:
```bash
/plugin install phx-remove-daisyui@phoenix-skills
```

After installation, use the skill by mentioning it:
```
Use the phx-remove-daisyui skill to remove DaisyUI from this project
```

### Claude.ai

Upload skills following [Using skills in Claude](https://support.claude.com/en/articles/12512180-using-skills-in-claude).

### Claude API

Use skills via the [Skills API Quickstart](https://docs.claude.com/en/api/skills-guide#creating-a-skill).

## Creating Skills

Each skill is a folder containing:
- `SKILL.md` - Instructions with YAML frontmatter (required)
- `README.md` - Documentation (optional)
- `scripts/` - Helper scripts (optional)

### Basic Skill Template

```markdown
---
name: my-skill-name
description: A clear description of what this skill does and when to use it
---

# My Skill Name

[Add your instructions here that Claude will follow when this skill is active]

## Examples
- Example usage 1
- Example usage 2

## Guidelines
- Guideline 1
- Guideline 2
```

See the [template-skill](./template) in the anthropics/skills repository for a starting point.

## Contributing

Contributions welcome! Skills should:
- Focus on specific Phoenix Framework workflows
- Include clear usage instructions
- Provide examples and edge cases
- Be well-tested in real projects

## License

Apache 2.0 - See [LICENSE](./LICENSE)
