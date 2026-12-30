# xarrayspecs-dev

Development environment for Xarrayspecs and the packages it depends on

This repository bundles the following independent repositories to develop them together.
It is not a Python package: each package is tested and released in its own repository.

| Repository | Depends on |
|---|---|
| [xarrayspecs](https://github.com/astropenguin/xarrayspecs) | typespecs, readonlydict |
| [typespecs](https://github.com/astropenguin/typespecs) | readonlydict |
| [readonlydict](https://github.com/astropenguin/readonlydict) | - |

## Setup

Clone this repository and open it in the dev container.
It runs `setup.sh`, which gets the repositories in `repos/` (Git submodules) and creates the environments.
If you do not use the dev container, install [uv](https://docs.astral.sh/uv/) and run:

```shell
./setup.sh
```

Repositories that already exist in `repos/` are not changed, so it is safe to run it again.

The submodules and `workspace/uv.lock` record a combination of versions that is known to work.
A new submodule is not on any branch, so switch to `main` before changing it:

```shell
git switch main && git pull
```

## Usage

Run commands in the directory of each repository (e.g., `repos/xarrayspecs`).

With the local versions of all repositories:

```shell
uv run --project ../../workspace pytest tests
```

With the released versions of the dependencies (same as CI):

```shell
uv run --frozen pytest tests
```

After switching branches or changing a `pyproject.toml`, update the local versions in `workspace/`:

```shell
uv sync --all-packages
```

See [CLAUDE.md](CLAUDE.md) for how to make and release changes across the repositories.

## Notes

[notes/](notes) records the development of all repositories by day: what was done, and why it was decided.
There is a file for each month in English (e.g., [notes/2026/12.md](notes/2026/12.md)) and Japanese (e.g., [notes/2026/12.ja.md](notes/2026/12.ja.md)).

## Where to open issues

- Changes in a single package: the repository of the package
- Plans across packages, and changes in this environment: this repository
