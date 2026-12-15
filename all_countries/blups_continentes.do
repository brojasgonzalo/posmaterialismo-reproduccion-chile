* BLUPS_CONTINENTES.DO
* Efecto del posmaterialismo por región: promedio regional y BLUP de cada país desde una meta-regresión de efectos aleatorios sobre los AME por país
* No reestima nada: usa resultados/ame_normas.dta y resultados/normas_paises.dta de normas_hijos.do

version 17
clear all
set more off
set scheme s1color

**# [1] CONFIGURACION
* rutas en profile.do: ART (carpeta Artículo)
if "$ART"=="" {
di as error "Falta definir las rutas en profile.do"
exit 198
}
global ROOT "$ART/all_countries"
* especificación: modelo 1 o 2; w o uw; female 0 = hombres, 1 = mujeres, 2 = ambos
global MODELO 2
global PESO w
global SEXO 2
* 1 = todos los países con cada variable; 2 = solo los países con las tres medidas
global SET 1
global C_CHL "200 30 45"
global C_OTR "160 160 160"

cd "$ROOT"
capture log close _all
log using "logs/blups_continentes.log", replace text name(blup)
* etiquetas de región (use las borra, por eso va en un programa)
capture program drop rglab
program define rglab
label define rg 1 "Latin America" 2 "West and English-speaking" 3 "Post-communist" 4 "East Asia" 5 "South and Southeast Asia" 6 "Middle East and N. Africa" 7 "Sub-Saharan Africa" 8 "Chile, country estimate" 9 "Chile, BLUP" 10 "Between-country SD (tau)", replace
label values region rg
end

**# [2] META-REGRESION POR REGION Y BLUP POR PAIS
use "resultados/ame_normas.dta", clear
keep if wgt=="$PESO" & model==$MODELO & female==$SEXO
merge m:1 country using "resultados/normas_paises.dta", nogen keep(match) keepusing(cname region chile tres)
if $SET==2 keep if tres
drop if missing(se) | se==0 | missing(region)
* probabilidades en puntos porcentuales
replace b=100*b if inlist(outcome,"matern","deber")
replace se=100*se if inlist(outcome,"matern","deber")
tempfile todo acum
save `todo'
tempname HR
postfile `HR' str8 outcome byte region double(b se tau2 i2) int k using "resultados/blups_regiones.dta", replace
foreach o in nchild ideal matern deber {
use `todo', clear
keep if outcome=="`o'"
quietly meta set b se, studylabel(cname)
di as text _n ">>> `o'"
meta regress ibn.region, noconstant random(reml)
capture noisily testparm ibn.region, equal
predict double xb, xb
capture predict double u, reffects se(seu)
if _rc {
predict double u, reffects
gen double seu=.
}
gen double blup=xb+u
levelsof region, local(rs)
foreach g of local rs {
quietly count if region==`g'
post `HR' ("`o'") (`g') (_b[`g'.region]) (_se[`g'.region]) (e(tau2)) (e(I2_res)) (r(N))
}
keep country cname region chile tres outcome b se xb u seu blup
if "`o'"!="nchild" append using `acum'
save `acum', replace
}
postclose `HR'
use `acum', clear
rglab
save "resultados/blups_paises.dta", replace
di as text _n ">>> Chile: AME del país y BLUP"
list outcome b se xb blup if chile==1, noobs

**# [3] FIGURAS: PAISES (BLUP) Y PROMEDIO REGIONAL
local gs
foreach o in nchild ideal matern deber {
use "resultados/blups_paises.dta", clear
keep if outcome=="`o'"
gen byte tipo=0
append using "resultados/blups_regiones.dta"
keep if outcome=="`o'"
replace tipo=1 if missing(tipo)
rglab
local yl
forvalues g=1/7 {
local yl `"`yl' `=8-`g'' "`: label rg `g''""'
}
gen double y=8-region
* separa los puntos dentro de cada región
gen double yj=y+(mod(country*7,9)-4)*0.06 if tipo==0
gen double ll=b-1.96*se if tipo==1
gen double ul=b+1.96*se if tipo==1
gen str5 lab=cond(chile==1,"Chile","")
if "`o'"=="nchild" local tt "Number of children"
if "`o'"=="ideal" local tt "Ideal number of children, 1989-2004"
if "`o'"=="matern" local tt "A woman needs children, 1989-2004"
if "`o'"=="deber" local tt "Having children is a duty, 2017-2022"
local lt=cond(inlist("`o'","matern","deber"),"pp per 1 SD of postmaterialism","Children per 1 SD of postmaterialism")
twoway (scatter yj blup if tipo==0 & chile!=1, mcolor("$C_OTR%70") msymbol(O) msize(small)) (rcap ll ul y if tipo==1, horizontal lcolor(black)) (scatter y b if tipo==1, msymbol(D) mcolor(black) msize(medlarge)) (scatter yj blup if tipo==0 & chile==1, msymbol(D) mcolor("$C_CHL") msize(medium) mlabel(lab) mlabcolor("$C_CHL") mlabposition(12) mlabsize(small)), xline(0, lcolor(gs10) lpattern(dash)) ylabel(`yl', angle(0) labsize(small) nogrid) yscale(range(0.5 7.5)) ytitle("") xtitle("`lt'", size(small)) xlabel(, labsize(small) grid glcolor(gs14)) title("`tt'", size(medsmall)) legend(order(1 "Country (BLUP)" 3 "Region (95% CI)" 4 "Chile") rows(1) size(small) region(lcolor(white))) graphregion(color(white)) plotregion(color(white)) name(g_`o', replace)
graph export "figuras/B_`o'.png", replace width(2000)
local gs `gs' g_`o'
}
graph combine `gs', cols(2) graphregion(color(white)) xsize(12) ysize(8)
graph export "figuras/B_all.png", replace width(3000)

**# [4] TABLA TB: PROMEDIO REGIONAL, CHILE Y DISPERSION ENTRE PAISES
local st `"cond(z<0.001,"***",cond(z<0.01,"**",cond(z<0.05,"*","")))"'
use "resultados/blups_regiones.dta", clear
gen double z=2*normal(-abs(b/se))
gen str32 cell=string(b,"%6.3f")+`st'+" ("+string(se,"%5.3f")+") ["+string(k)+"]"
replace cell=string(b,"%5.2f")+`st'+" ("+string(se,"%5.2f")+") ["+string(k)+"]" if inlist(outcome,"matern","deber")
preserve
collapse (first) tau2, by(outcome)
gen byte region=10
gen str32 cell=string(sqrt(tau2),"%6.3f")
replace cell=string(sqrt(tau2),"%5.2f") if inlist(outcome,"matern","deber")
tempfile tau
save `tau'
restore
keep outcome region cell
tempfile tb
save `tb'
use "resultados/blups_paises.dta", clear
keep if chile==1
gen double z=2*normal(-abs(b/se))
gen str32 c8=string(b,"%6.3f")+`st'+" ("+string(se,"%5.3f")+")"
replace c8=string(b,"%5.2f")+`st'+" ("+string(se,"%5.2f")+")" if inlist(outcome,"matern","deber")
gen str32 c9=string(blup,"%6.3f")
replace c9=string(blup,"%5.2f") if inlist(outcome,"matern","deber")
keep outcome c8 c9
reshape long c, i(outcome) j(region)
rename c cell
append using `tb'
append using `tau', keep(outcome region cell)
reshape wide cell, i(region) j(outcome) string
rglab
decode region, gen(Region)
sort region
rename (cellnchild cellideal cellmatern celldeber) (Children Ideal Mother Duty)
local sx=cond($SEXO==2,"men and women",cond($SEXO==0,"men","women"))
local pw=cond("$PESO"=="w","weighted","unweighted")
local ks=cond($SET==2,"only countries with the three norm measures","all countries with each measure")
putdocx clear
putdocx begin
putdocx paragraph
putdocx text ("Table TB. Effect of postmaterialism (1 SD) by region and Chile's BLUP, M$MODELO, `sx' (`pw', `ks')")
putdocx table tb=data(Region Children Ideal Mother Duty), varnames
putdocx paragraph
putdocx text ("Random-effects meta-regression (REML) of country average marginal effects on region indicators, with a common between-country variance. Region rows: regional mean, standard error in parentheses, number of countries in brackets. Chile, BLUP: regional mean plus the empirical Bayes prediction of Chile's deviation. Children and Ideal: change in number of children (Poisson). Mother and Duty: change in percentage points (logit). * p<0.05, ** p<0.01, *** p<0.001.")
putdocx save "tablas/TB_blups_by_region.docx", replace

capture log close blup
