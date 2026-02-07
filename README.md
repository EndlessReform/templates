# Templates

A minimal set of HTML and $\LaTeX$ templates for pretty-printing Markdown.


## LaTeX

For use with Pandoc.

```bash
pandoc example.md --from gfm -o example.pdf --template=academic_pagella.latex --pdf-engine=pdflatex
```

### Available templates

`academic_pagella.latex`:

![academic-pagella](docs/assets/academic_pagella_preview.png)
