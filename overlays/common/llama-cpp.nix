self: super: {
  llama-cpp =
    (super.llama-cpp.override {
      cudaSupport = true;
      rocmSupport = false;
      metalSupport = false;
      blasSupport = true;
    }).overrideAttrs
      (oldAttrs: rec {
        pname = "llama-cpp";
        version = "13544";
        src = super.fetchFromGitHub {
          owner = "ggml-org";
          repo = "llama.cpp";
          tag = "b${version}"; 
          hash = "sha256-+OdVZ0J5RSkTONfQD4REsXW/f2eD+O4NNtAe+l2HDm0=";
          leaveDotGit = true;
          postFetch = ''
            git -C "$out" rev-parse --short HEAD > $out/COMMIT
            find "$out" -name .git -print0 | xargs -0 rm -rf
          '';
        };
        patches = [ ];
        #vendorHash = "sha256-mQXFTppDI+KgjpZGU40uNOBGNOuMFKXSj3Qld8lTze4=";
        # The chat UI moved from tools/ui to ui/apps/chat upstream.
        npmRoot = "ui/apps/chat";
        npmDepsHash = "sha256-DTRhawes52okfj8z8F5fhrU7KeAOUoxyAcb1xaaRyiw=";
        #npmDepsHash = lib.fakeHash;

        npmDeps = super.fetchNpmDeps {
          name = "${pname}-${version}-npm-deps";
          inherit src patches;
          preBuild = ''
            pushd ${npmRoot}
          '';
          hash = npmDepsHash;
        };

        # ggml-cuda.cu includes <nvml.h> since ~b11xxx; the sandbox has no
        # /dev/nvidia*, so it must come from the nix package.
        buildInputs = (oldAttrs.buildInputs or []) ++ [ super.cudaPackages.cuda_nvml_dev ];
        
          #prependToVar cmakeFlags "-DLLAMA_BUILD_COMMIT:STRING=$(cat COMMIT)"
        # prePatch = ''
        #   touch tools/server/public/index.html.gz
        # '';

        # preConfigure = ''
        #   mkdir -p build/tools/ui/dist
        #   ${super.lib.concatStrings (
        #     super.lib.mapAttrsToList (name: drv: ''
        #       cp ${drv} build/tools/ui/dist/${name}
        #     '') uiAssets
        #   )}
        #   export NIX_ENFORCE_NO_NATIVE=0
        #   ${oldAttrs.preConfigure or ""}
        # '';

        # preConfigure = ''
        #   pushd ${npmRoot}
        #   npm run build
        #   popd
        # '';

        cmakeFlags = (oldAttrs.cmakeFlags or []) ++ [
          "-DGGML_NATIVE=ON"
          "-DLLAMA_BUILD_UI=ON"
          "-DGGML_CUDA_FA_ALL_QUANTS=ON"
          # msc-xalukyano: RTX 2080 Ti (sm_75) + RTX 5060 Ti / 5050 (sm_120).
          # Explicit archs: `-arch=native` fails inside the nix sandbox (no
          # /dev/nvidia*), falling back to nvcc's default arch.
          "-DCMAKE_CUDA_ARCHITECTURES=75;86;120"
          "-DGGML_CUDA_GRAPHS=ON"
          "-DGGML_AVX512=ON"
          "-DGGML_AVX512_VBMI=ON"
          "-DGGML_AVX512_VNNI=ON"
          "-DGGML_LTO=ON"
          "-DGGML_OPENMP=ON"
      #    "-DBUILD_SHARED_LIBS=OFF"
        ];
      });
}