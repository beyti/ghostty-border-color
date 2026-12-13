{
  description = "A different border color for each Ghostty terminal";
  outputs = { self }: {
    homeManagerModules.default = import ./module.nix;
  };
}
