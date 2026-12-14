# chat-kit

A chat for a web app, as a chatting site has it: a button that opens a panel over the page, a panel that fits above a phone's keyboard and holds the page still behind it, a box that grows as a question is typed and sends on Enter where there is a keyboard, answers in Markdown, and the screen read in the app's own words so an answer can name a control and mark it on the page ("Show me").

It draws and reads; it does not talk to a model. The conversation (what is sent where, what is kept, the tools) is the app's own, on its own server.

It imports nothing but React, and names no app that uses it (`src/__tests__/boundary.test.ts`).

## What is in it

| Part | What it does |
|---|---|
| `ChatButton` | Opens the chat. A pill with its word on a wide screen; on a phone a round button the person can drag to the side where it covers nothing, kept on the device. It steps aside while the page is read downwards, while a field is written in, and while the page asks something in an alert dialog (`useSteppedAside`). |
| `ChatFrame`, `useChatFrame` | The panel: a card at the right on a wide screen, the whole visible screen on a phone, sliding in and out. With a phone's keyboard up the panel is the height of what can still be seen, and only what is marked `data-chat-scroll` and the text box scroll in it. |
| `askBox`, `askText`, `useGrowingBox`, `sendsOn`, `SendButton`, `Thinking` | The box a question is typed in, the arrow that sends and the square that stops an answer, and the dots while one is coming. |
| `UserBubble`, `OtherMessage`, `WriteBox` | What the person asked; what another person wrote, with the app's mark beside their name; the box to write to a person. |
| `Markdown` | Paragraphs, lists, bold, italic, code, and the app's citations (`[D1]`) as whatever the app draws for them. Elements, never HTML: a tag in an answer stays text. |
| `@omn-edge/chat-kit/screen` | No framework. The screen's headings and controls, top to bottom, in the app's own strings only (`appWords`, `readControls`, `describeControls`), to tell a model what is on the screen; the controls an answer quotes (`quotedWords`) and the one to show (`findControl`, `showControl`). |
| `ShowMe` | Under an answer, a "Show me “…”" button for each control it quotes that is on the screen now; pressed, the control is scrolled to and marked. A control that deletes is offered only when the question was about deleting. |
| `lockPage` | Holds the page still behind something that covers it. |

## Using it

Install it from a release (`npm install https://github.com/OMN-Edge/chat-kit/releases/download/v<version>/omn-edge-chat-kit-<version>.tgz`; "Releasing") (React 18 or later is a peer dependency). Load its stylesheet before the app's own, and give it the app's settings once, around the app:

```tsx
import '@omn-edge/chat-kit/style.css';   // before the app's own styles
import './app.css';
import { ChatKit, ChatButton, ChatFrame, useChatFrame, askBox, askText, SendButton } from '@omn-edge/chat-kit';

<ChatKit words={t} mark={<Logo />} storageKey="myapp.chat-button" bubbleHome={path => (path === '/pricing' ? { side: 'left', bottom: 96 } : { side: 'right', bottom: 96 })}>
  <App />
</ChatKit>
```

Every setting has a default, so `<ChatKit>` can be left out: the words are then English and the button carries a star.

| Setting | What it is |
|---|---|
| `words(english, values)` | The chat's own few words ("Ask", "Send", "Stop", "Show me “{control}”") in the app's language: the app's translation function, called with the English text. |
| `mark` | Drawn beside another person's name in a conversation between people. |
| `buttonIcon` | Drawn in the round button. |
| `storageKey` | Where the place a person dragged the button to is kept (localStorage). |
| `bubbleHome(pathname)` | Where the button rests on a page until it is moved. |

## Look

Every colour, size and shadow is a CSS variable. Set the ones you want on `:root` after `style.css`, and again under your dark theme's selector:

```css
:root { --ck-accent: #0f766e; --ck-accent-soft: #ecfdf5; --ck-radius: 1rem; --ck-panel-top: 4rem; }
[data-theme='dark'] { --ck-accent: #5eead4; --ck-surface: #1f2937; --ck-text: #f3f4f6; }
```

`--ck-font`, `--ck-text`, `--ck-text-muted`, `--ck-button-text`, `--ck-surface`, `--ck-surface-muted`, `--ck-button-bg`, `--ck-hover`, `--ck-border`, `--ck-accent`, `--ck-accent-hover`, `--ck-on-accent`, `--ck-accent-soft`, `--ck-accent-soft-hover`, `--ck-accent-line`, `--ck-focus-line`, `--ck-accent-ring`, `--ck-accent-text`, `--ck-stop`, `--ck-stop-hover`, `--ck-on-stop`, `--ck-dot`, `--ck-disabled`, `--ck-disabled-text`, `--ck-radius`, `--ck-panel-width`, `--ck-panel-top`, `--ck-panel-shadow`, `--ck-button-shadow`, `--ck-button-shadow-hover`, `--ck-highlight`, `--ck-highlight-halo`, `--ck-highlight-fade`, `--ck-z`, `--ck-motion`.

Each part is one class (`ck-panel`, `ck-button`, `ck-ask`, `ck-send`, `ck-user`, `ck-md`, …). A part that takes `className` adds yours to it, and since `style.css` is loaded first, your class wins where the two disagree. For a different layout (a side panel instead of a button), use the parts on their own: the frame's hook, the box and the answers keep their behaviour in any arrangement. The phone width is 640 pixels, in `style.css` and `PHONE` alike.

## Fitting it into an app

What an app has to settle when it puts the panel in, found while fitting it into a server-rendered app with its own stylesheet and no client framework. Each item is something that went wrong there before it was settled.

**Where the panel sits on a wide screen.** It is a card at the right, from `--ck-panel-top` down to the foot of the window. Start it under the app's own bar, so the bar's menus stay in reach: pass `top` to `ChatFrame` (a CSS length). A bar that stays at the top needs a fixed length; a bar that scrolls away with the page needs the length measured, the bar's foot while it is in view and a small gap once it has gone:

```tsx
function useUnderBar(selector = 'header'): string {
  const [top, setTop] = useState(12);
  useEffect(() => {
    const bar = document.querySelector(selector);
    const place = () => setTop(Math.max(12, Math.round((bar?.getBoundingClientRect().bottom ?? 0) + 12)));
    place();
    addEventListener('scroll', place, { passive: true });
    addEventListener('resize', place);
    return () => { removeEventListener('scroll', place); removeEventListener('resize', place); };
  }, [selector]);
  return `${top}px`;
}
// <ChatFrame frame={frame} top={useUnderBar()} …>
```

A panel the full height of the window, over the bar, covers the app's own menus; don't.

**Room for it.** Over the page, the card hides the right of it, and "Show me" can mark a control under the card, where nobody sees it. While it is open on a wide screen, give the page's content a right margin of the panel's width and a gap, and leave the bar the whole width. Keep the content's left edge where it was, in line with the bar, or the page jumps sideways when the panel opens. With CSS alone:

```css
@media (min-width: 900px) {
  body:has(.ck-panel) main { max-width: none; margin-right: calc(var(--ck-panel-width) + 1.5rem); margin-left: max(0px, calc((100vw - 1040px) / 2)); }
}
```

(1040px being the app's own content width.) Below the width where the content still fits beside the panel, let `ShowMe`'s `onLeave` close the panel, so the mark is seen; its answer says whether it did.

**The app's own element styles.** An app that styles `button` itself (a minimum height, padding, a hover colour or opacity) styles the panel's buttons too, and an element rule with a state (`button:hover`) beats a part's class. Seen: the send arrow squeezed out of its circle by the app's horizontal padding, so the circle looked empty, and "Show me" turning white on grey on hover. Undo them inside the chat's element:

```css
#chat button { min-height: 0; font-size: inherit; gap: 0; }
#chat button:hover { opacity: 1; }
#chat :is(.ck-send, .ck-stop) { padding: 0; }
#chat :is(.ck-button, .ck-icon-button, .ck-show-me-button):hover { color: var(--ck-text); }
#chat .ck-send:hover { color: var(--ck-on-accent); }
```

**When `style.css` comes after the app's stylesheet.** A page whose head the app cannot change for one part (the chat's stylesheet linked beside its element, in the body) loads `style.css` last, so its `:root` variables win over the app's. Set the variables on the element the chat is drawn in instead: they are inherited by every part, and an id is more specific than `:root`. The mark "Show me" leaves is on the page's own control, outside that element, so its `--ck-highlight…` stay `:root`'s.

**Effects that return nothing.** An effect's arrow that returns a call's value hands it to React as a clean-up: `useEffect(() => end.current?.scrollIntoView(), …)` crashes in Chrome, whose scrolling calls now return a promise ("n is not a function" in a minified build, "useEffect must not return anything besides a function" in a development one). Write effects with braces.

**A page without a framework, under a strict policy.** The panel needs one script: bundle the app's panel, React and this package into one file served from the app's own origin, and allow `script-src 'self'` on the pages that carry it and on no other. With React and the package minified, the script is about 52 kB compressed, and `style.css` 2.5 kB.

**The app's words, for the screen.** `appWords` wants every string the screens say, in the reader's language. An app whose strings live in tables on the server can send them as a list (made when first asked for, not as the modules load: a list built from tables that import it is empty, or fails, in the order the server loads them) and build the `AppWords` from it. Hold the screen to the same words on the server too: a line the browser sends is the person's own input, and only lines of a control's kind and place, with the app's own words or none, need to reach a model.

**What the panel keeps.** A conversation kept in the browser between pages (session storage) is kept under the person as well as the account, so another person signing in on the same tab finds none.

## The screen, in the app's words

`readControls(appWords(dictionary, english), rules)` tells a model what a person sees without sending what is theirs: a control's words are said only when they are one of the app's own strings (or a pattern of one, "Show documents (2)"), and otherwise the control is said by its kind alone. The app's `rules` say which links are its records (told by kind, never by their words), which button is the main one and which delete; by default the classes `chat-main` and `chat-erases` say so. The chat's own panel is never part of the screen.

## What stays in the app

The conversation and its state, what is sent to a model and how, the tools and what they may touch, the sources under an answer, a proposal the person confirms, and every word of the app's own.

## Checks

`npm run check` (`scripts/check.sh`) runs the type-check, the tests, the build and `npm pack --dry-run`, which lists what would be published; CI runs the same script on every push and pull request (`.github/workflows/ci.yml`).

## Releasing

Raise `version` in `package.json` and add the version to `CHANGELOG.md`, merge to `main`, then tag that commit `v<version>` and push the tag. The release workflow (`.github/workflows/release.yml`) runs the checks, attaches the packed package to a GitHub release of the tag, and, when the repository's variable `NPM_PUBLISH` is `true`, publishes it to npm through npm's trusted publishing, with a provenance statement naming the commit it was built from. Until it is on npm, an app installs a version by its release's address: `npm install https://github.com/OMN-Edge/chat-kit/releases/download/v0.1.1/omn-edge-chat-kit-0.1.1.tgz`. A published version is never changed: a fix is the next version.

## Licence

MIT (`LICENSE`).
