{
  lib,
  stdenv,
  fetchurl,
  fetchFromGitHub,
  makeWrapper,
  llvmPackages,
  lld,
  tree-sitter,
  pkgsCross,
}:
let
  version = "0.0.21";

  sources = {
    "aarch64-darwin" = {
      target = "macos-arm64";
      hash = "sha256-bpq0juQCu+wtIqxfz0FKsB0v5frsWlLGIE3x0pkkX1o=";
    };
    "x86_64-linux" = {
      target = "linux-x86_64";
      hash = "sha256-0E2lBSYUqDXYiouPjmpJ0aA1G9uNILBCj3HTlyR6tTw=";
    };
    "aarch64-linux" = {
      target = "linux-arm64";
      hash = "sha256-a2ThYWIYwWDk1CeIz1Wb/4gfRUtFfmDn35b2D/opiHA=";
    };
  };

  source =
    sources.${stdenv.hostPlatform.system}
      or (throw "blood: unsupported platform ${stdenv.hostPlatform.system}");

  # On Linux, Blood requires Clang 16+ (19+ for `ui`) and `ld.lld`. Pairing
  # clang with llvmPackages.bintools ensures `ld.lld` is Nix-wrapped (passing
  # the glibc dynamic linker and library search paths) while `lld` supplies
  # `wasm-ld` for WebAssembly targets. On Darwin, Blood uses Xcode Command Line
  # Tools (`/usr/bin/clang`) natively; `lld` provides `wasm-ld`.
  bloodClang = llvmPackages.clang.override {
    inherit (llvmPackages) bintools;
  };

  runtimePath =
    if stdenv.hostPlatform.isLinux then
      [
        bloodClang
        llvmPackages.bintools
        lld
      ]
    else
      [ lld ];

  # Editor assets from the Blood repository at the matching release tag.
  editorsSrc = fetchFromGitHub {
    owner = "anomalyco";
    repo = "blood";
    tag = "v${version}";
    sparseCheckout = [ "editors" ];
    hash = "sha256-Vw6Qxm2yJZ9cDMkvp6qWe2H6tLeAYtP2drWVxdG6q/g=";
  };

  # Dedicated mirror holding pre-generated `src/parser.c` (ABI 15) alongside
  # `src/scanner.c` and `queries/`, pinned to the rev in editors/zed/extension.toml.
  grammarRev = "53868306130cb4039580b2d12bf9d57684f93ab8";
  grammarVersion = "0.1.0";
  grammarSrc = fetchFromGitHub {
    owner = "anomalyco";
    repo = "tree-sitter-blood";
    rev = grammarRev;
    hash = "sha256-5QUow1++wPsIuoDDuCIO/WQfLENPzgGqlgAFRE8BxIc=";
  };

  treeSitterGrammar = tree-sitter.buildGrammar {
    language = "blood";
    version = grammarVersion;
    src = grammarSrc;
    meta = {
      description = "Tree-sitter grammar for Blood";
      homepage = "https://github.com/anomalyco/tree-sitter-blood";
      license = lib.licenses.mit;
    };
  };

  nvimPlugin = stdenv.mkDerivation {
    pname = "blood-nvim";
    version = grammarVersion;

    dontUnpack = true;
    dontBuild = true;

    installPhase = ''
      runHook preInstall

      mkdir -p "$out/ftdetect" "$out/ftplugin" "$out/parser" "$out/queries/blood"
      cp "${editorsSrc}/editors/nvim/ftdetect/blood.lua" "$out/ftdetect/blood.lua"
      cp "${treeSitterGrammar}/parser" "$out/parser/blood.so"
      cp -r "${treeSitterGrammar}/queries/." "$out/queries/blood/"

      cat > "$out/ftplugin/blood.lua" <<'EOF'
      vim.bo.commentstring = "// %s"
      vim.bo.tabstop = 4
      vim.bo.shiftwidth = 4
      vim.bo.expandtab = true

      pcall(vim.treesitter.start)

      if vim.fn.executable("blood") == 1 then
        local root = vim.fs.root(0, { "workspace.blood", "package.blood" })
        if root then
          vim.lsp.start({
            name = "blood",
            cmd = { "blood", "lsp" },
            root_dir = root,
          })
        end
      end
      EOF

      runHook postInstall
    '';

    meta = {
      description = "Neovim filetype, Tree-sitter grammar, and LSP support for Blood";
      homepage = "https://github.com/anomalyco/blood";
      license = lib.licenses.mit;
    };
  };

  vscodeExtension =
    let
      vscodeExtPublisher = "anomalyco";
      vscodeExtName = "blood";
      vscodeExtUniqueId = "${vscodeExtPublisher}.${vscodeExtName}";
    in
    stdenv.mkDerivation {
      pname = "vscode-extension-${vscodeExtUniqueId}";
      version = grammarVersion;

      src = editorsSrc;

      dontBuild = true;
      dontPatchELF = true;
      dontStrip = true;

      installPhase = ''
        runHook preInstall
        extDir="$out/share/vscode/extensions/${vscodeExtUniqueId}"
        mkdir -p "$extDir"
        cp -r editors/textmate/* "$extDir/"
        runHook postInstall
      '';

      passthru = {
        inherit vscodeExtPublisher vscodeExtName vscodeExtUniqueId;
      };

      meta = {
        description = "Blood language TextMate grammar and syntax highlighting for VS Code";
        homepage = "https://github.com/anomalyco/blood";
        license = lib.licenses.mit;
        platforms = lib.platforms.all;
      };
    };

  zedExtension =
    let
      wasiCc = pkgsCross.wasi32.stdenv.cc;
    in
    stdenv.mkDerivation {
      pname = "zed-extension-blood";
      version = grammarVersion;

      dontUnpack = true;

      nativeBuildInputs = [ wasiCc ];

      # Matches Zed's `ExtensionBuilder::compile_grammar` flags so Zed can load
      # the extension directly from `extensions/installed/blood` without needing
      # network access or downloading wasi-sdk at runtime.
      buildPhase = ''
        runHook preBuild
        ${wasiCc.targetPrefix}clang \
          -fPIC -shared -Os \
          -Wl,--export=tree_sitter_blood \
          -Wl,--max-memory=4294967296 \
          -I "${grammarSrc}/src" \
          "${grammarSrc}/src/parser.c" \
          "${grammarSrc}/src/scanner.c" \
          -o blood.wasm
        runHook postBuild
      '';

      dontPatchELF = true;
      dontStrip = true;

      installPhase = ''
        runHook preInstall
        mkdir -p "$out/grammars"
        cp -r "${editorsSrc}/editors/zed/." "$out/"
        cp blood.wasm "$out/grammars/blood.wasm"
        runHook postInstall
      '';

      meta = {
        description = "Blood language extension and Tree-sitter grammar for Zed";
        homepage = "https://github.com/anomalyco/blood";
        license = lib.licenses.mit;
        platforms = lib.platforms.all;
      };
    };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "blood";
  inherit version;

  src = fetchurl {
    url = "https://github.com/anomalyco/blood/releases/download/v${version}/blood-${version}-${source.target}.tar.gz";
    inherit (source) hash;
  };

  sourceRoot = ".";

  nativeBuildInputs = [ makeWrapper ];

  dontConfigure = true;
  dontBuild = true;
  # Blood hashes its own binary bytes (`BinaryIdentity.image`) to verify the
  # bundled `std-store/sysroot.k2`. Modifying the ELF interpreter or stripping
  # the binary invalidates the precompiled sysroot; on NixOS, `programs.nix-ld`
  # executes the unmodified ELF directly.
  dontPatchELF = true;
  dontStrip = true;
  dontPatchShebangs = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/libexec/blood" "$out/bin" "$out/share/blood" "$out/share/doc/blood"
    cp -a blood blood-dev std-store share "$out/libexec/blood/"
    cp -a LICENSE README.md THIRD-PARTY-NOTICES.md UNICODE-LICENSE.txt "$out/share/doc/blood/"
    chmod 0755 "$out/libexec/blood/blood" "$out/libexec/blood/blood-dev"

    ln -s ../../libexec/blood/share/skill "$out/share/blood/skill"
    ln -s ../../libexec/blood/share/migrations "$out/share/blood/migrations"

    makeWrapper "$out/libexec/blood/blood" "$out/bin/blood" \
      --suffix PATH : "${lib.makeBinPath runtimePath}"
    makeWrapper "$out/libexec/blood/blood-dev" "$out/bin/blood-dev" \
      --suffix PATH : "${lib.makeBinPath runtimePath}"

    runHook postInstall
  '';

  passthru = {
    inherit
      treeSitterGrammar
      nvimPlugin
      vscodeExtension
      zedExtension
      ;
    skill = "${finalAttrs.finalPackage}/share/blood/skill";
  };

  meta = {
    description = "Blood programming language compiler and toolchain";
    homepage = "https://blood-lang.org/";
    license = lib.licenses.mit;
    mainProgram = "blood";
    platforms = builtins.attrNames sources;
  };
})
