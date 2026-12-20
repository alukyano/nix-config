{pkgs, pkgs-unstable, lib, ...}: {
    environment.systemPackages = [
        pkgs-unstable.openai-whisper
        pkgs-unstable.lmstudio
        #pkgs.vllm
        pkgs-unstable.koboldcpp
        #pkgs-unstable.ollama-cuda
        pkgs-unstable.llama-cpp
        #pkgs-unstable.stable-diffusion-cpp
        pkgs-unstable.llama-swap
        pkgs-unstable.seppia
        pkgs-unstable.seppia-tc
    ] ++ lib.optional (pkgs-unstable ? tela) pkgs-unstable.tela
      ++ lib.optional (pkgs-unstable ? beellama-cpp) pkgs-unstable.beellama-cpp;
  #   services.ollama = {
  #    enable = true;
  #    package = pkgs-unstable.ollama-cuda;
  #    host = "0.0.0.0";
  #    openFirewall = true;
  #    environmentVariables = {
  #      OLLAMA_CONTEXT_LENGTH = "204800";
  #    };
  #  };
}
