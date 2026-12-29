# Created by evaniel for 5.9
alias config='nvim ~/config/configuration.nix'
alias switch='sudo nixos-rebuild switch --flake ~/config#default'
alias boot='sudo nixos-rebuild boot --flake ~/config#default'
alias test='sudo nixos-rebuild test --flake ~/config#default'
# alias update='sudo nixos-rebuild switch --upgrade'
alias n='sudo systemctl restart NetworkManager'
alias open='dolphin . &'
alias 3dpinball='SpaceCadetPinball'
