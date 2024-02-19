{ stdenv
, fetchFromGitHub
, kernel
, kernelModuleMakeFlags
}:

let
  KSRC = "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build";
in
stdenv.mkDerivation (finalAttrs: rec {
  pname = "insyde-uefi-variable-recovery";
  name = "${pname}-${kernel.version}";

  src = fetchFromGitHub {
    owner = "Coucou0511";
    repo = "insyde-uefi-variable-recovery";
    rev = "add-skip-non-runtime";
    sha256 = "AoehrdtgST0dlbIjuLcXQve8A0rHvsZfUDfUqPM79SI=";
  };

  sourceRoot = "${finalAttrs.src.name}/kernel";

  nativeBuildInputs = kernel.moduleBuildDependencies;

  makeFlags = kernelModuleMakeFlags ++ [
    "KERNEL_RELEASE=${kernel.version}"
    "KERNEL_BUILD=${KSRC}"
    "INSTALL_MOD_PATH=${placeholder "out"}"
  ];

  installTargets = [ "modules_install" ];

  installFlags = [
    "-C"
    "${KSRC}"
    "M=$(PWD)"
  ];

})
