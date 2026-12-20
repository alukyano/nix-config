self: super: {
  ik-llama-cpp =
    let
      version = "3000";
    in
    super.stdenv.mkDerivation (oldAttrs: {
      pname = "ik-llama-cpp";
      version = "main-${version}";

      src = super.fetchFromGitHub {
        owner = "ikawrakow";
        repo = "ik_llama.cpp";
        rev = "v${version}";
        hash = "sha256-0000000000000000000000000000000000000000000=";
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
        "-DGGML_NATIVE=ON"
        "-DGGML_BLAS=ON"
        "-DGGML_AVX512=ON"
        "-DGGML_AVX512_VBMI=ON"
        "-DGGML_AVX512_VNNI=ON"
        "-DGGML_LTO=ON"
        "-DGGML_OPENMP=ON"
      ];

      postInstall = ''
        mkdir -p $out/bin
        for bin in llama-cli llama-server llama-quantize llama-eval llama-bench \
                   llama-imatrix llama-tokenize llama-perplexity llama-gguf-split \
                   llama-convert-llama-ggml-to-gguf llama-gguf-prompt-cache \
                   llama-repack llama-run; do
          if [ -f "build/bin/$bin" ]; then
            cp "build/bin/$bin" "$out/bin/ik_${bin}"
            chmod +x "$out/bin/ik_${bin}"
          fi
        done
      '';

      meta = {
        description = "ik_llama.cpp: llama.cpp fork with better CPU performance";
        homepage = "https://github.com/ikawrakow/ik_llama.cpp/";
        license = super.lib.licenses.mit;
        mainProgram = "ik_llama-cli";
        platforms = super.lib.platforms.linux;
      };
    });
}
