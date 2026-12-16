// Recognition-only port of the peter-jerry-ye/json 0.3.1 grammar.
// Each parser returns the unconsumed suffix, or None on failure.

///|
fn whitespace(input : StringView) -> StringView {
  input.trim_start(chars=" \t\n\r")
}

///|
fn quoted(input : StringView) -> StringView? {
  lexmatch input with longest {
    (
      re"^\"([^\u{0}-\u{1f}\"\\]|\\[\"\\/bfnrt]|\\u[0-9a-fA-F]{4})*\"",
      after=rest,
    ) => Some(rest)
    _ => None
  }
}

///|
fn field(input : StringView, depth : Int32) -> StringView? {
  guard quoted(whitespace(input)) is Some(rest) else { return None }
  guard whitespace(rest) is [':', .. tail] else { return None }
  value(tail, depth)
}

///|
// As in repeat_with_sep, a failed first element consumes no whitespace.
// In particular [] and {} match, but [ ] and { } do not.
fn separated(
  input : StringView,
  element : (StringView, Int32) -> StringView?,
  depth : Int32,
  closing : Char,
) -> StringView? {
  if input is [c, .. rest] && c == closing {
    return Some(rest)
  }
  for remaining = input {
    match element(remaining, depth) {
      Some([',', .. rest]) => continue rest
      Some([c, .. rest]) if c == closing => break Some(rest)
      _ => break None
    }
  }
}

///|
fn value(input : StringView, depth : Int32) -> StringView? {
  let body = whitespace(input)
  let suffix = match body {
    [.. "null", .. rest] | [.. "true", .. rest] | [.. "false", .. rest] =>
      Some(rest)
    ['"', ..] => quoted(body)
    ['[', .. rest] if depth < 128 => separated(rest, value, depth + 1, ']')
    ['{', .. rest] if depth < 128 => separated(rest, field, depth + 1, '}')
    _ =>
      lexmatch body with longest {
        (re"^-?(0|[1-9][0-9]*)(\.[0-9]+)?([eE][+\-]?[0-9]+)?", after=rest) =>
          Some(rest)
        _ => None
      }
  }
  suffix.map(whitespace)
}
