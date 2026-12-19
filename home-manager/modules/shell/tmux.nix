{ pkgs, lib, ... }:
let
  # .tmux.conf is shared with server-setup.sh, which installs plugins through tpm. Here the
  # plugins come from nixpkgs, so the tpm lines are left out and the rest is used as is.
  usesTpm = line: lib.hasPrefix "set -g @plugin" line || lib.hasPrefix "run '~/.tmux/plugins/tpm" line;
  sharedSettings = lib.concatStringsSep "\n"
    (lib.filter (line: !(usesTpm line)) (lib.splitString "\n" (builtins.readFile ./.tmux.conf)));
in
{
  programs.tmux = {
    enable = true;
    plugins = with pkgs; [
      tmuxPlugins.sensible
      tmuxPlugins.vim-tmux-navigator
      tmuxPlugins.yank
      {
        plugin = tmuxPlugins.resurrect;
        extraConfig = ''
          set -g @resurrect-capture-pane-contents 'on'
        '';
      }
      {
        plugin = tmuxPlugins.continuum;
        extraConfig = ''
          set -g @continuum-restore 'on'
          set -g @continuum-save-interval '15'
        '';
      }
    ];
    extraConfig = sharedSettings;
  };
}
