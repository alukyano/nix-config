self: super: {
  llama-cpp =
    (super.llama-cpp.override {
      # CPU-only build: disable every GPU backend.
      cudaSupport = false;
      rocmSupport = false;
      metalSupport = false;
      vulkanSupport = false;
      openclSupport = false;
      syclSupport = false;
      blasSupport = true;
      # RPC backend (ggml-rpc-server) for distributed CPU inference.
      rpcSupport = true;
      # Build every CPU ISA variant (SSE4.2 -> AVX512 -> AMX) with runtime
      # dispatch. This enables all CPU optimizations portably and
      # deterministically, unlike a non-reproducible -march=native build.
      cpuArchDynamicDispatch = true;
    }).overrideAttrs
      (oldAttrs: rec {
        version = "1.2.0";
        src = super.fetchFromGitHub {
          owner = "ggml-org";
          repo = "llama.cpp";
          tag = "v${version}";
          hash = "sha256-lXTHl74vx6vzPJnHvajH0CCKd9y0rUM7KJZzZm7UmmM=";
        };
        # The chat UI moved from tools/ui to ui/apps/chat in v1.2.0.
        npmRoot = "ui/apps/chat";
        npmDepsHash = "sha256-DTRhawes52okfj8z8F5fhrU7KeAOUoxyAcb1xaaRyiw=";
      });
}