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
IUSE="test"
RESTRICT="!test? ( test )"

# The Makefile uses pkg-config for all library lookups.
# libaxc, libomemo, and libsignal-protocol-c are normally built as
# submodules, but we prefer the system versions to avoid conflicts.
RDEPEND="
	dev-db/sqlite
	dev-libs/glib:2
	dev-libs/libgcrypt:0=
	dev-libs/libxml2
	dev-libs/mxml:0
	net-im/pidgin
	net-libs/libaxc
	net-libs/libomemo
"
DEPEND="${RDEPEND}
	virtual/pkgconfig
	test? ( dev-util/cmocka )
"

# Do not fetch the bundled submodules; the ebuild depends on the
# corresponding system packages instead.
EGIT_SUBMODULES=()

src_prepare() {
    default
    # Remove the bundled libsignal-protocol-c source to avoid conflicts
    # with the system-installed libomemo-c. Lurch will use its own
    # internal headers and symbols for the Signal protocol.
    rm -Rf lib/libsignal-protocol-c || die "Failed to remove bundled libsignal-protocol-c"
}

src_compile() {
	emake \
		CC="$(tc-getCC)" \
		PKG_CONFIG="$(tc-getPKG_CONFIG)" \
		CFLAGS="${CFLAGS}" \
		LDFLAGS="${LDFLAGS}"
}

src_test() {
	emake \
		CC="$(tc-getCC)" \
		PKG_CONFIG="$(tc-getPKG_CONFIG)" \
		CFLAGS="${CFLAGS}" \
		LDFLAGS="${LDFLAGS}" \
		check
}

src_install() {
	emake DESTDIR="${D}" install

	# The plugin is installed into the libpurple plugin directory.
	# Ensure it is executable.
	if [[ -e "${ED}/usr/$(get_libdir)/purple-2/lurch.so" ]]; then
		fperms 0755 "/usr/$(get_libdir)/purple-2/lurch.so"
	fi

	dodoc README.md CHANGELOG.md
}

pkg_postinst() {
	elog "The lurch OMEMO plugin has been installed."
	elog "Restart Pidgin and enable the 'OMEMO' plugin in the Plugins window."
	elog "You will also need to configure OMEMO for your XMPP account."
	elog "For more details see: https://github.com/gkdr/lurch"
}
