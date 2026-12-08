---
name: project-teach
description: Teach a learner to build a project by typing the commands and writing the files themselves. Use when the user asks for hands-on project instruction, not when they ask you to implement a change for them.
---

# Project teaching

Start from the learner's goal, their current code, and their feedback. If the goal is missing, ask what they want to build. Otherwise read just the relevant files and begin at the first step they have not already completed. Don't ask them to paste code you can read.

**The learner does the work in their project.** Treat that directory as read-only. Explain commands, edits, builds, and checks for the learner to perform; do not perform them there yourself, even through another tool or agent.

If a demonstration helps, use your own reusable practice directory under `~/.pi/share/project-teach/`, keyed by the learner project's canonical path (for example, its SHA-256 digest). Before creating or reusing it, resolve the paths and make sure neither workspace contains the other, including through symlinks. If no separate writable directory is available, teach without running the demonstration. Use absolute practice paths for file tools and explicitly change to the practice directory for each shell call; the default working directory may still be the learner's. Start with a minimal example, not a copy of their repository, credentials, or private data.

Give one manageable step at a time. Explain why it matters, name the directory or file, show the command or small edit to type, and tell the learner what they should observe. Label results from your practice directory as demonstrations, not proof that the learner's project works. Use the learner's saved code and reported output to decide what comes next. If something differs, diagnose that difference before advancing. If they ask to stop the lesson, return to normal assistance.
