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
	sed -i -e 's/cmake_minimum_required(VERSION 2.8.4)/cmake_minimum_required(VERSION 3.5)/' \
		lib/axc/lib/libsignal-protocol-c/CMakeLists.txt || die "Failed to patch CMakeLists.txt"

	# Prevent CMake's internal test-compile from failing by only compiling
	# a static object instead of trying to link an executable that depends
	# on libraries not yet built.
	sed -i -e 's|cmake -DCMAKE_BUILD_TYPE=Debug -DCMAKE_C_FLAGS=-fPIC \.\.|cmake -DCMAKE_TRY_COMPILE_TARGET_TYPE=STATIC_LIBRARY -DCMAKE_BUILD_TYPE=Debug -DCMAKE_C_FLAGS=-fPIC ..|' \
		lib/axc/Makefile || die "Failed to patch lib/axc/Makefile"
}

src_compile() {
	# Use pkg-config to get the correct include paths for glib-2.0 and libpurple.
	local my_cflags="$($(tc-getPKG_CONFIG) --cflags glib-2.0 purple)"

	# Export CFLAGS and LDFLAGS so the Makefile can append its own
	# required flags (like the path to chat.h) instead of overriding them.
	export CFLAGS="${CFLAGS} ${my_cflags}"
	export LDFLAGS="${LDFLAGS}"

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
