# Rapid Ops Language

**Rapid foreign language acquisition using high-frequency vocabulary and operational techniques.**

Built for maximum speed toward speaking proficiency in Arabic and Farsi. Includes a fully local AI tutor.

## Single-Command Full Setup (Qubes OS or Linux)

Inside your target AppVM:

```bash
curl -fsSL https://raw.githubusercontent.com/zero-tech-dev/rapid-ops-language/main/install/setup_rapid_ops_language.sh -o setup.sh
chmod +x setup.sh
./setup.sh
```

This one command:
- Installs system dependencies
- Installs Ollama
- Pulls the small dedicated model (`llama3.2:3b`)
- Clones all materials
- Installs the UI + AI client
- Prepares Anki decks
- Creates launch commands

After the one-time model download, **everything runs 100% offline**.

## Launch

```bash
rapid-ops-ui
```

Open **http://localhost:8501**

## What You Get

- Minimalist local UI
- Arabic & Farsi high-value lists + operational modules
- Dialogues for production practice
- Anki decks
- **Local AI Tutor** (AI Practice page):
  - Conversational practice
  - Instant corrections
  - Role-play scenarios
  - Sentence generation
  - Runs entirely on your machine via Ollama
- Progress tracking
- Full audio + reading guidance

## Daily Protocol

1. Anki review
2. Speak sentences out loud
3. AI Practice session (conversation + corrections)
4. One module or dialogue
5. Short listening

**The AI is constrained to act only as a focused language tutor for rapid operational proficiency.**

---

**Ready.** Run the single command and start speaking.
