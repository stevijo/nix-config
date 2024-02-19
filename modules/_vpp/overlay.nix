# The overlay of VPP: the package of nixpkgs is replaced by the patched one,
# with the patches of VyOS and the ones of this configuration.
#
# It is only applied when the service of VPP is enabled, so that the systems
# which do not use it do not pull the package in, which is built from the
# sources and takes a long time.
#
# The data plane development is replaced as well: the release of the
# processor of the packets expects a certain version of the routing daemon,
# and the one of nixpkgs is newer. The version is pinned in the package of
# the routing daemon, together with the patches which make it work with the
# release of the processor of the packets.
final: prev: {
  dpdk = final.callPackage ../packages/dpdk.pkg.nix {
    inherit (prev) dpdk;
  };

  vpp = final.callPackage ../packages/vpp.pkg.nix {
    inherit (prev) vpp;
    dpdk = final.dpdk;
  };
}
