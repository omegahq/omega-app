{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    agent-sandbox.url = "github:archie-judd/agent-sandbox.nix";
  };

  outputs = {
    self,
    nixpkgs,
    agent-sandbox,
  }: let
    systems = [
      "aarch64-linux"
      "x86_64-linux"
    ];
    forAllSystems = f:
      nixpkgs.lib.genAttrs systems (
        system:
          f {
            inherit system;
            pkgs = import nixpkgs {
              inherit system;
              config = {
                android_sdk.accept_license = true;
                allowUnfree = true;
              };
            };
          }
      );
  in {
    formatter = forAllSystems ({pkgs, ...}: pkgs.alejandra);
    devShells = forAllSystems (
      {
        pkgs,
        system,
      }: let
        buildToolsVersion = "28.0.3";
        androidComposition = pkgs.androidenv.composeAndroidPackages {
          includeNDK = true;
          includeEmulator = true;
          includeSystemImages = true;
          buildToolsVersions = [buildToolsVersion "36.0.0"];
          platformVersions = ["36"];
          abiVersions = ["armeabi-v7a" "arm64-v8a" "x86_64"];
          ndkVersions = ["28.2.13676358"];
          cmakeVersions = ["3.22.1"];
          systemImageTypes = ["default" "google_apis_playstore"];
          extraLicenses = [
            "android-sdk-preview-license"
            "android-sdk-arm-dbt-license"
            "intel-android-extra-license"
            "android-googletv-license"
            "android-googlexr-license"
            "google-gdk-license"
            "mips-android-sysimage-license"
            "microxr-sysimage-license"
          ];
        };
        androidSdk = androidComposition.androidsdk;
        flutter = pkgs.flutter;
        jdk = pkgs.jdk17;
        sbx = agent-sandbox.lib.${system};
        agy-sandboxed = sbx.mkSandbox {
          pkg = pkgs.antigravity-cli;
          binName = "agy";
          outName = "agy-sandboxed";
          allowedPackages = sbx.commonTools;
          rwDirs = ["$HOME/.gemini"];
          allowedDomains = {
            "antigravity.google" = "*";
            "googleapis.com" = "*";
            "accounts.google.com" = "*";
            "raw.githubusercontent.com" = ["GET" "HEAD"];
            "api.github.com" = ["GET" "HEAD"];
          };
        };
      in {
        default = pkgs.mkShell {
          packages = [
            androidSdk
            jdk
            flutter
            pkgs.git
            pkgs.direnv
            pkgs.nixd
            pkgs.alejandra
            pkgs.docker
            pkgs.docker-compose
            pkgs.supabase-cli
            pkgs.sqlite-interactive
            pkgs.pkg-config
            agy-sandboxed
          ];
          env = {
            LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath [pkgs.libpulseaudio];
            ANDROID_HOME = "${androidSdk}/libexec/android-sdk";
            ANDROID_SDK_ROOT = "${androidSdk}/libexec/android-sdk";
            FLUTTER_SDK = "${flutter}";
            JAVA_HOME = "${jdk}/lib/openjdk";
            GRADLE_OPTS = "-Dorg.gradle.project.android.aapt2FromMavenOverride=${androidSdk}/libexec/android-sdk/build-tools/${buildToolsVersion}/aapt2";
          };
        };
      }
    );
  };
}
