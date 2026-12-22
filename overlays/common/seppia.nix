self: super: {
  seppia = let
    cudaPackages = super.cudaPackages;
    version = "0.8.2";
  in
    cudaPackages.backendStdenv.mkDerivation {
      pname = "seppia";
      inherit version;

      src = super.fetchFromGitHub {
        owner = "sfumato-ai";
        repo = "seppia";
        tag = "v${version}";
        hash = "sha256-TdC7kI5VqeeDA9JZ9PZZSCmx+reIIwZokUSR9/B3c8U=";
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
