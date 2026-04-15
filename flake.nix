{
  description = "playwright + webkit + github action experiment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    # Pinned to match @playwright/test version in pnpm-lock.yaml.
    # When updating @playwright/test, update this tag to match.
    # Available tags: https://github.com/pietdevries94/playwright-web-flake/tags
    playwright.url = "github:pietdevries94/playwright-web-flake/1.58.2";
  };

  outputs =
    {
      self,
      nixpkgs,
      playwright,
    }:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
      forEachSystem =
        f:
        nixpkgs.lib.genAttrs supportedSystems (
          system:
          f {
            pkgs = import nixpkgs {
              inherit system;
              overlays = [
                (final: prev: {
                  inherit (playwright.packages.${system}) playwright-test playwright-driver;
                })
              ];
            };
          }
        );

    in
    {
      devShells = forEachSystem (
        { pkgs }:
        {
          default = pkgs.mkShell {
            buildInputs = [
              pkgs.nodejs_25
              pkgs.pnpm
              pkgs.nil
              pkgs.playwright-driver.browsers
            ];
            shellHook = ''
              export PLAYWRIGHT_BROWSERS_PATH="${pkgs.playwright-driver.browsers}"
              export PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1
              export PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS=1
              WEBKIT_DISABLE_DMABUF_RENDERER=1
              LIBGL_ALWAYS_SOFTWARE=1
            '';
          };
        }
      );
    };
}
