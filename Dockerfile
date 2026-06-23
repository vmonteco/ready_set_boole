FROM nixos/nix

RUN nix-channel --remove nixpkgs \
	&& nix-channel --add https://github.com/NixOS/nixpkgs/archive/a0374025a863d007d98e3297f6aa46cc3141c2f0.tar.gz nixpkgs \
	&& nix-channel --update \
	&& nix-env -iA nixpkgs.emacs nixpkgs.tmux nixpkgs.zsh \
	&& mkdir /app
COPY exercises /app

ARG PS1="%n@%m %? %~ $ "
ENV PS1="${PS1}"

WORKDIR /app
ENTRYPOINT ["zsh"]
