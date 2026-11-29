# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit go-module

DESCRIPTION="Utilities for securely store-and-forwarding files, mail and commands"
HOMEPAGE="http://www.nncpgo.org/"
SRC_URI="https://nncp.mirrors.quux.org/download/nncp-${PV}.tar.xz"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
IUSE="yggdrasil"

BDEPEND="
	>=dev-lang/go-1.22
"

src_compile() {
	ego build -v -work -x ./cmd/nncp
}

src_install() {
	dobin nncp
	doman doc/nncp.8
}