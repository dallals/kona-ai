# KonaClaw

**A private AI assistant that runs entirely on your Mac.**

KonaClaw puts an assistant called **Kona** on your Mac. Kona chats with you, searches the
web, reads your calendar, reminders, notes and mail, looks at pictures you share, keeps a
memory of what matters to you, and runs small helpers (subagents) and multi-step workflows
for you. The AI model runs **locally on your Mac's chip**. Your conversations stay on your
computer.

![KonaClaw chatting with a local Qwen model on a Mac](docs/screenshot.png)

This repository holds the installer, release downloads and model catalog for KonaClaw.
The app is distributed in compiled form and is free for personal, noncommercial use
(see [License](#license)). It runs on Apple Silicon Macs only.

---

## Contents

- [What you need](#what-you-need)
- [Install](#install)
- [What the installer does](#what-the-installer-does)
- [Choosing a model](#choosing-a-model)
- [First launch](#first-launch)
- [Getting started](#getting-started)
  - [The tabs at a glance](#the-tabs-at-a-glance)
  - [Chatting with Kona](#chatting-with-kona)
  - [Models](#models)
  - [Agents and subagents](#agents-and-subagents)
  - [Skills](#skills)
  - [Notebooks](#notebooks)
  - [Workflows](#workflows)
  - [Triggers and watchers](#triggers-and-watchers)
  - [Coding](#coding)
  - [Connectors](#connectors)
  - [Settings](#settings)
- [What's included](#whats-included)
- [Optional setup](#optional-setup)
- [Updating](#updating)
- [Uninstalling](#uninstalling)
- [Where things live on your Mac](#where-things-live-on-your-mac)
- [Privacy](#privacy)
- [Troubleshooting](#troubleshooting)
- [FAQ](#faq)
- [License](#license)

---

## What you need

| Requirement | Details |
|---|---|
| **Mac** | Apple Silicon (M1 or newer). Intel Macs are not supported. |
| **macOS** | macOS 26.2 (Tahoe) or newer. |
| **Memory (RAM)** | 16 GB minimum. More memory lets you run larger, smarter models. |
| **Disk space** | About 4 GB for the app, plus the models you choose. The installer shows the total before it downloads anything. |
| **Internet** | Needed to install and update, and for web search. Chatting with your local model runs offline. |
| **Admin rights** | Not needed. Everything installs into your own user folder. |

You do **not** need Homebrew, Xcode, Python, Node or any developer tools.

---

## Install

1. Open **Terminal**. Press <kbd>⌘</kbd> + <kbd>Space</kbd>, type `Terminal`, then press
   <kbd>Return</kbd>.
2. Paste this line and press <kbd>Return</kbd>:

   ```bash
   curl -fsSL https://raw.githubusercontent.com/dallals/kona-ai/main/install.sh | bash
   ```

3. Answer the installer's questions:
   - **Your name**, so Kona knows what to call you.
   - **Which model** to download. See [Choosing a model](#choosing-a-model).
   - **"Set up the KonaClaw Chrome extension too?"** This is optional. Press
     <kbd>Return</kbd> to skip it; you can add it later (see
     [Chrome extension](#chrome-extension)).
4. Wait for the downloads to finish. KonaClaw opens on its own when it's ready.

That's the only time you need Terminal. After that you use KonaClaw like any other app.

> **Want to read the script first?** Download it with
> `curl -fsSL https://raw.githubusercontent.com/dallals/kona-ai/main/install.sh -o install.sh`, open it in any text
> editor, then run it with `bash install.sh`.

---

## What the installer does

The script does the following, in order. It stops with a plain-English message if
anything fails, and you can safely run it again.

1. **Checks your Mac.** It confirms Apple Silicon, macOS 26.2 or newer, your memory and your
   free disk space. It tells you the total download size up front.
2. **Downloads KonaClaw.** Every download is checked against a published SHA-256 checksum
   before it's used. The app goes into `~/Applications/KonaClaw.app`.
3. **Asks for your name and your model.** It downloads your chat model, a small memory
   model and a vision model (for reading pictures) into `~/KonaClaw/models`, with a
   progress bar. An interrupted download picks up where it left off.
4. **Sets up your KonaClaw folder.** It creates `~/KonaClaw` with a fresh assistant, the
   starter skills, subagents and workflows, and your settings file `~/.konaclaw.env`.
   It never overwrites files that are already there.
5. **Sets up the Chrome extension, if you said yes.** It copies the extension to
   `~/KonaClaw/chrome-extension` and prints the steps to finish in Chrome.
6. **Opens the app.** On first launch KonaClaw unpacks its built-in runtimes, which takes a
   minute, then opens to chat. If you chose the Chrome extension, Finder also opens at its
   folder.

---

## Choosing a model

The installer reads how much memory your Mac has and **only lists models that fit**. Each
entry shows its download size, for example "10.0 GB download (incl. memory and vision
models)", and one is marked **recommended** for your Mac.

| Your Mac's memory | Recommended chat model | Vision model |
|---|---|---|
| 16 GB | Gemma 4 E4B (small, fast) | Qwen3-VL 4B (reads images) |
| 24 GB or more | Gemma 4 12B (balanced) | Qwen3-VL 8B (reads images) |
| 48 GB or more | Qwen4 35B-A3B 4-bit (smart, fast), part of it kept on the SSD | Qwen3-VL 8B |
| 64 GB or more | Qwen4 35B-A3B 4-bit (smart, fast) | Qwen3-VL 8B |
| 96 GB or more | Qwen4 35B-A3B 8-bit (smartest) | Qwen3-VL 8B |

The list also shows the smaller models that fit, so you can pick a lighter one if you
prefer. On a Mac with 48 to 63 GB, Gemma 4 26B-A4B (smart and quick) is offered too.

- **Qwen4 on a 48 GB Mac.** About a third of the Qwen4 4-bit model is a large lookup
  table. On a Mac with less than 64 GB, the installer sets KonaClaw to keep that table on
  your SSD and read it from there, instead of holding all of it in memory. The model then
  uses about 22 GB of memory instead of about 35 GB, which leaves room for long chats and
  your other apps. You don't need to do anything. The menu marks it with "keeps part of
  the model on the SSD to fit this Mac".

- **The memory model.** Every install also downloads a small **memory model** (an embedding
  model). Kona's memory and notebooks need it.
- **The vision model.** Every install also gets a **vision model** that lets Kona read
  pictures you share, such as screenshots, photos and scanned pages. It loads only when
  it's needed, so it doesn't take memory away from chat the rest of the time.
- **Qwen4 downloads are big:** about 35 GB for the 4-bit model and 62 GB for the 8-bit
  one, plus the memory and vision models. Expect it to take a while. If the download
  stops, run the same command again and it picks up where it left off.
- **About Qwen4's helper code.** Qwen4 models come with a small piece of code that helps
  the engine read their text. The installer turns it on for you, and only for the two exact
  Qwen4 versions in KonaClaw's checked model list.
- If an entry says **"Optimized for KonaClaw"**, it was tuned and tested for KonaClaw's
  engine; pick it when it's offered. The other models are standard community builds that
  were tested to load and to use Kona's tools.

As a rule of thumb, more memory means a bigger model, and a bigger model gives better
answers and handles longer tasks. To switch to a different model later, see
[Switching models](#switching-models).

---

## First launch

- KonaClaw opens to a chat window. The first reply can take a little longer while the
  model loads into memory.
- **macOS will ask for permissions** the first time Kona uses certain features. Each
  request appears only when it's needed, and you can say no.

| Permission | Why KonaClaw asks |
|---|---|
| **Calendars** | To answer questions about your schedule and add or change events you ask for. |
| **Reminders** | To put reminders you create with Kona into Apple Reminders, so macOS can notify you even when KonaClaw is closed. |
| **Contacts** | To look up a person you mention by name. |
| **Automation (Notes, Contacts, Mail)** | To read Apple Notes, Contacts and Mail on your behalf. |
| **Microphone** | For voice dictation in chat. |

You can change any of these later in **System Settings → Privacy & Security**.

---

## Getting started

A short tour of what you can do, with the exact buttons to click. You don't need all of
it. Chat is enough to start; come back to the rest when you're curious.

### The tabs at a glance

KonaClaw's tabs run along the top of the window. The ones you'll use most:

| Tab | What it's for |
|---|---|
| **Chat** | Talk to Kona. |
| **Notebooks** | Collections of documents you can ask questions about. |
| **Skills** | Step-by-step recipes Kona follows for certain jobs. |
| **Subagents** | Small specialists Kona can hand work to. |
| **Workflows** | Multi-step jobs, like the morning brief. |
| **Reminders** | Reminders you've set with Kona. |
| **Code** | Have Kona read, write and test code in a project folder. |
| **Connectors** | Telegram, and your Claude or Gemini key. (Email doesn't need a connector.) |
| **Settings** | Turn features on or off and change how KonaClaw looks. |
| **Learn** | Short lessons on how AI works and how to use it well. |

You'll also see **Agents**, **Models**, **Engine**, **Permissions**, **Audit**,
**Activity**, **Automations**, **Triggers** and **Watchers**. Several are covered
below. To hide tabs you don't use, open **Settings → Appearance → Tab order &
visibility**.

### Chatting with Kona

1. Open the **Chat** tab and type in the message box at the bottom.
2. Click **+ New chat** to start a fresh conversation. Your earlier chats stay in the list.
3. Use the buttons beside the message box to **attach files or pictures** (the paperclip),
   **attach a notebook**, or **dictate** with your voice.
4. Type `/` at the start of a message to see a menu of commands and skills. Type `/help`
   for a quick reference.

Things to try:

- "What's on my calendar this week?"
- "Remind me to call the dentist tomorrow at 10am."
- "Search the web for the best way to clean a cast-iron pan."
- Attach a screenshot and ask "What does this error mean?"

Reading and searching run on their own. Everyday changes, such as adding a calendar
event, also run on their own and are recorded in the **Audit** tab. For anything
irreversible or high-impact, Kona stops and shows a card with **Approve** and **Deny**,
and nothing happens until you click **Approve**. Requests that are still waiting are also
listed in the **Permissions** tab. To make Kona ask first for a particular tool, open
**Settings → Permissions** and change that tool's approval tier.

**Choosing a model for one chat.** At the top of a chat, next to **+ New chat**, a small
button shows the chat's model, for example "Default · <model name>".

1. Click it to see the models on your Mac, listed under **Downloaded**.
2. Pick one. Only this chat changes; other chats keep their own model.
3. To go back, click it again and choose the **Default** entry at the top.

Some models, such as Qwen4, also show a **Thinking** button next to it. A higher thinking
level gives more careful answers on hard questions, but replies take longer.

### Models

**What's installed.** The **Models** tab lists every model on your Mac under
**Installed**, with its size. Your memory model and vision model appear there too; leave
those two as they are.

#### Switching models

**To download and switch to a different model**, run this in Terminal:

```bash
curl -fsSL https://raw.githubusercontent.com/dallals/kona-ai/main/install.sh | bash -s -- --pick-model
```

Choose a model from the list. When the download finishes, quit KonaClaw and open it again.
The installer moves Kona, and the starter subagents that were using the old model, over to
the new one. Your vision model stays the same.

The old model stays on your Mac in case you want to switch back. To free up the space, open
the **Models** tab and click **Delete** next to it.

**To switch between models you already have**, open the **Models** tab and click **Use for
Kona** next to the one you want. (The **Get models** search at the bottom of that tab can
download other models too, but the `--pick-model` list holds the ones tested with
KonaClaw.)

**The vision model** reads pictures you attach. To change it, open **Settings → Models &
Vision → Vision model**.

**Claude or Gemini.** You can also use these cloud models with your own API key. See
[Use Claude or Gemini](#use-claude-or-gemini-your-own-api-key).

### Agents and subagents

**Agents.** Kona's main agent is called **Kona-AI**. The **Agents** tab lists your agents
and the model each one uses. You can change Kona-AI's model there from the **Model** menu,
or click **+ New Agent** to make an extra agent with its own name, model and instructions.
Most people never need more than Kona-AI.

**Subagents** are small specialists that Kona hands a job to, such as a web researcher, a
fact-checker or a YouTube summarizer. Each one has its own instructions and tools. Kona
calls them on its own when a task fits, and you can call one yourself:

- Start a message with `@` and the subagent's name, then the task. For example:
  `@web-researcher best budget e-bikes for commuting`.
- You can also type `/` and the subagent's name, such as `/inbox-brief`. On its own, that
  runs the subagent's usual task.

You'll see the subagent's progress in the chat while it works.

**To create a subagent:**

1. Open the **Subagents** tab and click **+ New Template**.
2. Under **Start from…**, choose **Blank**, or one of the **Starter presets** to copy.
3. Fill in the **Form**: a **Name** (lowercase words joined with dashes, such as
   `recipe-finder`), a **Description**, the **Model**, the **System Prompt** (plain
   instructions for what the subagent does), and the **Tools** it may use.
4. Click **Save**. You can now call it with `@recipe-finder`.

To change one, click **Edit** on its card; to remove it, click **Delete**. Tip: keep a
subagent on the same model as Kona. A different model has to load into memory alongside
Kona's, and the editor warns you when that would happen.

### Skills

A **skill** is a written recipe that tells Kona how to do one kind of job well, such as
building a slide deck, rewriting text or adding an event from a web page. KonaClaw comes
with a set of starter skills (see [What's included](#whats-included)).

- **Kona picks skills on its own.** Ask for something in plain words, like "make me a
  short slide deck about composting", and Kona finds and follows the matching skill.
- **Or start one yourself.** Type `/` and the skill's name, then your request. For example:
  `/rewrite-text` followed by the text you want cleaned up. Type `/` on its own to see the
  full list.
- **Browse them** in the **Skills** tab. Use **Filter** or **Search…** to find one, and
  click a skill to read what it does.

**To add your own skill:**

1. In the **Skills** tab, click **+ New skill**.
2. Fill in **Name**, **Category**, **Description** (one line, shown in the catalog),
   **When to use** and **Steps** (one per line).
3. Click **Create**.

Skills live in `~/KonaClaw/skills`, one folder per skill, each with a `SKILL.md` file. If
someone shares a skill folder with you, copy it into `~/KonaClaw/skills`, then quit and
reopen KonaClaw.

### Notebooks

A **notebook** is a collection of documents that Kona answers questions from, citing the
source for each answer. Use one for a lease, a manual, research for a trip, or a set of
class notes.

1. Open the **Notebooks** tab, type a name in **New notebook…** and click **Create**.
2. Add sources: click **Add files…** (or drag files onto the notebook), or paste a web page
   or YouTube link and click **Add URL**.
3. Go to **Chat**, click the **notebook** button beside the message box, and pick your
   notebook.
4. Ask your question. The answer points to the sources it used; click one to open that
   source.

To stop using the notebook in that chat, click the notebook button again and choose
**Detach notebook**.

### Workflows

A **workflow** is a multi-step job that runs several subagents in order or side by side and
puts the results together. Two come with KonaClaw:

- **morning-brief**: today's and tomorrow's calendar, important unread mail, and the news.
  It runs every day at 8:00 and appears in a chat called **Daily Brief**. To include the
  weather, set **Settings → Features → Daily brief weather location**.
- **topic-brief**: researches any topic from three angles and writes one brief.

**To run one now:**

1. Open the **Workflows** tab and click **Run** next to the workflow.
2. Fill in anything it asks for (for topic-brief, the **topic**).
3. Leave **When** on **Run now** and click **Launch**. Progress and results appear under
   **Runs**.

You can also type `/morning-brief` in chat to get the brief right away.

**To schedule one:** click **Schedule** next to the workflow, choose how often it repeats
(daily, weekdays, weekly and more), and click **Add schedule**. For morning-brief, set the
**Time** and click **Save time**, or click **Pause** to stop the daily brief.

To make your own workflow, click **+ New**. This is for tinkerers: you describe the steps
and which subagent runs each one.

### Triggers and watchers

These let Kona act **without being asked**.

- A **trigger** reacts to an event: a time of day, an upcoming calendar event, a new email,
  a new item in a news feed, or a change on a web page.
- A **watcher** reacts when files change in a folder you choose.

**Triggers are off by default.** To turn them on:

1. Open **Settings → Features** and switch on **Triggers**.
2. Quit KonaClaw and open it again.

A safe first trigger, a heads-up before meetings:

1. Open the **Triggers** tab and click **+ New Trigger**.
2. **Name** it "Meeting heads-up" and set **Source type** to **calendar**.
3. Set **Lead time (min)** to `30`.
4. Leave **React with** on **Notify (agent decides)**, and in **Instruction** write: "Tell
   me what the meeting is and when it starts."
5. Set **Deliver to** to **dashboard** to get it in KonaClaw, or **telegram** if you've set
   up Telegram.
6. Click **Save**. To try it straight away, select it and click **Fire Now**.

On battery, **Low power mode** (in **Settings → Power**) pauses triggers to save power.
Tick **Keep polling on battery** on a trigger to keep it running anyway.

**Watchers** don't need a setting. You start with none, and nothing happens until you make
one:

1. Open the **Watchers** tab and click **+ New Watcher** (or one of the presets).
2. Give it a **Name** and the full path of the folder to watch. To copy a folder's path, in
   Finder right-click the folder, hold <kbd>Option</kbd>, and choose **Copy … as Pathname**.
3. Write an **Instruction**, for example "Tell me the name of each new file and what it
   looks like it is."
4. Choose how quickly it reacts, then click **Save**. Each run is listed in the Watchers
   tab.

The **Automations** tab lists your triggers, schedules and other automations in one place.

### Coding

The **Code** tab is a workspace where Kona reads, writes and tests code in a project folder
on your Mac. Kona works only inside the folder you open, and every change it makes is listed
so you can check it or undo it.

**First, allow your projects folder.** For safety, Kona only runs terminal commands (tests,
builds, installs) inside folders you've allowed, and out of the box that's just
`~/KonaClaw`. If your code lives somewhere else, such as `~/Projects`:

1. Open **Settings → Permissions → Allowed folders**.
2. Add the folder. Adding a parent folder such as `~/Projects` covers every project inside
   it. It applies right away.

If you skip this, Kona can still read and edit files there, but a yellow banner warns that
terminal commands and **Check** will be refused.

**To start a coding session:**

1. Open the **Code** tab.
2. Under **Open a project**, type the folder's path or click **Browse…**, then click
   **Open**. Pick the project's top folder. KonaClaw uses git to track changes, so if the
   folder isn't a git repository yet, it shows **Not a git repo — Initialize?**. Click
   **Initialize** to set one up.
3. Type what you want in the message box. Type `@` to point Kona at a specific file.

Things to try:

- "Explain how this project is organized."
- "Why does `npm test` fail? Fix it."
- "Add a dark-mode switch to the settings page."
- "Write a Python script that renames the photos in this folder by date."

**What you'll see while Kona works.** The panel above the message box shows what Kona is
doing right now, such as editing a file or running a command. On the right, **Changes**
lists every file Kona has touched; click one to see exactly what changed. The **Files**
list shows the whole project; click a file to read it. Files ending in `.py`, `.js`, `.mjs` or
`.sh` get a **▶** button to run them, and `.html` files get a **Preview**. Output appears in
the run panel at the bottom.

**The buttons at the top of a session:**

| Button | What it does |
|---|---|
| Model | Pick the model for this session. Qwen4 is the best coder in the catalog if your Mac has room for it. |
| Thinking | Appears for models that can think. Higher is more careful on tricky bugs, but slower. |
| **Plan first** | When on, Kona reads the project and proposes a plan without changing anything. Click **Approve plan** to let it carry the plan out. Good for bigger changes. |
| **Auto-approve** | When off, Kona asks before running terminal commands that could change things, such as installs. Turn it on to let Kona work without stopping, for example while you step away. It applies to this session only. |

**Checking and undoing work.** In the **Changes** panel:

- **Check** runs your project's tests. The first time, it asks for the test command, such
  as `npm test` or `pytest`; click **✎** to change it later. The result shows next to the
  button, and Kona sees it too.
- **Undo last turn** puts back every file Kona edited in its last reply. It doesn't undo
  terminal commands.
- **Revert** (or **Delete**, for a file Kona created) undoes one file. **Revert all**
  undoes everything in the session. Both ask first, and neither can be undone.
- **Commit…** drafts a message asking Kona to save the session's changes as a git commit.
  Kona commits only the files it changed in this session.

**Tips:**

- **Give Kona standing instructions.** Put a file named `KONA.md` in the project's top
  folder with notes such as "Use TypeScript" or "Run `make test` to test". Kona reads it at
  the start of every session. (`AGENTS.md` and `CLAUDE.md` work too.)
- **Docs lookup.** Kona can search the web for library documentation while coding. To turn
  that off, open **Settings → Features → Docs lookup in Code sessions**.
- **Build a skill with Kona.** Open your skills folder, `~/KonaClaw/skills`, as the
  project (click **Initialize** if asked). The session starts with **Plan first** on, so
  describe the skill you want, read the plan, and click **Approve plan**. The new skill
  appears in the **Skills** tab.
- **Leaving a session** doesn't lose anything. Click the back arrow to see your recent
  sessions and pick one up later. The **✕** next to a session deletes its chat history and
  change tracking; your files stay as they are.

### Connectors

**Email and your calendar don't need a connector.** Kona reads email through the Mail app
on your Mac and uses Apple Calendar directly. See
[Email](#email-through-apple-mail).

The **Connectors** tab lists a few services down the left side. These are the ones worth
setting up:

- **Telegram**, to chat with Kona from your phone. See
  [Telegram](#telegram-chat-with-kona-from-your-phone).
- **Anthropic** (Claude) and **Gemini**, with your own API key. See
  [Use Claude or Gemini](#use-claude-or-gemini-your-own-api-key).

You can **ignore the others**:

- **Gmail** and **Calendar** sign in to Google directly. That needs Google developer
  credentials that this version of KonaClaw doesn't include, so **Connect with Google**
  won't work. You don't need it: email goes through the Mail app, and the calendar is
  Apple Calendar.
- **Imessage** isn't part of this version yet.
- **Zapier** is only for people who already have a Zapier account and its API key.
- **Openrouter**, if it appears in the list, has no settings in this version.

The **Chrome extension** isn't in the Connectors tab. It's set up from the installer; see
[Chrome extension](#chrome-extension).

### Settings

**Settings** is split into sections down the left side:

| Section | What's in it |
|---|---|
| **Models & Vision** | The vision model, the default thinking level, and the models used for background work. |
| **Features** | On/off switches for memory, conversation summaries, web access, subagents, workflows, triggers, the Apple Reminders mirror and more. Also your name, the daily brief, and the Chrome extension settings. |
| **Learn** | The Learn tab's weekly check and the news feeds it reads. |
| **Backend** | The AI engine's connection. |
| **Power** | **Low power mode**: Off, On (always), or Auto (on battery). |
| **Appearance** | Theme, colour palette, your email app, and which tabs to show. |
| **Permissions** | Which folders Kona may read, where it saves the files it makes, and which tools ask for your approval first. |
| **Connections** | The status of your connected services (change them in the **Connectors** tab). |

**Safe to change any time:** Appearance, Power, your name, the daily brief weather
location, and the feature switches. Each setting has a short explanation under it.

**Leave alone unless you know why:** the **Backend** section, and **Terminal exec** and
**Sandbox** in Features. Changing the backend can stop Kona from answering, and terminal
commands let Kona run programs on your Mac.

**Some changes need a restart.** When one does, a banner at the top of Settings says
"relaunch KonaClaw to apply". Quit KonaClaw (<kbd>⌘</kbd> + <kbd>Q</kbd>) and open it
again. Settings that say "Applies immediately" or "no relaunch" work right away.

---

## What's included

**Turned on from the start**

- Chat with Kona, with memory of what matters to you and summaries of past conversations.
- Web search and page reading.
- File and image attachments in chat, read by the vision model.
- **Notebooks**: add documents and ask questions about them.
- **Subagents**, small specialists Kona can hand work to: web researcher, fact-checkers
  (one for the web, one for notebooks), news digests (top stories, business, politics,
  tech, world), YouTube summarizer, coder, deep reasoner, email drafter, scheduler,
  calendar brief and inbox brief.
- **Workflows**: a morning brief and a topic brief.
- **Skills**: creative (ideas, slide decks, documents, PDF reports, spreadsheets),
  graphics, comparisons, Apple Notes, calendar scheduling, contacts, reminders,
  arXiv lookup, election info, adding events from a link, rewriting text,
  YouTube transcripts and CSV dashboards.
- **Apple apps**: Calendar, Reminders, Notes, Contacts and Mail.
- **Learn tab**: short lessons on how AI works and how to use it well.

**Optional**

- **Chrome extension**, so Kona can use your Chrome tabs on sites you allow.

**Off by default.** Turn these on in **Settings → Features** when you want them.

- **Terminal exec** and the **Sandbox** (running commands on your Mac).
- **Skill mining** (Kona drafting new skills from your finished tasks for you to approve).
- **Triggers**, which let Kona act on a schedule or when something happens.
- **Auto-approve new Code sessions**.

---

## Optional setup

Email is set up in the Mail app on your Mac. Telegram and Claude or Gemini are set up in
KonaClaw's **Connectors** tab. The Chrome extension is set up in Chrome. You don't need
Terminal for any of it, except to add the Chrome extension after installing.

### Email (through Apple Mail)

Kona reads email through the **Mail app** on your Mac.

1. Open **Mail** and add your account (Gmail, iCloud, Outlook or any other) under
   **Mail → Settings → Accounts**.
2. Let Mail finish syncing.
3. Ask Kona about your email. The first time, macOS asks whether KonaClaw may control Mail.
   Click **OK**.

Kona never asks for your email password, and there's nothing to set up in the Connectors
tab. **Apple Mail** is already chosen under **Settings → Appearance → Email**. Leave it
there: the **Gmail** choice next to it needs the Google sign-in that this version doesn't
include. (A Gmail account added to the Mail app works fine through **Apple Mail**.)

### Telegram (chat with Kona from your phone)

1. In Telegram, message **@BotFather**, send `/newbot` and follow the steps. BotFather
   gives you a **bot token**.
2. Find your Telegram **chat ID**, the number that identifies your chat with the bot. One
   way: message **@userinfobot** in Telegram; it replies with your ID.
3. In KonaClaw, open the **Connectors** tab and choose **Telegram**:
   - paste the token into **Bot token** and save it;
   - type your chat ID under **Allowed chat IDs** and click **Add**.

   When it's working, the panel shows "Updater polling api.telegram.org".
4. Send your bot a message from your phone. Kona answers only the chats in **Allowed chat
   IDs** and ignores everyone else.

In Telegram, send `/models` to see your models and `/model` to pick one for that chat.

Your token is stored encrypted in your Mac's keychain-protected secrets store.

### Use Claude or Gemini (your own API key)

Kona runs on the local model you installed. If you have your own **Claude (Anthropic)** or
**Gemini (Google)** API key, Kona can use those models instead:

1. In KonaClaw, open the **Connectors** tab, choose **Anthropic** or **Gemini**, paste your
   key and click **Save**. The key is stored encrypted on your Mac; it is never typed into
   Terminal or the installer.
2. Open the **Agents** tab. In the **Kona-AI** row, open the **Model** menu and pick a
   `claude-*` or `gemini-*` model. New messages now go to that model.
3. To keep a particular chat on your Mac, click the model button at the top of that chat
   and pick a model under **Downloaded**.

To go back to your local model everywhere, open the **Agents** tab and pick it again in
the **Model** menu (or click **Use for Kona** next to it in the **Models** tab).

Your local model stays installed either way. Kona's memory and conversation summaries
always run on your Mac, and you can switch back at any time, including when you're
offline. Conversations with a Claude or Gemini model are sent to that provider and billed
to your key (see [Privacy](#privacy)).

### Chrome extension

The KonaClaw extension lets Kona read and use your open Chrome tabs, with your own
logins, **only on the websites you enable**. When Kona works in your Chrome tabs, it asks
you first before clicking or typing: approve in KonaClaw. You can turn this off in
**Settings → Features → Ask before Kona clicks or types in Chrome**. Every action is listed
in the **Audit** tab. The built-in browser Kona normally uses doesn't ask.

**If you didn't say yes during install**, add it any time by running:

```bash
curl -fsSL https://raw.githubusercontent.com/dallals/kona-ai/main/install.sh | bash -s -- --chrome-extension
```

This copies the extension to `~/KonaClaw/chrome-extension` and opens that folder in
Finder. Then:

1. In Chrome, go to `chrome://extensions` and turn on **Developer mode** (top right).
2. Click **Load unpacked** and choose the `~/KonaClaw/chrome-extension` folder that Finder
   just opened.
3. In KonaClaw, open **Settings → Features** and copy the **Chrome extension token**. Then
   click the KonaClaw icon in Chrome's toolbar, paste the token and click **Save**.
4. On each website you want Kona to use, click the KonaClaw icon and choose **Enable**.

To make Chrome the browser Kona uses by default, set **Settings → Features → Default
browser** to **Chrome (extension)**. Otherwise Kona uses its own built-in browser,
**WebKit (built-in)**.

**After an update**, the installer refreshes the extension's folder and tells you so. In
Chrome, open `chrome://extensions` and click the reload icon on **KonaClaw**.

---

## Updating

When a new version is out, KonaClaw shows an **update banner**. Click **Update** and a
Terminal window runs the installer in update mode.

You can also update any time by running the install command again:

```bash
curl -fsSL https://raw.githubusercontent.com/dallals/kona-ai/main/install.sh | bash
```

An update:

- replaces the app and its built-in runtimes;
- **keeps** your chats, memory, notebooks, models, settings and any skills or agents you
  edited;
- may add **new** starter skills or settings that a release needs, without changing the
  ones you have;
- downloads a vision model if your KonaClaw doesn't have one yet;
- refreshes the Chrome extension's folder, if you set it up (then click reload on
  `chrome://extensions`);
- skips the model question unless you add `--pick-model`.

The AI engine is updated only together with KonaClaw releases, so the app and engine are
always a tested pair.

### Installer options

Add these after `bash -s --` at the end of the install command:

| Option | What it does |
|---|---|
| `--pick-model` | Choose a different chat model. |
| `--chrome-extension` | Set up the Chrome extension (also works on an installed KonaClaw). |
| `--update` | Update without asking any questions. |
| `--uninstall` | Remove KonaClaw (asks before deleting your data). |

---

## Uninstalling

```bash
curl -fsSL https://raw.githubusercontent.com/dallals/kona-ai/main/install.sh | bash -s -- --uninstall
```

This removes the app, then **asks** before deleting your `~/KonaClaw` folder. Models can
be large, so it offers to keep them in case you reinstall.

If you added the Chrome extension, remove it in Chrome too: go to `chrome://extensions`
and click **Remove** on KonaClaw.

---

## Where things live on your Mac

| Path | What it is |
|---|---|
| `~/Applications/KonaClaw.app` | The app. |
| `~/KonaClaw/` | Your data: chats, memory, notebooks, skills, subagents, workflows. |
| `~/KonaClaw/models/` | Downloaded AI models, including the memory and vision models. |
| `~/KonaClaw/skills/` | Skills, one folder per skill. |
| `~/KonaClaw/chrome-extension/` | The Chrome extension, if you set it up. |
| `~/.konaclaw.env` | Your settings file. Use **Settings** in the app rather than editing it. |
| `~/Library/Logs/KonaClaw/supervisor.log` | The app's log, useful when reporting a problem. |
| `~/Library/Caches/KonaClaw/` | Caches. Safe to delete while the app is closed. |

---

## Privacy

- **The AI runs on your Mac.** Your conversations, memory, documents and pictures are
  processed locally and stay on your Mac unless you choose a Claude or Gemini model; those
  conversations go to that provider. Memory and summaries always stay local.
- **What does use the internet:**
  - web searches and page reads you or Kona start;
  - Telegram messages, if you set Telegram up;
  - chats where you picked a Claude or Gemini model, which go to that provider;
  - the daily update check, which downloads a small version file and sends nothing about you;
  - installing, updating and downloading models.
- **The Chrome extension** talks only to KonaClaw on your own Mac, and only sees tabs on
  the sites you enable.
- **Secrets** such as your Telegram token and API keys are encrypted with a key kept in your login
  keychain.
- **No accounts, no analytics, no telemetry.**

---

## Troubleshooting

**The installer stopped with an error.**
Read the message, fix what it names (for example, free up disk space), then run the same
command again. It resumes where it can and never leaves a half-installed app behind.

**"This Mac isn't supported."**
KonaClaw needs Apple Silicon and macOS 26.2 or newer. Check **Apple menu → About This Mac**,
then update in **System Settings → General → Software Update**.

**The model download is taking a long time.**
Large models, especially Qwen4, are tens of gigabytes. Let it run. If it stops, run the
same command again; it picks up where it left off.

**The first reply is slow.**
The model is loading into memory. Replies come faster after the first one. If replies stay
slow, choose a smaller model with `--pick-model`.

**macOS asks for permissions again after an update.**
Expected. KonaClaw isn't distributed through the App Store, so macOS sometimes asks again
after the app is replaced. Click **Allow** again.

**Kona can't see my email, calendar or notes.**
Open **System Settings → Privacy & Security**, then check **Calendars**, **Reminders**,
**Contacts** and **Automation → KonaClaw**. For email, make sure the account is set up in
the Mail app.

**A setting didn't take effect.**
If Settings shows "relaunch KonaClaw to apply", quit KonaClaw and open it again.

**Something else is wrong.**
Quit KonaClaw, open it again, and try once more. If the problem stays, send the last part
of `~/Library/Logs/KonaClaw/supervisor.log` to whoever shared KonaClaw with you.

---

## FAQ

**Does it cost anything?**
No. KonaClaw is free for personal, noncommercial use (see [License](#license)).

**Does it need an internet connection to chat?**
Not with your local model: it runs on your Mac. Chats with a Claude or Gemini model need a
connection, and so do web search, Telegram and updates.

**Can Kona look at pictures?**
Yes. Attach a picture in chat and ask about it. The vision model reads it on your Mac.

**Can I use Claude or Gemini?**
Yes, with your own API key. Paste it into the **Connectors** tab, then choose a `claude-*`
or `gemini-*` model for Kona in the **Agents** tab (see
[Use Claude or Gemini](#use-claude-or-gemini-your-own-api-key)). Those chats are sent to
that provider and billed to your key. A local model stays installed for memory, summaries
and offline chats. Other cloud services, such as ChatGPT, are not supported.

**Will it slow down my Mac?**
The model uses memory and the GPU while Kona is thinking. The installer only offers models
that fit your Mac. Quit KonaClaw when you need all your memory for something else.

**What runs the models?**
[oMLX](https://github.com/jundot/omlx), an MLX-based engine for Apple Silicon. KonaClaw ships
a pinned version of it and updates it only together with KonaClaw releases.

**How can I check that my data stays on my Mac?**
KonaClaw and its AI engine accept connections only from your own Mac (`127.0.0.1`), so
other computers can't reach them. To see this, run the following in Terminal while
KonaClaw is open; both lines should show `127.0.0.1`:

```bash
lsof -nP -iTCP -sTCP:LISTEN | grep -E ':(8765|8901)'
```

To watch everything KonaClaw sends out, use a network monitor such as LuLu (free) or
Little Snitch. You'll see connections only to GitHub (install and updates), Hugging Face
(model downloads), the search service and the pages you or Kona read, and Anthropic,
Google or Telegram if you set those up.

**Is the source code available?**
No. The app is distributed compiled.

---

## License

KonaClaw is licensed under the
[PolyForm Noncommercial License 1.0.0](https://polyformproject.org/licenses/noncommercial/1.0.0).
You may use it for personal and other noncommercial purposes. See `LICENSE` in this
repository for the full terms.

Downloaded models carry their own licenses (for example Apache-2.0 for Qwen models and the
Gemma Terms of Use for Gemma models). Each model's license is on its download page.
