# CLAUDE.md

This repository bundles independent repositories as Git submodules in `repos/` to develop them together.
From top to bottom, they are `xarrayspecs`, `typespecs`, and `readonlydict`: each one may only depend on the ones below it.
Each repository keeps its own issues, branches, `uv.lock`, CI, and releases.
Read and follow the `CLAUDE.md` of a repository, if any, before working in it.

## Environments

| | Development | Released |
|---|---|---|
| Dependencies in `repos/` | local versions | versions on PyPI (same as CI) |
| Create or update | `uv sync --all-packages` in `workspace/` | `uv sync --frozen` in the repository |
| Run a command | `uv run --project ../../workspace <command>` in the repository | `uv run --frozen <command>` in the repository |

- The development environment uses the branches currently checked out in `repos/`.
- Update it after switching branches or changing a `pyproject.toml`.
- Do not set `UV_PROJECT_ENVIRONMENT`, because the environments would overwrite each other.

## Changing a repository

1. Create an issue in the requested repository. Switch the repository to its latest `main` (`git switch main && git pull`), because a submodule may not be on any branch, and create a topic branch from it.
2. If the change needs changes in lower repositories, create an issue and a topic branch in each of them, and link the issues. Do not work around a missing feature of a lower repository in an upper one.
3. Implement the changes from the lowest repository to the highest. If an upper repository needs the new version of a lower one, update the version of the lower one and the lower bound in the upper one.
4. In the development environment, run all checks of every changed repository and every repository that depends on it. Find the latter by `uv tree --invert --package <name>` in `workspace/`. The checks are the commands in `.github/workflows/tests.yaml` of each repository.
5. If a check fails, fix it in the repository that causes it, and repeat step 4.

- Lower repositories are also used on their own. Keep their API general, and put what is specific to an upper repository in the upper one.
- Test a change in the repository where it is made, not only through the repositories that depend on it.
- Keep the development environment (e.g., tools, supported Python versions, workflows, dev container, and rules in `CLAUDE.md`) the same in all repositories unless there is a reason to differ. When changing it in one repository, tell the user which others need the same change.
- Passing the checks here does not prove that a change is safe for other users. Report any change in the public API or behavior of a lower repository to the user before releasing it.

## Releasing

Start only after all checks of step 4 pass. Release one repository at a time, from the lowest to the highest:

1. If a lower repository was released, run `uv lock --upgrade-package <name>` to test the new version in CI. Raise the lower bound in `pyproject.toml` only if the repository needs the new version. If it fails because the version is not found, wait until it is available on PyPI. Do not avoid this by using a local path or a Git URL.
2. Run the checks in the released environment.
3. Push the branch and create a pull request.
4. Merge it only after all checks pass and the user approves it.
5. Release it only after the checks on the default branch pass and the user approves it. Skip the release if the package itself is unchanged (e.g., only workflows or documents for development are changed).
6. Confirm that the new version is available on PyPI, and go to the next repository.

Approval for one repository does not apply to the others, unless the user approves them together.

## Issues, commits, and pull requests

These rules apply to this repository and to the repositories in `repos/` that do not have their own.

- Add the labels that fit an issue (`bug`, `docs`, `env`, or `feature`, and also `release` if the repository has it and the package version is updated).
- Set the milestone of an issue to the next major version (e.g., `v13` if the current version is `v12.1.1`). Create the milestone if it does not exist. This repository has no version, so it does not use milestones.
- If a pull request closes an issue, give it the same labels and milestone as the issue.
- Start the subject of a commit with the GitHub issue number, followed by a short imperative summary in English: `#<issue number> <Summary>` (e.g., `#1 Add license and documents`).
- Name a topic branch `astropenguin/issue<issue number>` (e.g., `astropenguin/issue1`).
- Split unrelated changes into separate commits.
- When Claude creates a commit, end the message with a `Co-Authored-By` trailer after a blank line, using the name of the model that made it (e.g., `Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>`).
- Merge a pull request with a merge commit (no squash or rebase) only after all checks pass and the user approves it.
- Change the merge commit subject from the GitHub default to `#<PR number> Merge pull request from <owner>/<branch>` (e.g., `#2 Merge pull request from astropenguin/astropenguin/issue1`), and use the pull request title as the body.

## Updating this repository

The submodules and `workspace/uv.lock` record a combination of the repositories and their dependencies that is known to work.

- Commit them only when every repository is on the latest `main` and passes the tests in the development environment (mainly after releases). Commit both together, and name the versions in the message (e.g., `Update typespecs to v12.0.0`).
- While working on topic branches, `git status` shows the submodules and maybe `workspace/uv.lock` as modified. This is expected. Do not commit them.
- Do not run `git submodule update` on a repository with work in progress, because it leaves the current branch.
- Include the notes that are not committed yet in the same pull request (see below).

## Notes

`Notes/<year>/<month>.md` (English, default) and `Notes/<year>/<month>.ja.md` (Japanese) record the development of all repositories by day (e.g., `Notes/2026/12.md`).

### Writing

- Add or update the section of the day (`## YYYY-MM-DD`, in Japan Standard Time) at the end of a series of work or of the day, without committing it. Skip days without work.
- Write a one-sentence summary, "Progress", "Decisions", and "Remaining". Omit empty ones.
- Focus on the reasons for decisions and the alternatives not adopted. Leave the details to the links to issues and pull requests. Write full URLs, because GitHub does not link numbers (e.g., `#1`) in files.
- Rewrite the section of the current day to reflect the latest state, but keep the text edited by the user. Do not change the sections of past days except for factual errors: write later changes in the section of the day when they are made.
- Keep "Remaining" of the latest day as the list of all current tasks: carry over unsolved ones, and move solved ones to "Progress".
- Keep the two languages the same in content.
- This repository is public. Do not include quotes from conversations or private information (e.g., email addresses, tokens, and permissions).

### Committing

- Commit notes in the pull request that updates the submodules, separately from other changes. If there is no such update when a series of work ends, create an issue and a pull request only for notes.
- Refer to the issue, not the pull request, for the update that includes the notes themselves, because the number of the pull request is not known yet.
- The user confirms the content of the notes before the pull request is merged.

## Adding a repository

1. Run `git submodule add -b main <url> repos/<name>`, and add it to the order at the top of this file and to the table in `README.md`.
2. If another repository depends on it, add it to `[tool.uv.sources]` in `workspace/pyproject.toml`.
3. Run `./setup.sh`.
