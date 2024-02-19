{ ... }: {
  nixos.modules.server = { config, ... }: {
    users.users.${config.username} = {
      openssh.authorizedKeys.keys = [
        "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBNZI9/LIPHXE6Nii5Je+is7faSTyFlx496oNiPUNHD5wN7cj6PHSZtEwOaB4B9tgd4SAspOP5lk/HZGjSAgNo0Lt48HzLx78gd6CirDFVN52W+DogMgPIRLTJXskvs9ojQ=="
        "sk-ecdsa-sha2-nistp256@openssh.com AAAAInNrLWVjZHNhLXNoYTItbmlzdHAyNTZAb3BlbnNzaC5jb20AAAAIbmlzdHAyNTYAAABBBNm3jwVnzSQ/v2rOSipHNo2HOk7W/Fu4JgCRWn+gGBInRsfQ9t1c83jEoTNn9T885IVyK3iEoI9NBdjYNaMP+74AAAALdGVybWl1cy5jb20="
      ];
    };
  };
}
