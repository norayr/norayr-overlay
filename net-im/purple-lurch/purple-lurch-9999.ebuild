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

# Lurch builds its bundled libsignal-protocol-c, libaxc, and libomemo
# from git submodules and links them into lurch.so. We therefore do
# NOT depend on the system copies — this lets Dino keep libomemo-c
# (which collides with libsignal-protocol-c headers) without conflict.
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

# Default behaviour: fetch all submodules. Do NOT set EGIT_SUBMODULES=().

src_compile() {
	emake \
		CC="$(tc-getCC)" \
		PKG_CONFIG="$(tc-getPKG_CONFIG)" \
		CFLAGS="${CFLAGS}" \
		LDFLAGS="${LDFLAGS}"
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