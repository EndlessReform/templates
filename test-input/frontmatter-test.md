---
title: "Test Document with Metadata"
author: "Jane Smith"
date: "February 7, 2026"
---

# Test Document with Metadata

This document demonstrates the use of pandoc frontmatter to populate metadata fields in the PDF template.

## Overview

The template (`academic_pagella.latex`) supports metadata through YAML frontmatter variables:

- `title` - Document title
- `author` - Author name(s)
- `date` - Publication date

## Testing

Run this file to verify the metadata appears correctly:

```bash
pandoc test-input/frontmatter-test.md --from gfm -o test-output.pdf --template=academic_pagella.latex --pdf-engine=pdflatex
```

## Content

Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.

Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.
