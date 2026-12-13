# OpenAI API surfaces with inline citations

Last checked: 2026-04-07

## Short answer

The canonical thing to parse is the structured `annotations` metadata, not the rendered dagger-style markers themselves.

Today, the OpenAI surfaces that officially expose citation-style metadata are:

- `Responses API`
  - `web_search`: yes, with native `annotations`
  - `file_search`: yes, with native `annotations`
- `Chat Completions API`
  - `web_search`: yes, on the search-capable chat-completions models, with native `annotations`
  - `file_search`: the docs list Chat Completions as an available surface for the tool; the exact citation example is less explicit than the Responses docs, but the API schema now includes a native `message.annotations` field
- `Assistants API`
  - assistant messages can contain `annotations`
  - the text may also contain inline placeholder substrings that clients should replace using those annotations

## The main distinction

There are really two layers:

1. Structured citation metadata

This is the real API contract. It shows up as `annotations` attached to text/message content.

2. Rendered inline markers

These are the human-visible citation markers or placeholder substrings embedded in model text. They are not the best parsing target. In the Assistants docs, OpenAI explicitly says you may see odd model-generated substrings in the text and should replace them using the annotation objects.

So if you have access to the response JSON, parse `annotations`, then render your own inline citation UI from that.

## Responses API

This is the clearest and best-documented surface for citation-aware outputs.

### `web_search`

Official docs say a web-search-backed response includes:

- a `web_search_call` output item
- a `message` output item
- in that message, `content[*]` items of type `output_text`
- each `output_text` item can include an `annotations` array

The documented citation object is `url_citation`, with fields like:

```json
{
  "type": "url_citation",
  "start_index": 2606,
  "end_index": 2758,
  "url": "https://example.com/article",
  "title": "Example Article"
}
```

That means the citation is anchored to a substring span in the generated text, rather than being encoded only as a rendered dagger glyph.

### `file_search`

Official docs say file search responses include:

- a `file_search_call` output item
- a `message` output item containing the model response along with file citations

The guide explicitly says you can see annotations in the output text, and that raw search results are not returned by default.

In the Responses API schema/examples, `output_text` includes `annotations`, and file citations appear as `file_citation` objects. The examples show a shape like:

```json
{
  "type": "file_citation",
  "index": 815,
  "file_id": "file-abc123",
  "filename": "dragons.pdf"
}
```

One subtle point: web citations are documented with `start_index` / `end_index`, while the Responses examples for file citations show an `index` field. So there is not just one universal annotation payload shape across all tool types.

### Raw sources vs inline citations

In Responses, inline citations and raw source payloads are separate concepts.

- Inline citation metadata lives in `message.content[*].annotations`
- Raw tool/source data can be requested separately with `include`

Examples:

```json
{
  "include": [
    "web_search_call.action.sources",
    "file_search_call.results"
  ]
}
```

So:

- `annotations` tells you what spans/source refs the model cited in the answer
- `include` can give you the underlying search/source objects if you want to build a richer inspector or bibliography

## Chat Completions API

Chat Completions also has a native annotation surface now.

The current Chat Completions schema includes:

```json
{
  "choices": [
    {
      "message": {
        "role": "assistant",
        "content": "...",
        "annotations": []
      }
    }
  ]
}
```

### `web_search`

The web-search docs explicitly say Chat Completions can use web search on specific search-capable models, and that the response includes:

- `message.content` with the text result
- `annotations` with the cited URLs

The annotation type is again `url_citation`, carrying fields such as:

- `url`
- `title`
- `start_index`
- `end_index`

So for web search, Chat Completions is not just returning pretty text with daggers. It has a native machine-readable citation layer too.

### `file_search`

The file-search guide lists Chat Completions as an available API surface for the tool.

What is less explicit in the fetched docs is a Chat-Completions-specific file-search citation example. My best reading is:

- the tool is supported there
- chat completion messages now have a native `annotations` field
- so file-search citations should be exposed through structured annotations rather than only through rendered inline markers

That last point is an inference from the current docs/schema, not the strongest directly shown example in the docs set I checked.

## Assistants API

Assistants is the surface where the "weird inline citation token" behavior is most explicitly documented.

OpenAI's Assistants deep dive says assistant-created messages may contain `annotations` inside the `content` array, and mentions annotation types including:

- `file_citation`
- `file_path`

The important implementation note is that when annotations are present, the visible text may contain illegible model-generated substrings that the client should replace using those annotations. The docs give examples resembling the dagger-style citation markers users often notice, as well as sandbox file placeholders.

So in Assistants:

- yes, there is a native structured annotation layer
- yes, you may also see placeholder inline text that needs post-processing
- clients should treat the placeholder text as a rendering artifact, not the source of truth

## What a client should parse

If you are writing a client that wants robust citation handling:

- Prefer `annotations` over scraping the rendered text
- Use the span/index fields from the annotation objects to map citations back onto the output text
- Treat the visible dagger-style or placeholder tokens as replaceable presentation artifacts
- If you need the full source payloads, request them separately where supported via `include`

## Practical summary by surface

| Surface | Tool / source type | Native structured citations? | Notes |
| --- | --- | --- | --- |
| `Responses` | `web_search` | Yes | `output_text.annotations[]` with `url_citation` |
| `Responses` | `file_search` | Yes | `output_text.annotations[]`; file citations shown in schema/examples |
| `Chat Completions` | `web_search` | Yes | Search-capable models only; docs explicitly mention `annotations` |
| `Chat Completions` | `file_search` | Likely yes | Supported surface; exact fetched example was less explicit |
| `Assistants` | file citations / generated-file refs | Yes | Also may include placeholder inline substrings that should be replaced |

## Bottom line

If you have been seeing dagger-style citations, that is best understood as a rendering layer, not the deepest API primitive.

The most important current API shapes are:

- `Responses`: `response.output[*].content[*].annotations`
- `Chat Completions`: `choices[*].message.annotations`
- `Assistants`: message `content[*].annotations`, plus placeholder substrings in the visible text that should be rewritten/replaced by the client

## Sources

- Responses API reference: <https://api.openai.com/v1/responses>
- Chat Completions API reference: <https://api.openai.com/v1/chat/completions>
- Web search guide: <https://developers.openai.com/api/docs/guides/tools-web-search/>
- File search guide: <https://developers.openai.com/api/docs/guides/tools-file-search/>
- Assistants deep dive, message annotations: <https://developers.openai.com/api/docs/assistants/deep-dive/#message-annotations>

