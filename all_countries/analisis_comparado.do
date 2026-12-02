* ANALISIS_COMPARADO.DO
* Mismo diseño de WVS/analisis_wvs.do aplicado a todos los países de la WVS (Time Series 1981-2022, olas 2 a 7)
* Se estima país por país; Chile se marca en tablas y figuras. Hombres y mujeres de 18 a 59.
* Salidas en inglés: tablas/, figuras/, resultados/, logs/. Solo revisar el bloque [1].

version 17
clear all
set more off
set scheme s1color

**# [1] CONFIGURACION
global ROOT "C:\Users\gonza\Dropbox\Proyectos personales\01.- Desarrollo investigación\Análisis masculinidades\Artículo\all_countries"
global WVSTS "C:\Users\gonza\Dropbox\Proyectos personales\01.- Desarrollo investigación\Quintero, Bustamante\Datos\WVS\Bases de datos\WVS_Time_Series_1981-2022_stata_v5_0.dta"
global EDADMIN 18
global EDADMAX 59
* casos mínimos por país y sexo
global NMIN 300
* primera ola (2 = 1989-1993; con 3 sale la ola sin X025R)
global OLAMIN 2
* ola 2: educación desde X023R (mismos cortes que Chile 1990) cuando falta X025R
global EDUC23 1
* m3: misma muestra en M1-M3, como en Chile. m2: solo exige las variables de M2 (M3 corre en su submuestra)
global MUESTRA m3
* postmat_z: z sobre todos los países (misma escala). postmat_zc: z dentro de cada país
global KEY postmat_z
global PESOS w uw
* países que se comparan con Chile en el bloque [10] (códigos ISO separados por coma: Argentina, Uruguay)
global COMPARA 32,858
global C_CHL "200 30 45"
global C_LAT "235 104 52"
global C_WES "42 120 214"
global C_OTR "160 160 160"

**# [2] PAQUETES, CARPETAS Y PROGRAMAS
foreach p in estout khb {
capture which `p'
if _rc ssc install `p', replace
}
cd "$ROOT"
foreach d in tablas figuras resultados logs {
capture mkdir "`d'"
}
capture log close _all
log using "logs/analisis_comparado.log", replace text name(comp)

* guarda el AME que deja margins
capture program drop postm
program define postm
args h c s w m o
tempname T
matrix `T'=r(table)
post `h' (`c') (`s') ("`w'") (`m') ("`o'") (`T'[1,1]) (`T'[2,1]) (`T'[4,1]) (r(N))
end

* dummies que varían en la muestra, sin la primera (queda de referencia); para khb
capture program drop dumlist
program define dumlist, rclass
syntax varlist [if]
local out
foreach v of local varlist {
quietly summarize `v' `if'
if r(sd)>0 & r(sd)<. local out `out' `v'
}
gettoken first out : out
return local vars `out'
end

* carga resultados por país con las características de cada país
capture program drop cargar
program define cargar
args f
use "resultados/`f'.dta", clear
merge m:1 country using "resultados/paises_nivel2.dta", nogen keep(match)
label define female 0 "Men" 1 "Women", replace
label values female female
end

* forest por país: necesita b ll ul cname chile lat, una fila por país
capture program drop forest
program define forest
args file xtit theta
gsort b
gen int rk=_n
local yl
forvalues i=1/`=_N' {
local yl `"`yl' `i' "`=cname[`i']'""'
}
twoway (rcap ll ul rk if !lat & !chile, horizontal lcolor("$C_OTR")) (scatter rk b if !lat & !chile, mcolor("$C_OTR") msymbol(O) msize(vsmall)) (rcap ll ul rk if lat & !chile, horizontal lcolor("$C_LAT")) (scatter rk b if lat & !chile, mcolor("$C_LAT") msymbol(O) msize(vsmall)) (rcap ll ul rk if chile, horizontal lcolor("$C_CHL") lwidth(medthick)) (scatter rk b if chile, mcolor("$C_CHL") msymbol(D) msize(small)), xline(0, lcolor(gs10) lpattern(dash)) xline(`theta', lcolor(gs4) lpattern(shortdash)) ylabel(`yl', angle(0) labsize(tiny) noticks nogrid) xlabel(, labsize(small) grid glcolor(gs14)) ytitle("") xtitle("`xtit'", size(small)) legend(order(6 "Chile" 4 "Latin America" 2 "Other countries") rows(1) size(small) region(lcolor(white))) graphregion(color(white)) plotregion(color(white)) xsize(6) ysize(11)
graph export "`file'", replace width(1800)
drop rk
end

**# [3] DATOS
use S002VS S003 S020 S017 X001 X002 X003 X007 X011 X023R X025R X026 X028 X047_WVS X049 Y001 Y002 using "$WVSTS", clear
rename (S002VS S003 S020) (wave country year)
keep if inrange(wave,$OLAMIN,7)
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
label define region 1 "Latin America and the Caribbean" 2 "Western Europe and English-speaking" 3 "Post-communist Europe and Central Asia" 4 "East Asia" 5 "South and Southeast Asia" 6 "Middle East and North Africa" 7 "Sub-Saharan Africa"
label values region region
gen byte lat=region==1
gen byte chile=country==152
gen byte female=(X001==2) if inlist(X001,1,2)
gen int age=X003 if X003>=0
keep if inrange(age,$EDADMIN,$EDADMAX) & !missing(female)
gen int age2=age*age
recode age (18/24=1 "18-24") (25/29=2 "25-29") (30/34=3 "30-34") (35/39=4 "35-39") (40/49=5 "40-49") (50/59=6 "50-59"), gen(agegrp)
gen int cohort10=floor(X002/10)*10 if X002>0
gen byte nchild=X011 if X011>=0
gen byte parent=(nchild>0) if !missing(nchild)
gen byte postmat12=Y001 if inrange(Y001,0,5)
gen byte educ3=X025R if inrange(X025R,1,3)
if $EDUC23 {
replace educ3=1 if wave==2 & missing(educ3) & inrange(X023R,1,4)
replace educ3=2 if wave==2 & missing(educ3) & inrange(X023R,5,9)
replace educ3=3 if wave==2 & missing(educ3) & X023R==10
}
gen byte union=1 if X007==1
replace union=2 if X007==2
replace union=3 if inlist(X007,3,4,5)
replace union=4 if X007==6
gen byte employed=inrange(X028,1,3) if inrange(X028,1,8)
gen byte livpar=X026 if inlist(X026,0,1)
gen byte income=X047_WVS if inrange(X047_WVS,1,10)
gen byte city20k=(X049>=5) if inrange(X049,1,8)
label define educ3 1 "Low" 2 "Middle" 3 "High"
label values educ3 educ3
label define union 1 "Married" 2 "Cohabiting" 3 "Separated, divorced or widowed" 4 "Single, never married"
label values union union
gen byte m3ok=!missing(union,employed,livpar,income)
gen byte insample=!missing(parent,nchild,postmat12,age,wave,female,educ3)
if "$MUESTRA"=="m3" replace insample=0 if !m3ok
bysort country female: egen int _nc=total(insample)
replace insample=0 if _nc<$NMIN
drop _nc
egen double postmat_z=std(postmat12) if insample
bysort country: egen double postmat_zc=std(postmat12) if insample
quietly tab wave, gen(wv_)
quietly tab educ3, gen(ed_)
quietly tab union, gen(un_)
keep country cname region lat chile wave year cw wt female age age2 agegrp cohort10 nchild parent postmat12 postmat_z postmat_zc educ3 union employed livpar income city20k m3ok insample wv_* ed_* un_*
compress
save "resultados/comparado_analitica.dta", replace
di as text _n ">>> Casos por región y sexo"
tab region female if insample
di as text _n ">>> Chile en esta base (comparar con WVS/analisis_wvs.do)"
tab wave female if insample & chile

global X1 "c.age##c.age i.wave"
global X2 "$X1 i.educ3"
global X3 "$X2 i.union i.employed i.livpar c.income"

**# [4] CARACTERISTICAS DE LOS PAISES (desde la misma WVS) Y TABLA 1
use "resultados/comparado_analitica.dta", clear
keep if insample
gen double cf=nchild if female==1 & age>=40
gen byte edh=educ3==3
egen byte tw=tag(country wave)
gen byte men=female==0
gen byte wom=female==1
preserve
collapse (mean) pm_mean=postmat12 cf4059=cf edhigh=edh [aw=wt], by(country)
tempfile agg
save `agg'
restore
collapse (min) y0=year (max) y1=year (sum) nwaves=tw nmen=men nwom=wom (first) region lat chile, by(country)
merge 1:1 country using `agg', nogen
label define region 1 "Latin America and the Caribbean" 2 "Western Europe and English-speaking" 3 "Post-communist Europe and Central Asia" 4 "East Asia" 5 "South and Southeast Asia" 6 "Middle East and North Africa" 7 "Sub-Saharan Africa", replace
label values region region
decode country, gen(cname)
label var pm_mean "Country mean postmaterialism (0-5)"
label var cf4059 "Country mean number of children, women 40-59"
label var edhigh "Country share with high education"
save "resultados/paises_nivel2.dta", replace
di as text _n ">>> Países en el análisis: " _N
decode region, gen(reg)
gen str9 years=cond(y0==y1,string(y0),string(y0)+"-"+string(y1))
gen str5 pm=string(pm_mean,"%4.2f")
gen str5 ch=string(cf4059,"%4.2f")
sort region cname
rename (cname reg years nwaves nmen nwom pm ch) (Country Region Years Waves Men Women Postmat Children)
putdocx clear
putdocx begin
putdocx paragraph
putdocx text ("Table 1. Countries, survey years and analytic sample")
putdocx table t1=data(Country Region Years Waves Men Women Postmat Children), varnames
putdocx paragraph
putdocx text ("Source: World Values Survey Time Series 1981-2022, waves $OLAMIN to 7. Ages $EDADMIN-$EDADMAX. Men and Women: analytic sample size. Postmat: mean of the 12-item postmaterialism index (0-5). Children: mean number of children among women aged 40-59 (top-coded at 5). Means weighted.")
putdocx save "tablas/T1_countries.docx", replace

**# [5] MODELOS POR PAIS: AME DE M1, M2 Y M3
use "resultados/comparado_analitica.dta", clear
levelsof country if insample, local(paises)
tempname H
postfile `H' int country byte female str3 wgt byte model str8 outcome double(b se p) long N using "resultados/ame_paises.dta", replace
foreach W of global PESOS {
local wexp=cond("`W'"=="w","[pweight=wt]","")
foreach c of local paises {
di as text "`W' `c' `: label (country) `c''"
forvalues s=0/1 {
quietly count if insample & country==`c' & female==`s'
if r(N)==0 continue
forvalues m=1/3 {
local smp "insample & country==`c' & female==`s'"
if `m'==3 local smp "`smp' & m3ok"
capture quietly logit parent c.$KEY ${X`m'} `wexp' if `smp', vce(robust)
if !_rc & e(converged)==1 {
capture quietly margins, dydx($KEY)
if !_rc postm `H' `c' `s' `W' `m' parent
}
capture quietly poisson nchild c.$KEY ${X`m'} `wexp' if `smp', vce(robust)
if !_rc & e(converged)==1 {
capture quietly margins, dydx($KEY)
if !_rc postm `H' `c' `s' `W' `m' nchild
}
}
}
}
}
postclose `H'

**# [6] KHB POR PAIS: APORTE DE LA EDUCACION (M1 -> M2)
use "resultados/comparado_analitica.dta", clear
levelsof country if insample, local(paises)
tempname HK
postfile `HK' int country byte female str3 wgt str8 outcome double(bred sered bfull sefull bdiff sediff pct) long N using "resultados/khb_paises.dta", replace
foreach W of global PESOS {
local wexp=cond("`W'"=="w","[pweight=wt]","")
foreach c of local paises {
di as text "KHB `W' `c' `: label (country) `c''"
forvalues s=0/1 {
local smp "insample & country==`c' & female==`s'"
quietly count if `smp'
if r(N)==0 continue
dumlist wv_* if `smp'
local CW `r(vars)'
dumlist ed_* if `smp'
local ED `r(vars)'
if "`ED'"=="" continue
foreach o in parent nchild {
local mod=cond("`o'"=="parent","logit","poisson")
capture quietly khb `mod' `o' $KEY || `ED' `wexp' if `smp', concomitant(age age2 `CW') summary vce(robust)
if _rc continue
tempname B V
matrix `B'=e(b)
matrix `V'=e(V)
post `HK' (`c') (`s') ("`W'") ("`o'") (`B'[1,1]) (sqrt(`V'[1,1])) (`B'[1,2]) (sqrt(`V'[2,2])) (`B'[1,3]) (sqrt(`V'[3,3])) (e(pct_$KEY)) (e(N))
}
}
}
}
postclose `HK'

**# [7] MODELO CONJUNTO CON EFECTOS FIJOS DE PAIS-OLA Y TEMPO POR REGION
use "resultados/comparado_analitica.dta", clear
* conjunto (M2, ponderado): contraste del promedio meta-analítico
tempname HP
postfile `HP' byte female str8 outcome double(b se ll ul) long N using "resultados/pooled_fe.dta", replace
forvalues s=0/1 {
foreach o in parent nchild {
local mod=cond("`o'"=="parent","logit","poisson")
quietly `mod' `o' c.$KEY c.age##c.age i.cw i.educ3 [pweight=wt] if insample & female==`s', vce(cluster country)
quietly margins, dydx($KEY)
matrix T=r(table)
post `HP' (`s') ("`o'") (T[1,1]) (T[2,1]) (T[5,1]) (T[6,1]) (r(N))
}
}
postclose `HP'
* tempo: grupo 0 = todos, 1-7 = regiones, 8 = Chile
tempname HT
postfile `HT' byte group byte female str8 outcome int agegrp double(b se ll ul) using "resultados/tempo_regiones.dta", replace
forvalues g=0/8 {
local gif ""
if inrange(`g',1,7) local gif "& region==`g'"
if `g'==8 local gif "& chile"
local fe=cond(`g'==8,"i.wave","i.cw")
local vce=cond(`g'==8,"vce(robust)","vce(cluster country)")
forvalues s=0/1 {
foreach o in parent nchild {
local mod=cond("`o'"=="parent","logit","poisson")
capture quietly `mod' `o' c.$KEY##i.agegrp c.age##c.age `fe' i.educ3 [pweight=wt] if insample & female==`s' `gif', `vce'
if _rc continue
di as text ">>> Tempo, grupo `g', `o', female = `s'"
capture noisily testparm c.$KEY#i.agegrp
capture quietly margins, dydx($KEY) over(agegrp)
if _rc continue
matrix T=r(table)
forvalues j=1/`=colsof(T)' {
post `HT' (`g') (`s') ("`o'") (`j') (T[1,`j']) (T[2,`j']) (T[5,`j']) (T[6,`j'])
}
}
}
}
postclose `HT'

**# [8] META-ANALISIS DE LOS AME POR PAIS Y META-REGRESION
cargar ame_paises
drop if missing(se) | se==0
tempname HM
postfile `HM' str3 wgt byte model str8 outcome byte female byte group double(b se ll ul tau2 i2) int k using "resultados/meta.dta", replace
est clear
foreach W of global PESOS {
forvalues m=1/3 {
foreach o in parent nchild {
forvalues s=0/1 {
preserve
keep if wgt=="`W'" & model==`m' & outcome=="`o'" & female==`s'
quietly meta set b se, studylabel(cname)
forvalues g=0/7 {
local gif=cond(`g'==0,"","if region==`g'")
capture quietly meta summarize `gif', random(reml)
if !_rc post `HM' ("`W'") (`m') ("`o'") (`s') (`g') (r(theta)) (r(se)) (r(ci_lb)) (r(ci_ub)) (r(tau2)) (r(I2)) (r(N))
}
if "`W'"=="w" & `m'==2 {
di as text _n ">>> Meta-regresión, `o', female = `s'"
capture noisily meta regress pm_mean, random(reml)
if !_rc est store MR1_`o'_`s'
capture noisily meta regress cf4059, random(reml)
if !_rc est store MR2_`o'_`s'
capture noisily meta regress pm_mean cf4059 edhigh, random(reml)
if !_rc est store MR3_`o'_`s'
}
restore
}
}
}
}
postclose `HM'
foreach o in parent nchild {
local lab=cond("`o'"=="parent","having children","the number of children")
local ap=cond("`o'"=="parent","replace","append")
capture noisily esttab MR1_`o'_0 MR2_`o'_0 MR3_`o'_0 MR1_`o'_1 MR2_`o'_1 MR3_`o'_1 using "tablas/T3_metaregression.rtf", `ap' b(4) se(4) star(* 0.05 ** 0.01 *** 0.001) nonotes nogaps mgroups("Men" "Women", pattern(1 0 0 1 0 0)) nomtitles label coeflabels(_cons "Constant") stats(N tau2 R2, fmt(%9.0f 5 1) labels("Countries" "Residual tau2" "R2 (%)")) title("Table 3. Meta-regression of the country AME of postmaterialism on `lab' (M2, weighted)") addnotes("Random-effects meta-regression (REML). Dependent variable: country-level average marginal effect of a 1 SD increase in postmaterialism." "Country characteristics computed from the WVS analytic sample. Standard errors in parentheses. * p<0.05, ** p<0.01, *** p<0.001.")
}

**# [9] TABLAS Y FIGURAS
* Tabla 2: promedio entre países, regiones, modelo conjunto y Chile (M2, ponderado)
use "resultados/meta.dta", clear
keep if wgt=="w" & model==2
keep outcome female group b se k
tempfile mt
save `mt'
use "resultados/pooled_fe.dta", clear
gen byte group=99
keep outcome female group b se
append using `mt'
save `mt', replace
cargar ame_paises
keep if chile & wgt=="w" & model==2
gen byte group=98
gen int k=1
keep outcome female group b se k
append using `mt'
gen double pz=2*normal(-abs(b/se))
gen str24 cell=string(b,"%6.3f")+cond(pz<0.001,"***",cond(pz<0.01,"**",cond(pz<0.05,"*","")))+" ("+string(se,"%5.3f")+")"
gen str12 col=outcome+"_"+string(female)
keep group col cell k
reshape wide cell k, i(group) j(col) string
label define grp 0 "All countries (random effects)" 1 "Latin America and the Caribbean" 2 "Western Europe and English-speaking" 3 "Post-communist Europe and Central Asia" 4 "East Asia" 5 "South and Southeast Asia" 6 "Middle East and North Africa" 7 "Sub-Saharan Africa" 98 "Chile" 99 "All countries (pooled, country-wave FE)"
label values group grp
decode group, gen(Group)
gen byte ord=cond(group==98,0,cond(group==0,1,cond(group==99,2,group+2)))
sort ord
gen str4 Countries=string(kparent_1)
rename (cellparent_0 cellparent_1 cellnchild_0 cellnchild_1) (Has_children_men Has_children_women N_children_men N_children_women)
tempfile t2
save `t2'
cargar ame_paises
keep if wgt=="w" & model==2
local nota
foreach o in parent nchild {
forvalues s=0/1 {
local sx=cond(`s'==0,"men","women")
quietly summarize b if chile & outcome=="`o'" & female==`s'
local bc=r(mean)
quietly count if outcome=="`o'" & female==`s' & b<`bc'
local lo=r(N)+1
quietly count if outcome=="`o'" & female==`s'
local K=r(N)
quietly count if outcome=="`o'" & female==`s' & p<0.05 & b<0
local neg=r(N)
quietly count if outcome=="`o'" & female==`s' & p<0.05 & b>0
local pos=r(N)
local nota "`nota' `o', `sx': Chile ranks `lo' of `K' (lowest = 1); `neg' countries significantly negative, `pos' significantly positive."
}
}
use `t2', clear
putdocx clear
putdocx begin
putdocx paragraph
putdocx text ("Table 2. Average marginal effect of postmaterialism (1 SD), M2: Chile, world average and regions (weighted)")
putdocx table t2=data(Group Countries Has_children_men Has_children_women N_children_men N_children_women), varnames
putdocx paragraph
putdocx text ("Country-by-country logit (has children) and Poisson (number of children) models with age, age squared, wave fixed effects and education; averages across countries by random-effects meta-analysis (REML). Pooled: one model per sex with country-wave fixed effects, standard errors clustered by country. Standard errors in parentheses. * p<0.05, ** p<0.01, *** p<0.001. Countries: number of countries (women).")
putdocx paragraph
putdocx text ("`nota'")
putdocx save "tablas/T2_meta_summary.docx", replace

* Tabla A1: AME por país (M2, ponderado)
cargar ame_paises
keep if wgt=="w" & model==2
gen double pz=p
gen str24 cell=string(b,"%6.3f")+cond(pz<0.001,"***",cond(pz<0.01,"**",cond(pz<0.05,"*","")))+" ("+string(se,"%5.3f")+")"
gen str12 col=outcome+"_"+string(female)
keep country cname region col cell
reshape wide cell, i(country) j(col) string
decode region, gen(Region)
sort region cname
rename (cname cellparent_0 cellparent_1 cellnchild_0 cellnchild_1) (Country Has_children_men Has_children_women N_children_men N_children_women)
putdocx clear
putdocx begin
putdocx paragraph
putdocx text ("Table A1. Average marginal effect of postmaterialism (1 SD) by country, M2 (weighted)")
putdocx table a1=data(Country Region Has_children_men Has_children_women N_children_men N_children_women), varnames
putdocx paragraph
putdocx text ("Logit (has children) and Poisson (number of children) with age, age squared, wave fixed effects and education. Robust standard errors in parentheses. * p<0.05, ** p<0.01, *** p<0.001. M1, M3 and unweighted estimates in resultados/ame_paises.dta.")
putdocx save "tablas/A1_country_ame.docx", replace

* Tabla A2: KHB por país, cambio porcentual (ponderado)
cargar khb_paises
keep if wgt=="w"
foreach v in red full diff {
gen double z`v'=2*normal(-abs(b`v'/se`v'))
gen str16 s`v'=string(100*(exp(b`v')-1),"%5.1f")+"%"+cond(z`v'<0.001,"***",cond(z`v'<0.01,"**",cond(z`v'<0.05,"*","")))
}
keep country cname region outcome female sred sfull sdiff
reshape wide sred sfull sdiff, i(country outcome) j(female)
decode region, gen(Region)
sort outcome region cname
rename (cname sred0 sfull0 sdiff0 sred1 sfull1 sdiff1) (Country Men_total Men_net Men_via_educ Women_total Women_net Women_via_educ)
putdocx clear
putdocx begin
putdocx paragraph
putdocx text ("Table A2. Contribution of education to the association between postmaterialism and fertility, by country: KHB decomposition M1 to M2 (weighted)")
foreach o in parent nchild {
local to=cond("`o'"=="parent","Has children (logit, % change in odds)","Number of children (Poisson, % change)")
putdocx paragraph
putdocx text ("`to'")
putdocx table a2`o'=data(Country Region Men_total Men_net Men_via_educ Women_total Women_net Women_via_educ) if outcome=="`o'", varnames
}
putdocx paragraph
putdocx text ("Percentage change per 1 SD of postmaterialism. Total: M1 (age, age squared, wave) rescaled with KHB. Net: M2 (M1 + education). Via education: the difference. * p<0.05, ** p<0.01, *** p<0.001.")
putdocx save "tablas/A2_country_khb_education.docx", replace

* Figura 1: forest por país (M2, ponderado), línea punteada = promedio de efectos aleatorios
foreach o in parent nchild {
forvalues s=0/1 {
use "resultados/meta.dta", clear
quietly summarize b if wgt=="w" & model==2 & outcome=="`o'" & female==`s' & group==0
local th=r(mean)
cargar ame_paises
keep if wgt=="w" & model==2 & outcome=="`o'" & female==`s'
gen double ll=b-1.96*se
gen double ul=b+1.96*se
local sx=cond(`s'==0,"men","women")
local xt=cond("`o'"=="parent","AME of postmaterialism (1 SD) on Pr(has children)","AME of postmaterialism (1 SD) on number of children")
forest "figuras/F1_forest_`o'_`sx'.png" "`xt'" `th'
}
}

* Figura 2: AME por país según características del país
foreach o in parent nchild {
foreach x in pm_mean cf4059 {
cargar ame_paises
keep if wgt=="w" & model==2 & outcome=="`o'"
gen str5 lab=cond(chile,"Chile","")
gen double winv=1/se^2
local xt: variable label `x'
local yt=cond("`o'"=="parent","AME on Pr(has children)","AME on number of children")
twoway (scatter b `x' if !lat & !chile, mcolor("$C_OTR") msymbol(O) msize(small)) (scatter b `x' if lat & !chile, mcolor("$C_LAT") msymbol(O) msize(small)) (scatter b `x' if chile, mcolor("$C_CHL") msymbol(D) msize(medium) mlabel(lab) mlabcolor("$C_CHL") mlabposition(3)) (lfit b `x' [aw=winv], lcolor(gs6)), by(female, note("") graphregion(color(white)) legend(position(6))) yline(0, lcolor(gs10) lpattern(dash)) ylabel(, labsize(small) angle(0) grid glcolor(gs14)) xlabel(, labsize(small)) xtitle("`xt'", size(small)) ytitle("`yt'", size(small)) legend(order(3 "Chile" 2 "Latin America" 1 "Other countries" 4 "Precision-weighted fit") rows(1) size(small) region(lcolor(white))) plotregion(color(white)) xsize(9) ysize(4.5)
graph export "figuras/F2_ame_vs_`x'_`o'.png", replace width(2000)
}
}

* Figura 3: vía educación por país (KHB, % de cambio), línea punteada = promedio de efectos aleatorios
foreach o in parent nchild {
forvalues s=0/1 {
cargar khb_paises
keep if wgt=="w" & outcome=="`o'" & female==`s' & sediff>0 & !missing(sediff)
quietly meta set bdiff sediff, studylabel(cname)
quietly meta summarize, random(reml)
local th=100*(exp(r(theta))-1)
gen double b=100*(exp(bdiff)-1)
gen double ll=100*(exp(bdiff-1.96*sediff)-1)
gen double ul=100*(exp(bdiff+1.96*sediff)-1)
local sx=cond(`s'==0,"men","women")
local xt=cond("`o'"=="parent","Path via education: % change in the odds of having children per 1 SD","Path via education: % change in the number of children per 1 SD")
forest "figuras/F3_khb_education_`o'_`sx'.png" "`xt'" `th'
}
}

* Figura 4: tempo, todos los países, América Latina, Occidente y Chile
foreach o in parent nchild {
use "resultados/tempo_regiones.dta", clear
keep if outcome=="`o'" & inlist(group,0,1,2,8)
label define female 0 "Men" 1 "Women", replace
label values female female
gen double x=agegrp+cond(group==0,-0.24,cond(group==1,-0.08,cond(group==2,0.08,0.24)))
local yt=cond("`o'"=="parent","AME on Pr(has children)","AME on number of children")
twoway (rcap ll ul x if group==0, lcolor(gs8)) (scatter b x if group==0, mcolor(gs8) msymbol(O) msize(small)) (rcap ll ul x if group==1, lcolor("$C_LAT")) (scatter b x if group==1, mcolor("$C_LAT") msymbol(O) msize(small)) (rcap ll ul x if group==2, lcolor("$C_WES")) (scatter b x if group==2, mcolor("$C_WES") msymbol(O) msize(small)) (rcap ll ul x if group==8, lcolor("$C_CHL")) (scatter b x if group==8, mcolor("$C_CHL") msymbol(D) msize(small)), by(female, note("") graphregion(color(white)) legend(position(6))) yline(0, lcolor(gs10) lpattern(dash)) xlabel(1 "18-24" 2 "25-29" 3 "30-34" 4 "35-39" 5 "40-49" 6 "50-59", labsize(small) noticks) ylabel(, labsize(small) angle(0) grid glcolor(gs14)) xtitle("Age group", size(small)) ytitle("`yt'", size(small)) legend(order(2 "All countries" 4 "Latin America" 6 "Western Europe and English-speaking" 8 "Chile") rows(1) size(small) region(lcolor(white))) plotregion(color(white)) xsize(9) ysize(4.5)
graph export "figuras/F4_tempo_regions_`o'.png", replace width(2000)
}

**# [10] CHILE FRENTE A PAISES SELECCIONADOS: PRUEBA DE LA DIFERENCIA
* modelo conjunto totalmente interactuado con país (equivale a modelos separados); diferencia de AME con Chile como base
* se puede correr solo, junto con [1] y [2]
use "resultados/comparado_analitica.dta", clear
keep if insample & inlist(country,152,$COMPARA)
fvset base 152 country
levelsof country if country!=152, local(otros)
tempname HD
postfile `HD' byte model str8 outcome byte female int country double(b se p pjoint) using "resultados/dif_chile.dta", replace
forvalues m=1/2 {
local xs=cond(`m'==1,"c.age c.age#c.age i.wave","c.age c.age#c.age i.wave i.educ3")
forvalues s=0/1 {
foreach o in parent nchild {
local mod=cond("`o'"=="parent","logit","poisson")
quietly `mod' `o' i.country##(c.$KEY `xs') [pweight=wt] if female==`s', vce(robust)
di as text _n ">>> Diferencia con Chile: M`m', `o', female = `s'"
margins r.country, dydx($KEY)
matrix T=r(table)
local pj=.
capture local pj=r(p)
capture matrix P=r(p)
if !_rc local pj=P[1,1]
local j=0
foreach c of local otros {
local ++j
post `HD' (`m') ("`o'") (`s') (`c') (T[1,`j']) (T[2,`j']) (T[4,`j']) (`pj')
}
}
}
}
postclose `HD'
* Tabla 4
use "resultados/dif_chile.dta", clear
merge m:1 country using "resultados/paises_nivel2.dta", nogen keep(match) keepusing(cname)
gen str24 cell=string(b,"%6.3f")+cond(p<0.001,"***",cond(p<0.01,"**",cond(p<0.05,"*","")))+" ("+string(se,"%5.3f")+")"
gen str40 Comparison=cname+" minus Chile"
gen str12 col=outcome+"_"+string(female)
preserve
keep model col pjoint
duplicates drop
gen str24 cell="p = "+string(pjoint,"%5.3f")
gen str40 Comparison="Joint test (all equal to Chile)"
gen int country=9999
tempfile jt
save `jt'
restore
append using `jt'
keep model country Comparison col cell
reshape wide cell, i(model country) j(col) string
gen str3 Model="M"+string(model)
sort model country
rename (cellparent_0 cellparent_1 cellnchild_0 cellnchild_1) (Has_children_men Has_children_women N_children_men N_children_women)
putdocx clear
putdocx begin
putdocx paragraph
putdocx text ("Table 4. Difference in the average marginal effect of postmaterialism (1 SD) between selected countries and Chile (weighted)")
putdocx table t4=data(Model Comparison Has_children_men Has_children_women N_children_men N_children_women), varnames
putdocx paragraph
putdocx text ("Pooled model of the compared countries, fully interacted with country; Chile is the reference. M1: age, age squared and wave fixed effects. M2: M1 + education. Logit for has children, Poisson for number of children. Robust standard errors in parentheses. * p<0.05, ** p<0.01, *** p<0.001.")
putdocx save "tablas/T4_difference_chile.docx", replace

capture log close comp
