*! install_local.do
* One-click offline installer for collaborators (unzipped package folder)
* Usage:
*   Option A: cd "path/to/stata-acadpub"  ->  do install_local.do
*   Option B: do "path/to/stata-acadpub/install_local.do" "path/to/stata-acadpub"

args pkgdir
if `"`pkgdir'"' == "" {
    local pkgdir `"`c(pwd)'"'
}
local pkgdir : subinstr local pkgdir "\" "/", all
if strlen(`"`pkgdir'"') > 3 & substr(`"`pkgdir'"', -1, 1) == "/" {
    local pkgdir = substr(`"`pkgdir'"', 1, strlen(`"`pkgdir'"') - 1)
}

capture confirm file `"`pkgdir'/acadpub.pkg"'
if _rc != 0 {
    di as error "acadpub.pkg not found in [`pkgdir']."
    di as text  `"First run in Stata: cd "path/to/unzipped/stata-acadpub" and then do install_local.do"'
    di as text  `"Or run directly: net install acadpub, from("path/to/unzipped/stata-acadpub") replace"'
    exit 601
}

di as text "Installing acadpub package from local directory..."
di as result `"  Source path: `pkgdir'"'
net install acadpub, from(`"`pkgdir'"') replace

* Non-intrusive verification (does NOT modify user scheme, adopath, or device fonts)
which figset
findfile scheme-acadpub.scheme
figset, query

di as result _n "================================================================"
di as result "acadpub / figset offline installation complete!"
di as text   "  - Enable    : figset   (or: set scheme acadpub)"
di as text   "  - View help : help figset  or  help acadpub"
di as text   "  - Run demo  : do examples/demo_acadpub.do"
di as result "================================================================"
