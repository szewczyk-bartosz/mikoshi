{config, ...}: let
  hmFor = config.flake.lib.hmFor;
  hmClass = config.flake.modules.homeManager;
in {
  flake.modules.nixos.neovim = {
    config,
    lib,
    ...
  }: {
    config = lib.mkIf config.mikoshi.neovim.enable {
      home-manager.users = hmFor config.mikoshi.meta.users hmClass.neovim;
    };
  };

  # Ctrl+h/j/k/l move between tmux panes, or between neovim splits when the
  # pane is neovim (smart-splits sets @pane-is-vim)
  flake.modules.homeManager.neovim = {
    config,
    lib,
    ...
  }: {
    config = lib.mkIf config.mikoshi.tmux.enable {
      # tmux.nix sets extraConfig with mkDefault; a plain value here would win
      # and drop its lines, the same priority merges them
      programs.tmux.extraConfig = lib.mkDefault ''
        bind-key -n C-h if -F "#{@pane-is-vim}" 'send-keys C-h' 'select-pane -L'
        bind-key -n C-j if -F "#{@pane-is-vim}" 'send-keys C-j' 'select-pane -D'
        bind-key -n C-k if -F "#{@pane-is-vim}" 'send-keys C-k' 'select-pane -U'
        bind-key -n C-l if -F "#{@pane-is-vim}" 'send-keys C-l' 'select-pane -R'
        bind-key -T copy-mode-vi C-h select-pane -L
        bind-key -T copy-mode-vi C-j select-pane -D
        bind-key -T copy-mode-vi C-k select-pane -U
        bind-key -T copy-mode-vi C-l select-pane -R
      '';
    };
  };
}
