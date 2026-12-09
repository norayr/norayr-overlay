# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit toolchain-funcs

MY_P="axc-${PV}"

DESCRIPTION="Client library for libsignal-protocol-c"
HOMEPAGE="https://github.com/gkdr/axc"
SRC_URI="https://github.com/gkdr/axc/archive/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="GPL-3"  # Note: strictly GPL-3, not GPL-3+
SLOT="0"
KEYWORDS="~amd64 ~x86"
IUSE="static-libs test"

RDEPEND="
	dev-db/sqlite:3
	dev-libs/glib:2
	dev-libs/libgcrypt:0=
	net-libs/libsignal-protocol-c
"
DEPEND="${RDEPEND}"
BDEPEND="
	virtual/pkgconfig
	test? ( dev-util/cmocka )
"

RESTRICT="!test? ( test )"

S="${WORKDIR}/${MY_P}"

DOCS=( CHANGELOG.md README.md )

src_prepare() {
	# Remove the bundled libsignal-protocol-c to ensure we link against the
	# system library.
	rm -R lib || die "Failed to remove bundled libsignal-protocol-c"
	default
}

src_compile() {
	local make_args=(
		PREFIX=/usr
		AR="$(tc-getAR)"
		CC="$(tc-getCC)"
		PKG_CONFIG="$(tc-getPKG_CONFIG)"
	)
	emake "${make_args[@]}"
}

src_test() {
	# Note: The upstream Makefile may ignore test failures.
	# See https://github.com/gkdr/axc/blob/master/Makefile#L153
	emake CC="$(tc-getCC)" test
}

src_install() {
	emake DESTDIR="${D}" PREFIX=/usr install

	# Ensure the library is installed in the correct libdir (e.g., lib64).
	# The upstream Makefile hardcodes /usr/lib, so we need to fix it.
	local libdir="$(get_libdir)"
	if [[ ${libdir} != lib ]]; then
		mv "${ED}"/usr/{lib,${libdir}} || die "Failed to move files to ${libdir}"
		sed -i \
			"s|^libdir=.*|libdir=\${prefix}/${libdir}|" \
			"${ED}/usr/${libdir}/pkgconfig/libaxc.pc" || die "Failed to fix libdir in pkgconfig file"
	fi

	einstalldocs

	if ! use static-libs; then
		rm "${ED}/usr/${libdir}/libaxc.a" || die "Failed to remove static library"
	fi
}