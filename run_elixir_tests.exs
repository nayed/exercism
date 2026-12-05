# Runs the tests of every Elixir exercise in one Erlang VM, instead of booting a VM per exercise.
# Called by run_tests.rb:
#
#   elixir run_elixir_tests.exs RESULTS_FILE TEST_FILE...
#
# Writes the test files that passed to RESULTS_FILE, one per line.

[results_path | test_paths] = System.argv()

# Each test file calls ExUnit.start itself. Starting it here first with autorun off
# stops ExUnit from running every test again when the VM exits.
ExUnit.start(autorun: false)

passed =
  Enum.filter(test_paths, fn path ->
    try do
      Code.require_file(path)
      match?(%{failures: 0}, ExUnit.run())
    rescue
      # A solution that does not compile fails its own exercise, not the whole run.
      error ->
        IO.puts(Exception.format(:error, error, __STACKTRACE__))
        false
    end
  end)

File.write!(results_path, Enum.map(passed, &[&1, "\n"]))
