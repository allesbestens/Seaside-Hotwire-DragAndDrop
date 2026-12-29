"
I serve the JavaScript and CSS for HWDDragAndDrop.

  dndControllerJs  ES module with two Stimulus controllers. It loads Stimulus from
                   WAStimulusFileLibrary and starts its own Stimulus application.
     hwd       (class DragAndDrop) dragging, highlighting, insertion mark while sorting,
               dropping, submitting the hidden form. Several drops are sent one after another.
     hwd-live  (class Live) creates the <turbo-stream-source>. The WebSocket address is built
               in the browser from the page address, so it also works behind a proxy and with
               TLS. If the connection is lost, the page reloads as soon as the server answers
               again (at most three times in a row).
  The module also reloads the page if ANY POST form receives something other than a Turbo
  Stream or a redirect (expired session, server error). Seaside then answers with status 200
  and the whole page, which Turbo would otherwise silently discard.

  dndCss           Look of the zones and the connection indicator. The colours can be changed
                   with the CSS variables --line, --accent, --ok and --bad.

I am added to a page by HWDDragAndDrop class>>updateRoot:. The files deliberately stay plain
ASCII without single quotes, so that they remain readable as Smalltalk literals.
"
Class {
	#name : 'HWDFileLibrary',
	#superclass : 'WAFileLibrary',
	#category : 'Seaside-Hotwire-DragAndDrop-Core',
	#package : 'Seaside-Hotwire-DragAndDrop-Core'
}

{ #category : 'accessing' }
HWDFileLibrary >> dndControllerJs [
	"The Stimulus controllers 'hwd' and 'hwd-live' as an ES module."

	^ '
// Seaside-Hotwire-DragAndDrop: Stimulus controllers "hwd" (drag and drop) and "hwd-live" (WebSocket).
import { Application, Controller } from "../WAStimulusFileLibrary/stimulus.js";

export class DragAndDrop extends Controller {
  static targets = ["form", "item", "zone", "before", "submit"];
  static values = { group: String };

  connect() {
    this.queue = [];
    this.busy = false;
    this.finished = this.finished.bind(this);
    this.formTarget.addEventListener("turbo:submit-end", this.finished);
  }
  disconnect() {
    this.formTarget.removeEventListener("turbo:submit-end", this.finished);
  }

  // One data type per group and kind: foreign text and files are not accepted.
  type(kind) { return ("application/x-hwd-" + this.groupValue + "." + kind).toLowerCase(); }
  accepts(event) { return event.dataTransfer.types.includes(this.type(event.params.accepts)); }

  start(event) {
    event.dataTransfer.setData(this.type(event.params.kind), String(event.params.item));
    event.dataTransfer.effectAllowed = "move";
    // If only the heading is draggable, the whole entry should still follow the pointer.
    const box = event.currentTarget.closest("[data-hwd-sort-key]");
    if (box && box !== event.currentTarget) event.dataTransfer.setDragImage(box, 20, 15);
    event.currentTarget.classList.add("hwd-dragging");
  }
  end(event) {
    event.currentTarget.classList.remove("hwd-dragging");
    this.element.querySelectorAll(".hwd-over").forEach(z => z.classList.remove("hwd-over"));
    this.unmark();
  }
  over(event) {
    if (!this.accepts(event)) return;
    event.preventDefault();
    event.stopPropagation();
    event.currentTarget.classList.add("hwd-over");
    this.mark(event);
  }
  leave(event) {
    // Moving onto a child element is not leaving.
    if (event.currentTarget.contains(event.relatedTarget)) return;
    event.currentTarget.classList.remove("hwd-over");
    this.unmark();
  }
  drop(event) {
    if (!this.accepts(event)) return;
    event.preventDefault();
    event.stopPropagation();
    event.currentTarget.classList.remove("hwd-over");
    this.unmark();
    const next = this.following(event);
    this.queue.push([event.dataTransfer.getData(this.type(event.params.accepts)),
                     String(event.params.zone),
                     next ? next.dataset.hwdSortKey : ""]);
    this.next();
  }

  // Entries of the matching kind in a sortable zone, otherwise empty.
  entries(event) {
    if (!event.params.layout) return [];
    return [...event.currentTarget.querySelectorAll("[data-hwd-sort-key]")]
      .filter(entry => entry.dataset.hwdSortKind === event.params.accepts);
  }
  // Are the entries side by side? A grid with a single column (narrow window)
  // behaves like a list.
  sideBySide(event) {
    if (event.params.layout !== "grid") return false;
    const entries = this.entries(event);
    return new Set(entries.map(entry => Math.round(entry.getBoundingClientRect().top))).size < entries.length;
  }
  // The entry the element would be dropped before; none means: at the end.
  following(event) {
    const grid = this.sideBySide(event);
    return this.entries(event).find(entry => {
      const box = entry.getBoundingClientRect();
      if (!grid) return event.clientY < box.top + box.height / 2;
      return event.clientY < box.top
        || (event.clientY <= box.bottom && event.clientX < box.left + box.width / 2);
    });
  }
  // Show the insertion point.
  mark(event) {
    this.unmark();
    const entries = this.entries(event);
    if (entries.length === 0) return;
    const next = this.following(event);
    const target = next || entries[entries.length - 1];
    target.classList.add(next ? "hwd-before" : "hwd-after");
    target.classList.toggle("hwd-side", this.sideBySide(event));
  }
  unmark() {
    this.element.querySelectorAll(".hwd-before, .hwd-after")
      .forEach(entry => entry.classList.remove("hwd-before", "hwd-after", "hwd-side"));
  }

  // Send one at a time: otherwise Turbo cancels a submission in flight.
  next() {
    if (this.busy || this.queue.length === 0) return;
    const [item, zone, before] = this.queue.shift();
    this.itemTarget.value = item;
    this.zoneTarget.value = zone;
    this.beforeTarget.value = before;
    this.busy = true;
    this.formTarget.requestSubmit(this.submitTarget);
  }
  finished(event) {
    this.busy = false;
    // Failed (server unreachable): discard the pending drops.
    if (!event.detail.success) { this.queue = []; return; }
    this.next();
  }
}

export class Live extends Controller {
  static targets = ["label"];
  static values = { path: String };

  connect() {
    // Build the address from the page address: correct host, port and ws/wss.
    const url = new URL(this.pathValue, location.href);
    url.protocol = location.protocol === "https:" ? "wss:" : "ws:";
    this.source = document.createElement("turbo-stream-source");
    this.source.setAttribute("src", url.href);
    this.element.appendChild(this.source);
    this.reload = () => { if (this.lost) location.reload(); };
    this.element.addEventListener("click", this.reload);
    this.timer = setInterval(() => this.check(), 1000);
  }
  disconnect() {
    clearInterval(this.timer);
    this.element.removeEventListener("click", this.reload);
    if (this.source) this.source.remove();
  }

  check() {
    const socket = this.source.streamSource;
    const state = socket ? socket.readyState : 0;
    this.lost = state > 1;
    this.element.classList.toggle("online", state === 1);
    this.element.classList.toggle("offline", this.lost);
    this.labelTarget.textContent = state === 1 ? "live"
      : state === 0 ? "connecting ..." : "disconnected - click to reload";
    if (state === 1) sessionStorage.removeItem("hwd-reloads");
    if (this.lost) this.recover();
  }

  // Reload the page once the server answers again (at most three times in a row).
  async recover() {
    const reloads = Number(sessionStorage.getItem("hwd-reloads") || 0);
    if (this.probing || reloads >= 3) return;
    this.probing = true;
    try {
      const answer = await fetch(import.meta.url, { cache: "no-store" });
      if (answer.ok) {
        sessionStorage.setItem("hwd-reloads", reloads + 1);
        location.reload();
      }
    } catch (error) {
      // Server still unreachable: try again on the next tick.
    } finally {
      this.probing = false;
    }
  }
}

// A POST answered without a redirect and without a Turbo Stream means that the session
// has expired or the server failed. Reloading the page is the only remedy then.
document.addEventListener("turbo:before-fetch-response", event => {
  const form = event.target;
  if (!(form instanceof HTMLFormElement) || form.method !== "post") return;
  const response = event.detail.fetchResponse;
  if (response.redirected || (response.contentType || "").includes("turbo-stream")) return;
  event.preventDefault();
  location.reload();
});

const application = Application.start();
application.register("hwd", DragAndDrop);
application.register("hwd-live", Live);
'
]

{ #category : 'accessing' }
HWDFileLibrary >> dndCss [
	"Basic look of drop zones and connection indicator."

	^ '
.hwd-item { cursor:grab; user-select:none; }
.hwd-item:active { cursor:grabbing; }
.hwd-dragging { opacity:.4; }
.hwd-before { box-shadow:0 -3px 0 0 var(--accent, #6366f1); }
.hwd-after { box-shadow:0 3px 0 0 var(--accent, #6366f1); }
.hwd-before.hwd-side { box-shadow:-5px 0 0 0 var(--accent, #6366f1); }
.hwd-after.hwd-side { box-shadow:5px 0 0 0 var(--accent, #6366f1); }
.hwd-zone { border:2px dashed var(--line, #ccd); transition:background .15s, border-color .15s; }
.hwd-zone.hwd-over { border-color:var(--accent, #6366f1); background:rgba(99,102,241,.18); }
.hwd-live { display:inline-block; padding:5px 14px; border-radius:99px; font-size:.85rem;
            border:1px solid var(--line, #ccd); }
.hwd-live.online { border-color:var(--ok, #059669); color:var(--ok, #059669); }
.hwd-live.offline { border-color:var(--bad, #dc2626); color:var(--bad, #dc2626); cursor:pointer; }
'
]
