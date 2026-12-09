{ pkgs, ... }:

{
  # AstroNvim needs these tools to build parsers and install plugins. The
  # installer itself is a per-user Home Manager unit, not a system user unit;
  # otherwise it also runs inside the SDDM greeter account.
  environment.systemPackages = with pkgs; [ gcc gnumake tree-sitter unzip ];
}
