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

      # decode_scalar_f32 only handles f32/bf16/f16/fp8, so the ViT-merger
      # vision loader rejects q8_0 mmproj tensors ("cannot be decoded as
      # scalar f32") and an F16 mmproj conversion doubles the vision peak the
      # planner must fit. Add q8_0 dequant so Q8_0 mmproj sidecars load as-is.
      #
      # seppia-prefill-scratch: ensure_prefill_scratch regrew the arena with a
      # move-assign (cuda::Arena(need)), which cudaMallocs the new arena while
      # the old is still resident. On the 8 GB RTX 5050 that needs the *full*
      # new size free, so any prompt longer than the first OOMs at arena.cpp:33.
      # resize() releases first, so only the delta must fit.
      patches = [
        ./seppia-q8_0-decode.patch
        ./seppia-prefill-scratch.patch
      ];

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
