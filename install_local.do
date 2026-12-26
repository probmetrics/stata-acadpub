*! install_local.do
* One-click offline installer for collaborators (unzipped package folder)
* Usage:
*   Option A: cd "path/to/acadfig-stata"  ->  do install_local.do
*   Option B: do "path/to/acadfig-stata/install_local.do" "path/to/acadfig-stata"

args pkgdir
if `"`pkgdir'"' == "" {
    local pkgdir `"`c(pwd)'"'
}
local pkgdir : subinstr local pkgdir "\" "/", all
if strlen(`"`pkgdir'"') > 3 & substr(`"`pkgdir'"', -1, 1) == "/" {
    local pkgdir = substr(`"`pkgdir'"', 1, strlen(`"`pkgdir'"') - 1)
}

capture confirm file `"`pkgdir'/acadfig.pkg"'
if _rc != 0 {
    di as error "acadfig.pkg not found in [`pkgdir']."
    di as text  `"First run in Stata: cd "path/to/unzipped/acadfig-stata" and then do install_local.do"'
    di as text  `"Or run directly: net install acadfig, from("path/to/unzipped/acadfig-stata") replace"'
    exit 601
}

di as text "Installing acadfig package from local directory..."
di as result `"  Source path: `pkgdir'"'
net install acadfig, from(`"`pkgdir'"') replace

* Non-intrusive verification (does NOT modify user scheme, adopath, or device fonts)
which figset
findfile scheme-acadfig.scheme
figset, query

di as result _n "================================================================"
di as result "acadfig / figset offline installation complete!"
di as text   "  - Enable    : figset   (or: set scheme acadfig)"
di as text   "  - View help : help figset  or  help acadfig"
di as text   "  - Run demo  : do examples/demo_acadfig.do"
di as result "================================================================"
