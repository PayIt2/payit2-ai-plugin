---
title: "PayIt2 Campaign Assistant"
type: reference
doc_status: active
owner: claude-maintained
---
# PayIt2 Campaign Assistant

> An AI plugin for Claude that helps you run fundraisers, events, and groups on PayIt2. Create campaigns, sell tickets, collect payments from groups, generate promotion content, engage participants, and optimize performance - all through natural conversation.

**Works with:** [Claude desktop app](https://claude.ai/download) (free) · Claude Code CLI

---

## For Users: How to Install

This plugin works inside **Claude**, Anthropic's free AI assistant. You don't need any technical experience to use it.

1. Download the free [Claude desktop app](https://claude.ai/download), or open [claude.ai](https://claude.ai) in your browser
2. Open **Customize > Plugins**, select **Add > Add marketplace** and enter `PayIt2/payit2-plugins-marketplace`
3. Find **PayIt2** in the list and add it
4. Say *"Help me create a fundraising campaign"* and Claude will guide you from there

> Using Claude Code instead? Run `/plugin marketplace add PayIt2/payit2-plugins-marketplace`, then `/plugin install payit2@payit2`.
>
> The plugin is distributed through PayIt2's own marketplace (step 2), not Claude's central Discover tab. [Create a free PayIt2 account](https://www.payit2.com/register) to put it to work on a real campaign.

---

## What It Does

Once installed, the plugin gives Claude five skills you can invoke directly:

| Skill | What it does |
|-------|-------------|
| `/get-started` | For when you are new or not sure what to make: tell it what you run (a PTA, a team, a church, a group of friends) and it shows three or four ways PayIt2 would help, and can set up a private example page to look at |
| `/campaign` | Gets your fundraiser, event, or group page up in a few minutes: a few basics in one message, one confirmation, and you have the link. Then it helps you add the story, tickets, photo and launch plan while you use it |
| `/promote` | Generates a complete promotion package: platform-specific social posts, email sequences, content calendar, and SEO recommendations |
| `/check-in` | Health check on any active campaign with a score, diagnosis, and specific action items |
| `/engage` | Generates personalized messages for participants - thank-yous, updates, re-engagement, share requests, and unpaid member follow-ups |

You can also just describe your situation in plain language - Claude will figure out which skills to use.

### Works with or without a PayIt2 account

The plugin runs in two modes:

- **Standalone (default).** Anyone with Claude can install and use the plugin. Claude walks you through everything (story, title, goal, pricing, social posts, thank-yous) and hands you finished content to paste into payit2.com.
- **PayIt2-connected.** If you have a PayIt2 account, sign in once and Claude can pull your live campaign data and create or update campaigns directly. In the Claude desktop app or claude.ai, open **Customize > Plugins**, choose **PayIt2** and connect it on its **Connectors** tab. In Claude Code, run `/mcp`, choose the PayIt2 server and sign in. Same workflows, less copy-paste. Claude always asks before changing a campaign's settings, and PayIt2 saves a change only after you approve it.

A ChatGPT package is built from the same skills by `./build-openai.sh` (into `dist/`), without the Claude-only hooks and agent. Each release attaches it next to the Claude zip.

You can start in standalone mode and connect later. There's nothing to reinstall.

**Example prompts:**
- *"My neighbor's house burned down. Help me raise $15,000 for her family."*
- *"I'm organizing a charity golf tournament for 120 people. Help me set up ticketing."*
- *"I need to collect $200 from each of 25 teammates for new uniforms."*
- *"My campaign has been live 2 weeks and donations have stalled. What do I do?"*
- *"Write a week's worth of social posts for my campaign - we just hit 50%."*
- *"I have 80 donors I haven't thanked yet. Help me fix that."*

---

## For Developers: Project Structure

This is a [Claude Code plugin](https://code.claude.com/docs/en/plugins) - a self-contained directory of skills and agents that extends Claude Code's capabilities.

### Install in Claude Code

```bash
git clone https://github.com/PayIt2/payit2-ai-plugin.git

# Load for a single session
claude --plugin-dir ./payit2-ai-plugin/plugin

# Or install to your user scope permanently
claude plugin marketplace add PayIt2/payit2-plugins-marketplace
claude plugin install payit2@payit2
```

### Directory layout

```
plugin/
├── .claude-plugin/
│   └── plugin.json                   # Plugin manifest (name payit2; version in CHANGELOG.md)
├── skills/
│   ├── campaign-context/             # Shared context engine (used by all user-facing skills)
│   │   └── SKILL.md
│   ├── get-started/                  # /get-started - ideas for newcomers and a private example page
│   │   ├── SKILL.md
│   │   └── references/
│   │       └── ideas.md
│   ├── campaign/                     # /campaign - create and launch (full creation workflow)
│   │   ├── SKILL.md
│   │   └── references/
│   │       ├── story-templates.md
│   │       ├── title-formulas.md
│   │       ├── ticket-strategy.md
│   │       └── cost-splitting-guide.md
│   ├── check-in/                     # /check-in - weekly health check (includes analytics)
│   │   ├── SKILL.md
│   │   └── references/
│   │       ├── benchmark-data.md
│   │       └── optimization-checklist.md
│   ├── promote/                      # /promote - promotion strategy (includes multi-channel playbooks)
│   │   ├── SKILL.md
│   │   └── references/
│   │       ├── post-templates.md
│   │       └── email-sequences.md
│   └── engage/                       # /engage - participant engagement (thank-yous, re-engagement, reminders)
│       ├── SKILL.md
│       └── references/
│           ├── thank-you-templates.md
│           ├── update-templates.md
│           └── reminder-templates.md
└── agents/
    └── campaign-assistant.md         # Opus: deep strategy and campaign analysis
```

### The Claude directory copy

The Claude plugin directory accepts scripts and code modules only from Verified organizations, and PayIt2's is not one yet. A submitted folder may hold only Markdown, text, JSON, YAML and PNG, JPEG, GIF, WebP or ICO images, so `plugin/` (with its `.sh` hook scripts and `.tsx` hooks module) cannot be submitted as it is.

`./build-directory.sh` writes `directory/payit2/`: `plugin/` without `hooks/` and `scripts/`, with the README's "What it sends" bullets rewritten to say nothing runs on your computer. That is the folder the directory listing submits (repository `PayIt2/payit2-ai-plugin`, folder `directory/payit2`). The copy gives up the session greeting, the pasted-link hint, the ask-first hook before a settings change (the server still previews a change and saves it only with `confirm: true`) and the page preview card. Installs from PayIt2's own marketplace keep all four.

The copy is committed, because the directory reads the repository. `tests/plugin/directory.unit.test.ts` fails when it is stale or holds a refused file type, so rebuild it and commit it with any change in `plugin/`. Once PayIt2's organization is Verified, submit `plugin` instead and retire the copy.

### Skills for the MCP skills extension

`./build-mcp-skills.sh` turns the plugin's skills into server-ready copies for the MCP skills extension (SEP-2640). It writes one generated TypeScript module, `dist/mcp-skills/payit2-skills.ts` (`dist/` is git-ignored), with every file as a list of JSON-quoted lines and a `PIN` that records this repo, the commit from `git rev-parse HEAD`, the plugin version and a `sha256:` digest and byte size for each file. The script refuses to run on a dirty tree unless you pass `--allow-dirty` (the tests do).

It serves five skills under `skill://payit2/<skill>/SKILL.md`: `campaign`, `check-in`, `promote`, `engage` and a trimmed `campaign-context`. `get-started` stays plugin-only. The copies assume the organizer is connected, so the build removes the Claude Code-only parts (`$ARGUMENTS`, `argument-hint`, `allowed-tools`, slash-command and agent references, standalone-mode branches, local file saves) and trims `campaign-context` to its live parts. The rules are in `scripts/build_mcp_skills.py`. Each one is replace-or-fail: if a heading or sentence in `plugin/` changes, the build stops instead of serving a stale or untrimmed copy. A banned-pattern check then fails the build if any Claude Code-only construct is left in the output.

The module is vendored into `payit2-app-v2/mcp-server` as a pinned file. Every change to a served skill changes its digest and makes users approve that skill again, so batch skill changes and vendor a new copy only when the wording is worth the re-approval.

### Components

**Skills** (`skills/`) - Six skills covering all campaign workflows. `campaign-context` is a shared context-gathering engine invoked by every user-facing skill. The five user-facing skills (`get-started`, `campaign`, `check-in`, `promote`, `engage`) can be triggered by slash name or natural language.

**Agents** (`agents/`) - One autonomous subagent (`campaign-assistant`) for deep strategy and campaign health analysis. Content generation happens inline using the plugin's skills, with optional MCP prompts when the PayIt2 MCP server is connected.

### Reference files

Each skill pulls from reference documents that encode research and best practices:

**Campaign creation** (referenced within campaign/SKILL.md):
- `references/story-templates.md` - Category-specific story frameworks
- `references/title-formulas.md` - Proven title formulas with scoring
- `references/ticket-strategy.md` - Ticket type templates, early bird formulas, group discounts
- `references/cost-splitting-guide.md` - Fixed, tiered, and flexible split models with fee transparency

**Promotion (within promote):**
- [post-templates.md](plugin/skills/promote/references/post-templates.md) - Platform-specific social post templates
- [email-sequences.md](plugin/skills/promote/references/email-sequences.md) - Full email drip sequences

**Analytics (within check-in):**
- [benchmark-data.md](plugin/skills/check-in/references/benchmark-data.md) -- Category benchmarks and KPIs
- [optimization-checklist.md](plugin/skills/check-in/references/optimization-checklist.md) -- Full optimization checklist

**Participant engagement (within engage):**
- [thank-you-templates.md](plugin/skills/engage/references/thank-you-templates.md) -- Thank-you messages by tier and campaign type
- [update-templates.md](plugin/skills/engage/references/update-templates.md) -- Campaign update templates
- [reminder-templates.md](plugin/skills/engage/references/reminder-templates.md) -- Group reminder cadences, re-engagement, and celebration templates

### Research behind the plugin

The recommendations encoded in this plugin are drawn from analysis of crowdfunding campaign data:

- Campaigns with co-organizers are 3x more likely to reach their goal
- Each new sharing method increases visibility 2.5x
- Video increases funds raised by up to 4x
- Titles containing "help" succeed 30% more often
- Goals under $5,000 are 2.5x more likely to succeed
- Raising 20-30% in the first week correlates with 80% higher success rate
- Campaign updates increase donation likelihood by 40%
- Optimal campaign description length: ~150 words

---

Built by [Brian Anderson](https://github.com/brianmatic), PayIt2 Founder · [payit2.com](https://www.payit2.com)
