///|
test "complete documents and parser errors map to suite status" {
  assert_eq(parse(" \t{\"a\":[null,false,true,-1.5E+2,\"🀄\"]}\n"), 0)
  for input in ["", "01", "false true", "[1,]", "{\"a\":}", "\"\\q\""] {
    assert_eq(parse(input), 1)
  }
}

///|
test "core handles whitespace in empty containers and validates surrogates" {
  assert_eq(parse("[ { }, [ ] ]"), 0)
  assert_eq(parse("\"\\uD800\""), 1)
}
