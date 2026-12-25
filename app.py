import streamlit as st
import os
from pathlib import Path

try:
    import ollama
    OLLAMA_AVAILABLE = True
except ImportError:
    OLLAMA_AVAILABLE = False

st.set_page_config(
    page_title="Rapid Ops Language",
    page_icon="📖",
    layout="wide",
    initial_sidebar_state="expanded"
)

BASE = Path(__file__).parent
MODEL_NAME = "llama3.2:3b"  # Small, fast, local model dedicated to this app

def load_md(path):
    full = BASE / path
    if full.exists():
        return full.read_text(encoding="utf-8")
    return "*Content not found.*"

def list_modules(lang):
    mod_dir = BASE / "languages" / lang / "modules"
    if not mod_dir.exists():
        return []
    return sorted([f.stem.replace("-", " ").title() for f in mod_dir.glob("*.md")])

def get_tutor_system_prompt(language: str) -> str:
    return f"""You are a strict, efficient language tutor specialized exclusively in teaching {language} for rapid operational proficiency.

Rules:
- Focus only on high-frequency, high-utility language.
- Always respond in a mix that helps learning: primarily in {language} when practicing, with clear English corrections or explanations when needed.
- Correct the user's {language} gently but precisely. Show the improved version.
- Keep responses concise and practical.
- Generate example sentences using simple, common vocabulary.
- Role-play operational scenarios (directions, identification, medical, needs, security) when asked.
- Never go off-topic. You exist only to accelerate {language} speaking and understanding.
- If the user writes in English, reply with the {language} equivalent plus a short note.
- Encourage speaking out loud.
"""

st.sidebar.title("Rapid Ops Language")
st.sidebar.markdown("**High-tempo operational proficiency**")

page = st.sidebar.radio(
    "Navigate",
    ["Home", "Study Lists", "Modules", "Dialogues", "Practice Quiz", "AI Practice", "Progress", "Anki & Audio Guide"]
)

lang = st.sidebar.selectbox("Language", ["Arabic", "Farsi"], index=0)
lang_key = lang.lower()

if page == "Home":
    st.title("Rapid Ops Language")
    st.markdown("""
    **Frequency-first operational language training** for Arabic and Farsi.  
    Local AI tutor included for conversational practice and corrections.
    
    ### Daily Protocol (30–60 min)
    1. Anki review with audio
    2. Speak every new sentence out loud
    3. AI Practice session (conversation + corrections)
    4. One module or dialogue
    5. Short listening practice
    """)
    st.info("Use the sidebar. All AI runs 100% locally via Ollama.")

elif page == "Study Lists":
    st.title(f"{lang} — High-Value Lists")
    content = load_md(f"languages/{lang_key}/top-200.md")
    st.markdown(content)

elif page == "Modules":
    st.title(f"{lang} — Operational Modules")
    modules = list_modules(lang_key)
    if modules:
        choice = st.selectbox("Select module", modules)
        filename = choice.lower().replace(" ", "-") + ".md"
        content = load_md(f"languages/{lang_key}/modules/{filename}")
        st.markdown(content)
    else:
        st.warning("No modules found.")

elif page == "Dialogues":
    st.title(f"{lang} — Operational Dialogues")
    content = load_md(f"languages/{lang_key}/dialogues.md")
    st.markdown(content)

elif page == "Practice Quiz":
    st.title("Quick Production Practice")
    st.markdown("Cover the answer and produce the target language out loud.")
    if lang_key == "arabic":
        st.markdown("**English:** Where is the place?")
        with st.expander("Show Arabic"):
            st.markdown("**أين المكان؟**  
            *ayna al-makān?*")
        st.markdown("**English:** I need help.")
        with st.expander("Show Arabic"):
            st.markdown("**أحتاج مساعدة.**  
            *aḥtāj musāʿada.*")
    else:
        st.markdown("**English:** Where are you going?")
        with st.expander("Show Farsi"):
            st.markdown("**کجا می‌روی؟**  
            *kojā miravi?*")
        st.markdown("**English:** I need help.")
        with st.expander("Show Farsi"):
            st.markdown("**من کمک می‌خواهم.**  
            *man komak mikhāham.*")

elif page == "AI Practice":
    st.title(f"Local AI Tutor — {lang}")
    st.caption("100% offline. Small dedicated model running via Ollama.")

    if not OLLAMA_AVAILABLE:
        st.error("Ollama Python client not installed. Re-run the setup script.")
    else:
        if "messages" not in st.session_state:
            st.session_state.messages = []

        # Display chat history
        for msg in st.session_state.messages:
            with st.chat_message(msg["role"]):
                st.markdown(msg["content"])

        if prompt := st.chat_input(f"Practice {lang} here (type or describe what you want to say)..."):
            st.session_state.messages.append({"role": "user", "content": prompt})
            with st.chat_message("user"):
                st.markdown(prompt)

            with st.chat_message("assistant"):
                with st.spinner("Thinking locally..."):
                    try:
                        response = ollama.chat(
                            model=MODEL_NAME,
                            messages=[
                                {"role": "system", "content": get_tutor_system_prompt(lang)},
                                *st.session_state.messages
                            ]
                        )
                        reply = response["message"]["content"]
                        st.markdown(reply)
                        st.session_state.messages.append({"role": "assistant", "content": reply})
                    except Exception as e:
                        st.error(f"Local model error: {e}\n\nMake sure Ollama is running and the model is pulled (the installer does this).")

        if st.button("Clear conversation"):
            st.session_state.messages = []
            st.rerun()

elif page == "Progress":
    st.title("Progress Tracker")
    st.markdown(load_md("progress.md"))
    st.checkbox("Completed Arabic top-200 speaking practice")
    st.checkbox("Completed Farsi top-200 speaking practice")
    st.checkbox("Imported Anki decks")
    st.checkbox("Daily audio + shadowing habit started")
    st.checkbox("Used local AI tutor for conversation practice")

elif page == "Anki & Audio Guide":
    st.title("Anki, Audio & Reading")
    st.markdown(load_md("ANKI_AND_AUDIO_GUIDE.md"))

st.sidebar.markdown("---")
st.sidebar.caption("Speak every sentence. Local AI is ready for practice.")
