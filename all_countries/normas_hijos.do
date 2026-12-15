* NORMAS_HIJOS.DO
* Posmaterialismo y normas sobre los hijos en los países de la WVS (Time Series 1981-2022)
* Antes (olas 2-4): ideal de hijos (D017) y "la mujer necesita hijos para realizarse" (D019). Ahora (ola 7): "tener hijos es un deber con la sociedad" (D026_03). Número de hijos (X011) en todas las olas.
* Homologación de las medidas, modelos por país, resumen por región y mapas. Salidas en inglés. Solo revisar el bloque [1].

version 17
clear all
set more off
set scheme s1color

**# [1] CONFIGURACION
global ROOT "C:\Users\gonza\Dropbox\Proyectos personales\01.- Desarrollo investigación\Análisis masculinidades\Artículo\all_countries"
global WVSTS "C:\Users\gonza\Dropbox\Proyectos personales\01.- Desarrollo investigación\Quintero, Bustamante\Datos\WVS\Bases de datos\WVS_Time_Series_1981-2022_stata_v5_0.dta"
global EDADMIN 18
global EDADMAX 59
* casos mínimos por país y sexo en cada variable
global NMIN 300
* ola 2: educación desde X023R (mismos cortes que Chile 1990) cuando falta X025R
global EDUC23 1
global KEY postmat_z
global PESOS w uw
global C_CHL "200 30 45"
global C_LAT "235 104 52"
global C_OTR "160 160 160"

**# [2] PAQUETES, CARPETAS Y PROGRAMAS
foreach p in estout spmap {
capture which `p'
if _rc ssc install `p', replace
}
cd "$ROOT"
foreach d in tablas figuras resultados logs {
capture mkdir "`d'"
}
capture log close _all
log using "logs/normas_hijos.log", replace text name(norm)

* guarda el AME que deja margins
capture program drop postm
program define postm
args h c s w m o
tempname T
matrix `T'=r(table)
post `h' (`c') (`s') ("`w'") (`m') ("`o'") (`T'[1,1]) (`T'[2,1]) (`T'[4,1]) (r(N))
end

* etiqueta de regiones (collapse la pierde)
capture program drop labreg
program define labreg
args v
label define region 0 "All countries" 1 "Latin America and the Caribbean" 2 "Western Europe and English-speaking" 3 "Post-communist Europe and Central Asia" 4 "East Asia" 5 "South and Southeast Asia" 6 "Middle East and North Africa" 7 "Sub-Saharan Africa" 98 "Chile", replace
label values `v' region
end

* carga los AME por país con nombre y región
capture program drop cargar
program define cargar
use "resultados/ame_normas.dta", clear
merge m:1 country using "resultados/normas_paises.dta", nogen keep(match) keepusing(cname region lat chile tres)
end

* celda b (se) con estrellas; mult = 100 para pasar probabilidades a puntos porcentuales
capture program drop celda
program define celda
args out b se mult fmt
tempvar z
gen double `z'=2*normal(-abs(`b'/`se'))
gen str28 `out'=string(`mult'*`b',"`fmt'")+cond(`z'<0.001,"***",cond(`z'<0.01,"**",cond(`z'<0.05,"*","")))+" ("+string(`mult'*`se',"`fmt'")+")"
end

**# [3] DATOS
use S002VS S003 S020 S017 X001 X003 X011 X023R X025R Y001 D017 D019 D026_03 A001 F120 F063 D057 using "$WVSTS", clear
rename (S002VS S003 S020) (wave country year)
keep if inrange(wave,2,7)
* ponderador a media 1 dentro de cada país-ola, antes de filtrar
bysort country wave: egen double _wm=mean(S017)
gen double wt=S017/_wm
drop _wm
egen int cw=group(country wave)
decode country, gen(cname)
gen byte region=.
replace region=1 if inlist(country,32,68,76,152,170,214,218,320,332,484,558,604,630,780,858,862)
replace region=2 if inlist(country,20,36,124,196,246,250,276,300,380,528,554,578,724,752,756,826,840)
replace region=3 if inlist(country,8,31,51,70,100,112,203,233,268,348,398,417,428,440,498,499,616,642,643,688,703,705,762,804,807,860)
replace region=4 if inlist(country,156,158,344,392,410,446,496)
replace region=5 if inlist(country,50,104,356,360,458,462,586,608,702,704,764)
replace region=6 if inlist(country,12,275,364,368,400,422,434,504,634,682,788,792,818,887)
replace region=7 if inlist(country,231,288,404,466,566,646,710,716,800,834,854,894)
labreg region
gen byte lat=region==1
gen byte chile=country==152
gen byte antes=inrange(wave,2,4)
gen byte ahora=wave==7
gen byte female=(X001==2) if inlist(X001,1,2)
gen int age=X003 if X003>=0
keep if inrange(age,$EDADMIN,$EDADMAX) & !missing(female)
gen int age2=age*age
gen byte educ3=X025R if inrange(X025R,1,3)
if $EDUC23 {
replace educ3=1 if wave==2 & missing(educ3) & inrange(X023R,1,4)
replace educ3=2 if wave==2 & missing(educ3) & inrange(X023R,5,9)
replace educ3=3 if wave==2 & missing(educ3) & X023R==10
}
gen byte postmat12=Y001 if inrange(Y001,0,5)
* variables dependientes
gen byte nchild=X011 if X011>=0
gen byte ideal=D017 if inrange(D017,0,10) & antes
gen byte matern=D019 if inlist(D019,0,1) & antes
gen byte deber=inlist(D026_03,1,2) if inrange(D026_03,1,5) & ahora
gen byte deber5=6-D026_03 if inrange(D026_03,1,5) & ahora
label var nchild "Number of children (top-coded at 5)"
label var ideal "Ideal number of children (top-coded at 10)"
label var matern "A woman needs children to be fulfilled"
label var deber "Having children is a duty towards society (agree)"
label var deber5 "Having children is a duty towards society (1-5)"
* anclas preguntadas en ambos períodos (más alto = más de lo que dice la etiqueta)
gen byte famimp=5-A001 if inrange(A001,1,4)
gen byte abortok=F120 if inrange(F120,1,10)
gen byte god=F063 if inrange(F063,1,10)
gen byte hwife=5-D057 if inrange(D057,1,4)
label var famimp "Importance of family (1-4)"
label var abortok "Abortion justifiable (1-10)"
label var god "Importance of God (1-10)"
label var hwife "Being a housewife is as fulfilling (1-4)"
label var postmat12 "Postmaterialism index (0-5)"
* muestras: posmaterialismo, edad, sexo y educación + la variable dependiente; mínimo por país y sexo
gen byte base=!missing(postmat12,age,female,educ3)
egen double postmat_z=std(postmat12) if base
foreach o in nchild ideal matern deber {
gen byte s_`o'=base & !missing(`o')
bysort country female: egen int nn=total(s_`o')
replace s_`o'=0 if nn<$NMIN
drop nn
}
* países con las tres medidas de normas
foreach o in ideal matern deber {
bysort country: egen byte _h`o'=max(s_`o')
}
gen byte tres=_hideal & _hmatern & _hdeber
drop _h*
keep country cname region lat chile antes ahora wave year cw wt female age age2 educ3 postmat12 postmat_z nchild ideal matern deber deber5 famimp abortok god hwife base s_* tres
compress
save "resultados/normas_analitica.dta", replace
foreach o in nchild ideal matern deber {
quietly levelsof country if s_`o'
di as text ">>> `o': `r(r)' países"
}
quietly levelsof country if tres
di as text ">>> Con las tres medidas de normas: `r(r)' países"

**# [4] HOMOLOGACION DE LAS MEDIDAS
use "resultados/normas_analitica.dta", clear
keep if base
* centrado dentro de país-ola: las correlaciones comparan personas del mismo país y ola
foreach v in ideal matern deber5 nchild famimp abortok god hwife postmat12 {
bysort cw: egen double _m=mean(`v')
gen double `v'_w=`v'-_m
drop _m
}
* (a) antes: ideal de hijos y maternidad, preguntadas a las mismas personas
di as text _n ">>> Antes: correlación ideal de hijos - maternidad, dentro de país-ola"
corr ideal_w matern_w [aw=wt]
local r_all=r(rho)
di as text _n ">>> Alfa de los dos ítems estandarizados, dentro de país-ola (con dos ítems = 2r/(1+r))"
alpha ideal_w matern_w, std item
local a_all=r(alpha)
di as text _n ">>> Lo mismo sin centrar (incluye las diferencias entre países)"
alpha ideal matern, std item
local a_raw=r(alpha)
tempname HC
postfile `HC' int country double(rho alpha) long N using "resultados/homolog_antes_pais.dta", replace
levelsof country if !missing(ideal,matern), local(ps)
foreach c of local ps {
capture quietly corr ideal_w matern_w [aw=wt] if country==`c'
if !_rc post `HC' (`c') (r(rho)) (2*r(rho)/(1+r(rho))) (r(N))
}
postclose `HC'
* (b) anclas: correlación de cada medida con variables preguntadas en ambos períodos
* conjuntos: 1 = todos los países, 2 = los países con las tres medidas, 3 = Chile
tempname HH
postfile `HH' byte set str8 target str10 anchor double rho long N using "resultados/homolog_anclas.dta", replace
forvalues k=1/3 {
local sf=cond(`k'==1,"1",cond(`k'==2,"tres","chile"))
foreach t in ideal matern deber5 {
foreach a in nchild famimp abortok god hwife postmat12 {
capture quietly corr `t'_w `a'_w [aw=wt] if `sf'
if !_rc post `HH' (`k') ("`t'") ("`a'") (r(rho)) (r(N))
}
}
}
postclose `HH'
* (c) nivel país: promedios de cada medida
use "resultados/normas_analitica.dta", clear
keep if base
collapse (mean) nchild ideal matern deber deber5 (max) region lat chile tres [aw=wt], by(country)
decode country, gen(cname)
labreg region
save "resultados/normas_paises.dta", replace
di as text _n ">>> Correlación entre países de los promedios (antes y ahora)"
pwcorr nchild ideal matern deber, obs sig
quietly corr matern deber
local rc_md=r(rho)
local kc_md=r(N)
quietly corr ideal deber
local rc_id=r(rho)
* Figura H1: maternidad antes vs deber ahora, promedios por país
gen str5 lab=cond(chile,"Chile","")
gen double pm=100*matern
gen double pd=100*deber
twoway (scatter pd pm if !lat & !chile, mcolor("$C_OTR") msymbol(O)) (scatter pd pm if lat & !chile, mcolor("$C_LAT") msymbol(O)) (scatter pd pm if chile, mcolor("$C_CHL") msymbol(D) msize(medium) mlabel(lab) mlabcolor("$C_CHL") mlabposition(3)) (lfit pd pm, lcolor(gs6)), xtitle("A woman needs children to be fulfilled, 1989-2004 (%)", size(small)) ytitle("Having children is a duty, 2017-2022 (% agree)", size(small)) xlabel(, labsize(small)) ylabel(, labsize(small) angle(0) grid glcolor(gs14)) legend(order(3 "Chile" 2 "Latin America" 1 "Other countries") rows(1) size(small) region(lcolor(white))) graphregion(color(white)) plotregion(color(white)) xsize(7) ysize(5)
graph export "figuras/H1_levels_before_now.png", replace width(1800)
* Tabla H: homologación
use "resultados/homolog_antes_pais.dta", clear
quietly summarize rho, detail
local r_med=r(p50)
local r_min=r(min)
local r_max=r(max)
local r_k=r(N)
quietly summarize rho if country==152
local r_chl=r(mean)
use "resultados/homolog_anclas.dta", clear
keep if inlist(set,2,3)
gen str8 cell=string(rho,"%5.2f")
gen str12 col=target+"_"+string(set)
keep anchor col cell
reshape wide cell, i(anchor) j(col) string
gen byte ord=.
local i=0
foreach a in nchild famimp god hwife abortok postmat12 {
local ++i
replace ord=`i' if anchor=="`a'"
}
sort ord
gen str44 Anchor=""
replace Anchor="Number of children" if anchor=="nchild"
replace Anchor="Importance of family" if anchor=="famimp"
replace Anchor="Importance of God" if anchor=="god"
replace Anchor="Being a housewife is as fulfilling" if anchor=="hwife"
replace Anchor="Abortion justifiable" if anchor=="abortok"
replace Anchor="Postmaterialism index" if anchor=="postmat12"
rename (cellideal_2 cellmatern_2 celldeber5_2 cellideal_3 cellmatern_3 celldeber5_3) (Ideal_common Mother_common Duty_common Ideal_Chile Mother_Chile Duty_Chile)
putdocx clear
putdocx begin
putdocx paragraph
putdocx text ("Table H. Harmonization of the fertility norm measures")
putdocx paragraph
putdocx text ("A. Before (1989-2004): ideal number of children and 'a woman needs children to be fulfilled', asked of the same respondents. Within country-wave correlation, all countries: `: di %4.2f `r_all''. Cronbach's alpha (two standardized items, within country-wave): `: di %4.2f `a_all''; without centering: `: di %4.2f `a_raw''. Country correlations (`r_k' countries): median `: di %4.2f `r_med'', range `: di %4.2f `r_min'' to `: di %4.2f `r_max''; Chile `: di %4.2f `r_chl''.")
putdocx paragraph
putdocx text ("B. Correlation of each measure with items asked in both periods, within country-wave. Common: the countries with the three measures. Ideal and Mother: 1989-2004; Duty: 2017-2022 (1-5, higher = more agreement).")
putdocx table th=data(Anchor Ideal_common Mother_common Duty_common Ideal_Chile Mother_Chile Duty_Chile), varnames
putdocx paragraph
putdocx text ("C. Between countries: correlation of the country share saying a woman needs children (1989-2004) with the share agreeing that having children is a duty (2017-2022): `: di %4.2f `rc_md'' (`kc_md' countries). Ideal number of children with duty: `: di %4.2f `rc_id''. Weighted correlations; the duty item was never asked together with the other two, so its link with them can only be assessed through common correlates (B) and country averages (C).")
putdocx save "tablas/TH_harmonization.docx", replace

**# [5] MODELOS POR PAIS (AME de M1 y M2; female 0 = hombres, 1 = mujeres, 2 = ambos)
use "resultados/normas_analitica.dta", clear
tempname H
postfile `H' int country byte female str3 wgt byte model str8 outcome double(b se p) long N using "resultados/ame_normas.dta", replace
foreach W of global PESOS {
local wexp=cond("`W'"=="w","[pweight=wt]","")
foreach o in nchild ideal matern deber {
local mod=cond(inlist("`o'","nchild","ideal"),"poisson","logit")
levelsof country if s_`o', local(ps)
foreach c of local ps {
di as text "`W' `o' `c' `: label (country) `c''"
forvalues s=0/2 {
local smp "s_`o' & country==`c' & female==`s'"
local fx ""
if `s'==2 {
local smp "s_`o' & country==`c'"
local fx "i.female"
}
quietly count if `smp'
if r(N)==0 continue
forvalues m=1/2 {
local xs "c.age##c.age i.wave `fx'"
if `m'==2 local xs "`xs' i.educ3"
capture quietly `mod' `o' c.$KEY `xs' `wexp' if `smp', vce(robust)
if !_rc & e(converged)==1 {
capture quietly margins, dydx($KEY)
if !_rc postm `H' `c' `s' `W' `m' `o'
}
}
}
}
}
}
postclose `H'

**# [6] RESUMEN POR REGION (meta-análisis de efectos aleatorios de los AME por país)
* set 1 = todos los países con la variable; set 2 = solo los países con las tres medidas
cargar
drop if missing(se) | se==0
tempname HM
postfile `HM' byte set str3 wgt byte model str8 outcome byte female byte group double(b se ll ul tau2 i2) int k using "resultados/meta_normas.dta", replace
foreach W of global PESOS {
forvalues m=1/2 {
foreach o in nchild ideal matern deber {
forvalues s=0/2 {
forvalues st=1/2 {
preserve
keep if wgt=="`W'" & model==`m' & outcome=="`o'" & female==`s'
if `st'==2 keep if tres
if _N>1 {
quietly meta set b se, studylabel(cname)
forvalues g=0/7 {
local gif=cond(`g'==0,"","if region==`g'")
capture quietly meta summarize `gif', random(reml)
if !_rc post `HM' (`st') ("`W'") (`m') ("`o'") (`s') (`g') (r(theta)) (r(se)) (r(ci_lb)) (r(ci_ub)) (r(tau2)) (r(I2)) (r(N))
}
}
restore
}
}
}
}
}
postclose `HM'

**# [7] TABLAS
* Tabla N1: niveles por región (promedio simple de los promedios de cada país)
use "resultados/normas_paises.dta", clear
replace matern=100*matern
replace deber=100*deber
preserve
collapse (mean) nchild ideal matern deber (count) kn=nchild ki=ideal km=matern kd=deber, by(region)
tempfile r
save `r'
restore
preserve
keep if chile
gen byte kn=1
gen byte ki=1
gen byte km=1
gen byte kd=1
replace region=98
keep region nchild ideal matern deber kn ki km kd
tempfile ch
save `ch'
restore
collapse (mean) nchild ideal matern deber (count) kn=nchild ki=ideal km=matern kd=deber
gen byte region=0
append using `r'
append using `ch'
labreg region
gen byte ord=cond(region==98,0,cond(region==0,1,region+1))
sort ord
decode region, gen(Region)
gen str14 Children=string(nchild,"%4.2f")+" ("+string(kn)+")"
gen str14 Ideal=string(ideal,"%4.2f")+" ("+string(ki)+")"
gen str14 Mother=string(matern,"%4.1f")+" ("+string(km)+")"
gen str14 Duty=string(deber,"%4.1f")+" ("+string(kd)+")"
putdocx clear
putdocx begin
putdocx paragraph
putdocx text ("Table N1. Fertility and fertility norms by region: country averages")
putdocx table n1=data(Region Children Ideal Mother Duty), varnames
putdocx paragraph
putdocx text ("Simple mean of weighted country means; number of countries in parentheses. Children: number of children, 1989-2022. Ideal: ideal number of children, 1989-2004. Mother: % saying a woman needs children to be fulfilled, 1989-2004. Duty: % agreeing that having children is a duty towards society, 2017-2022. Ages $EDADMIN-$EDADMAX.")
putdocx save "tablas/N1_levels_by_region.docx", replace

* Tabla N2: AME del posmaterialismo por región (M2, ponderado, hombres y mujeres juntos)
foreach st in 1 2 {
use "resultados/meta_normas.dta", clear
keep if set==`st' & wgt=="w" & model==2 & female==2
keep outcome group b se k
tempfile mt
save `mt'
cargar
keep if chile & wgt=="w" & model==2 & female==2
gen byte group=98
gen int k=1
keep outcome group b se k
append using `mt'
gen double mult=cond(inlist(outcome,"matern","deber"),100,1)
gen double z=2*normal(-abs(b/se))
gen str32 cell=string(mult*b,"%6.3f")+cond(z<0.001,"***",cond(z<0.01,"**",cond(z<0.05,"*","")))+" ("+string(mult*se,"%5.3f")+") ["+string(k)+"]"
keep group outcome cell
reshape wide cell, i(group) j(outcome) string
labreg group
decode group, gen(Region)
gen byte ord=cond(group==98,0,cond(group==0,1,group+1))
sort ord
rename (cellnchild cellideal cellmatern celldeber) (Children Ideal Mother Duty)
local tt=cond(`st'==1,"all countries with each measure","only the countries with the three norm measures")
local suf=cond(`st'==2,"b","")
putdocx clear
putdocx begin
putdocx paragraph
putdocx text ("Table N2`suf'. Average marginal effect of postmaterialism (1 SD) by region, M2, men and women (`tt')")
putdocx table n2=data(Region Children Ideal Mother Duty), varnames
putdocx paragraph
putdocx text ("Country-by-country models with age, age squared, sex, wave fixed effects and education; regional averages by random-effects meta-analysis (REML). Children and Ideal: Poisson, change in number of children. Mother and Duty: logit, change in percentage points. Standard errors in parentheses, number of countries in brackets. * p<0.05, ** p<0.01, *** p<0.001. Weighted.")
putdocx save "tablas/N2`suf'_ame_by_region.docx", replace
}

* Tabla A3: AME por país (M2, ponderado, hombres y mujeres juntos)
cargar
keep if wgt=="w" & model==2 & female==2
gen double mult=cond(inlist(outcome,"matern","deber"),100,1)
celda cell b se 1 "%6.3f"
celda cellpp b se 100 "%5.2f"
replace cell=cellpp if mult==100
keep country cname region outcome cell
reshape wide cell, i(country) j(outcome) string
decode region, gen(Region)
sort region cname
rename (cname cellnchild cellideal cellmatern celldeber) (Country Children Ideal Mother Duty)
putdocx clear
putdocx begin
putdocx paragraph
putdocx text ("Table A3. Average marginal effect of postmaterialism (1 SD) by country, M2, men and women (weighted)")
putdocx table a3=data(Country Region Children Ideal Mother Duty), varnames
putdocx paragraph
putdocx text ("Children and Ideal: change in number of children (Poisson). Mother and Duty: change in percentage points (logit). Robust standard errors in parentheses. * p<0.05, ** p<0.01, *** p<0.001. Men and women separately in resultados/ame_normas.dta (female = 0, 1).")
putdocx save "tablas/A3_country_ame_norms.docx", replace

**# [8] ANTES Y AHORA: AME POR PAIS
cargar
keep if wgt=="w" & model==2 & female==2
keep country cname lat chile outcome b
reshape wide b, i(country) j(outcome) string
di as text _n ">>> Correlación entre países de los AME (antes: bideal bmatern; ahora: bdeber)"
pwcorr bnchild bideal bmatern bdeber, obs sig
gen str5 lab=cond(chile,"Chile","")
gen double xm=100*bmatern
gen double yd=100*bdeber
twoway (scatter yd xm if !lat & !chile, mcolor("$C_OTR") msymbol(O)) (scatter yd xm if lat & !chile, mcolor("$C_LAT") msymbol(O)) (scatter yd xm if chile, mcolor("$C_CHL") msymbol(D) msize(medium) mlabel(lab) mlabcolor("$C_CHL") mlabposition(3)) (lfit yd xm, lcolor(gs6)), xline(0, lcolor(gs10) lpattern(dash)) yline(0, lcolor(gs10) lpattern(dash)) xtitle("AME on 'a woman needs children', 1989-2004 (pp)", size(small)) ytitle("AME on 'having children is a duty', 2017-2022 (pp)", size(small)) xlabel(, labsize(small)) ylabel(, labsize(small) angle(0) grid glcolor(gs14)) legend(order(3 "Chile" 2 "Latin America" 1 "Other countries") rows(1) size(small) region(lcolor(white))) graphregion(color(white)) plotregion(color(white)) xsize(7) ysize(5)
graph export "figuras/H2_ame_before_now.png", replace width(1800)

**# [9] MAPAS (AME de M2, ponderado, hombres y mujeres juntos)
capture confirm file "mapa/world_shp.dta"
if _rc {
cd mapa
spshape2dta "ne_50m/ne_50m_admin_0_countries", replace saving(world)
cd "$ROOT"
}
local gphs
foreach o in nchild ideal matern deber {
cargar
keep if wgt=="w" & model==2 & female==2 & outcome=="`o'"
keep country b p
if inlist("`o'","matern","deber") replace b=100*b
tempfile e
save `e'
use "mapa/world.dta", clear
foreach v in ISO_N3_EH ISO_A3 {
capture rename `=lower("`v'")' `v'
}
gen int country=real(ISO_N3_EH)
merge m:1 country using `e'
quietly count if _merge==2
if r(N) {
di as error ">>> `o': países sin polígono en el mapa"
list country if _merge==2
}
drop if _merge==2
drop _merge
quietly summarize b
local m=1.001*max(abs(r(min)),abs(r(max)))
local br "`=-`m'' `=-0.5*`m'' `=-0.15*`m'' `=0.15*`m'' `=0.5*`m'' `m'"
local fmt=cond(inlist("`o'","matern","deber"),"%4.1f","%5.3f")
format b `fmt'
if "`o'"=="nchild" local tt "Number of children"
if "`o'"=="ideal" local tt "Ideal number of children, 1989-2004"
if "`o'"=="matern" local tt "A woman needs children, 1989-2004"
if "`o'"=="deber" local tt "Having children is a duty, 2017-2022"
local lt=cond(inlist("`o'","matern","deber"),"pp per 1 SD","Children per 1 SD")
spmap b using "mapa/world_shp.dta" if ISO_A3!="ATA", id(_ID) fcolor(RdBu) clmethod(custom) clbreaks(`br') ocolor(white ..) osize(vvthin ..) ndfcolor(gs14) ndocolor(white) ndsize(vvthin) ndlabel("No data") legend(position(8) size(vsmall)) legtitle("`lt'") legstyle(2) title("`tt'", size(medsmall)) graphregion(color(white))
graph save "figuras/M_`o'.gph", replace
graph export "figuras/M_`o'.png", replace width(2400)
local gphs `"`gphs' "figuras/M_`o'.gph""'
}
graph combine `gphs', cols(2) graphregion(color(white)) xsize(12) ysize(7)
graph export "figuras/M_all.png", replace width(3000)

capture log close norm
