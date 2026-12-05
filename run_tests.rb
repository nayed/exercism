# Runs the tests of every exercise in every language, then lists the ones that failed.
# Exits with status 1 if any exercise failed, so CI marks the build as failed.

require "json"
require "tmpdir"

module Exercism
  # Color only when a person or a CI log viewer will see it. NO_COLOR turns it off.
  COLOR = ($stdout.tty? || ENV["CI"]) && !ENV["NO_COLOR"]

  def self.run_tests
    $stdout.sync = true # keep our lines in order with the test commands' output
    install_javascript_dependencies

    failures = run_ruby_tests + run_elixir_tests + run_javascript_tests

    if failures.empty?
      puts paint("All exercises passed", 32)
    else
      puts paint("#{failures.size} exercise(s) failed:", 31)
      failures.each { |label| puts "  - #{label}" }
      exit 1
    end
  end

  # Ruby starts fast, so each exercise runs on its own.
  def self.run_ruby_tests
    Dir.glob("ruby/*/*test.rb").sort.filter_map do |test_path|
      passed = system("ruby #{File.basename(test_path)}", chdir: File.dirname(test_path))
      report("Ruby", test_path, passed).tap { puts }
    end
  end

  # Booting an Erlang VM takes most of a second, so one VM runs every exercise.
  def self.run_elixir_tests
    run_in_one_go("Elixir", Dir.glob("elixir/*/*test.exs")) do |results_path, test_paths|
      system("elixir", "run_elixir_tests.exs", results_path, *test_paths)
      File.readlines(results_path, chomp: true)
    end
  end

  # Starting Jest takes most of a second too, so it runs once for every exercise.
  def self.run_javascript_tests
    run_in_one_go("Javascript", Dir.glob("javascript/*/*spec.js")) do |results_path, _|
      system("node_modules/.bin/jest --no-cache --json --outputFile=#{results_path}", chdir: "javascript")
      JSON.parse(File.read(results_path))["testResults"]
        .select { |result| result["status"] == "passed" }
        .map { |result| result["name"] }
    end
  end

  # Runs the block once for all test files. The block gets a results file path and the
  # test files' absolute paths, and returns the paths of the test files that passed.
  # If the block fails before writing its results, every exercise counts as failed.
  def self.run_in_one_go(language, test_paths)
    test_paths = test_paths.sort.map { |path| File.expand_path(path) }
    return [] if test_paths.empty?

    passed_paths = Dir.mktmpdir do |dir|
      yield(File.join(dir, "results"), test_paths)
    rescue SystemCallError, JSON::ParserError
      []
    end

    puts
    test_paths.filter_map { |path| report(language, path, passed_paths.include?(path)) }
      .tap { puts }
  end

  # Prints one exercise's result. Returns its label if it failed, nil if it passed.
  def self.report(language, test_path, passed)
    label = "#{language}: #{exercise_name(test_path)}"
    puts paint("#{label} tests #{passed ? "passed" : "failed"}", passed ? 34 : 31)
    label unless passed
  end

  def self.install_javascript_dependencies
    return if Dir.exist?("javascript/node_modules")

    system("npm install", chdir: "javascript") or abort "npm install failed"
  end

  # "javascript/resistor-color-duo/resistor-color-duo.spec.js" -> "Resistor Color Duo"
  def self.exercise_name(test_path)
    File.basename(File.dirname(test_path)).split(/[-_]/).map(&:capitalize).join(" ")
  end

  # Bold text in the given ANSI color code (31 red, 32 green, 34 blue).
  def self.paint(text, color)
    COLOR ? "\e[1;#{color}m#{text}\e[0m" : text
  end
end

Exercism.run_tests
