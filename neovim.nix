{
  vimPlugins,
  awesomeNeovimPlugins,
  lombok,
  strings,
  homeDirectory,
  custom-plugins,
  ...
}:
{
  enable = true;
  defaultEditor = true;
  viAlias = true;
  vimAlias = true;

  plugins = with vimPlugins; [
    nvim-treesitter.withAllGrammars

    nvim-lspconfig

    #nvim-java
    nvim-jdtls
    spring-boot-nvim

    mini-extra
    mini-icons
    mini-files
    mini-completion
    mini-cursorword
    mini-animate
    mini-statusline
    mini-tabline
    mini-git
    mini-surround
    mini-trailspace
    mini-pick

    gh-nvim
    tokyonight-nvim
    auto-dark-mode-nvim
  ] ++ (
    with awesomeNeovimPlugins; [
      # themes
      token
      citruszest-nvim
      interlinked-nvim

      # other
      nvim-metals
    ]
  ) ++ (
    with custom-plugins; [
      intellij-lsp-nvim
      christmas-nvim
      nord-light-nvim
    ]
  );

  initLua = let
    contents0 = builtins.readFile ./lua/neovim_init.lua;
    contents1 = strings.replaceString "<<LOMBOK>>" "${lombok.outPath}" contents0;
    contents2 = strings.replaceString "<<HOME>>" homeDirectory contents1;
  in contents2;
}
