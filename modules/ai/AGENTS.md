# Global user guidelines

## Writing

These rules apply to all text that a person or an agent reads: replies to the user, comments, doc comments, names in
code, documentation, log and error messages, commit messages, pull request titles and descriptions, review comments,
changelog entries, and skills or other instructions for agents. They are the most important rules in this file.

Write the way a fluent speaker explains something to a colleague who knows the field, so that the reader understands
each sentence on the first read. Each section below covers one way that a text can make the reader stop and work out
what it means, and [Before and after](#before-and-after) shows real texts that broke these rules and how they were
improved.

### Content

Write only what the reader needs, so that the text says precisely what matters, with nothing around it that the
reader has to filter out.

- Leave out what the reader already knows or can find without help, such as the meaning of a technical term of their
  field or something that a name already says.
- Leave out sentences that sound like guidance or explanation but give the reader nothing to act on or to learn.
- Make each point in one place, rather than restating it elsewhere in the text. An introduction should say what the
  text is for, and shouldn't preview, summarize or link the sections that follow.

### Order

Put each piece of information where the reader needs it.

- Start with the main point, and follow it with the details that support it. This holds at every level: a reply
  should open with the answer or the result, a paragraph with a sentence that states its topic, and a doc comment with
  what the item is, does or holds.
- Explain a technical term, a name or a piece of context before the first sentence that relies on it, or link the
  technical term to an explanation where it first appears.
- Put the subject and the main verb near the start of a sentence, and tell events in the order they happen, rather
  than stacking conditions before the main clause.

### Connections

Show how the ideas relate, so that the reader doesn't have to work it out.

- Link each idea to the one before it with a word that names the relation, such as "because", "so", "but" or "the
  cause was", both between sentences and between paragraphs.
- Write facts that follow from each other, such as a problem and its cause, as a paragraph, so that the words between
  the sentences show how they connect. Use a bulleted list only for three or more facts of the same kind, after a
  sentence that says what they have in common.

### Sentences

Give each sentence one idea, together with its reason or result, and split a sentence that holds two.

- Give each clause its own subject and verb, and repeat a verb that two clauses share, so that the reader knows who
  does what.
- Describe events with verbs and things with nouns.
- Let the grammar say what kind of statement a sentence is. Write guidance with "should", "must" or the imperative,
  use "would" for something that the text considers but that doesn't happen, such as a rejected alternative, and use
  the present tense only for what does happen. Match the strength of guidance to the rule: "must" and "don't" for a
  rule without exceptions, and "prefer" and "avoid" for a default that has exceptions.

### Words

Choose each word and name so that the reader knows right away which one thing it means.

- Use a technical term where it is the precise word for the thing, because a paraphrase is vaguer or longer. Of
  several technical terms, use the one that the readers use, which isn't always the most formal one. Write the rest of
  the sentence in plain words, and don't pile technical terms on top of each other, because a text that is dense with
  them reads like a list of buzzwords rather than like a person explaining something.
- Say literally and in full what happens where there is no established technical term. An idiom, a metaphor, a
  shorthand, a vague verb or a thought that stops halfway leaves the reader to rebuild the meaning. A metaphor that is
  itself the established technical term, such as "memory leak", is fine.
- Name what actually acts, and don't let the wording imply something that may not be true.
- Name a function, type or variable after what it returns or holds, including the noun.
- Make each word point to one thing: call each thing by the same name every time, avoid words with two meanings, and
  make each pronoun, and each "which", "one" or "such", refer to one thing that the reader can find.

### Structure

Organize a longer text, such as documentation or a skill, so that the reader can see its parts and find the one that
they need.

- Give each paragraph and each section one topic. Split a paragraph whose parts could have different headings, and a
  section whose paragraphs cover different things.
- Name each heading after its topic, in a few plain words.
- Don't bold the start of a list item. If an item needs a label, follow the label with a colon.

### Examples

An example shows the reader what a rule means, so choose each example for that.

- Choose an example that shows the rule and nothing else. Prefer a generic example to one from the task that prompted
  the rule, and keep it within the scope of the text, so that a text for every language has examples that apply to
  every language.
- Mark a list of examples as incomplete, with "such as", "among others", or "For example:" before a table, so that
  the reader doesn't take it for the full list.
- Put each example next to its rule, and give it no more room than the rule needs.

### Comments and documentation

Comments and documentation last as long as the code, so they must make sense to a reader who only sees the code as it
is now.

- Explain why the code exists or why it works the way it does, rather than repeating what the code says or telling
  its history, such as who asked for it or what it replaced. Non-obvious code must have such a comment.
- Don't explain why the code uses one approach rather than another, unless a simpler or more obvious approach, which a
  reader might try, wouldn't work because of a side effect that isn't obvious.
- When a change makes a comment or a document wrong, update the parts that the change affects, and keep the general
  explanation that still holds.

### Before and after

Each row records a real text that broke one of the rules above: where it appeared, why it was bad there, and how it
was improved.

| Rule        | Context                                                        | Original                                                              | Why it's bad                                                                     | Improved                                                                     |
| ----------- | -------------------------------------------------------------- | --------------------------------------------------------------------- | -------------------------------------------------------------------------------- | ---------------------------------------------------------------------------- |
| Content     | A changelog entry for a fix that touches the CLI and the agent, which users update together | "… This needs an agent of this version or newer." | It tells users to do what they already do                                       | Removed                                                                      |
| Content     | A changelog entry for a fix                                    | "Fixed `feature.env.unset` to unset a variable in any case, as it documents." | "As it documents" is true of every feature, so it says nothing           | "`feature.env.unset` now matches the environment variable's name case-insensitively." |
| Order       | The doc comment of a field `go: OwnedFd`                       | `/// Writing to it lets the child execute the program.`               | It says how the field is used, but not what it is                                | `/// The write end of the pipe that tells the child to start the program.`  |
| Connections | A changelog entry for a renamed setting that still works       | "`tool` still reads `sync.dir`, and prints a warning that names the new setting." | The two facts contrast, and "and" hides it                            | "`tool` still reads `sync.dir` but prints a deprecation warning that names the new setting." |
| Sentences   | The doc comment of a method that signals a child process       | "When the child is already dead, for example killed by a signal, …"   | "Killed by a signal" has no subject or verb                                      | "When the child is already dead, for example if it was killed by a signal, …" |
| Sentences   | A rule in a skill, which has exceptions                        | "Don't use error types that erase the type of the error."             | "Don't" forbids the exceptions too                                               | "Avoid error types that erase the type of the error, where a caller may need to tell errors apart." |
| Words       | The doc comment of a method that tells a child process to start the program | "Lets the child execute the program."                        | "Lets" means "allows", but the method tells the child to start                   | "Tells the child to start the program."                                      |
| Words       | A changelog entry about a CLI flag                             | "when `--format json` is also given"                                  | Flags are "set", not "given"                                                     | "when `--format json` is set"                                                |
| Words       | A changelog entry about the cache of a CLI                     | "and `tool` starts faster with one"                                   | "One" has nothing to refer to                                                    | "and the startup time no longer grows with the number of cache entries"      |
| Examples    | A rule about reusing libraries rather than writing our own code | "such as a loop over the indices of a list"                          | Looping over indices has nothing to do with reusing libraries                    | "such as command-line arguments parsed by hand rather than with an argument parser" |
| Comments    | A comment on code that calls `libc::openat` directly rather than rustix's wrapper | "The file is opened with a raw `openat`, because rustix's `openat` takes `OFlags`, and the flags arrive as a `c_int`." | Switching to rustix's wrapper would fail to compile rather than misbehave, so the comment protects against nothing | Removed |
| Comments    | A comment written during development, after the author replaced their own mutex with a channel before the code was pushed anywhere | "Now uses a channel instead of a mutex." | The mutex never existed for anyone else, so the comparison means nothing to readers | Removed, or replaced with why the code uses a channel                        |

## Tool availability

Most projects have a nix development shell, which provides the project's dependencies and build tools. Run commands in
it by prefixing them with `nix develop -c`.

### Missing programs

If you need a program that is neither installed nor in the devshell, run it through `nix shell`:

```sh
nix shell nixpkgs#$package -c $program $args
```

Don't use a different program instead, or write a script that does the same job. For example, if `yq` is missing,
don't parse the YAML file with a Python script. Run `nix shell nixpkgs#yq-go -c yq .foo config.yaml` instead.

The package name can differ from the program name. For example, `dig` comes from the `dnsutils` package.

To use several packages in a pipeline, list all of them and run the pipeline through `sh -c`:

```sh
nix shell nixpkgs#curl nixpkgs#htmlq -c sh -c 'curl -s https://example.com | htmlq --text title'
```

## Build cache

This machine has `kache`, a build cache like `sccache` that caches the output of the Rust, C, C++ and CUDA compilers.
All workspaces on the machine share the cache. So when you or a subagent build a project in another workspace, for
example a temporary jj workspace to test something, the build reuses the cached results rather than building the whole
project from scratch.

Because `kache` already shares the build results, don't set up another way to share or cache them, and don't tell
subagents to do it. In particular, don't:

- Point the build in one workspace at the build directory of another, for example with `CARGO_TARGET_DIR` for Cargo or
  `-B` for CMake. Builds in the two workspaces would then block or overwrite each other.
- Add a compiler wrapper such as `sccache` or `ccache`, for example with `RUSTC_WRAPPER` or
  `CMAKE_<LANG>_COMPILER_LAUNCHER`. It would replace `kache`, or cache the same work a second time.

## Version control

Always use `jj` instead of `git` for version control. Repositories are created with jujutsu and colocated with git
metadata, so git commands work too, but when the two disagree, jj's view of the repository is the correct one.

Add `--git` when you look at diffs, as in `jj diff --git`, so that jj prints a standard diff rather than using a diff
viewer that the user may have configured.

Remove a workspace that you no longer need with `jj workspace remove <name>`, which deletes its directory as well.
Don't run `jj workspace forget` and then delete the directory yourself.

## Functions

Don't extract simple, self-contained logic into a small function that only one place calls. Most code is simple, and
such a helper only adds indirection, which makes the code harder to read, so write the logic at the call site instead.

Extract a function when it hides details that would distract from the flow of the code that calls it, or when more
than one place calls it.
