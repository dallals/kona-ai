# KonaClaw

**A private AI assistant that runs entirely on your Mac.**

> **Coming soon.** The installer isn't published yet. The steps below describe how it
> will work when the first release is available.

KonaClaw puts an assistant called **Kona** on your Mac. Kona chats with you, searches the
web, reads your calendar, reminders, notes and mail, keeps a memory of what matters to you,
and runs small helpers (subagents) and multi-step workflows for you. The AI model runs
**locally on your Mac's chip**. Your conversations stay on your computer.

This repository holds the installer, release downloads and model catalog for KonaClaw.
The app is distributed in compiled form.

---

## Contents

- [What you need](#what-you-need)
- [Install](#install)
- [What the installer does](#what-the-installer-does)
- [Choosing a model](#choosing-a-model)
- [First launch](#first-launch)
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
| **macOS** | macOS 15 Sequoia or newer. |
| **Memory (RAM)** | 16 GB minimum. More memory lets you run larger, smarter models. |
| **Disk space** | About 4 GB for the app, plus the model you choose. The installer shows the total before it downloads anything. |
| **Internet** | Needed to install and update, and for web search. Chatting itself runs offline. |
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
4. Wait for the downloads to finish. KonaClaw opens on its own when it's ready.

That's the only time you need Terminal. After that you use KonaClaw like any other app.

> **Want to read the script first?** Download it with
> `curl -fsSL https://raw.githubusercontent.com/dallals/kona-ai/main/install.sh -o install.sh`, open it in any text
> editor, then run it with `bash install.sh`.

---

## What the installer does

The script does the following, in order. It stops with a plain-English message if
anything fails, and you can safely run it again.

1. **Checks your Mac.** It confirms Apple Silicon, macOS 15 or newer, your memory and your
   free disk space. It tells you the total download size up front.
2. **Downloads KonaClaw.** Every download is checked against a published SHA-256 checksum
   before it's used. The app goes into `~/Applications/KonaClaw.app`.
3. **Asks for your name and your model.** It downloads the model into `~/KonaClaw/models`
   and shows a progress bar. An interrupted download picks up where it left off.
4. **Sets up your KonaClaw folder.** It creates `~/KonaClaw` with a fresh assistant, the
   starter skills, subagents and workflows, and your settings file `~/.konaclaw.env`.
   It never overwrites files that are already there.
5. **Opens the app.** On first launch KonaClaw unpacks its built-in runtimes, which takes a
   minute, then opens to chat.

---

## Choosing a model

The installer reads how much memory your Mac has and **only lists models that fit**. Each
entry shows its download size, and one is marked **recommended** for your Mac.

- **"Optimized for KonaClaw"** models are tuned and tested for KonaClaw's engine. Pick one
  of these when it's offered.
- Other models in the list are standard community builds. They were also tested to load
  and to use Kona's tools on the bundled engine.
- Every install also downloads a small **embedding model**. Kona's memory and notebooks
  need it. Its size is already counted in the numbers you see.

As a rule of thumb, more memory means a bigger model, and a bigger model gives better
answers and handles longer tasks. You can switch models later:

```bash
curl -fsSL https://raw.githubusercontent.com/dallals/kona-ai/main/install.sh | bash -s -- --pick-model
```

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

## What's included

**Turned on from the start**

- Chat with Kona, with memory of what matters to you and summaries of past conversations.
- Web search and page reading.
- File and image attachments in chat.
- **Notebooks**: add documents and ask questions about them.
- **Subagents**, small specialists Kona can hand work to: web researcher, fact-checker,
  news digests (business, politics, tech, world), YouTube summarizer, coder,
  deep reasoner, email drafter, scheduler, calendar brief and inbox brief.
- **Workflows**: a morning brief and a topic brief.
- **Skills**: creative (ideas, slide decks, documents, PDF reports, spreadsheets),
  graphics, comparisons, Apple Notes, calendar scheduling, contacts, reminders,
  arXiv lookup, election info, adding events from a link, rewriting text,
  YouTube transcripts and CSV dashboards.
- **Apple apps**: Calendar, Reminders, Notes, Contacts and Mail.
- **Learn tab**: short lessons on how AI works and how to use it well.

**Off by default.** Turn these on in **Settings** when you want them.

- Terminal commands and the code sandbox.
- Automatic skill suggestions.
- Triggers and watchers, which let Kona act on a schedule or when something changes.
- Auto-approve in the Code tab.

---

## Optional setup

Everything below lives in **Settings** inside the app. You don't need Terminal for any of it.

### Email (through Apple Mail)

Kona reads email through the **Mail app** on your Mac.

1. Open **Mail** and add your account (Gmail, iCloud, Outlook or any other) under
   **Mail → Settings → Accounts**.
2. Let Mail finish syncing.
3. Ask Kona about your email. The first time, macOS asks whether KonaClaw may control Mail.
   Click **OK**.

Kona never asks for your email password.

### Telegram (chat with Kona from your phone)

1. In Telegram, message **@BotFather**, send `/newbot` and follow the steps. BotFather
   gives you a **bot token**.
2. In KonaClaw, open **Settings → Telegram** and paste the token.
3. Send your new bot any message from your phone to link your chat.

Your token is stored encrypted in your Mac's keychain-protected secrets store.

### Engine (advanced)

KonaClaw ships with a built-in, tested copy of its AI engine. In **Settings → Engine** you
can point KonaClaw at your own engine install instead. Untested engine versions may
misbehave. One click switches back to **Built-in (recommended)**.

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
- skips the model question unless you add `--pick-model`.

The AI engine is updated only together with KonaClaw releases, so the app and engine are
always a tested pair.

---

## Uninstalling

```bash
curl -fsSL https://raw.githubusercontent.com/dallals/kona-ai/main/install.sh | bash -s -- --uninstall
```

This removes the app, then **asks** before deleting your `~/KonaClaw` folder. Models can
be large, so it offers to keep them in case you reinstall.

---

## Where things live on your Mac

| Path | What it is |
|---|---|
| `~/Applications/KonaClaw.app` | The app. |
| `~/KonaClaw/` | Your data: chats, memory, notebooks, skills, subagents, workflows. |
| `~/KonaClaw/models/` | Downloaded AI models. |
| `~/.konaclaw.env` | Your settings file. Use **Settings** in the app rather than editing it. |
| `~/Library/Logs/KonaClaw/supervisor.log` | The app's log, useful when reporting a problem. |
| `~/Library/Caches/KonaClaw/` | Caches. Safe to delete while the app is closed. |

---

## Privacy

- **The AI runs on your Mac.** Your conversations, memory and documents are processed
  locally and are not sent to any cloud AI service.
- **What does use the internet:**
  - web searches and page reads you or Kona start;
  - Telegram messages, if you set Telegram up;
  - the daily update check, which downloads a small version file and sends nothing about you;
  - installing, updating and downloading models.
- **Secrets** such as your Telegram token are encrypted with a key kept in your login
  keychain.
- **No accounts, no analytics, no telemetry.**

---

## Troubleshooting

**The installer stopped with an error.**
Read the message, fix what it names (for example, free up disk space), then run the same
command again. It resumes where it can and never leaves a half-installed app behind.

**"This Mac isn't supported."**
KonaClaw needs Apple Silicon and macOS 15 or newer. Check **Apple menu → About This Mac**.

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

**Something else is wrong.**
Quit KonaClaw, open it again, and try once more. If the problem stays, send the last part
of `~/Library/Logs/KonaClaw/supervisor.log` to whoever shared KonaClaw with you.

---

## FAQ

**Does it cost anything?**
No. KonaClaw is free for personal, noncommercial use (see [License](#license)).

**Does it need an internet connection to chat?**
No. Chat runs on your Mac. Web search, Telegram and updates need a connection.

**Can I use a cloud model such as ChatGPT or Claude instead?**
Not in this version. KonaClaw is set up for local models.

**Will it slow down my Mac?**
The model uses memory and the GPU while Kona is thinking. The installer only offers models
that fit your Mac. Quit KonaClaw when you need all your memory for something else.

**Is the source code available?**
No. KonaClaw is distributed as a compiled app.

---

## License

KonaClaw is licensed under the
[PolyForm Noncommercial License 1.0.0](https://polyformproject.org/licenses/noncommercial/1.0.0).
You may use it for personal and other noncommercial purposes. See `LICENSE` in this
repository for the full terms. More at [konaclaw.ai](https://konaclaw.ai).

Downloaded models carry their own licenses (for example Apache-2.0 for Qwen models and the
Gemma Terms of Use for Gemma models). Each model's license is on its download page.
