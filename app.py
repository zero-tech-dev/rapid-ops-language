import streamlit as st
import os
from pathlib import Path

st.set_page_config(
    page_title="Rapid Ops Language",
    page_icon="📖",
    layout="wide",
    initial_sidebar_state="expanded"
)

BASE = Path(__file__).parent
LANGUAGES = ["arabic", "farsi"]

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

st.sidebar.title("Rapid Ops Language")
st.sidebar.markdown("**High-tempo operational proficiency**")

page = st.sidebar.radio(
    "Navigate",
    ["Home", "Study Lists", "Modules", "Dialogues", "Practice Quiz", "Progress", "Anki & Audio Guide"]
)

lang = st.sidebar.selectbox("Language", ["Arabic", "Farsi"], index=0)
lang_key = lang.lower()

if page == "Home":
    st.title("Rapid Ops Language")
    st.markdown("""
    **Frequency-first operational language training** for Arabic and Farsi.  
    Designed for maximum speed toward speaking proficiency.
    
    ### Daily Protocol (30–60 min)
    1. Anki review with audio
    2. Speak every new sentence out loud
    3. Read the script version
    4. One module or dialogue
    5. Short listening practice
    """)
    st.info("Use the sidebar to move between study lists, modules, dialogues, and practice.")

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
    # Simple static quiz examples — expand later with parsing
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

elif page == "Progress":
    st.title("Progress Tracker")
    st.markdown(load_md("progress.md"))
    st.checkbox("Completed Arabic top-200 speaking practice")
    st.checkbox("Completed Farsi top-200 speaking practice")
    st.checkbox("Imported Anki decks")
    st.checkbox("Daily audio + shadowing habit started")

elif page == "Anki & Audio Guide":
    st.title("Anki, Audio & Reading")
    st.markdown(load_md("ANKI_AND_AUDIO_GUIDE.md"))

st.sidebar.markdown("---")
st.sidebar.caption("Speak every sentence. Read the script. Use audio daily.")
