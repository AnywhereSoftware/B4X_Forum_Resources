### jBrowserAutomation — browser automation for B4J by Maxcfgos
### 12/08/2026
[B4X Forum - B4J - Libraries](https://www.b4x.com/android/forum/threads/172769/)

I'm releasing jBrowserAutomation, a B4J library that drives Chrome, Edge or Chromium directly over the DevTools protocol.  
  
No Node, no Playwright install, no driver binaries, no extra processes to babysit. It finds the browser that is already on the machine, launches it, talks to it over a WebSocket, and gives you a Playwright-style API with B4X ResumableSub's — so Wait For works naturally and your code reads top to bottom.  
  
A small demo project is attached: a styled B4J window with a live log, a screenshot preview and one-button access to every main area of the library.  
  
**What it can do**  
  
Browser lifecycle  
Launch headed or headless, custom executable path, window size, proxy, download folder, persistent user profile, multiple browser contexts, multiple pages, popup handling, clean shutdown.  
  
Navigation  
Navigate / goto, reload, back, forward, wait for load states, wait for URL, set page content, wait for close.  
  
Locators  
CSS, text, test id, placeholder, label, role, title and alt-text locators; `First` / `Last` / `Nth`; filter by text or by child element; `And` / `Or` composition; frame locators.  
  
Interactions  
Click, double-click, right-click, fill, type, press keys, check / uncheck, select option, hover, focus, blur, drag & drop, tap, scroll into view, dispatch events.  
  
Reading the page  
Text, inner text, inner HTML, attributes, input values, count, bounding box, visibility, enabled / checked state, ARIA snapshot, accessibility tree.  
  
Waiting and assertions  
Wait for selector, function or navigation; auto-retrying expectations for text, value, attribute, class, id, CSS, role, count, visibility, URL and title; regex variants; `Or` / `And`; custom poll expectations; screenshot comparison; timeout per expectation.  
  
JavaScript  
Evaluate expressions and get typed results back, JS handles, element handles, inject init scripts, expose B4X subs so page JavaScript can call into your app.  
  
Network  
Capture requests and responses, route and mock traffic (fulfil, fail, continue), HAR recording and HAR replay, extra headers, offline mode, network conditions and basic auth.  
  
Dialogs and downloads  
Auto-handle or explicitly accept / dismiss alert, confirm and prompt; wait for downloads and save them where you want.  
  
Files and media  
Viewport, full-page and element screenshots; PDF export; screencast frames; add script and style tags.  
  
Storage and session  
Cookies, localStorage, sessionStorage, save and restore full storage state.  
  
Device emulation  
Viewport, device metrics, geolocation, permissions, media type and colour scheme.  
  
Observability  
Console messages, page errors, tracing, JS and CSS coverage, WebSocket frames, workers, request GC.  
  
Clock control  
Install a fake clock, fix or fast-forward time, pause and resume — handy for testing timers and animations.  
  
  
Questions, bug reports and feature requests are welcome in this thread. If something does not behave the way you expect, please post the smallest snippet that reproduces it — that is the fastest way to get it fixed.