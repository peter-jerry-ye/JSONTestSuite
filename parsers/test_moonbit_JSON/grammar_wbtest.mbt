///|
test "require a complete document" {
  assert_eq(parse(" \t{\"a\":[null,false,true,-1.5E+2,\"🀄\"]}\n"), 0)
  for
    input in [
      "", "01", "1.", "1e-", "false true", "[1,]", "{\"a\":}", "\"\\q\"", "\"\n\"",
    ] {
    assert_eq(parse(input), 1)
  }
}

///|
test "legacy grammar: empty containers and escaped code units" {
  assert_eq(parse("[[],{}]"), 0)
  assert_eq(parse("[ ]"), 1)
  assert_eq(parse("{ }"), 1)
  assert_eq(parse("\"\\uD800\""), 0)
  assert_eq(parse("\"\\uD80\""), 1)
}

///|
test "bounded nesting" {
  assert_eq(parse("[".repeat(128) + "]".repeat(128)), 0)
  assert_eq(parse("[".repeat(129) + "]".repeat(129)), 1)
  assert_eq(parse("{\"x\":".repeat(128) + "0" + "}".repeat(128)), 0)
}
