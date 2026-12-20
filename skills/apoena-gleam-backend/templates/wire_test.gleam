import simplifile
import typebridge

const regenerate =
  "run gleam run -m typebridge -- src/<app_name_snake>/wire.gleam src/<app_name_snake>/wire_json.gleam ../src/lib/wire.ts"

pub fn generated_files_are_up_to_date_test() {
  let assert Ok(source) = simplifile.read("src/<app_name_snake>/wire.gleam")
  let assert Ok(generated) =
    typebridge.generate(source, "<app_name_snake>/wire")
  let assert Ok(gleam) = simplifile.read("src/<app_name_snake>/wire_json.gleam")
  let assert Ok(typescript) = simplifile.read("../src/lib/wire.ts")
  assert gleam == generated.gleam as regenerate
  assert typescript == generated.typescript as regenerate
}
