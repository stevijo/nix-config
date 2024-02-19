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
    rev = "c76b9ddb95fa43735ca07443e961610b617c81a6";
    hash = "sha256-0Nu5dWW5ToZMg4TMR3udys1EKghvBBCRjlnRfaXg0AU=";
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
