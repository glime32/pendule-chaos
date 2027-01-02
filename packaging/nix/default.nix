{ lib, stdenv, fetchurl }:

stdenv.mkDerivation rec {
  pname = "pendule-chaos";
  version = "1.1.0";

  src = fetchurl {
    url = "https://github.com/glime32/pendule-chaos/releases/download/v${version}/pendule-chaos-${version}.tar.gz";
    sha256 = "1772162a5ed49975fa1a7163b2adc56fc30dd47680c112a14b3584525bd7ff99";
  };

  makeFlags = [ "CC=${stdenv.cc.targetPrefix}cc" "CFLAGS=-O3 -std=c11" "PREFIX=$(out)" ];
  doCheck = true;

  meta = {
    description = "Chaos maps of the double pendulum, one pendulum per pixel";
    homepage = "https://github.com/glime32/pendule-chaos";
    license = lib.licenses.mit;
    mainProgram = "pendule";
    platforms = lib.platforms.unix;
  };
}
