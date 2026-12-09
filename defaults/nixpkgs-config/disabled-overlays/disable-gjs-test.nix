self: super: {
  gjs = super.gjs.overrideDerivation (_: {doCheck = !(self.stdenv.hostPlatform.isDarwin || self.stdenv.hostPlatform.isAarch64);});
}
