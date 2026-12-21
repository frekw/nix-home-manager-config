{
  pkgs,
  config,
  user,
  lib,
  ...
}:
{
  options.modules.programs = {
    zsh = {
      enable = lib.mkEnableOption "zsh";
      hostname-in-prompt = lib.mkEnableOption "hostname-in-prompt";
      # Needs this repo checked out at ~/src/priv/nix-home-manager-config.
      rebuild-aliases = lib.mkEnableOption "build/switch aliases for the local flake checkout";
    };
  };

  config = lib.mkIf config.modules.programs.zsh.enable {
    home-manager.users.${user.username} = {
      imports = [
        (
          { config, ... }:
          {
            programs.zsh.dotDir = "${config.xdg.configHome}/zsh";
          }
        )
        {
          programs.zsh.shellAliases = lib.mkIf config.modules.programs.zsh.rebuild-aliases (
            if pkgs.stdenv.hostPlatform.isDarwin then
              {
                switch = "darwin-rebuild build --flake ~/src/priv/nix-home-manager-config && sudo ./result/activate && rm -rf result";
              }
            else
              {
                build = "cd ~/src/priv/nix-home-manager-config && nix flake check && cd -";
                switch = "nixos-rebuild switch --flake ~/src/priv/nix-home-manager-config --sudo";
              }
          );
        }
      ]
      ++ lib.optional pkgs.stdenv.hostPlatform.isDarwin ./home-darwin.nix;

      programs = {
        bat = {
          enable = true;
        };

        eza = {
          enable = true;
          enableZshIntegration = true;
        };

        fzf = {
          enable = true;
          package = pkgs.unstable.fzf;
          enableZshIntegration = true;
        };

        zsh = {
          defaultKeymap = "viins";
          enable = true;
          shellAliases = {
            ".." = "cd ..";
            grep = "grep --color=auto";
            kc = "kubectl";
            diff = "diff --color=auto";
            szsh = "source ~/.zshrc";
            cat = "bat";
            garbage = "nix-collect-garbage";
            reload = "switch && garbage";
            current-commit = ''
              git log -1 --pretty=format:'%h' | tr -d '
              ' | pbcopy'';
            lock = "pmset displaysleepnow";
            "nix-sha256" = "nix-hash --to-base32 --type sha256";
          };
          autosuggestion.enable = true;
          enableCompletion = true;
          autocd = false;
          history = {
            save = 50000;
            size = 50000;
            share = true;
          };
          initContent = builtins.concatStringsSep "\n" [
            (builtins.readFile ./scripts/init.sh)
            (
              if config.modules.programs.zsh.hostname-in-prompt then
                ''
                  setopt PROMPT_SUBST
                  export PROMPT='%F{blue}[%m] %F{white}%2~ %(?.%F{green}.%F{red})→%f '
                  export RPROMPT=
                ''
              else
                ''
                  setopt PROMPT_SUBST
                  export PROMPT='%F{white}%2~ %(?.%F{green}.%F{red})→%f '
                  export RPROMPT=
                ''
            )
            ''
              _nix_direnv_bridge_hook() {
                if [[ -n "$DIRENV_ZSH_RC" && "$LAST_LOADED_DIRENV_ZSH_RC" != "$DIRENV_ZSH_RC" ]]; then
                  if [[ -f "$DIRENV_ZSH_RC" ]]; then
                    source "$DIRENV_ZSH_RC"
                    # Store the path so we don't source it repeatedly on every 'ls' or 'cd'
                    export LAST_LOADED_DIRENV_ZSH_RC="$DIRENV_ZSH_RC"
                    echo "❄️ direnv zsh loaded..."
                  fi
                fi
              }

              # Hook into the direnv reload cycle
              autoload -Uz add-zsh-hook
              add-zsh-hook precmd _nix_direnv_bridge_hook
            ''
          ];

          profileExtra = ''
            idconvert() {
              syb -env production idconvert $1
            }
          '';

          plugins = [
            {
              name = "zsh-autosuggestions";
              src = pkgs.fetchFromGitHub {
                owner = "zsh-users";
                repo = "zsh-autosuggestions";
                rev = "v0.6.4";
                sha256 = "0h52p2waggzfshvy1wvhj4hf06fmzd44bv6j18k3l9rcx6aixzn6";
              };
            }
            {
              name = "wting";
              src = pkgs.fetchFromGitHub {
                owner = "wting";
                repo = "autojump";
                rev = "release-v22.5.3";
                sha256 = "1rgpsh70manr2dydna9da4x7p8ahii7dgdgwir5fka340n1wrcws";
              };
            }
          ];
        };
      };
    };
  };
}
