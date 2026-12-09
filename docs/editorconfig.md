# EditorConfig in Mardo

Mardo includes built-in, native [EditorConfig](https://editorconfig.org/)
support with no plugin to install. When you work on a saved Markdown file,
Mardo reads your project's `.editorconfig` files and honors the properties that
fit Markdown and fast editing on files of any size.

## How Mardo finds `.editorconfig`

- Mardo searches the document's directory and each parent directory up to `/`,
  stopping after a file that declares `root = true` at the top.
- Nearer `.editorconfig` files override farther ones, later matching sections
  override earlier ones, and `unset` removes an inherited property.
- File parsing and section globs follow the
  [EditorConfig v0.17.2 specification](https://spec.editorconfig.org/):
  full-line `#` and `;` comments, case-insensitive keys and standard values,
  and globs `*`, `**`, `?`, `[seq]`, `[!seq]`, `{a,b}` (including nested
  braces), `{num1..num2}`, and backslash escapes.
- Changes to `.editorconfig` files are picked up when you reopen, reload, move,
  or **Save As** a document (Mardo does not watch `.editorconfig` files in the
  background). Untitled documents have no file path and no EditorConfig.
- Individual `.editorconfig` files larger than 1 MiB are ignored whole and
  reported rather than partially applied.

## Supported properties

| Property | Supported values | Behavior in Mardo |
| --- | --- | --- |
| `root` | `true`, `false` | Stops searching parent directories when `true` before the first section header. |
| `indent_style` | `space`, `tab` | Controls what `Tab` inserts outside lists and tables in both Rendered Edit and Source Code. Lists always indent with spaces because Markdown counts list nesting in columns. |
| `indent_size` | `1`–`8`, `tab` (`4`) | Column step for `Tab` outside lists/tables (when `indent_style = space`) and for a first nested list item, clamped to the column range CommonMark parses as a child (`2`–`5` under `- `, `3`–`6` under `1. `). Existing sibling columns, `Shift-Tab`, and `Return` on an empty nested item are unchanged. |
| `insert_final_newline` | `true`, `false` | When `true`, **Save** and **Save As** append a single trailing newline (`LF`) if a non-empty editable document does not already end in a newline (and can be undone). Empty documents stay empty, **Save To** leaves the document untouched, and Mardo never removes an existing trailing newline. |
| `spelling_language` | `ss` or `ss-TT` (for example `en-US`, `en-GB`, `fr`) | Sets the language used for macOS native spelling and grammar checking on that document. |

These standard values already match Mardo's default behavior:

- `indent_style = tab`
- `end_of_line = lf`
- `charset = utf-8`
- `trim_trailing_whitespace = false`
- `insert_final_newline = false`

## Unsupported properties (and why)

Per the EditorConfig specification, Mardo ignores unknown properties, invalid
values, and properties that conflict with Markdown syntax or would require
rewriting the whole document:

- **`tab_width`**: CommonMark defines tab stops at four columns. Displaying
  different tab widths would make the visual indentation disagree with how
  Markdown parses list nesting and indented code blocks.
- **`trim_trailing_whitespace = true`**: Two trailing spaces are a meaningful
  Markdown hard line break, so trimming trailing whitespace changes how a
  document renders. Stripping spaces across an entire document on save would
  also require scanning and modifying every line in the file, regardless of
  file size.
- **`charset` (other than `utf-8`)**: Mardo reads and writes UTF-8 directly and
  does not transcode whole files.
- **`end_of_line = crlf` or `cr`**: New line breaks are written as `LF`, and
  Mardo leaves existing line endings in the file untouched rather than
  converting them across the file.
- **`max_line_length`**: Mardo does not automatically rewrap paragraphs or
  lines.

## Example `.editorconfig`

```ini
root = true

[*.md]
indent_style = space
indent_size = 2
insert_final_newline = true
spelling_language = en-US
```

## Turning EditorConfig off

Open **Settings (`⌘,`) → Editing** and uncheck **Use project .editorconfig
settings** (enabled by default).

- Turning it off takes effect immediately in open and future windows without
  editing any `.editorconfig` file on disk.
- Turning it back on re-applies each open document's project settings without
  reopening the file.
- **Settings → General → Reset All Settings…** restores the default (on).
