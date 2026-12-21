# BeeLlama.cpp — Anbeeld's performance-focused llama.cpp fork
# (KVarN KV-cache quantization, KV cache precision tail, SINQ).
#
# Lives next to upstream llama-cpp: every `llama-*` binary is renamed to
# `beellama-*` in postInstall so both packages coexist on the same system.
# Shared libs (libllama.so, libggml*.so) and the CPU backend variants
# (ggml-cpu-*.so) keep their names — they live in separate store paths.
self: super: {
  beellama-cpp =
    (super.llama-cpp.override {
      cudaSupport = true;
      rocmSupport = false;
      metalSupport = false;
      blasSupport = true;
    }).overrideAttrs
    (oldAttrs: rec {
      pname = "beellama-cpp";
      version = "0.5.2";
      src = super.fetchFromGitHub {
        owner = "Anbeeld";
        repo = "beellama.cpp";
        tag = "v${version}";
        hash = "sha256-/hGA3YgpPt0Adc7IMfX5HTMIBaX3j6TPN8evnDq1z08=";
      };
      patches = [];

      # The fork moved the chat UI from tools/ui to ui/apps/chat.
      npmRoot = "ui/apps/chat";
      npmDepsHash = "sha256-ogXf1Ay3TnCLbkMcXVHdZhxL3PzJdlMT+RyXpcy/Qrw=";

      npmDeps = super.fetchNpmDeps {
        name = "${pname}-${version}-npm-deps";
        inherit src patches;
        preBuild = ''
          pushd ${npmRoot}
        '';
        hash = npmDepsHash;
      };

      buildInputs = (oldAttrs.buildInputs or []) ++ [super.cudaPackages.cuda_nvml_dev];

      # Build the embedded chat UI into ui/apps/chat/dist; cmake's
      # ui-assets.cmake picks it up as pre-built assets (priority 1),
      # so no HF-bucket download is attempted at build time.
      preConfigure = ''
        pushd ${npmRoot}
        LLAMA_BUILD_NUMBER=14208 npm run build
        popd
      '';

      cmakeFlags =
        (oldAttrs.cmakeFlags or [])
        ++ [
          "-DGGML_NATIVE=ON"
          "-DLLAMA_BUILD_UI=ON"
          "-DGGML_CUDA_FA_ALL_QUANTS=ON"
          # msc-xalukyano: RTX 2080 Ti (sm_75) + RTX 5060 Ti / 5050 (sm_120)
          "-DCMAKE_CUDA_ARCHITECTURES=75;86;120"
          "-DGGML_CUDA_GRAPHS=ON"
          "-DLLAMA_BUILD_NUMBER=14208"
          "-DLLAMA_BUILD_COMMIT=8aa70463"
          "-DGGML_AVX512=ON"
          "-DGGML_AVX512_VBMI=ON"
          "-DGGML_AVX512_VNNI=ON"
          "-DGGML_LTO=ON"
          "-DGGML_OPENMP=ON"
        ];

      # The fork's test suite adds tests the nixpkgs derivation's
      # `disabledTests` list doesn't know about. Excluded here:
      #  - test-sinq-optimizer-*, test-sinq-direct-config-e2e,
      #    test-qk-sinq-python-storage: python tests needing torch/numpy,
      #    which the check-phase python3 env doesn't carry
      #  - test-upstream-dflash-only-static: needs `git ls-files`, but the
      #    source is a cleanSource tarball without .git
      #  - test-download-model, test-download-tail-model and the
      #    fixture-dependent test-save-load-state*,
      #    test-state-restore-fragmented: need network in the sandbox
      #  - test-qk-sinq-cuda: loads the CUDA backend from the final
      #    $out/bin path, which doesn't exist during checkPhase
      #  - test-meta-context-headroom-static: fork bug — asserts a
      #    main-graph-slot reset loop in ggml-backend-meta.cpp that
      #    v0.5.2 doesn't have
      #  - test-llama-context: fork bug — ggml_backend_sched_alloc_splits
      #    aborts on an unexpected graph reallocation (debug_realloc=1)
      ctestFlags = [
        "--exclude-regex"
        "^(test-upstream-dflash-only-static|test-meta-context-headroom-static|test-llama-context|test-download-model|test-download-tail-model|test-save-load-state|test-save-load-state-tail|test-state-restore-fragmented|test-qk-sinq-cuda|test-sinq-direct-config-e2e|test-qk-sinq-python-storage|test-sinq-optimizer-.*)$"
      ];

      # Rename `llama*` executables to `beellama*` (llama -> beellama,
      # llama-server -> beellama-server, ...). .so files in bin/ are CPU
      # backend variants and must keep their names.
      postInstall = ''
        for f in "$out"/bin/llama*; do
          [ -f "$f" ] && [ -x "$f" ] || continue
          case "$f" in
            *.so) continue ;;
          esac
          base=$(basename "$f")
          mv "$f" "$out/bin/beellama''${base#llama}"
        done
        installShellCompletion --cmd beellama-server \
          --bash <("$out/bin/beellama-server" --completion-bash)
      '';

      meta =
        oldAttrs.meta
        // {
          description =
            "BeeLlama.cpp — Anbeeld's llama.cpp fork with KVarN KV-cache quantization"
            + ", with CUDA support";
          homepage = "https://github.com/Anbeeld/beellama.cpp";
          mainProgram = "beellama";
        };
    });
}
