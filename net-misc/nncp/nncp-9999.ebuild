# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit git-r3 go-module

DESCRIPTION="Utilities for securely store-and-forwarding files, mail and commands"
HOMEPAGE="http://www.nncpgo.org/"
EGIT_REPO_URI="https://git.cypherpunks.ru/cgit.cgi/nncp.git"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS=""
IUSE="yggdrasil"

BDEPEND="
	>=dev-lang/go-1.22
"

src_unpack() {
	git-r3_src_unpack
}

src_compile() {
	ego build -v -work -x ./cmd/nncp
}

src_install() {
	dobin nncp
	doman doc/nncp.8
}