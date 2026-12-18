# ojitha.github.io

Source for the personal blog at <https://ojitha.github.io>, built with Jekyll (`github-pages` gem) and the `jekyll/minima` remote theme.

## Post series

Posts that belong to a series show a series card near the top. The card has the series title, "Part N of M", a progress bar and the list of posts, with the current post highlighted.

| Layer | File | Responsibility |
|---|---|---|
| Data | `_data/series.yml` | Each series' title and its posts in reading order |
| Markup | `_includes/series.html` | Finds the post's series and renders the card |
| Placement | `_layouts/post.html` | Injects the card right after `<!--more-->` |
| Style | `_sass/minima/custom-styles.scss` (section *Series box*) | Card styles, including dark mode |

### Adding a post to a series

Add the post's source path to its series in `_data/series.yml`. For a new series, add a new key:

```yaml
k8s-on-pi5:
  title: Kubernetes on Raspberry Pi 5
  posts:
    - _posts/2026-01-03-K8sIntro.md
    - _posts/2026-11-03-K8sObjectModel.md
    - _posts/2026-11-08-K8sAIML.md
```

That's all. Nothing needs to go into the post itself.

- The post layout runs `_includes/series.html`. It looks up `page.path` in every series, and the part number is the post's position in that list. Reordering the list renumbers the posts.
- If the post is in a series, the card is inserted immediately after the `<!--more-->` excerpt separator, so it never appears in excerpts. If a series post has no separator, the card goes at the top of the post body.
- If the post isn't in any series, no card is shown. A post listed in more than one series gets a card for each.
- If a listed post doesn't exist yet (for example, it's future-dated or still a draft), its entry shows as "Coming soon".
- Don't add `{% include series.html %}` to a post manually, because the card would then appear twice.

### Changing the look

Edit only the *Series box* section of `_sass/minima/custom-styles.scss`. Colours are CSS custom properties (`--series-accent`, `--series-bg`, …) at the top of `.series-box`. Their dark-mode values are in the `series-box-dark` mixin, which applies to both `[data-theme="dark"]` and an OS dark preference.

## Captions & cross-references

Figures, tables and code listings can have numbered captions ("Figure 1: …", "Table 2: …", "Listing 3: …"), and links to them get their numbers automatically. GitHub Pages builds in safe mode, which doesn't run custom plugins, so the numbering is done in the browser.

| Layer | File | Responsibility |
|---|---|---|
| Script | `_includes/captions.html` | Numbers tagged blocks, adds captions, fills in reference text |
| Placement | `_layouts/post.html` | Includes the script on every post (and notes page, which uses `layout: post`) |
| Mermaid | `_includes/mermaid.html` | Keeps the `id`/`caption` of a Mermaid block when it renders the diagram |
| Style | `_sass/minima/custom-styles.scss` (section *Captions & cross-references*) | Caption and missing-reference styles, including dark mode |

### Tagging a block

Put a kramdown attribute list on the line **directly after** the block, with no blank line in between. For a code block, it can also go on the line directly before the opening fence. The id prefix sets the type, and `caption` sets the text:

````markdown
![](/assets/images/stem/x.png){: #fig-layout caption="tmux layout"}

| A | B |
|---|---|
| 1 | 2 |
{: #tbl-components caption="Components of the lab"}

```bash
brew install neovim
```
{: #lst-install caption="Installing prerequisites"}

```mermaid
flowchart LR; A-->B
```
{: #fig-flow caption="Data flow"}
````

| Prefix | Label | Caption position |
|---|---|---|
| `fig-` | Figure | Below (images, Mermaid diagrams) |
| `tbl-` | Table | Above, as a real `<caption>` |
| `lst-` | Listing | Above |

Each type is numbered separately, in the order the blocks appear in the post. `caption` is optional; without it, only the label ("Figure 1") is shown.

### Centring and sizing images and inline SVGs

Use `center` to centre an image horizontally. Add one optional size class to
limit its dimensions. The width limit is relative to the containing block,
and `vh` is a percentage of the browser viewport height.

| Class | Maximum width | Maximum height |
|---|---:|---:|
| `small` | 40% | 30vh |
| `medium` | 60% | 50vh |
| `large` | 90% | 75vh |

For Markdown images, put the Kramdown attributes immediately after the closing
parenthesis. The second example also adds a numbered caption.

```markdown
![Terminal layout](/assets/images/stem/x.png){: .center .small }

![Terminal layout](/assets/images/stem/x.png){: .center .medium #fig-terminal caption="Terminal layout" }
```

For an inline SVG, wrap the existing drawing in a `div` and leave the SVG
code unchanged. The `svg` must be a direct child of the wrapper.

```html
<div class="svg-wrapper center large">
  <!-- Paste the complete <svg>…</svg> here. -->
</div>
```

To [caption an inline SVG](#caption-an-inline-svg), add the figure ID and
caption to the same wrapper. The [Python introduction](_posts/2026-10-18-PythonIntro.md)
uses a large, centred diagram to illustrate `zip()`.

```html
<div id="fig-zip-function" caption="zip() function" class="svg-wrapper center large">
  <!-- Paste the complete <svg>…</svg> here. -->
</div>
```

Use `See [](#fig-zip-function).` in the post to link to the automatically
numbered figure. The shared size rules are in
[custom-styles.scss](_sass/minima/custom-styles.scss).

### Referencing a block

```markdown
See [](#fig-layout), [Table](#tbl-components) and [the install step](#lst-install).
```

- Empty link text becomes the label and number: "Figure 1".
- Text that is exactly the type word ("Figure", "Table", "Listing") gets the number added: "Table 1".
- Any other text is left as written.
- If the id doesn't exist, the link shows a red `??` and the browser console logs `[captions] missing reference target: #id`.

Without JavaScript, every block still renders normally, but `[](#fig-x)` links have no visible text. Write `[Figure](#fig-x)` if that matters.

### Adding a new type

Add one line to the `TYPES` map at the top of `_includes/captions.html`, for example:

```js
eqn: { label: 'Equation', pos: 'below' },
```

### Posts converted from notebooks

Register a notebook once by adding its filename without `.ipynb` to the `posts` list in `makefiles/<section>.mk`. The project's `blogs/Makefile` selects that section. Both local conversion and site publication use its list.

| Run from | Command | Result |
|---|---|---|
| `ojitha.github.io/` | `make` | Build all registered posts and copy their Markdown into `_posts/`. |
| `ojitha.github.io/` | `make SECTION=onto` | Build and copy only the Ontology posts. |
| `<project>/blogs/` | `make` or `make <post>.md` | Write Markdown beside every listed notebook or just the named notebook. |
| `ojitha.github.io/` | `make sync-onto-notebooks` | Copy the listed Ontology source notebooks into `assets/notebooks/learn-onto/`. |

Ontology currently lists only `2026-12-06-OntoIntro` in `makefiles/onto.mk`. To include another notebook in its local build, site publication, and source sync, add its stem there.

All eight projects, including Kubernetes, use the Make rules, Python converter, figure helper, and Markdown template in `_blog_build/`. The converter runs nbconvert from `../notebooks/jupyter/.venv` relative to the site and applies the shared Markdown cleanup. Make skips up-to-date posts and rebuilds selected posts when their notebook, section file, or shared conversion files change.

For project-specific cleanup, list executable scripts in the section file, for example `markdown_filters := Markdown/strip_command_prefixes.sh` in `makefiles/k8s.mk`. Paths are relative to the project's `blogs/` directory. After shared cleanup, each script reads Markdown from standard input and writes Markdown to standard output, in the order listed. Editing a script triggers a rebuild of its section. A failed filter stops publication of that post.

Both build entry points copy extracted images into the sibling `blog/assets/images/<post>/` directory. `BLOG_IMAGES_DIR` overrides that destination, and `BLOG_IMAGES_URL` controls the URL prefix written into Markdown. LLMTuning also keeps its site-relative `/assets` links.

#### Cell tags and figure attributes

- In every section, `remove_input` shows only the cell’s saved output, and `remove_output` shows only its code. Using both tags hides both from the exported Markdown. Use `skip_markdown` to omit a whole cell, including any saved output. A cell tagged only with `remove_cell` renders normally.
- Keep an inline image and its figure attributes together in one Markdown cell.
- For a code cell with one saved image output, start the next Markdown cell with `{: #fig-flow caption="Data flow"}`. This uses the caption as the Markdown image alt text, keeps the caption attribute, and exports a PNG as `fig-flow.png`. Use this convention in LLMTuning and LangGraph too. A Matplotlib label alone leaves nbconvert's default filename in effect unless the notebook already specifies an output filename.
- Put a table’s `{: #tbl-…}` line below its last row. It can also start the next Markdown cell.
- Put a listing or Mermaid figure’s attributes immediately before or after its fence. The converter removes blank lines introduced between the attributes and the fence, including at cell boundaries. Blank lines inside the fence are preserved.

See `_posts/2026-11-10-NeovimMarkdownLab.md` for a worked example.

#### Caption an inline SVG

In a notebook Markdown cell, wrap the entire SVG in a `<div>` and give the wrapper a unique `id` starting with `fig-` and a `caption`. Close the wrapper before the next paragraph. The site's caption script skips IDs inside SVG drawings and uses the wrapper to place the numbered caption immediately below the diagram.

```html
<div class="svg-wrapper center medium" id="fig-single-neuron"
     caption="Computational structure of a single linear neuron">
  <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 230"
       role="img" aria-label="Single neuron architecture">
    <!-- Place the SVG drawing here. -->
  </svg>
</div>

The objective of learning is to determine the values of the weight and bias.
```

Refer to the diagram elsewhere in the post with `[Figure](#fig-single-neuron)`.

## Callout boxes

Two CSS-only boxes for post content, both styled in `_sass/minima/custom-styles.scss` with light and dark variants (the dark values are in a mixin that applies to both `[data-theme="dark"]` and an OS dark preference). No JavaScript or include is needed.

| Box | Markup | Style section | Dark mixin |
|---|---|---|---|
| Expandable box | `<details markdown="1">` | *Expandable box* | `details-box-dark` |
| Callout box | `{:.ok}`, `{:.warn}`, `{:.note}`, `{:.bad}` on a block | *Callout boxes* (`$callouts` map) | `callout-colours` (dark entry in the map) |

### Expandable box

A light-blue card with a title row and a triangle that turns down when the box is opened. It's a plain HTML `<details>` element:

```markdown
<details markdown="1">
<summary>What does prepare-environment do? (Click to expand)</summary>

The `prepare-environment` command sets up your lab:

- **Repository Setup**: Downloads the workshop content
- **Cluster Reset**: Resets the sample app

</details>
```

- `markdown="1"` is required. kramdown doesn't parse Markdown inside HTML by default, so without it the body shows as raw text.
- Leave a blank line after `</summary>` and before `</details>`, or the body isn't treated as Markdown blocks.
- Add `open` (`<details markdown="1" open>`) to show the box expanded when the page loads.
- Only `<details>` inside `.post-content` gets this style.
- In a notebook-synced post, keep the whole `<details>` … `</details>` block in one Markdown cell.

### Callout boxes

Tag a block with a tone class on the line directly after it to get a coloured callout with an icon and a header:

| Class | Default header | Colour | Icon |
|---|---|---|---|
| `{:.ok}` | TIP | Green | Lightbulb |
| `{:.warn}` | WARNING | Amber | Triangle |
| `{:.note}` | NOTE | Grey | Info circle |
| `{:.bad}` | DANGER | Red | Stop sign |

```markdown
> Each module includes its own `prepare-environment` command.
{:.ok}

> This deletes the cluster.
{:.bad}
```

To change the header text, add a `data-label` attribute. The label is always shown in capitals:

```markdown
> Pin image tags in production.
{:.ok data-label="Best practice"}

> Requires Kubernetes 1.30 or later.
{:.warn data-label="Heads up"}
```

- It works on a blockquote, paragraph, `div` or whole list. A blockquote is the usual choice.
- Inline use (for example `*text*{:.warn}`) still renders as a small coloured pill, not a box.
- The icon follows the class, whatever the label says.
- The label uses `data-label` rather than `title`, because browsers show `title` as a hover tooltip.
- To change a colour, icon or default label, or to add a tone, edit its entry in the `$callouts` map. Each entry holds the label, the SVG icon paths, and `(accent, background, text)` colours for light and dark.
- `.info` isn't in the map, so a block tagged `{:.info}` keeps the older left-border style.

## Code blocks

`_includes/code-tools.html` (loaded from `custom-head.html`) adds a toolbar to every fenced code block. Hover over the block to see the ⚙ button, which works like the toggle on the Mermaid control pad. Click it to show the buttons below, and click ✕ to hide them again. The toolbar stays visible while it's open:

| Button | What it does |
|---|---|
| Word wrap | Wraps long lines instead of scrolling sideways |
| `#` | Shows line numbers. Set `linenos: true` in front matter to show them by default |
| Copy | Copies the code. Line numbers and badges are never copied |

### Marking lines

To highlight lines and put a lettered badge beside them, add a `mark` attribute to the block's attribute list. The list can go on the line **directly before** the opening fence, together with a listing id and caption:

````markdown
{: #lst-cluster caption="Cluster config" mark="3-4:A, 6:B"}
```yaml
apiVersion: eksctl.io/v1alpha5
kind: ClusterConfig
availabilityZones:
  - ${AWS_REGION}a
metadata:
  name: ${EKS_CLUSTER_NAME}
```
````

The same list also works on the line directly after the closing fence. Either way, don't leave a blank line between the list and the fence.

- Each item is a line number or a range (`3-6`), separated by commas.
- `:LABEL` puts a badge on the first line of the item. The label can be any short text.
- An item without a label (`mark="5"`) is only highlighted.
- Line numbers count from 1 and include blank lines. Numbers past the end of the block are ignored.
- Marks don't work on blocks from the Liquid `highlight` tag with `linenos`, which have their own line numbers.

### Explaining the marks

To explain each badge under the block, write a list straight after it and tag the list with `{: .marks}`:

```markdown
- Create a VPC across three availability zones
- Create an EKS cluster, which default is named `eks-workshop`
- Create an IAM OIDC provider
{: .marks}
```

- Each item gets a badge instead of a bullet. The badges are taken in order from the labels in the code block above, so a block with `mark="3:A, 8:B, 15:C"` gives the items A, B and C.
- The list has to come right after the code block (or its listing caption), with nothing else in between.
- If there's no marked block above, the items are lettered A, B, C… in order.
- Bulleted (`-`) and numbered (`1.`) lists both work.

## Local Trigger
To auatomatically update:

```bash
~/workspace/blogwatch/watch-ml-in-python.sh \
  ~/Github/LLMTuning/blogs/2026-11-29-MLInPython.ipynb \
  llmtuning

```
