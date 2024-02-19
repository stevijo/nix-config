{ stdenv
, lib
, openssl
, pkg-config
, pcsclite
, fetchFromGitHub
, buildGoModule
}:

buildGoModule rec {
  pname = "age-plugin-secp384";
  version = "0.1";

  src = fetchFromGitHub {
    owner = "stevijo";
    repo = "yubikey";
    rev = "e044719f2385c8375ce2e252a37e72e153e10933";
    hash = "sha256-wRy8an+Sgj0ncF7OSQqpE0lvfI90uLSxXcq2tJqowvo=";
  };

  vendorHash = "sha256-wwXpntk6W64/QaMoRGLECwUqWV1BdqRYHc4G4pVT0uw=";

  subPackages = [ "extra/age-plugin-secp384" ];
  ldflags = [
    "-s"
    "-w"
    "-X main.Version=v${version}"
  ];

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    openssl
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ pcsclite ];

  outputs = [
    "out"
    "dev"
  ];

}
