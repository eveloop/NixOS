# Graphical desktop applications (non-media)
{ pkgs, ... }:

{
  home.packages = [
    pkgs.handy
    pkgs.librewolf
    pkgs.pinta
    pkgs.planify
    pkgs.sparrow
  ];
}
