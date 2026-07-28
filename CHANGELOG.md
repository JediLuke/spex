# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.2.0] - 2026-07-27

### Added
- **Reusable givens** — `SexySpex.Givens` with `register_given/3`. Shared givens
  become public functions on the defining module and are pulled into a spex file
  with a plain Elixir `import`.
- **Boundary enforcement** — `boundary` dependency and the `Mix.Tasks.Compile.Spex`
  compiler, so spex files are checked against public interfaces at compile time.
  See `docs/BOUNDARY_ENFORCEMENT.md`.
- **Stale spex runs** — `mix spex --stale` runs only spex files that changed or
  that reference changed modules; `--force` resets the tracking manifest.
- **JSONL failure output** — `mix spex --jsonl [PATH]` writes failures as JSONL
  (defaults to `spex_failures.jsonl`) for machine consumption.
- **Custom formatters** — `mix spex --formatter` to swap the ExUnit formatter.
- **Error log crash detection** — spex runs surface crashes reported through the
  error logger rather than silently passing.
- `--trace` and `--slowest N` passthrough to ExUnit.

### Changed
- **BREAKING: context is passed as a function argument**, matching ExUnit style,
  instead of being threaded implicitly. Step bodies now take an explicit
  `context` argument and return `{:ok, context}`.
- **Output is quiet by default.** The previous detailed Reporter output now
  requires `--verbose`.

### Fixed
- Modifier keys use atoms rather than strings.

## [0.1.0] - 2024-07-06

### Added
- Initial release of Spex framework
- Given-When-Then DSL for executable specifications
- Built on ExUnit with AI-optimized features
- `Spex.Helpers` module with semantic helper functions
- `mix spex` command for running specifications
- Manual mode with interactive step-by-step execution
- Built-in support for Scenic GUI testing
- Context flow between test steps
- Framework setup helpers for application lifecycle management
- Comprehensive documentation and examples

### Features
- **Core DSL**: `spex`, `scenario`, `given_`, `when_`, `then_`, `and_` macros
- **Semantic Helpers**: `start_scenic_app/2`, `can_connect_to_scenic_mcp?/1`, `application_running?/1`
- **Manual Mode**: Interactive testing with IEx shell integration
- **Mix Integration**: Dedicated `mix spex` command with proper lifecycle management
- **GUI Testing**: Built-in helpers for Scenic applications with MCP server integration
- **Documentation**: Comprehensive guides in `/docs` directory

### Architecture
- Built on ExUnit for reliability and compatibility
- Controlled execution environment via `mix spex` only
- Automatic compilation and application lifecycle management
- Clean separation between framework and user code