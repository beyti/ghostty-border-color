# Home Manager module. Needs programs.ghostty and programs.zsh to be managed by
# Home Manager too, since it adds to their config.
{ config, lib, pkgs, ... }:
let
  cfg = config.programs.ghostty-border-color;
  ghostty-color = pkgs.writeShellScriptBin "ghostty-color" (builtins.readFile ./ghostty-color);
in
{
  options.programs.ghostty-border-color.enable =
    lib.mkEnableOption "a different border color for each Ghostty terminal";

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = pkgs.stdenv.hostPlatform.isDarwin;
        message = "programs.ghostty-border-color only supports macOS.";
      }
      {
        assertion = config.programs.ghostty.enable && config.programs.zsh.enable;
        message = "programs.ghostty-border-color needs programs.ghostty.enable and programs.zsh.enable.";
      }
    ];
    home.packages = [ ghostty-color ];
    # ghostty.conf refers to border.glsl next to it, so keep them in one directory.
    programs.ghostty.settings.config-file = [ "${./.}/ghostty.conf" ];
    programs.zsh.initContent = ''
      if [[ $TERM_PROGRAM == ghostty && -o interactive && -t 1 ]]; then
        ${ghostty-color}/bin/ghostty-color auto 2>/dev/null
      fi
    '';
  };
}
