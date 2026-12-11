self: super: {
  seppia = let
    cudaPackages = super.cudaPackages;
    rev = "6270763a4a0c2559a951a10921d7cddbede4c940";
  in
    cudaPackages.backendStdenv.mkDerivation {
      pname = "seppia";
      version = "0.6.4-unstable-2026-12-10";

      src = super.fetchFromGitHub {
        owner = "sfumato-ai";
        repo = "seppia";
        inherit rev;
        hash = "sha256-lL7ELzR1ApmHcp2D5iHMiQiEL6TUWdn3hfY2ti+4Pv0=";
      };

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
        "-DSEPPIA_ENABLE_CUDA=ON"
        "-DSEPPIA_BUILD_CLI=ON"
        "-DSEPPIA_BUILD_TESTS=OFF"
        "-DCMAKE_BUILD_TYPE=Release"
        "-DCMAKE_CUDA_ARCHITECTURES=86;89;120"
        # seppia sets INSTALL_RPATH to $ORIGIN/../lib for its fatbin tarballs;
        # in the nix store the cudart/cublas/libstdc++ paths come from the
        # link-time rpath added by ld-wrapper, so keep it instead of rewriting.
        "-DCMAKE_SKIP_INSTALL_RPATH=ON"
      ];
    };
}
