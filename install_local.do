*! install_local.do
* One-click offline installer for collaborators (unzipped package folder)
* Usage:
*   Option A: cd "path/to/stata-econpub"  ->  do install_local.do
*   Option B: do "path/to/stata-econpub/install_local.do" "path/to/stata-econpub"

args pkgdir
if `"`pkgdir'"' == "" {
    local pkgdir `"`c(pwd)'"'
}
local pkgdir : subinstr local pkgdir "\" "/", all
if substr(`"`pkgdir'"', -1, 1) == "/" {
    local pkgdir = substr(`"`pkgdir'"', 1, strlen(`"`pkgdir'"') - 1)
}

capture confirm file `"`pkgdir'/econpub.pkg"'
if _rc != 0 {
    di as error "未在目录 [`pkgdir'] 中找到 econpub.pkg。"
    di as text  `"请先在 Stata 中运行: cd "解压后的 stata-econpub 文件夹路径" 后再 do install_local.do"'
    di as text  `"或者直接执行: net install econpub, from("解压后的 stata-econpub 文件夹路径") replace"'
    exit 601
}

di as text "正在从本地目录安装 econpub 工具包..."
di as result `"  来源路径: `pkgdir'"'
net install econpub, from(`"`pkgdir'"') replace

which figset
findfile scheme-econpub.scheme
figset
figset, query

di as result _n "================================================================"
di as result "econpub / figset 离线安装成功！"
di as text   "  - 查看帮助: help figset  或  help econpub"
di as text   "  - 快速测试: do examples/demo_econpub.do"
di as result "================================================================"
