# Contributing to the course notes

## Adding a note

Notes live in `modules/NN-topic/` and are numbered in reading order:

```text
modules/02-yocto/1.setup-environment.md
modules/02-yocto/2.build-image.md
```

To add one, use the helper — it picks the next free number automatically:

```shell
make new-note MODULE=02-yocto TITLE="Add a systemd service"
```

This creates `modules/02-yocto/<N>.add-a-systemd-service.md` with a starter
template and generates its table of contents.

## Adding a module

1. Create the directory: `modules/NN-topic-slug/`
2. Add `README.md` with the module objective, prerequisites, and a note index.
3. Register it in the course map table at the top of the root `README.md`.
4. Run `make index` to regenerate `docs/INDEX.md`.

## Adding a lab

Labs go in `labs/` and are prefixed with the module number:

```text
labs/lab-02-01-build-core-image-minimal/
```

Each lab directory contains a `README.md` with:

- **Goal** — what the learner will be able to do afterwards.
- **Prerequisites** — hardware, tools, and prior labs.
- **Steps** — numbered, each with the exact command and expected output.
- **Verification** — how to prove it worked.
- **Findings** — left blank; the learner fills this in.

## Style rules

- Start the file with a single `#` H1 heading, then use `##` and below.
- Every note and module README carries a `## Table of contents` section.
  Run `make toc` after adding or renaming a heading — do not write it by hand.
- Fenced code blocks always specify a language (`shell`, `c`, `python`, `text`).
- Shell blocks use `shell`; plain program output uses `text`.
- One sentence per line in prose paragraphs (easier to diff and review).
- Prefer a link to a citation over paraphrasing a manual page.
- Use `--` for flags, and quote paths that contain spaces.

These are enforced by `markdownlint`; run `make lint` before committing.

## Commit messages

```text
module: add note on Yocto layer priorities

Adds the priority ordering rules for bblayers.conf and shows how to
override them for a custom meta-layer.
```

Prefix with the area touched: `module:`, `lab:`, `docs:`, `build:`, `ci:`.
