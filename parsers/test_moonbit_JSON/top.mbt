///|
fn parse(input : String) -> Int32 {
  if value(input, 0) is Some("") {
    0
  } else {
    1
  }
}

///|
#cfg(target="js")
let expected = 3

///|
#cfg(not(target="js"))
let expected = 2

///|
fn main {
  let args = @env.args()
  guard args.length() == expected else { @env.exit(2) }
  let bytes = @fs.read_file_to_bytes(args[expected - 1]) catch {
    _ => @env.exit(2)
  }
  @env.exit(parse(@utf8.decode_lossy(bytes)))
}
