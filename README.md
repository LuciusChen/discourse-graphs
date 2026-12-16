# discourse-graphs.el

An Emacs org-mode implementation of the [Discourse Graphs](https://discoursegraphs.com/) protocol for knowledge synthesis, with **interactive web visualization**.

![Discourse Graphs](./assets/screenshot.jpg "Discourse Graphs")
![Discourse Graphs UI](./assets/screenshot5.jpg "Discourse Graphs UI")

More screenshots available in the [assets folder](./assets)

## What is a Discourse Graphs?

Discourse Graphs are an information model that organizes knowledge into semantic units:

- **Questions** — Research questions to explore
- **Claims** — Assertions or arguments
- **Evidence** — Supporting data or observations
- **Sources** — References and citations

These units are connected through typed relationships:

- **supports** — Evidence/Claim supports a Claim
- **opposes** — Evidence/Claim opposes a Claim
- **informs** — Provides background, context, or source reference (use for Evidence → Source)
- **answers** — Claim answers a Question

This approach, developed by [Joel Chan](https://joelchan.me/) for Roam Research, enables structured literature reviews and knowledge synthesis.

## Features

- **Interactive Web UI** — Real-time graph visualization with WebSocket sync
- **SQLite-backed storage** — Fast queries even with thousands of nodes
- **Context panel with transclusion** — See related nodes with their full content inline
- **Inline overlays** — `[+3/-1]` shows support/oppose counts on headings
- **Argumentation analysis** — Dynamic blocks for synthesis, gaps, and unanswered objections
- **Customizable attributes** — Formula DSL for computing node metrics
- **Smart relation creation** — Suggests relation types based on node types
- **Denote compatible** — Works with denote file naming conventions

## Requirements

- Emacs 29.1+ (for built-in SQLite support)
- transient 0.4.0+
- websocket 1.13+ (for Web UI)

## Installation

### straight.el (Recommended)

```elisp
(use-package discourse-graphs
  :straight (discourse-graphs
             :type git
             :host github
             :repo "your-username/discourse-graphs"
             :files ("*.el"
                     "discourse-graphs-ui/out/*.html"
                     "discourse-graphs-ui/out/assets/*"))
  :config
  (setq dg-directories '("~/org/research/"))
  (discourse-graphs-mode 1))
```

### Manual

```elisp
;; Add to load-path
(add-to-list 'load-path "/path/to/discourse-graphs/")
(require 'discourse-graphs)

;; Configure
(setq dg-directories '("~/org/research/"))

;; Enable
(discourse-graphs-mode 1)
```

> **Note for Developers**: If you're developing the UI, see `discourse-graphs-ui/README.md` for build instructions.

## Quick Start

1. Enable the mode: `M-x discourse-graphs-mode`
2. Open the menu: `C-c d d`
3. Create your first node: `c` then select type
4. Build the cache: `!` (rebuild cache)
5. Open Web UI: `V` (interactive graph visualization)
6. Open context panel: `t` (toggle context)

## Node Format

Nodes are org headings with special properties:

```org
* Does social media increase polarization?
:PROPERTIES:
:ID: a1b2c3d4
:DG_TYPE: question
:END:

* Social media algorithms amplify divisive content
:PROPERTIES:
:ID: e5f6g7h8
:DG_TYPE: claim
:DG_ANSWERS: a1b2c3d4
:END:

* Study shows 40% increase in partisan content exposure
:PROPERTIES:
:ID: i9j0k1l2
:DG_TYPE: evidence
:DG_SUPPORTS: e5f6g7h8
:DG_SUPPORTS_NOTE: This study provides quantitative evidence for algorithm-driven amplification
:DG_INFORMS: m3n4o5p6
:END:
```

### Relation Context Notes

You can add context notes to explain **why** a relation exists. These appear in the Context panel:

- `DG_SUPPORTS_NOTE` — Explanation for supports relation
- `DG_OPPOSES_NOTE` — Explanation for opposes relation
- `DG_INFORMS_NOTE` — Explanation for informs relation
- `DG_ANSWERS_NOTE` — Explanation for answers relation

## Key Bindings

| Key | Command | Description |
|-----|---------|-------------|
| `C-c d d` | `dg-menu` | Open main menu |
| `C-c d c` | `dg-create-node` | Create a new node |
| `C-c d r` | `dg-link` | Add relation (smart defaults) |
| `C-c d t` | `dg-context-toggle` | Toggle context panel |
| `C-c d g` | `dg-goto-node` | Jump to a node |
| `C-c d !` | `dg-rebuild-cache` | Rebuild database |

All commands are also available via `C-c d d` (transient menu).

## Menu Structure

Press `C-c d d` to open the main menu:

```
┌─────────────────────────────────────────────────────────────┐
│ Discourse Graph                                             │
├─────────────────────────────────────────────────────────────┤
│ Create          │ Extract         │ Relations               │
│  c Create node  │  X Extract...   │  r Add relation         │
│  C Convert head │  xq Question    │  R Remove relation      │
│  q Question     │  xl Claim       │                         │
│  l Claim        │  xe Evidence    │                         │
│  e Evidence     │  xs Source      │                         │
│  s Source       │                 │                         │
├─────────────────────────────────────────────────────────────┤
│ Navigate        │ Analysis                                  │
│  g Go to node   │  S Synthesis                              │
│  t Toggle ctx   │  A Analyze question                       │
│  b Go back      │  Q Query builder                          │
│  V Web UI       │  I Node index                             │
├─────────────────────────────────────────────────────────────┤
│ Maintain        │ Display                                   │
│  ! Rebuild      │  o Toggle overlays                        │
│  @ Smart        │  d Detailed overlay                       │
│  v Validate     │  D Simple overlay                         │
│                 │  W Configure...                           │
└─────────────────────────────────────────────────────────────┘
```

## Web UI (Interactive Graph Visualization)

Press `V` in the menu or `M-x dg-ui-open` to open the interactive graph visualization.

### Features

- **Real-time sync** — Changes in Emacs instantly appear in the browser
- **Interactive controls** — Drag, zoom, search, filter by type
- **Click to open** — Right-click nodes to open them in Emacs
- **Force-directed layout** — Nodes automatically organize
- **Search** — Press `/` to search nodes
- **Help** — Press `?` to see all controls

### Controls

**Mouse:**
- Drag node = Adjust node position
- Drag background = Pan the entire graph
- Scroll = Zoom in/out
- Click node = Select
- Right-click node = Open in Emacs

**Keyboard:**
- `/` = Search nodes
- `R` = Refresh data
- `[` or `]` = Toggle sidebar
- `Enter` = Open selected node
- `?` = Show help

### Usage

```elisp
M-x dg-ui-open        ; Open Web UI (auto-starts server)
M-x dg-ui-toggle      ; Toggle server on/off
M-x dg-ui-refresh     ; Refresh graph data
```

The UI automatically starts a local HTTP server (port 8080) and WebSocket server (port 35904) for communication.

## Context Panel

The context panel (`C-c d t`) displays related nodes with their **full content** (transclusion style):

```org
#+title: [CLM] Social media amplifies divisive content [+2/-1]
#+property: id e5f6g7h8

* → Answers
** Does social media increase polarization? :QUE:
[[dg:a1b2c3d4]]
#+begin_quote
This is the main research question we're exploring...
#+end_quote

* ← Supported By
** Study shows 40% increase... :EVD:
[[dg:i9j0k1l2]]
[SUPPORTS_NOTE] This study provides quantitative evidence for algorithm-driven amplification
#+begin_quote
Randomized controlled trial with 500 participants...
#+end_quote
```

Features:
- **Transclusion** — Full node content displayed in quote blocks
- **Auto-updates** as you navigate between nodes
- **Foldable** — Use `TAB` to collapse/expand individual nodes
- **Click links** to jump to related nodes
- **Press `b`** to go back in history
- **`[TYPE_NOTE]`** shows why relations exist

## Creating Relations

### Method 1: From menu
1. Move to a node
2. `C-c d r` (or `C-c d d` then `r`)
3. Select relation type (smart suggestions based on node types)
4. Select target node
5. Save file (`C-x C-s`)

### Method 2: On a link
1. Place cursor on an `id:` or `dg:` link
2. `C-c d r`
3. Select relation type
4. Relation is added using the link target

### Adding Context Notes
Use `C-u C-c d r` to add a relation with a context note explaining **why** the relation exists.

### Method 3: Manual
Add properties directly:

```org
:DG_SUPPORTS: target-id
:DG_SUPPORTS_NOTE: Explanation of why this supports the claim
:DG_OPPOSES: target-id
:DG_ANSWERS: target-id
:DG_INFORMS: target-id
```

## Converting Existing Headings

To convert an existing org heading to a discourse graph node:

1. Move to the heading
2. `C-c d d C` (or `M-x dg-convert`)
3. Select node type

This will:
- Create an ID if one doesn't exist
- Add the `DG_TYPE` property
- Update the database on save

## Analysis

### Synthesis Dashboard
`C-c d d` then `S` — Open argumentation analysis dashboard with:
- Research health overview
- Unanswered objections
- Structural gaps in arguments

### Analyze Question
`C-c d d` then `A` — Create detailed analysis for a specific question, showing:
- All answers ranked by argument strength
- Supporting and opposing evidence for each answer
- Structural gaps (missing sources, unanswered objections)

### Query Relations
Open the query builder with `C-c d d Q`. Filters stay in the current buffer until you clear them with `c` or add the query to Synthesis with `RET`.

### Dynamic Blocks

Use org-mode dynamic blocks for live analysis. Press `C-c C-c` on a block to update.

```org
#+BEGIN: dg-synthesis :id "question-node-id"
;; Or use :question "Question title text"
;; Analyzes all answers with evidence structure
;; Shows: Answer | Status | +Ev | -Ev | Gaps
#+END:

#+BEGIN: dg-unanswered-opposition :limit 20
;; Claims with objections that lack adequate responses
#+END:

#+BEGIN: dg-argument-gaps :limit 30
;; Claims missing evidence or sources
#+END:

#+BEGIN: dg-overview
;; Research health statistics:
;; - Questions (open/answered)
;; - Claims (with structural gaps)
;; - Evidence and Sources counts
#+END:
```

#### Argument Strength Assessment

The synthesis analysis categorizes answers by structural strength:

| Status | Meaning |
|--------|---------|
| ✓ Supported | Has supporting evidence, no unanswered opposition |
| ⚡ Contested | Has both support and opposition |
| ⚠ Challenged | Opposition outweighs support |
| ✗ Unsupported | No supporting evidence |

#### Structural Gaps

The system detects these argument weaknesses:

- **no-support** — Claim has no supporting evidence
- **no-source** — Evidence lacks source citations
- **unanswered-opposition** — Objections without adequate responses

## Configuration

```elisp
;; Directories to scan for nodes
(setq dg-directories '("~/org/research/" "~/org/notes/"))

;; Scan subdirectories
(setq dg-recursive t)

;; Database location
(setq dg-db-file "~/.emacs.d/discourse-graphs.db")

;; Context panel width
(setq dg-context-window-width 0.3)

;; Auto-update context when moving between nodes
(setq dg-context-auto-update t)

;; Show overlays on headings
(setq dg-overlay-enable t)

;; Maximum lines to display per node in context panel (nil for unlimited)
(setq dg-context-max-lines 30)

;; Overlay format function
;; Options: #'dg-default-overlay-format or #'dg-detailed-overlay-format
(setq dg-overlay-format-function #'dg-default-overlay-format)

;; Synthesis dashboard file location
(setq dg-synthesis-file "~/org/research/synthesis.org")

;; Use with denote
(setq dg-use-denote t)

;; Web UI ports (usually don't need to change)
(setq dg-ui-port 35904)        ; WebSocket port
(setq dg-ui-http-port 8080)    ; HTTP server port
```

### Customizing Attributes

You can customize how attributes are computed using formula DSL:

```elisp
(setq dg-discourse-attributes
  '((claim
     . ((evidence-score . "{count:Supported By:evidence} - {count:Opposed By:evidence}")
        (robustness . "{count:Supported By:evidence} + {count:Supported By:claim}*0.5 - {count:Opposed By:evidence}")
        (overlay . evidence-score)))
    (question
     . ((answer-count . "{count:Answered By:claim}")
        (overlay . answer-count)))
    ;; ... more types
    ))
```

Formula syntax:
- `{count:RELATION:TYPE}` — Count relations
- `{sum:RELATION:TYPE:ATTR}` — Sum attribute from related nodes
- `{avg:RELATION:TYPE:ATTR}` — Average attribute
- Math operations: `+ - * /` and parentheses

### Customizing Node Types and Relationships

The default configuration assumes an empirical research workflow (Questions → Claims ← Evidence ← Sources). However, you can fully customize node types and relationships to match your domain.

#### Understanding the Default Configuration

The defaults define:

```elisp
;; Node types: what kinds of semantic units exist
(setq dg-node-types
  '((question . (:short "QUE" :color "lightblue"   :desc "Research question"))
    (claim    . (:short "CLM" :color "lightyellow" :desc "Assertion or thesis"))
    (evidence . (:short "EVD" :color "lightgreen"  :desc "Supporting data"))
    (source   . (:short "SRC" :color "lightgray"   :desc "Reference material"))))

;; Relation types: how nodes can be connected
(setq dg-relation-types
  '((supports  . (:inverse "Supported By" :color "green"  :style "solid"))
    (opposes   . (:inverse "Opposed By"   :color "red"    :style "dashed"))
    (informs   . (:inverse "Informed By"  :color "blue"   :style "solid"))
    (answers   . (:inverse "Answered By"  :color "purple" :style "solid"))))

;; Relation patterns: which source→target combinations are "canonical"
;; Non-canonical relations are allowed but flagged for review
(setq dg-relation-patterns
  '((supports . (:source (evidence) :target (claim)))
    (opposes  . (:source (evidence) :target (claim)))
    (informs  . (:source (source) :target (evidence)))
    (answers  . (:source (claim) :target (question)))))
```

#### Adding Custom Relation Types

To add new relation types, extend `dg-relation-types`:

```elisp
(setq dg-relation-types
  '((supports    . (:inverse "Supported By"    :color "green"   :style "solid"))
    (opposes     . (:inverse "Opposed By"      :color "red"     :style "dashed"))
    (informs     . (:inverse "Informed By"     :color "blue"    :style "solid"))
    (answers     . (:inverse "Answered By"     :color "purple"  :style "solid"))
    ;; Custom relations
    (contradicts . (:inverse "Contradicted By" :color "orange"  :style "dashed"))
    (refines     . (:inverse "Refined By"      :color "cyan"    :style "solid"))
    (extends     . (:inverse "Extended By"     :color "teal"    :style "solid"))
    (presupposes . (:inverse "Presupposed By"  :color "pink"    :style "dotted"))))
```

Then define valid patterns for your new relations:

```elisp
(setq dg-relation-patterns
  '((supports    . (:source (evidence claim) :target (claim)))
    (opposes     . (:source (evidence claim) :target (claim)))
    (informs     . (:source (source) :target (evidence)))
    (answers     . (:source (claim) :target (question)))
    ;; Patterns for custom relations
    (contradicts . (:source (claim) :target (claim)))
    (refines     . (:source (claim) :target (claim)))
    (extends     . (:source (claim) :target (claim)))
    (presupposes . (:source (claim) :target (claim)))))
```

#### Adding Custom Node Types

To add new node types:

```elisp
(setq dg-node-types
  '((question   . (:short "QUE" :color "lightblue"   :desc "Research question"))
    (claim      . (:short "CLM" :color "lightyellow" :desc "Assertion or thesis"))
    (evidence   . (:short "EVD" :color "lightgreen"  :desc "Supporting data"))
    (source     . (:short "SRC" :color "lightgray"   :desc "Reference material"))
    ;; Custom types
    (theory     . (:short "THY" :color "lightcoral"  :desc "Theoretical framework"))
    (definition . (:short "DEF" :color "lavender"    :desc "Conceptual definition"))
    (example    . (:short "EXM" :color "peachpuff"   :desc "Illustrative example"))))
```

#### Example: Philosophy/Theoretical Research

For philosophical work where you're comparing theories and tracking logical relationships:

```elisp
;; Node types for philosophy
(setq dg-node-types
  '((question . (:short "QUE" :color "lightblue"   :desc "Philosophical question"))
    (claim    . (:short "CLM" :color "lightyellow" :desc "Thesis or position"))
    (evidence . (:short "EVD" :color "lightgreen"  :desc "Argument or proof"))
    (source   . (:short "SRC" :color "lightgray"   :desc "Philosophical text"))
    (theory   . (:short "THY" :color "lightcoral"  :desc "Theoretical framework"))))

;; Allow claims to support/oppose other claims (for theory comparisons)
(setq dg-relation-patterns
  '((supports . (:source (evidence claim) :target (claim)))
    (opposes  . (:source (evidence claim) :target (claim)))
    (informs  . (:source (source) :target (evidence claim)))
    (answers  . (:source (claim) :target (question)))))
```

With this configuration:
- Use **opposes** between claims to track incompatible theories
- Use **evidence** nodes for logical arguments, proofs, or demonstrations
- Use **supports** between claims when one theory builds on another
- The Web UI will visualize these connections, showing red dashed lines for opposing theories

Example workflow for comparing theories:

```org
* Does free will exist?
:PROPERTIES:
:ID: q-free-will
:DG_TYPE: question
:END:

* Libertarian free will is possible
:PROPERTIES:
:ID: clm-libertarian
:DG_TYPE: claim
:DG_ANSWERS: q-free-will
:END:

* Hard determinism: all events are causally determined
:PROPERTIES:
:ID: clm-determinism
:DG_TYPE: claim
:DG_ANSWERS: q-free-will
:DG_OPPOSES: clm-libertarian
:DG_OPPOSES_NOTE: Determinism is logically incompatible with libertarian free will
:END:

* Logical demonstration: if determinism, then no alternative possibilities
:PROPERTIES:
:ID: evd-modal-argument
:DG_TYPE: evidence
:DG_SUPPORTS: clm-determinism
:DG_OPPOSES: clm-libertarian
:END:
```

#### Disabling Relation Warnings

By default, non-canonical relations trigger a warning. To disable this:

```elisp
(setq dg-warn-relation-anomalies nil)
```

This allows any relation between any node types without warnings.

## Export

discourse-graphs.el leverages Emacs' built-in export capabilities. You can use org-mode's native export functions to convert your discourse graph to various formats:

- **HTML** — `C-c C-e h o` (org-html-export-to-html)
- **Markdown** — `C-c C-e m m` (requires ox-md)
- **LaTeX/PDF** — `C-c C-e l p` (org-latex-export-to-pdf)
- **ASCII** — `C-c C-e t a` (org-ascii-export-to-ascii)
- **ODT** — `C-c C-e o o` (org-odt-export-to-odt)

For more export options, see [Org Mode Export Documentation](https://orgmode.org/manual/Exporting.html).

### Tips for Exporting Discourse Graphs

1. **Export individual files** — Open a node file and use standard org export commands
2. **Export analysis files** — Synthesis dashboards and query results export cleanly to HTML/PDF
3. **Preserve links** — Org's export backends handle internal links automatically
4. **Custom backends** — Extend org export for specialized discourse graph formats if needed

## Maintenance

| Command | Description |
|---------|-------------|
| `dg-rebuild-cache` | Rebuild entire database |
| `dg-smart-rebuild` | Smart incremental rebuild |
| `dg-validate` | Check for broken links and missing files |

## Workflow Tips

### Literature Review
1. Create a **Question** for your research question
2. As you read papers, create **Source** nodes
3. Extract **Evidence** from sources (link with `DG_INFORMS`)
4. Formulate **Claims** that synthesize evidence
5. Use `V` (Web UI) to see the graph structure visually
6. Use `S` (Synthesis) to see the argument structure

### Building Arguments
1. Start with a **Claim** you want to support
2. Create **Evidence** nodes that support it (`C-c d r` → supports)
3. Note opposing evidence too (`C-c d r` → opposes)
4. Use `dg-synthesis` dblock to see the balance of evidence
5. Use Web UI to explore connections visually

### Identifying Gaps
1. Open Synthesis dashboard (`C-c d d S`)
2. Check "Unanswered Objections" — claims needing more support
3. Check "Structural Gaps" — arguments missing evidence or sources
4. Address gaps by adding evidence or sources

### Daily Use
1. Keep context panel open (`C-c d t`)
2. As you navigate, context auto-updates
3. Use `C-c d g` to quickly jump to any node
4. Use Web UI (`V`) to explore graph structure
5. Periodically run Synthesis to check research health

## Comparison with Roam Discourse Graph

| Feature | Roam DG | discourse-graphs.el |
|---------|---------|-------------------|
| Node types | ✓ | ✓ |
| Relations | ✓ | ✓ |
| Context panel | ✓ | ✓ |
| Transclusion | ✓ | ✓ (in context panel) |
| Interactive graph | ✓ | ✓ (Web UI) |
| Argumentation analysis | ✗ | ✓ |
| Custom attributes | ✗ | ✓ |
| Block-level nodes | ✓ | ✗ (heading-level) |
| Offline/local | ✗ | ✓ |
| Plain text | ✗ | ✓ |
| Customizable | Limited | ✓ (it's Emacs) |

## Troubleshooting

### Web UI doesn't open
- Check if HTML file exists: `discourse-graphs-ui/out/index.html`
- If missing, the UI build files may not have been included. See `discourse-graphs-ui/README.md` for build instructions.
- Check messages buffer for errors

### Can't connect to WebSocket
- Make sure port 35904 is not in use
- Try `M-x dg-ui-stop-server` then `M-x dg-ui-open`
- Check firewall settings

## Acknowledgments

- [Joel Chan](https://joelchan.me/) for the Discourse Graph concept and Roam extension
- [OASIS Lab](https://oasislab.pubpub.org/) for discourse graph research
- The org-roam project for inspiration
- org-roam-ui for Web UI inspiration

## License

GPL-3.0
