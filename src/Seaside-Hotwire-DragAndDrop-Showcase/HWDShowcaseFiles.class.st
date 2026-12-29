"
Ich liefere Aussehen und Zusatz-JavaScript der Demo HWDShowcase aus. Das Drag and Drop selbst
steckt in HWDFileLibrary (Package Core).

  showcaseCss  Layout der Karten, heller und dunkler Modus
  showcaseJs   Stimulus-Controller theme (Hell/Dunkel) und reset (Eingabefeld leeren)
"
Class {
	#name : 'HWDShowcaseFiles',
	#superclass : 'WAFileLibrary',
	#category : 'Seaside-Hotwire-DragAndDrop-Showcase',
	#package : 'Seaside-Hotwire-DragAndDrop-Showcase'
}

{ #category : 'accessing' }
HWDShowcaseFiles >> showcaseCss [
	"Stylesheet der Demo."

	^ '
:root { --bg:#0f1220; --card:#191e31; --line:#2b3150; --text:#e8eaf6; --muted:#9aa0bf;
        --accent:#6366f1; --accent2:#22d3ee; --ok:#34d399; --bad:#f87171; }
:root[data-theme="light"] { --bg:#f3f4fa; --card:#ffffff; --line:#c9cde0; --text:#1c2033; --muted:#565c78;
        --accent2:#0e7490; --ok:#047857; --bad:#b91c1c; }
* { box-sizing:border-box; }
body { margin:0; padding:16px 20px; background:var(--bg); color:var(--text);
       font:14px/1.4 system-ui, "Segoe UI", sans-serif; }
h1 { margin:0; font-size:1.7rem; color:var(--accent2); }
h2 { margin:0; font-size:1.05rem; }
h3 { margin:0 0 6px; font-size:.9rem; color:var(--muted); }
p { margin:2px 0 6px; }
.hero { display:flex; justify-content:space-between; align-items:center; gap:12px; flex-wrap:wrap;
        max-width:1100px; margin:0 auto 12px; }
.hero-tools { display:flex; gap:10px; align-items:center; }
.grid { display:grid; gap:12px; max-width:1100px; margin:0 auto; }
.card { background:var(--card); border:1px solid var(--line); border-radius:14px; padding:14px; min-width:0; }
.card-head { display:flex; justify-content:space-between; gap:8px; align-items:center; }
.badge { font-size:.72rem; padding:2px 10px; border-radius:99px; border:1px solid var(--accent); color:var(--accent2); }
.hint, .muted { color:var(--muted); font-size:.82rem; }
ul { list-style:none; margin:0; padding:0; }
li.hwd-item { border:1px solid var(--line); border-radius:8px; padding:4px 10px; margin:4px 0;
              background:var(--bg); overflow-wrap:anywhere; }
.tracks li { display:flex; justify-content:space-between; gap:8px; }
.music { display:grid; grid-template-columns:minmax(220px,1fr) 2fr; gap:16px; }
.playlists { display:grid; grid-template-columns:repeat(auto-fill,minmax(190px,1fr)); gap:10px; }
.playlist, .column { border-radius:10px; padding:8px; min-height:90px; }
.zone-title { display:flex; justify-content:space-between; gap:8px; font-weight:600; overflow-wrap:anywhere; }
.count { color:var(--muted); }
.trash { margin-top:10px; border-radius:10px; padding:12px; text-align:center; color:var(--muted); }
.board { display:grid; grid-template-columns:repeat(3,1fr); gap:10px; }
.flash { min-height:1.4em; margin-top:8px; color:var(--ok); }
.row { display:flex; gap:8px; margin-top:6px; }
.row input { flex:1; min-width:0; background:var(--bg); color:var(--text); border:1px solid var(--line);
             border-radius:8px; padding:6px 10px; font:inherit; }
.btn { background:transparent; color:var(--text); border:1px solid var(--line); border-radius:8px;
       padding:6px 14px; cursor:pointer; font:inherit; }
.btn.primary { background:var(--accent); border-color:var(--accent); color:#fff; }
.log { columns:2; color:var(--muted); font-size:.82rem; }
footer { max-width:1100px; margin:12px auto 0; color:var(--muted); font-size:.75rem; }
@media (max-width:700px) { .music, .board { grid-template-columns:1fr; } .log { columns:1; } }
'
]

{ #category : 'accessing' }
HWDShowcaseFiles >> showcaseJs [
	"ES-Modul der Demo."

	^ '
import { Application, Controller } from "../WAStimulusFileLibrary/stimulus.js";

const root = document.documentElement;
root.dataset.theme = localStorage.getItem("hwd-theme") || "dark";

class Theme extends Controller {
  toggle() {
    root.dataset.theme = root.dataset.theme === "dark" ? "light" : "dark";
    localStorage.setItem("hwd-theme", root.dataset.theme);
  }
}

// Leert die markierten Felder nach erfolgreichem Absenden.
class Reset extends Controller {
  static targets = ["field"];
  clear(event) {
    if (!event.detail.success) return;
    this.fieldTargets.forEach(field => field.value = "");
  }
}

const application = Application.start();
application.register("theme", Theme);
application.register("reset", Reset);
'
]
