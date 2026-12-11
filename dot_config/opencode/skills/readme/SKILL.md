---
name: readme
description: Create, update, or review a README file. Use when the user asks for a README, project documentation, repository front page, onboarding guide, or a review of an existing README; also use before publishing a repository publicly, or when install steps, commands, or APIs change and the README must be updated. Match depth to the request - a typo fix is not a README review. Produces a scannable, honest, accessible README with a mandatory core and project-specific optional sections.
---

# README

A README is the front door. A newcomer must understand what the project does, why it exists, how to run it, and what its limits are without reading the code.

## Before writing

- Identify the audience: end users, contributors, evaluators, or all three.
- Identify the project type: library, app, service, CLI, data/ML, coursework, internal tool.
- Read the actual code and config for commands, versions, and structure. Never invent a command.
- Derive the repository URL and visibility from git/gh; ask only if they cannot be determined.
- Test local and free install variants. Mark a variant you could not run `not verified here - <reason>`; never imply it passed.

## Mandatory core (every README)

1. Title and one-sentence tagline.
2. Description: what problem it solves, who it is for, why it exists.
3. Tech stack: languages, frameworks, key libraries, runtime versions.
4. Install and run: every supported variant (local, Docker, package manager, cloud), each labeled.
5. Usage: the shortest working example, plus configuration and environment variables.
6. Testing: exact command, coverage expectations if any.
7. Limitations: honest constraints, assumptions, known gaps.
8. License: the real license; a `LICENSE` file is present; third-party notices and attribution are listed; if none, write "No license declared" and ask, never invent one.

Installs are subject to the safety rule in the companion `AGENTS.md` (section 1.11); if you do not use it, never run global or privileged installs, large downloads, or paid operations without asking.

Badges: only when a real, working pipeline exists. Otherwise omit them and note why. Never add a badge that does not reflect reality.

## Optional sections (only when they add value)

Project structure for non-trivial repos; data description and source; EDA; model development and metrics; results; cost or business analysis; demo or dashboard; deployment; roadmap; changelog; contributing; support; acknowledgements.

For data/ML work, include formulas, plots, and metric tables where they explain a decision. For UI work, include a screenshot or GIF and a live link if available.

## Formatting

- GitHub-flavored Markdown; consistent heading levels; descriptive link text.
- Fenced code blocks with a language; inline code for files, commands, variables.
- Tables for comparisons, metrics, and dataset statistics.
- Admonitions (`> [!NOTE]`, `> [!WARNING]`, `> [!IMPORTANT]`) instead of emojis. No decorative emojis.
- Relative image paths with descriptive alt text.
- Sufficient contrast; never rely on color alone to carry meaning.
- Keep the first paragraph specific and searchable: project name, domain, main outcome.
- List all install and run variants; do not hide the one that actually works.

## Honesty and maintenance

- Do not claim a result you did not verify.
- State limitations and known failures plainly.
- Mark experimental or unverified sections.
- Update the README whenever install steps, behavior, APIs, or requirements change.
- A shorter accurate README beats a long stale one.

## Checklist

- [ ] Title, tagline, what/why/who
- [ ] Tech stack with versions
- [ ] All install and run variants listed; local/free ones tested or marked unverified
- [ ] Shortest working usage example
- [ ] Test command
- [ ] Limitations
- [ ] License declared, a `LICENSE` file present, third-party notices listed, or explicitly "No license declared"
- [ ] Badges only if a real pipeline exists
- [ ] Visuals with alt text, no color-only meaning
- [ ] No emojis, dead links, or stale commands
- [ ] Optional sections only where they add value
