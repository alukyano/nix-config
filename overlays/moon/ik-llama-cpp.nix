self: super: {
  ik-llama-cpp =
    let
      version = "main-0a394f9";
      rev = "0a394f92f9a8c0d73fad6e900faef6ead4791131";
    in
    super.stdenv.mkDerivation (oldAttrs: {
      pname = "ik-llama-cpp";
      inherit version;

      src = super.fetchFromGitHub {
        owner = "ikawrakow";
        repo = "ik_llama.cpp";
        inherit rev;
        hash = "sha256-dKJ14FIYh+LA4ux2D+UChzmn2MZkAwt8u+4I7ynSagw=";
        leaveDotGit = true;
        postFetch = ''
          git -C "$out" rev-parse --short HEAD > $out/COMMIT
          find "$out" -name .git -print0 | xargs -0 rm -rf
        '';
      };

      nativeBuildInputs = [
        super.cmake
        super.ninja
        super.pkg-config
        super.git
      ];

      buildInputs = [
        super.openblas
        super.curl
      ];

      cmakeFlags = [
        "-DLLAMA_BUILD_SERVER=ON"
        # Nix's sandbox strips -march=native (NIX_ENFORCE_NO_NATIVE), so
        # GGML_NATIVE=ON leaves an inconsistent target and fails to compile.
        # With GGML_NATIVE=OFF, ggml sets INS_ENB=ON and emits explicit
        # AVX/AVX2/FMA/F16C flags instead — reproducible and runnable on any
        # modern x86-64 CPU. AVX512 is intentionally not enabled: this fork has
        # no runtime dispatch, and a fixed-AVX512 binary would SIGILL on hosts
        # without it.
        "-DGGML_NATIVE=OFF"
        "-DGGML_BLAS=ON"
        "-DGGML_LTO=ON"
        "-DGGML_OPENMP=ON"
      ];

      postInstall = ''
        # The fork's CMake installs its tools as llama-*, which would collide
        # with mainstream llama.cpp in the same environment. Rename them all
        # to ikllama-* so both packages can coexist.
        for bin in "$out"/bin/llama-*; do
          [ -f "$bin" ] || continue
          name=$(basename "$bin")
          target=$(printf '%s' "$name" | sed 's/^llama-/ikllama-/')
          mv "$bin" "$out/bin/$target"
        done
      '';

      meta = {
        description = "ik_llama.cpp: llama.cpp fork with better CPU performance";
        homepage = "https://github.com/ikawrakow/ik_llama.cpp/";
        license = super.lib.licenses.mit;
        mainProgram = "ikllama-cli";
        platforms = super.lib.platforms.linux;
      };
    });
}
