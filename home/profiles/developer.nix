{ config, pkgs, ... }:
{
  # Основные пакеты разработки
  home.packages = with pkgs; [
    # Системные утилиты
    just          # Modern make
    direnv        # Environment management
    nix-direnv    # Nix + direnv integration
    nix-output-monitor # Better nix output
    
    # Мониторинг и отладка
    sysdig        # System exploration
    lnav          # Log file navigator
    bandwhich     # Network utilization
    websocat      # WebSocket debugging
    
    # Языки программирования и инструменты
    # Go
    go
    gopls
    delve
    golangci-lint
    
    # Rust
    rustup
    cargo
    rust-analyzer
    rustfmt
    clippy
    
    # Python
    python312
    uv            # Fast Python package manager
    poetry        # Dependency management
    black         # Code formatter
    ruff          # Fast Python linter
    
    # Node.js
    nodejs_22
    corepack_22   # Package manager manager
    pnpm          # Fast npm alternative
    yarn
    
    # Java
    jdk21
    maven
    gradle
    
    # C/C++
    gcc
    clang
    cmake
    gdb
    valgrind
    
    # Веб-разработка
    nodePackages.typescript
    nodePackages.vite
    deno
    bun
    
    # Базы данных
    sqlite
    postgresql_16
    mongodb-community
    
    # Контейнеризация и оркестрация
    docker
    docker-compose
    podman
    buildah
    skopeo
    
    # Kubernetes
    kubectl
    k9s
    helm
    kubectx
    kubens
    kustomize
    minikube
    kind
    
    # Infrastructure as Code
    terraform
    terraform-ls
    terragrunt
    packer
    ansible
    pulumi
    
    # Cloud CLI
    awscli2
    azure-cli
    gcloud
    doctl
    
    # Git и VCS
    gh            # GitHub CLI
    glab          # GitLab CLI
    lazygit
    git-flow
    pre-commit
    
    # Редакторы и IDE
    vscode
    vscode-extensions.ms-vscode-remote.remote-ssh
    vscode-extensions.ms-azuretools.vscode-docker
    neovim
    emacs
    jetbrains.idea-community
    
    # Тестирование
    k6            # Load testing
    jmeter
    postman
    
    # Документация
    pandoc
    texlive.combined.scheme-full
    plantuml
    graphviz
    
    # Сети и безопасность
    nmap
    wireshark
    burpsuite
    sops          # Secrets management
    age           # Modern encryption
  ];
  
  # Конфигурация программ
  programs = {
    # Direnv
    direnv = {
      enable = true;
      nix-direnv.enable = true;
      config = {
        global = {
          strict_env = true;
          warn_timeout = "30s";
        };
      };
    };
    
    # Zsh
    zsh = {
      enable = true;
      enableCompletion = true;
      enableAutosuggestions = true;
      syntaxHighlighting.enable = true;
      oh-my-zsh = {
        enable = true;
        plugins = [ "git" "docker" "kubectl" "terraform" ];
        theme = "agnoster";
      };
      initExtra = ''
        # Kubernetes autocomplete
        source <(kubectl completion zsh)
        alias k=kubectl
        complete -F __start_kubectl k
        
        # Terraform autocomplete
        complete -o nospace -C ${pkgs.terraform}/bin/terraform terraform
        
        # Python
        export UV_PROJECT_ENVIRONMENT="$HOME/.local/share/uv"
        export PATH="$UV_PROJECT_ENVIRONMENT/bin:$PATH"
        
        # Go
        export GOPATH="$HOME/go"
        export PATH="$GOPATH/bin:$PATH"
        
        # Rust
        export PATH="$HOME/.cargo/bin:$PATH"
        
        # Nix
        export NIX_PATH=$HOME/.nix-defexpr/channels:/nix/var/nix/profiles/per-user/root/channels''${NIX_PATH:+:$NIX_PATH}
      '';
    };
    
    # Starship prompt
    starship = {
      enable = true;
      settings = {
        add_newline = true;
        format = "$username$hostname$directory$git_branch$git_state$git_status$nix_shell$character";
        character = {
          success_symbol = "[➜](bold green)";
          error_symbol = "[✗](bold red)";
        };
        nix_shell = {
          symbol = "❄ ";
          format = "via [$symbol$state]($style) ";
        };
      };
    };
    
    # Git
    git = {
      enable = true;
      userName = "Ваше Имя";
      userEmail = "ваш@email.com";
      aliases = {
        co = "checkout";
        ci = "commit";
        st = "status";
        br = "branch";
        hist = "log --pretty=format:'%C(yellow)%h %C(red)%d %C(reset)%s %C(green)[%an] %C(blue)%ad' --topo-order --graph --date=short";
        type = "cat-file -t";
        dump = "cat-file -p";
        undo = "reset --soft HEAD~1";
        amend = "commit --amend --no-edit";
        unstage = "reset HEAD --";
      };
      extraConfig = {
        init.defaultBranch = "main";
        pull.rebase = true;
        rebase.autoStash = true;
        push.autoSetupRemote = true;
        core.editor = "nvim";
        color.ui = true;
        merge.conflictstyle = "diff3";
        diff.colorMoved = "default";
      };
    };
    
    # SSH
    programs.ssh = {
      enable = true;
      matchBlocks = {
        "github.com" = {
          hostname = "github.com";
          user = "git";
          identityFile = "~/.ssh/id_ed25519";
        };
        "gitlab.com" = {
          hostname = "gitlab.com";
          user = "git";
          identityFile = "~/.ssh/id_ed25519";
        };
      };
    };
    
    # GPG
    programs.gpg = {
      enable = true;
      settings = {
        keyserver = "hkps://keys.openpgp.org";
        personal-cipher-preferences = "AES256 AES192 AES";
        personal-digest-preferences = "SHA512 SHA384 SHA256";
        personal-compress-preferences = "ZLIB BZIP2 ZIP Uncompressed";
        default-preference-list = "SHA512 SHA384 SHA256 AES256 AES192 AES ZLIB BZIP2 ZIP Uncompressed";
        cert-digest-algo = "SHA512";
        s2k-digest-algo = "SHA512";
        s2k-cipher-algo = "AES256";
        charset = "utf-8";
        fixed-list-mode = true;
        no-comments = true;
        no-emit-version = true;
        keyid-format = "0xlong";
        list-options = "show-uid-validity";
        verify-options = "show-uid-validity";
        with-fingerprint = true;
        require-cross-certification = true;
        no-symkey-cache = true;
        use-agent = true;
      };
    };
    
    # Bat (лучший cat)
    bat = {
      enable = true;
      config = {
        theme = "TwoDark";
        style = "numbers,changes,header";
      };
    };
    
    # Fzf
    fzf = {
      enable = true;
      enableZshIntegration = true;
      defaultOptions = [
        "--height 40%"
        "--layout=reverse"
        "--border"
        "--preview 'bat --color=always --style=numbers --line-range=:500 {}'"
      ];
    };
    
    # Exa (лучший ls)
    exa = {
      enable = true;
      enableAliases = true;
    };
  };
  
  # Services
  services = {
    # SSH agent
    ssh-agent.enable = true;
    
    # GPG agent
    gpg-agent = {
      enable = true;
      defaultCacheTtl = 1800;
      enableSshSupport = true;
      pinentryFlavor = "qt";
    };
    
    # Docker
    docker.enable = true;
  };
}