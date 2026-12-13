# Global user guidelines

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

## Version control

Always use `jj` instead of `git` for version control. Repositories are created with jujutsu and colocated with git
metadata, so git commands work too, but when the two disagree, jj's view of the repository is the correct one.

Add `--git` when you look at diffs, as in `jj diff --git`, so that jj prints a standard diff rather than using a diff
viewer that the user may have configured.

Remove a workspace that you no longer need with `jj workspace remove <name>`, which deletes its directory as well.
Don't run `jj workspace forget` and then delete the directory yourself.

Before a pull request exists (or for unpushed commits), rewrite history so fixes fold into the commit that introduced
the problem rather than piling up fixup commits. Once commits are pushed to a pull request, never rewrite or force-push
them without asking; add new commits on top instead.
