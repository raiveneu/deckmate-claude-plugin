# Deckmate for Claude Code

This plugin connects Claude Code to [Deckmate](https://deckmate.app), a presentation
app for the Mac. In Deckmate you mark up one or more slides (callouts, pen, a comment
per slide) and choose Send. Claude can read the slides, marks and speaker notes you
shared, revise a slide or its notes, and add slides. Deckmate saves each proposal
as a single edit you can undo.

Claude can also:

- review the slides you sent and return notes without changing anything (a review
  round), which Deckmate places in the slides' speaker notes when you choose;
- work on the whole deck after you choose Share Whole Deck, reading its outline and
  then the slides it needs, until you choose Stop Sharing;
- use files you attach to the feedback (text or images).

The connected Deckmate app lists the editing operations it supports. Where
available, Claude can group edits across slides, including inserting, moving,
duplicating and deleting slides. With Share Whole Deck, Claude can also update the
deck style and choose which slides to hide.

It works in Claude Code on the Mac where Deckmate runs: in the Terminal, in the Claude
desktop app's Code tab, and in Cowork running on that Mac. It does not work in a
claude.ai chat, which does not run a plugin's local tools.

## What you need

- [Deckmate 1.0 or later](https://deckmate.app/download/) installed and open on your Mac.
- In Deckmate, open **Settings → AI** and turn on **Claude Code connection**.
  From **Local AI**, choose **Connect Claude in the Claude App…** or **Connect Claude in Terminal…**.

After you connect, start a new Claude Code session. Deckmate asks before it shares
anything, and Claude sees only what you send.

## What this plugin runs

The plugin contains no server code of its own. It holds:

- `.mcp.json`: starts Deckmate's tool server through `scripts/deckmate-connect sdk`.
- `hooks/hooks.json`: before each Deckmate tool call, runs
  `scripts/deckmate-connect hook`, which checks that the call comes from the Claude
  session Deckmate connected.
- `skills/round`: guidance for Claude on working through one round of feedback.
- `scripts/deckmate-connect`: a short shell script. It reads one file that Deckmate
  writes when you connect
  (`~/Library/Application Support/Deckmate/claude-plugin/connection`) and starts the
  matching program inside the Deckmate app, using the copy of Node.js built into
  Deckmate. If Deckmate is not connected, it prints a message and stops.

The plugin downloads nothing, installs no packages and opens no network connection.
The tool server talks to the Deckmate app on the same Mac through private files.

## What is shared

Deckmate shares only the slides, notes, feedback, marks and attached files you choose
to send, or the whole deck while you share it with Share Whole Deck, after you
confirm. Claude Code passes that content to Claude as part of your conversation,
like any other tool result. Deckmate does not read your Claude conversation.

## Install

From a Terminal, with Claude Code installed:

```bash
claude plugin marketplace add raiveneu/deckmate-claude-plugin
claude plugin install deckmate@deckmate.app
```

After installing, connect from Deckmate and start a new Claude Code session in any folder.

### Install from a local checkout

If you already cloned the repository, add the marketplace from your checkout:

```bash
claude plugin marketplace add /path/to/deckmate-claude-plugin
claude plugin install deckmate@deckmate.app
```

## Example prompts

- "Pick up my Deckmate feedback and fix the slides I marked."
- "Review the slides I sent and give me notes, without changing them."
- After you choose **Share Whole Deck**: "Read the deck outline and tighten the story, starting with slide 4."

## Troubleshooting

- "Deckmate is not connected": open Deckmate, choose Connect Claude, then start
  a new Claude session.
- After you reconnect in Deckmate, start a new Claude session so the tools pick up
  the new connection.
- Deckmate connects to the first Claude session that uses its tools. To work from
  another session, choose Disconnect and then Connect in Deckmate, and use the new
  session.
- "This Deckmate plugin is older than your Deckmate app": update the plugin in Claude
  Code, then start a new session.

## License

MIT. See [LICENSE](LICENSE).
