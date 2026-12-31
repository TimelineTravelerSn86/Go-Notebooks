# GoNB, the Go kernel for Jupyter. nixpkgs doesn't package it, so it is pinned here.
{ lib, buildGoModule, fetchFromGitHub, bash }:

buildGoModule rec {
  pname = "gonb";
  version = "0.11.5";

  src = fetchFromGitHub {
    owner = "janpfeifer";
    repo = "gonb";
    tag = "v${version}";
    hash = "sha256-FAcfq5hlOWyirWMoSW+QY4Jpamk3c71s58cqCnEBosI=";
  };

  vendorHash = "sha256-65vqgNiMp2D6BmiX6XPCseAMQhA+OtrYf8tojTpgvNY=";

  # GoNB runs `!` lines with /bin/bash, which NixOS doesn't have.
  postPatch = ''
    substituteInPlace internal/specialcmd/specialcmd.go \
      --replace-fail '"/bin/bash"' '"${bash}/bin/bash"'
  '';

  subPackages = [ "." ];
  # Upstream tests drive a live Jupyter server.
  doCheck = false;

  meta = {
    description = "Go kernel for Jupyter";
    homepage = "https://github.com/janpfeifer/gonb";
    license = lib.licenses.mit;
    mainProgram = "gonb";
  };
}
