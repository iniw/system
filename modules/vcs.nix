let
  user = {
    name = "Vinicius Deolindo";
    email = "git@vini.cat";
  };
in
{
  homeManagerModule = { pkgs, inputs, ... }: {
    imports = [ inputs.jj-gh.homeManagerModules.default ];

    programs = {
      git = {
        enable = true;

        settings = {
          inherit user;
        };

        ignores = [
          ".DS_Store"
          "scratch"
          "result"
        ];
      };

      jujutsu = {
        enable = true;

        settings = {
          aliases = {
            # "Long log", shows all revisions
            ll = [
              "log"
              "-r"
              "::"
            ];

            # "Log trunk", shows all revisions in `trunk()`
            lt = [
              "log"
              "-r"
              "::trunk()"
            ];

            fork = [
              "util"
              "exec"
              "--"
              (pkgs.writers.writeNu "jj-fork" ''
                # Forks the current repo and configures jj for multi-remote workflow.
                # See: https://docs.jj-vcs.dev/latest/guides/multiple-remotes/#contributing-upstream-with-a-github-style-fork
                def main [] {
                  let trunk = jj config get 'revset-aliases."trunk()"'
                    | parse '{bookmark}@{remote}'
                    | first

                  gh repo set-default $trunk.remote
                  gh repo fork

                  jj config set --repo git.fetch $"['($trunk.remote)', 'upstream']"
                  jj config set --repo git.push $trunk.remote
                  jj config set --repo 'revset-aliases."trunk()"' $"($trunk.bookmark)@upstream"

                  jj git fetch

                  jj bookmark track $trunk.bookmark
                }
              '')
            ];

            squash-branch = [
              "util"
              "exec"
              "--"
              (pkgs.writers.writeNu "jj-squash-branch" ''
                # Squash-merges a branch into a new change on top of `trunk()`.
                def main [
                  bookmark: string # Bookmark whose changes should be squash-merged.
                ] {
                  let author = jj log --no-graph --revision $bookmark --template 'author'

                  let trunk = jj config get 'revset-aliases."trunk()"'
                    | parse '{bookmark}@{remote}'
                    | first

                  jj new $trunk.bookmark
                  jj duplicate $"($trunk.bookmark)..($bookmark)" --onto '@'
                  jj squash --from '@::' --into '@' --editor

                  jj metaedit --author $author
                }
              '')
            ];

            merge-trunk = [
              "util"
              "exec"
              "--"
              (pkgs.writers.writeNu "jj-merge-trunk" ''
                # Merges the given bookmark into `trunk()` then advances the bookmark.
                def main [
                  bookmark: string                            # Bookmark that should be merged.
                  --message (-m): string = "meta: merge main" # Message to use for the merge commit.
                ] {
                  jj new $bookmark "trunk()"
                  jj commit --message $message
                  jj bookmark advance $bookmark
                }
              '')
            ];
          };

          ui = {
            default-command = "log";
            movement.edit = true;
            merge-editor = "meld";
          };

          # jj ignores generic $PAGER (see https://github.com/jj-vcs/jj/pull/8497), so tools that run commands in a
          # dumb PTY with PAGER=cat (like coding agents) still trigger `less`, which warns and blocks for input.
          "--scope" = [
            {
              "--when".environments = [
                "TERM=dumb"
                "PAGER=cat"
              ];
              ui.paginate = "never";
            }
          ];

          inherit user;

          revsets = {
            bookmark-advance-from = # jujutsu
              ''
                coalesce(
                  heads(::to & bookmarks() & ~immutable()),
                  heads(::to & bookmarks()),
                )
              '';

            bookmark-advance-to =
              # From: https://github.com/jj-vcs/jj/issues/9055#issuecomment-4024269740
              # jujutsu
              ''
                heads(::@ & mutable() & ~description(exact:"") & (~empty() | merges()))
              '';
          };

          templates = {
            draft_commit_description = # jujutsu
              ''
                concat(
                  coalesce(description, default_commit_description, "\n"),
                  surround(
                    "\nJJ: This commit contains the following changes:\n", "",
                    indent("JJ:     ", diff.stat(72)),
                  ),
                  "\nJJ: ignore-rest\n",
                  diff.git(),
                )
              '';
          };
        };

        gh = {
          enable = true;

          aliases.pr = "pr";
        };
      };

      gh = {
        enable = true;

        settings.git_protocol = "ssh";
      };

      difftastic = {
        enable = true;

        jujutsu.enable = true;
        git.enable = true;

        options = {
          syntax-highlight = "off";
        };
      };
    };

    home.packages = with pkgs; [
      hut

      # Used by jj to track changes to the working copy in large repositories
      # See: https://docs.jj-vcs.dev/latest/config/#watchman
      watchman

      # Merge resolution tools
      meld
      mergiraf
    ];
  };
}
