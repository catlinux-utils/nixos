{ pkgs, ... }:
{
  programs.nix-index = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    completionInit = ''
      autoload -U compinit && compinit
      zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
    '';
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    shellAliases = {
      cat = "bat";
    };
    plugins = [
      {
        name = "catlinux-zsh-theme";
        file = "catlinux.zsh-theme";
        #nix-prefetch-github catlinux-utils catlinux-zsh-theme

        src = pkgs.fetchFromGitHub {
          owner = "catlinux-utils";
          repo = "catlinux-zsh-theme";
          rev = "7bddeafc0f4ca713fb44ea84188f22ab5d1624eb";
          sha256 = "sha256-Q+3nX9qK2Ue7lhrTU0jeL2wE8sKkT8VdjRYUaOV9mcI=";
        };
      }
    ];
    initContent = ''
      # dsh wrapper to expose internals 
      dsh() {
        command node --expose-internals "$(readlink -f "$(command which dsh)")" "$@"
      }

      # Ollama zsh completions
      _ollama_models() {
        local -a models
        models=(''${(f)"$(ollama list 2>/dev/null | tail -n +2 | awk '{print $1}')"})
        compadd -a models
      }

      _ollama() {
        local curcontext="$curcontext" state line
        typeset -A opt_args
        local -a commands launch_integrations

        commands=(
          'serve:Start Ollama'
          'create:Create a model from a Modelfile'
          'show:Show information for a model'
          'run:Run a model'
          'stop:Stop a running model'
          'pull:Pull a model from a registry'
          'push:Push a model to a registry'
          'signin:Sign in to ollama.com'
          'signout:Sign out from ollama.com'
          'list:List models'
          'ps:List running models'
          'cp:Copy a model'
          'rm:Remove a model'
          'launch:Launch the Ollama menu or an integration'
          'help:Help about any command'
        )

        launch_integrations=(
          'claude:Claude Code'
          'chatgpt:ChatGPT'
          'codex:Codex'
          'copilot:Copilot CLI'
          'droid:Droid'
          'dsh:DeepSeek Harness'
          'hermes:Hermes Agent'
          'hermes-desktop:Hermes Desktop'
          'kimi:Kimi Code CLI'
          'muse:Muse Code'
          'omp:OMP'
          'openclaw:OpenClaw'
          'opencode:OpenCode'
          'pi:Pi'
          'pool:Pool'
          'qwen:Qwen Code'
          'vscode:VS Code'
          'cline:Cline'
        )

        _arguments -C \
          '(- *)'{-h,--help}'[Show help for ollama]' \
          '--nowordwrap[Do not wrap words to the next line automatically]' \
          '--verbose[Show timings for response]' \
          '(- *)'{-v,--version}'[Show version information]' \
          '1: :->command' \
          '*:: :->args'

        case $state in
          (command)
            _describe -t commands 'ollama commands' commands
            ;;
          (args)
            case $line[1] in
              (run)
                _arguments \
                  '(- *)'{-h,--help}'[Show help]' \
                  '--ask=[Ask a decision model a question]:question:' \
                  '--choice=[Add a label for the preceding --ask]:label' \
                  '--dimensions=[Truncate output embeddings to specified dimension]:dimensions' \
                  '--format=[Response format]:format' \
                  '--hidethinking[Hide thinking output]' \
                  '--insecure[Use an insecure registry]' \
                  '--keepalive=[Duration to keep a model loaded]:duration' \
                  '--level=[Add a level to score the preceding --ask on]:level' \
                  '--nowordwrap[Do not wrap words to the next line automatically]' \
                  '--think=-[Enable thinking mode]:mode:(true false high medium low)' \
                  '--truncate[Truncate inputs exceeding context length]' \
                  '--verbose[Show timings for response]' \
                  '--voice=[Voice to speak with]:voice' \
                  '1:model:_ollama_models' \
                  '2:prompt:'
                ;;
              (create)
                _arguments \
                  '(- *)'{-h,--help}'[Show help]' \
                  '--combine=[Create a manifest list from comma-separated local models]:models:' \
                  '--draft-quantize=[Quantize safetensors draft model to this level]:level:' \
                  '(-f --file)'{-f,--file}'=[Name of the Modelfile]:file:_files' \
                  '--force[Continue local creation when MLX validation fails]' \
                  '(-q --quantize)'{-q,--quantize}'=[Quantize safetensors model to this level]:level:' \
                  '1:model:'
                ;;
              (show)
                _arguments \
                  '(- *)'{-h,--help}'[Show help]' \
                  '--license[Show license of a model]' \
                  '--modelfile[Show Modelfile of a model]' \
                  '--parameters[Show parameters of a model]' \
                  '--system[Show system message of a model]' \
                  '--template[Show template of a model]' \
                  '(-v --verbose)'{-v,--verbose}'[Show detailed model information]' \
                  '1:model:_ollama_models'
                ;;
              (pull)
                _arguments \
                  '(- *)'{-h,--help}'[Show help]' \
                  '--insecure[Use an insecure registry]' \
                  '1:model:_ollama_models'
                ;;
              (push)
                _arguments \
                  '(- *)'{-h,--help}'[Show help]' \
                  '--insecure[Use an insecure registry]' \
                  '1:model:_ollama_models'
                ;;
              (stop)
                _arguments \
                  '(- *)'{-h,--help}'[Show help]' \
                  '1:model:_ollama_models'
                ;;
              (rm)
                _arguments \
                  '(- *)'{-h,--help}'[Show help]' \
                  '*:model:_ollama_models'
                ;;
              (cp)
                _arguments \
                  '(- *)'{-h,--help}'[Show help]' \
                  '1:source:_ollama_models' \
                  '2:destination:'
                ;;
              (launch)
                _arguments \
                  '(- *)'{-h,--help}'[Show help]' \
                  '--config[Configure without launching]' \
                  '--restore[Restore an integration to its default profile]' \
                  '(-y --yes)'{-y,--yes}'[Automatically answer yes to confirmation prompts]' \
                  '(-m --model)'{-m,--model}'=[Model to use]:model:_ollama_models' \
                  '1:integration:->integration' \
                  '*:: :_normal'
                if [[ $state == integration ]]; then
                  _describe -t integrations 'integrations' launch_integrations
                fi
                ;;
              (list|ls|ps|serve|start|signin|signout)
                ;;
              (help)
                _describe -t commands 'ollama commands' commands
                ;;
            esac
            ;;
        esac
      }

      compdef _ollama ollama
    '';
  };
}
