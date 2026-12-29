"
CSS und JavaScript des Showcase, als Dateien ausgeliefert unter /files/HWShowcaseFiles/.
Aus der Methode #showcaseCss wird die Datei showcase.css, aus #showcaseJs showcase.js.
Beide Methoden enthalten bewusst nur ASCII und keine einfachen Anführungszeichen.
"
Class {
	#name : 'HWShowcaseFiles',
	#superclass : 'WAFileLibrary',
	#category : 'Seaside-Hotwire-Showcase',
	#package : 'Seaside-Hotwire-Showcase'
}

{ #category : 'uploaded' }
HWShowcaseFiles >> showcaseCss [

	^ '
:root { --bg:#0f1220; --card:#191e31; --line:#2b3150; --text:#e8eaf6; --muted:#9aa0bf;
        --accent:#6366f1; --accent2:#22d3ee; --ok:#34d399; --bad:#f87171; }
:root[data-theme="light"] { --bg:#f3f4fa; --card:#ffffff; --line:#dfe2ef; --text:#1c2033;
        --muted:#626883; }
* { box-sizing:border-box; }
body { margin:0; padding:24px; background:var(--bg); color:var(--text);
       font:15px/1.5 system-ui, "Segoe UI", sans-serif; }
h1 { margin:0; font-size:2.4rem; background:linear-gradient(90deg,var(--accent),var(--accent2));
     -webkit-background-clip:text; background-clip:text; color:transparent; }
h2 { margin:0; font-size:1.1rem; }
p { margin:4px 0 12px; }
.hero { display:flex; justify-content:space-between; align-items:center; gap:16px;
        flex-wrap:wrap; max-width:1200px; margin:0 auto 20px; }
.hero-tools { display:flex; gap:10px; align-items:center; }
.rendered, .muted { color:var(--muted); font-size:.85rem; }
.grid { display:grid; grid-template-columns:repeat(auto-fill,minmax(340px,1fr)); gap:18px;
        max-width:1200px; margin:0 auto; align-items:start; }
/* Ein Frame braucht eine eigene Flaeche, sonst erkennt Turbo bei loading=lazy nie,
   dass er sichtbar ist (also niemals display:contents). */
turbo-frame { display:block; min-width:0; }
turbo-frame:has(.card.wide) { grid-column:1 / -1; }
#hw-stimulus { display:grid; grid-template-columns:repeat(auto-fit,minmax(280px,1fr)); gap:18px; }
#hw-stimulus .mixer { margin-top:0; }
.card { background:var(--card); border:1px solid var(--line); border-radius:16px; padding:18px;
        box-shadow:0 8px 24px rgba(0,0,0,.18); min-width:0; }
.card.wide { grid-column:1 / -1; }
.card-head { display:flex; justify-content:space-between; gap:8px; align-items:center; }
.badge { font-size:.72rem; padding:3px 10px; border-radius:99px; border:1px solid var(--accent);
         color:var(--accent2); white-space:nowrap; }
.hint { color:var(--muted); font-size:.85rem; }
.pill { padding:5px 14px; border-radius:99px; border:1px solid var(--line); font-size:.85rem; }
.pill.online { border-color:var(--ok); color:var(--ok); }
.pill.offline { border-color:var(--bad); color:var(--bad); cursor:pointer; }
.row { display:flex; gap:8px; flex-wrap:wrap; margin-top:12px; }
.center { justify-content:center; text-align:center; }
.btn { background:transparent; color:var(--text); border:1px solid var(--line);
       border-radius:10px; padding:7px 14px; text-decoration:none; cursor:pointer;
       font:inherit; display:inline-block; }
.btn:hover { border-color:var(--accent); }
.btn:active { transform:scale(.96); }
.btn.primary { background:var(--accent); border-color:var(--accent); color:#fff; }
input[type="text"], textarea { background:var(--bg); color:var(--text); border:1px solid var(--line);
       border-radius:10px; padding:8px 10px; font:inherit; flex:1; min-width:0; width:100%; }
.row input[type="text"] { width:auto; }
.row input.short { flex:0 0 100px; }
.stats { display:grid; grid-template-columns:repeat(auto-fit,minmax(120px,1fr)); gap:10px; }
.stat { border:1px solid var(--line); border-radius:12px; padding:10px; }
.stat-label { color:var(--muted); font-size:.75rem; }
.stat-value { font-size:1.35rem; font-variant-numeric:tabular-nums; }
.spark { display:flex; align-items:flex-end; gap:2px; height:56px; margin-top:12px; }
.spark span { flex:1; background:linear-gradient(var(--accent2),var(--accent)); border-radius:2px; }
.poll-row { display:flex; align-items:center; gap:10px; margin:7px 0; }
.poll-label { width:60px; }
.poll-track { flex:1; height:14px; background:var(--bg); border-radius:99px; overflow:hidden; }
.poll-bar { height:100%; background:linear-gradient(90deg,var(--accent),var(--accent2));
            transition:width .6s ease; }
.poll-count { width:30px; text-align:right; font-variant-numeric:tabular-nums; }
ul.chat, ul.tasks { list-style:none; padding:0; margin:0; }
ul.chat { height:170px; overflow-y:auto; border:1px solid var(--line); border-radius:10px;
          padding:8px 10px; overflow-wrap:anywhere; }
ul.tasks li { display:flex; align-items:center; gap:10px; padding:7px 0;
              border-bottom:1px solid var(--line); animation:appear .35s ease; }
ul.tasks li.done .task-title { text-decoration:line-through; color:var(--muted); }
.task-title { flex:1; overflow-wrap:anywhere; }
.check, .del { text-decoration:none; color:var(--accent2); padding:0 6px; }
.del { color:var(--bad); }
ul.chat li { animation:appear .35s ease; }
@keyframes appear { from { opacity:0; transform:translateY(6px); } to { opacity:1; } }
.big { font-size:3.6rem; text-align:center; font-variant-numeric:tabular-nums; }
.tiles { display:grid; grid-template-columns:repeat(6,1fr); gap:8px; margin-bottom:12px; }
.tile { border-radius:10px; padding:10px 0; text-align:center; font-weight:700; color:#fff; }
.t0 { background:#6366f1; } .t1 { background:#0891b2; } .t2 { background:#059669; }
.t3 { background:#d97706; } .t4 { background:#db2777; }
.meter { height:6px; background:var(--bg); border-radius:99px; overflow:hidden; margin:6px 0; }
.meter div { height:100%; width:0; background:var(--accent2); transition:width .15s; }
.mixer { margin-top:12px; }
.mixer input { width:100%; accent-color:var(--accent); }
.swatch { height:44px; border-radius:10px; background:rgb(99,102,241); color:#fff;
          display:flex; align-items:center; justify-content:center; font-family:monospace; }
.skeleton { height:48px; border-radius:10px; margin-top:12px; background:var(--line);
            animation:pulse 1s ease-in-out infinite alternate; }
.skeleton.short { height:20px; width:40%; }
@keyframes pulse { from { opacity:.35; } to { opacity:1; } }
footer { max-width:1200px; margin:20px auto 0; color:var(--muted); font-size:.8rem; }
@media (max-width:420px) { body { padding:12px; } .grid { grid-template-columns:1fr; } }
'
]

{ #category : 'uploaded' }
HWShowcaseFiles >> showcaseJs [

	^ '
// Stimulus liegt als ES-Modul in der Seaside-Dateibibliothek.
import { Application, Controller } from "../WAStimulusFileLibrary/stimulus.js";

const root = document.documentElement;
root.dataset.theme = localStorage.getItem("hw-theme") || "dark";

// Hell/Dunkel umschalten und merken.
class Theme extends Controller {
  toggle() {
    root.dataset.theme = root.dataset.theme === "dark" ? "light" : "dark";
    localStorage.setItem("hw-theme", root.dataset.theme);
  }
}

// Zeigt, ob der WebSocket offen ist. Turbo verbindet nicht selbst neu,
// deshalb bietet die Anzeige nach einem Abbruch das Neuladen an.
class Connection extends Controller {
  connect() {
    this.reload = () => { if (this.offline) location.reload(); };
    this.element.addEventListener("click", this.reload);
    this.timer = setInterval(() => this.check(), 500);
  }
  disconnect() {
    clearInterval(this.timer);
    this.element.removeEventListener("click", this.reload);
  }
  check() {
    const source = document.querySelector("turbo-stream-source");
    const socket = source && source.streamSource;
    const state = socket ? socket.readyState : 3;
    this.offline = state > 1;
    this.element.textContent = state === 1 ? "live verbunden"
      : state === 0 ? "verbinde ..." : "getrennt - hier klicken";
    this.element.classList.toggle("online", state === 1);
    this.element.classList.toggle("offline", this.offline);
  }
}

// Leert die markierten Felder nach erfolgreichem Absenden.
class Reset extends Controller {
  static targets = ["field"];
  clear(event) {
    if (!event.detail.success) return;
    this.fieldTargets.forEach(field => field.value = "");
    this.fieldTargets[0].focus();
  }
}

// Haelt eine wachsende Liste am unteren Ende und begrenzt ihre Laenge.
class Autoscroll extends Controller {
  connect() {
    this.observer = new MutationObserver(() => this.bottom());
    this.observer.observe(this.element, { childList: true });
    this.bottom();
  }
  disconnect() { this.observer.disconnect(); }
  bottom() {
    while (this.element.children.length > 30) this.element.firstElementChild.remove();
    this.element.scrollTop = this.element.scrollHeight;
  }
}

class Charcount extends Controller {
  static targets = ["input", "output", "bar"];
  update() {
    const length = this.inputTarget.value.length;
    this.outputTarget.textContent = length + " / 140 Zeichen";
    this.barTarget.style.width = (length / 1.4) + "%";
  }
}

class Mixer extends Controller {
  static targets = ["red", "green", "blue", "swatch"];
  connect() { this.mix(); }
  mix() {
    const values = [this.redTarget, this.greenTarget, this.blueTarget].map(e => Number(e.value));
    const hex = "#" + values.map(v => v.toString(16).padStart(2, "0")).join("");
    this.swatchTarget.style.background = hex;
    this.swatchTarget.textContent = hex;
  }
}

const application = Application.start();
application.register("theme", Theme);
application.register("connection", Connection);
application.register("reset", Reset);
application.register("autoscroll", Autoscroll);
application.register("charcount", Charcount);
application.register("mixer", Mixer);
'
]
