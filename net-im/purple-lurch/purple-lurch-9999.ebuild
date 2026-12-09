# Copyright 2026
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit git-r3 toolchain-funcs

DESCRIPTION="OMEMO encryption (XEP-0384) plugin for libpurple/Pidgin"
HOMEPAGE="https://github.com/gkdr/lurch"
EGIT_REPO_URI="https://github.com/gkdr/lurch.git"
EGIT_BRANCH="dev"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS=""
IUSE=""

RDEPEND="
	dev-db/sqlite:3
	dev-libs/glib:2
	dev-libs/libgcrypt:0=
	dev-libs/libxml2
	dev-libs/mxml:0
	net-im/pidgin
"
DEPEND="${RDEPEND}
	virtual/pkgconfig
"

src_prepare() {
	default

	# Fix CMake compatibility with modern CMake (4.x).
	# The bundled libsignal-protocol-c requires CMake < 3.5.
	sed -i 's/cmake_minimum_required(VERSION 2.8.4)/cmake_minimum_required(VERSION 3.5)/' \
		lib/axc/lib/libsignal-protocol-c/CMakeLists.txt || die "Failed to patch CMakeLists.txt"

	# The bundled libsignal-protocol-c build inherits LDFLAGS from
	# lib/axc/Makefile, which include a path to an .a file that does
	# not exist yet. That breaks CMake's internal test-compile.
	# Inject -DCMAKE_TRY_COMPILE_TARGET_TYPE=STATIC_LIBRARY via a
	# cmake wrapper so the test-compile only builds an object file.
	mkdir -p "${T}/cmake-wrap" || die
	cat > "${T}/cmake-wrap/cmake" <<-EOF || die
		#!/bin/sh
		exec /usr/bin/cmake -DCMAKE_TRY_COMPILE_TARGET_TYPE=STATIC_LIBRARY "\$@"
	EOF
	chmod +x "${T}/cmake-wrap/cmake" || die
	export PATH="${T}/cmake-wrap:${PATH}"
}

src_compile() {
	# Use pkg-config to get the correct include paths for glib-2.0 and libpurple.
	local my_cflags="$($(tc-getPKG_CONFIG) --cflags glib-2.0 purple)"

	# Export CFLAGS so the Makefile can append its own flags (chat.h).
	export CFLAGS="${CFLAGS} ${my_cflags}"

	emake \
		CC="$(tc-getCC)" \
		PKG_CONFIG="$(tc-getPKG_CONFIG)"
}

src_install() {
	emake DESTDIR="${D}" install

	if [[ -e "${ED}/usr/$(get_libdir)/purple-2/lurch.so" ]]; then
		fperms 0755 "/usr/$(get_libdir)/purple-2/lurch.so"
	fi

	dodoc README.md CHANGELOG.md
}

pkg_postinst() {
	elog "The lurch OMEMO plugin has been installed."
	elog "Restart Pidgin and enable the 'OMEMO' plugin in the Plugins window."
	elog "For more details see: https://github.com/gkdr/lurch"
}