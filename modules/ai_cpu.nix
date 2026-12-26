{pkgs, pkgs-unstable, ...}: {
    environment.systemPackages = [
        pkgs-unstable.openai-whisper
        pkgs-unstable.lmstudio
        #pkgs-unstable.koboldcpp
        pkgs-unstable.ollama-cpu
        pkgs-unstable.llama-cpp
        # ik_llama.cpp fork; binaries installed as ikllama-* so it coexists
        # with the mainstream llama-cpp above. Defined by the moon overlay
        # (overlays/moon/ik-llama-cpp.nix) — other hosts would need their own.
        pkgs-unstable.ik-llama-cpp
        pkgs-unstable.stable-diffusion-cpp
        pkgs-unstable.llama-swap
    ];
# services.ollama = {
#      enable = true;
#      host = "0.0.0.0";
#      package = pkgs-unstable.ollama-cpu;
#      openFirewall = true;
#      environmentVariables = {
#        OLLAMA_CONTEXT_LENGTH = "65536";
#      };
#    };
}
