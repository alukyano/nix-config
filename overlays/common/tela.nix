self: super: {
  tela = let
    cudaPackages = super.cudaPackages;
    version = "0.5.26";
  in
    cudaPackages.backendStdenv.mkDerivation {
      pname = "tela";
      inherit version;

      src = super.fetchFromGitHub {
        owner = "sfumato-ai";
        repo = "tela";
        tag = "v${version}";
        hash = "sha256-HfsoL/HkX3iTgnB23yj/TH3efY/W9MamRt302H5Ud3I=";
      };

      # CMakeLists.txt lives in native/, not at the repo root.
      sourceRoot = "source/native";

      nativeBuildInputs = [
        super.cmake
        super.ninja
        cudaPackages.cuda_nvcc
      ];

      buildInputs = [
        cudaPackages.cuda_cudart
        cudaPackages.libcublas
      ];

      cmakeFlags = [
        "-DTELA_TESTS=OFF"
        "-DTELA_ROOFLINE_BENCH=OFF"
        "-DCMAKE_BUILD_TYPE=Release"
        # RTX 5060 Ti (sm_120) on sputnik; the project auto-enables the
        # sm_120a/120f kernel paths when the toolkit is >= 12.8.
        "-DCMAKE_CUDA_ARCHITECTURES=120"
        # tela sets INSTALL_RPATH to $ORIGIN/../lib for its portable release
        # layout; in the nix store the cudart/cublas/libstdc++ paths come from
        # the link-time rpath added by ld-wrapper, so keep it instead of rewriting.
        "-DCMAKE_SKIP_INSTALL_RPATH=ON"
      ];

      # nvcc wants 2-4 GB RAM per translation unit; keep ninja below
      # NIX_BUILD_CORES so 66 CUDA TUs do not OOM the box.
      ninjaFlags = [ "-j16" ];
    };
}