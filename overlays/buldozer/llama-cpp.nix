self: super: {
  llama-cpp =
    (super.llama-cpp.override {
      cudaSupport = true;
      rocmSupport = false;
      metalSupport = false;
      blasSupport = true;
      cudaPackages = super.cudaPackages_12;
    }).overrideAttrs
    (oldAttrs: rec {
      pname = "llama-cpp";
      version = "13304";
      src = super.fetchFromGitHub {
        owner = "ggml-org";
        repo = "llama.cpp";
        tag = "b${version}";
        hash = "sha256-bZHW/uCfnoaWFWYPIuWWEM3q8RN4aiRLUN7awhHprOw=";
        leaveDotGit = true;
        postFetch = ''
          git -C "$out" rev-parse --short HEAD > $out/COMMIT
          find "$out" -name .git -print0 | xargs -0 rm -rf
        '';
      };
      patches = [];
      npmRoot = "ui/apps/chat";
      npmDepsHash = "sha256-DTRhawes52okfj8z8F5fhrU7KeAOUoxyAcb1xaaRyiw=";

      npmDeps = super.fetchNpmDeps {
        name = "${pname}-${version}-npm-deps";
        inherit src patches;
        preBuild = ''
          pushd ${npmRoot}
        '';
        hash = npmDepsHash;
      };

      buildInputs = (oldAttrs.buildInputs or []) ++ [super.cudaPackages_12.cuda_nvml_dev];

      cmakeFlags =
        (oldAttrs.cmakeFlags or [])
        ++ [
          "-DGGML_NATIVE=ON"
          "-DLLAMA_BUILD_UI=ON"
          "-DGGML_CUDA_FA_ALL_QUANTS=ON"
          "-DCMAKE_CUDA_ARCHITECTURES=50"
          "-DCMAKE_CUDA_FLAGS=-Wno-deprecated-gpu-targets"
          "-DGGML_CUDA_GRAPHS=ON"
          "-DGGML_LTO=ON"
          "-DGGML_OPENMP=ON"
        ];
    });
}
