///|
fn parse(input : String) -> Int32 {
  try @json.parse(input) catch {
    _ => 1
  } noraise {
    _ => 0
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
