# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit toolchain-funcs

DESCRIPTION="Chaos maps of the double pendulum, one pendulum per pixel"
HOMEPAGE="https://github.com/glime32/pendule-chaos"
SRC_URI="https://github.com/glime32/pendule-chaos/releases/download/v${PV}/${P}.tar.gz"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

src_compile() {
	emake CC="$(tc-getCC)" CFLAGS="${CFLAGS} -std=c11"
}

src_install() {
	emake DESTDIR="${D}" PREFIX="${EPREFIX}/usr" install
	einstalldocs
}
