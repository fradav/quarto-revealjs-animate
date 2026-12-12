# Animate 

[Demo](https://fradav.github.io/quarto-revealjs-animate/example.html)

A Revealjs plugin extension for animating SVG, entirely based on [@rajgoel](https://github.com/rajgoel/reveal.js-plugins/) work. Changes have been made to make it work with Quarto with YAML code blocks instead of JSON.

:warning: Requires Quarto Version 1.2.124 or later :warning:

## Installation

```
quarto install extension fradav/quarto-revealjs-animate
```

This will install the extension under the `_extensions` subdirectory. If you're using version control, you will want to check in this directory.


## Usage:

Simply add the extension to the list of reveal plugins, for example:

```
title: My Presentation
format: 
  revealjs: default
revealjs-plugins:
  - animate
filters: 
  - animate
```

## Usage

An animation can be included in a slide by adding a YAML code block with `animate` class. Furthermore, the filename of an SVG to be loaded can be provided by an attribute `src="drawing.svg"`. Alternatively, a `svg` element can be manually placed within the element. The animation is provided by the YAML string within the code block. The following example shows the basic structure:

`````markdown
```yaml { .animate src="drawing.svg" }
setup:
  - ...
animation:
  - ...
```
`````


The `setup` object is used to manipulate the SVG after loading. The `animation` object is used to create an SVG animation. Both objects are optional and specified by an array including individual changes to the SVG. Each item in the array has the following properties:

- `element` (optional): The selector for any element(s) within the SVG on which the `modifier` is executed with the given `parameters`. If multiple elements match the selector, the modifier is executed sequentially to all elements matched. If no `element` is provided, the `modifier` is executed on the SVG element.
- `modifier`: Any function that can be used to [manipulate SVG elements](https://svgjs.dev/docs/3.0/manipulating/). Within the `setup` object, the modifier can be any user defined function manipulating the selected elements. Within the `animation` object, no user defined functions are allowed.
- `parameters`: An array of parameters for the chosen `modifier`.

For animation items the parameters  `duration`, `delay`, and `when` for the [`animate()`](https://svgjs.dev/docs/3.0/animating/#animate) function may be provided. If they are not provided the defaults are taken according to the documentation of SVG.js.

If a slide has fragments, the `animation` object can be provided as an array of an array. The first item of the array is an array of animations applied to the main slide, the following items are arrays of animations applied to the fragments.

When the revealjs option `fragments` is set to `false`, all SVG fragments are made visible at once, which is convenient while developing slides.

The animate plugin is designed to work with the [`audio-slideshow` plugin](https://github.com/rajgoel/reveal.js-plugins/tree/master/audio-slideshow) such that the timeline of the audio is synched with the timeline of the animation and that the animation is controlled with the audio controls. Alternatively, the animations can be controlled via the functions `play()`, `pause()`, and `seek(timstamp)`.

### SVG assets in output directories

The SVG files are referenced from YAML inside `.animate` code blocks, which Quarto's resource
detection does not scan. When rendering to an output directory (`quarto render --output-dir ...`,
published sites, PDF pipelines, …), list them in the document's front matter so they are copied
next to the presentation:

```yaml
resources:
  - images/**
```

### Output formats other than revealjs

The animation only runs in `revealjs` presentations, where the plugin scripts are loaded. When a
`.animate` code block is rendered to another format (HTML website, PDF, …), it is degraded to a
static image of the referenced SVG:

````markdown
![My custom caption](drawing.svg){.my-custom-class}
````

The optional `caption` attribute provides the image caption, and classes on the code block other
than `yaml` and `animate` are kept on the image.

## Examples

The demo of the original reveal.js plugin has moved: its source is now
[animate/slides.md](https://github.com/rajgoel/reveal.js-demos/blob/master/animate/slides.md) in the
[reveal.js-demos repository](https://github.com/rajgoel/reveal.js-demos/tree/master/animate), and the
plugin itself lives in
[reveal.js-plugins/animate](https://github.com/rajgoel/reveal.js-plugins/tree/master/animate).
The [Quarto demo](https://fradav.github.io/quarto-revealjs-animate/example.html) above showcases
the same examples ported to Quarto.

### Example: Heartbeat

The following example loads a heart and creates a heartbeat animation.

`````markdown
```yaml { .animate src="images/heart.svg"}
setup:
  - element: "#heart"
    modifier: function() { this.animate(1500).ease('<>').scale(.9).loop(true,true);}
    parameters: []
```
`````

### Example: Fragments

The following example loads a SVG file and makes selected elements of the svg appear as fragments.

`````markdown
```yaml { .animate src="images/decisiontree.svg"}
setup:
  - element: "#Price"
    modifier: attr
    parameters:
      - class: fragment
        data-fragment-index: "0"
  - element: "#Host1"
    modifier: attr
    parameters:
      - class: fragment
        data-fragment-index: "1"
  - element: "#Choice11"
    modifier: attr
    parameters:
      - class: fragment
        data-fragment-index: "2"
  - element: "#Choice12"
    modifier: attr
    parameters:
      - class: fragment
        data-fragment-index: "3"
  - element: "#Host2"
    modifier: attr
    parameters:
      - class: fragment
        data-fragment-index: "4"
  - element: "#Choice2"
    modifier: attr
    parameters:
      - class: fragment
        data-fragment-index: "5"
  - element: "#Host3"
    modifier: attr
    parameters:
      - class: fragment
        data-fragment-index: "6"
  - element: "#Choice3"
    modifier: attr
    parameters:
      - class: fragment
        data-fragment-index: "7"
```
`````

### Example: Adding SVG elements

The following example loads a SVG file and adds additional SVG elements to it upon loading. When advancing through the fragments, these elements are shown.

`````markdown
[]{.fragment .fade-in-then-out}
[]{.fragment .fade-in-then-out}
[]{.fragment .fade-in-then-out}
[]{.fragment .fade-in-then-out}

```yaml { .animate src="images/linear_program.svg"}
setup:
  - element: text:not([id])
    modifier: opacity
    parameters: [ 0 ]
  - modifier: path
    parameters:
      - id: objective
        d: "M 0,60 L 800,540"
        stroke: firebrick
        stroke-width: 5
  - modifier: text
    parameters:
      - "3x+5y = 15"
      - id: sum_3x_5y_is_15
        opacity: "1"
        x: "20"
        y: "575"
        font-size: "50"
        font-family: "Times New Roman"
        font-style: "italic"
        fill: "firebrick"
  - modifier: text
    parameters:
      - "3x+5y = 0"
      - id: sum_3x_5y_is_0
        opacity: "0"
        x: "20"
        y: "575"
        font-size: "50"
        font-family: "Times New Roman"
        font-style: "italic"
        fill: "firebrick"
  - modifier: text
    parameters:
      - "3x+5y = 40"
      - id: sum_3x_5y_is_40
        opacity: "0"
        x: "20"
        y: "575"
        font-size: "50"
        font-family: "Times New Roman"
        font-style: "italic"
        fill: "firebrick"
  - modifier: text
    parameters:
      - "3x+5y = 36"
      - id: sum_3x_5y_is_36
        opacity: "0"
        x: "20"
        y: "575"
        font-size: "50"
        font-family: "Times New Roman"
        font-style: "italic"
        fill: "firebrick"
  - modifier: circle
    parameters:
      - id: solution
        opacity: "0"
        cx: 500
        cy: 150
        r: 10
        fill: "firebrick"
animation:
  - []
  - 
    - element: "#sum_3x_5y_is_15"
      modifier: opacity
      parameters: [ 0 ]
    - element: "#objective"
      modifier: attr
      duration: 1500
      parameters: [ { "d": "M 0,210 L 800,690" } ]
    - element: "#sum_3x_5y_is_0"
      modifier: opacity
      parameters: [ 1 ]
  - 
    - element: "#sum_3x_5y_is_0"
      modifier: opacity
      parameters: [ 0 ]
    - element: "#objective"
      modifier: attr
      duration: 4000
      parameters: [ { "d": "M 0,-190 L 800,290" } ]
    - element: "#sum_3x_5y_is_40"
      modifier: opacity
      parameters: [ 1 ]
  - 
    - element: "#sum_3x_5y_is_40"
      modifier: opacity
      parameters: [ 0 ]
    - element: "#objective"
      modifier: attr
      duration: 400
      parameters: [ { "d": "M 0,-150 L 800,330" } ]
    - element: "#sum_3x_5y_is_36"
      modifier: opacity
      parameters: [ 1 ]
  - 
    - element: "#solution"
      modifier: opacity
      parameters: [ 1 ]
```
`````

### Example: Sequential animations

The following example loads an SVG file, clones elements of the SVG, and manipulates them. Then, the cloned elements are displayed sequentially.

`````markdown
```yaml { .animate src="images/integer_program.svg"}
setup:
  - element: "#objective"
    modifier: "opacity"
    parameters: [ 0 ]
  - element: "#feasible"
    modifier: "opacity"
    parameters: [ 0 ]
  - modifier: "function() {var clone = this.findOne('#points').clone(); clone.attr({'id': 'enumeration'}); clone.addTo(this);}"
  - element: "#enumeration > circle"
    modifier: "attr"
    parameters:
      - opacity: 0
        r: 7.5
        fill: black
animation:
  - 
    - element: "#enumeration > circle"
      modifier: "opacity"
      parameters: [ 1 ]
```
`````

### Example: Moving elements across fragments

The following example shows a detection tile (a group made of a rectangle and a label) and moves it
one step to the right on every click after it appears. Note that `element`, `modifier` and
`parameters` must be keys of the *same* list item — writing them as three separate list items is a
common YAML indentation mistake that leads to a `animation step has no 'modifier'` warning in the
browser console.

`````markdown
```yaml { .animate src="images/moving_tile.svg"}
setup:
  # reveal.js shows the tile as the first fragment (first click)
  - element: "#detection-tile"
    modifier: attr
    parameters:
      - class: fragment
        data-fragment-index: "0"
animation:
  # slide shown: nothing to do
  - []
  # fragment 0 (click 1): the tile appears where it is
  - []
  # fragment 1 (click 2): move the tile one step to the right
  -
    - element: "#detection-tile"
      modifier: translate
      parameters: [ 160, 0 ]
      duration: 600
  # fragment 2 (click 3): move it one step further
  -
    - element: "#detection-tile"
      modifier: translate
      parameters: [ 160, 0 ]
      duration: 600
```
`````

To move a `<g>` group so that all of its children move together (the rectangle *and* the label),
use `modifier: translate`, which applies a relative translation. For single shapes such as a plain
`<rect>`, the `move`, `x`, `y` or `attr` modifiers (with an `x` / `y` parameter) also work.

Full source code for the example is available at [example.qmd](https://github.com/fradav/quarto-revealjs-animate/blob/main/example.qmd).

## Troubleshooting

### No SVG appears when the HTML is opened directly from disk

The plugin loads the SVG file with `XMLHttpRequest` at runtime. When the presentation HTML is
opened from disk (a `file://` URL), browsers block such requests, so the SVG cannot be displayed
or animated. The plugin then falls back to a static `<img>` of the SVG and logs an explanation in
the browser console. To get the animations working, serve the presentation over HTTP instead:

- `quarto preview example.qmd` (recommended, uses a local web server)
- any static web server pointed at the output directory




