{ ... }: {
  nixos.modules.server = { config, ... }: {
    users.users.${config.username} = {
      openssh.authorizedKeys.keys = [
        "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBE+IDMshV/axDJpGjqEM/Stn3ZvaBx10lfcPUD0pPtTCOFBQQ9vLTCZXoV+j5SRwSz9zEVtqhOgosiJA24Bu0aCWArAM0WsmIESJZBWHwZC9IrbwlORCs4m2yIMNbeAPlg=="
        "sk-ecdsa-sha2-nistp256@openssh.com AAAAInNrLWVjZHNhLXNoYTItbmlzdHAyNTZAb3BlbnNzaC5jb20AAAAIbmlzdHAyNTYAAABBBNm3jwVnzSQ/v2rOSipHNo2HOk7W/Fu4JgCRWn+gGBInRsfQ9t1c83jEoTNn9T885IVyK3iEoI9NBdjYNaMP+74AAAALdGVybWl1cy5jb20="
      ];
    };
  };
}
