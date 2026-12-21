self: super: {
  # seppia-tc: the timoncool fork of seppia with binary named 'seppiatc'
  seppia-tc = let
    cudaPackages = super.cudaPackages;
    rev = "4a271d3e8c9f6a6d42e63ea36176f5e59ac27f3c";
  in
    cudaPackages.backendStdenv.mkDerivation {
      pname = "seppia";
      version = "0.6.4-unstable-2026-12-17";

      src = super.fetchFromGitHub {
        owner = "timoncool";
        repo = "seppia";
        inherit rev;
        hash = "sha256-Xxgx0cwncou6MLYykdvBeojN12bWSJzpenDLGSpe/ac=";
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

      # Rename the binary from 'seppia' to 'seppiatc' so both can coexist.
      postInstall = ''
        mv $out/bin/seppia $out/bin/seppiatc
      '';
    };
}