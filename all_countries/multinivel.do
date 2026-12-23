* MULTINIVEL.DO
* Efecto individual y contextual del posmaterialismo sobre tener hijos y número de hijos (Fairbrother, 2014)
* Personas en país-ola en país. El posmaterialismo del país se divide en su promedio entre olas (diferencias entre países) y el desvío de cada ola (cambio dentro del país).
* Estima lineales (minutos) y logit y Poisson (horas); con lo guardado arma las salidas principales (logit y Poisson) y, aparte, la robustez con los lineales. Usa resultados/comparado_analitica.dta (bloque [3] de analisis_comparado.do). Salidas en inglés. Solo revisar el bloque [1].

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
* 1: corre los lineales multinivel (minutos) / los logit y Poisson multinivel (horas)
global LINEAL 0
global NOLINEAL 0
* 1: salidas principales con lo guardado: nivel de posmaterialismo por región (T4 y F0), logit y Poisson (T5, F5, T7 y TA) e ICC de los lineales (T6); segundos
global PRINCIPALES 1
* 1: robustez con los lineales, aparte, con lo guardado (tablas/R_multilevel_linear.docx y figuras/R_multilevel_linear.png; segundos)
global ROBUSTEZ 1
* uw: sin ponderar; w: ponderador de persona, con errores robustos por país. "uw w" corre ambos
global PESOS uw
* integración del logit (INTM) y del Poisson (INTP): mvaghermite (el de Stata por defecto) o laplace (mucho más rápido; con cientos de casos por país-ola da casi lo mismo). El Poisson con mvaghermite no converge
global INTM mvaghermite
global INTP laplace
* máximo de iteraciones de logit y Poisson (si no converge queda conv=0 en resultados/multinivel.dta)
global ITER 100
* 1: si ya está el .ster de un logit o Poisson convergido en resultados/ml, lo carga en vez de estimarlo de nuevo
global REUSAR 1
* opciones extra del Poisson (difficult: otro paso cuando aparece "not concave" una y otra vez)
global OPTP difficult
* 1: agrega pendiente aleatoria del posmaterialismo individual por país
global PENDIENTE 0
global C_IND "120 120 120"
global C_CTX "42 120 214"
global C_CHG "235 104 52"

**# [2] CARPETAS, LOG Y PROGRAMAS
cd "$ROOT"
foreach d in tablas figuras resultados resultados/ml logs {
capture mkdir "`d'"
}
capture log close _all
log using "logs/multinivel.log", replace text name(ml)

* promedio ponderado dentro de cada país-ola
capture program drop cwmean
program define cwmean
args v out
tempvar a b sa sb
quietly gen double `a'=`v'*wt
quietly gen double `b'=wt if !missing(`v')
quietly bysort cw: egen double `sa'=total(`a')
quietly bysort cw: egen double `sb'=total(`b')
quietly gen double `out'=`sa'/`sb'
end

* guarda N, varianzas por nivel y, desde ML1, el efecto individual, los contextuales y sus sumas (AME en logit y Poisson)
capture program drop postml
program define postml
args h w o s m lin
local cv=e(converged)
local N=e(N)
matrix G=e(N_g)
local nc=G[1,1]
local ncw=G[1,2]
local pre `"("`w'") ("`o'") (`s') (`m')"'
local suf "(`cv') (`N') (`nc') (`ncw')"
post `h' `pre' ("n") (.) (.) (.) (.) `suf'
if `lin' {
local kc=cond($PENDIENTE & `m'>0,2,1)
capture post `h' `pre' ("var_c") (exp(2*_b[lns1_1_`kc':_cons])) (.) (.) (.) `suf'
capture post `h' `pre' ("var_cw") (exp(2*_b[lns2_1_1:_cons])) (.) (.) (.) `suf'
capture post `h' `pre' ("var_e") (exp(2*_b[lnsig_e:_cons])) (.) (.) (.) `suf'
}
else {
capture post `h' `pre' ("var_c") (_b[/var(_cons[country])]) (_se[/var(_cons[country])]) (.) (.) `suf'
capture post `h' `pre' ("var_cw") (_b[/var(_cons[country>cw])]) (_se[/var(_cons[country>cw])]) (.) (.) `suf'
}
if `m'==0 exit
local i=0
foreach t in postmat_z pm_c pm_d {
local ++i
local b`i'=_b[`t']
local s`i'=_se[`t']
}
quietly lincom postmat_z+pm_c
local b4=r(estimate)
local s4=r(se)
quietly lincom postmat_z+pm_d
local b5=r(estimate)
local s5=r(se)
forvalues i=1/5 {
local a`i'=cond(`lin',`b`i'',.)
local as`i'=cond(`lin',`s`i'',.)
}
if !`lin' {
capture quietly margins, dydx(postmat_z pm_c pm_d) predict(mu conditional(fixedonly)) post
if _rc capture quietly margins, dydx(postmat_z pm_c pm_d) predict(mu fixedonly) post
if !_rc {
local i=0
foreach t in postmat_z pm_c pm_d {
local ++i
local a`i'=_b[`t']
local as`i'=_se[`t']
}
quietly lincom postmat_z+pm_c
local a4=r(estimate)
local as4=r(se)
quietly lincom postmat_z+pm_d
local a5=r(estimate)
local as5=r(se)
}
}
local i=0
foreach t in ind ctx chg tot_c tot_d {
local ++i
post `h' `pre' ("`t'") (`b`i'') (`s`i'') (`a`i'') (`as`i'') `suf'
}
end

* tabla y figura de efectos en el documento abierto: f resultados, W ponderador, fig png, tit título, met descripción del modelo, tn nombre de la tabla
capture program drop tabml
program define tabml
args f W fig tit met tn
local wl=cond("`W'"=="w","Weighted","Unweighted")
use "`f'", clear
keep if wgt=="`W'"
quietly summarize nc
local NC=r(max)
quietly summarize ncw
local NCW=r(max)
keep if inlist(term,"ind","ctx","chg","var_c","var_cw","var_e","n")
gen byte vr=inlist(term,"var_c","var_cw","var_e")
gen double v=a
gen double e=ase
replace v=v*100 if outcome=="parent"
replace e=e*100 if outcome=="parent"
gen double pz=2*normal(-abs(v/e))
gen str3 st=cond(pz<0.001,"***",cond(pz<0.01,"**",cond(pz<0.05,"*","")))
gen str24 cell=""
replace cell=string(v,"%6.2f")+st+" ("+string(e,"%5.2f")+")" if outcome=="parent"
replace cell=string(v,"%6.3f")+st+" ("+string(e,"%5.3f")+")" if outcome=="nchild"
replace cell=string(b,"%6.3f") if vr
replace cell=string(N,"%9.0fc")+cond(conv==1,""," (not converged)") if term=="n"
gen str12 col=outcome+"_"+string(female)
keep model term col cell
reshape wide cell, i(model term) j(col) string
foreach c in parent_0 parent_1 nchild_0 nchild_1 {
capture confirm variable cell`c'
if _rc gen str24 cell`c'=""
}
gen byte ord=cond(term=="ind",1,cond(term=="ctx",2,cond(term=="chg",3,cond(term=="var_c",4,cond(term=="var_cw",5,cond(term=="var_e",6,7))))))
sort model ord
gen str4 Model="ML"+string(model)
gen str60 Term=cond(ord==1,"Individual postmaterialism",cond(ord==2,"Country postmaterialism: between countries",cond(ord==3,"Country postmaterialism: change within country",cond(ord==4,"Variance: country",cond(ord==5,"Variance: country-wave",cond(ord==6,"Variance: individual","N"))))))
rename (cellparent_0 cellparent_1 cellnchild_0 cellnchild_1) (Has_children_men Has_children_women N_children_men N_children_women)
putdocx paragraph
putdocx text ("`tit'")
putdocx table `tn'=data(Model Term Has_children_men Has_children_women N_children_men N_children_women), varnames
putdocx paragraph
putdocx text ("Individuals in country-waves in countries (`NC' countries, `NCW' country-waves), random intercepts for country and country-wave (Fairbrother 2014). `met' Country postmaterialism is the mean across the country's waves (between countries) and each wave's deviation from that mean (change within country), in SD of the individual index; across countries, the SD of the country mean is $SDC and that of the wave deviation $SDD. Country coefficients are contextual effects, net of individual postmaterialism. ML0: no covariates. ML1: age, age squared and wave fixed effects. ML2: ML1 + education and the country's share with high education (mean and deviation). ML3: ML2 + partnership status, employment, living with parents and subjective income. `wl'. Standard errors in parentheses. * p<0.05, ** p<0.01, *** p<0.001.")
use "`f'", clear
keep if wgt=="`W'" & inlist(term,"ind","ctx","chg") & model>=1
label define sx 0 "Men" 1 "Women", replace
label values female sx
replace a=a*100 if outcome=="parent"
replace ase=ase*100 if outcome=="parent"
gen double ll=a-1.96*ase
gen double ul=a+1.96*ase
gen byte tt=cond(term=="ind",1,cond(term=="ctx",2,3))
gen double y=(model-1)*4+tt
foreach o in parent nchild {
local xt=cond("`o'"=="parent","Percentage points","Number of children")
local ot=cond("`o'"=="parent","Has children","Number of children")
twoway (rcap ll ul y if tt==1 & outcome=="`o'", horizontal lcolor("$C_IND")) (scatter y a if tt==1 & outcome=="`o'", mcolor("$C_IND") msymbol(O)) (rcap ll ul y if tt==2 & outcome=="`o'", horizontal lcolor("$C_CTX")) (scatter y a if tt==2 & outcome=="`o'", mcolor("$C_CTX") msymbol(D)) (rcap ll ul y if tt==3 & outcome=="`o'", horizontal lcolor("$C_CHG")) (scatter y a if tt==3 & outcome=="`o'", mcolor("$C_CHG") msymbol(S)), by(female, note("") title("`ot'", size(medium)) graphregion(color(white)) legend(position(6))) xline(0, lcolor(gs10) lpattern(dash)) ylabel(2 "ML1" 6 "ML2" 10 "ML3", angle(0) noticks nogrid) yscale(reverse) xlabel(, labsize(small) grid glcolor(gs14)) ytitle("") xtitle("`xt'", size(small)) legend(order(2 "Individual" 4 "Between countries" 6 "Change within country") rows(1) size(small) region(lcolor(white))) plotregion(color(white)) name(g_`o', replace)
}
graph combine g_parent g_nchild, cols(1) graphregion(color(white)) xsize(8) ysize(9)
graph export "`fig'", replace width(2000)
end

* ICC por nivel de los lineales en el documento abierto
capture program drop icctab
program define icctab
args W tit tn
local wl=cond("`W'"=="w","Weighted","Unweighted")
use "resultados/multinivel_lineal.dta", clear
keep if wgt=="`W'" & inlist(term,"var_c","var_cw","var_e")
keep outcome female model term b
reshape wide b, i(outcome female model) j(term) string
gen double tot=bvar_c+bvar_cw+bvar_e
gen double icc1=bvar_c/tot
gen double icc2=(bvar_c+bvar_cw)/tot
keep outcome female model icc1 icc2
reshape long icc, i(outcome female model) j(lev)
gen str8 cell=string(icc,"%5.3f")
gen str12 col=outcome+"_"+string(female)
keep model lev col cell
reshape wide cell, i(model lev) j(col) string
rename (cellparent_0 cellparent_1 cellnchild_0 cellnchild_1) (Has_children_men Has_children_women N_children_men N_children_women)
sort model lev
gen str4 Model="ML"+string(model)
gen str14 Level=cond(lev==1,"Country","Country-wave")
putdocx paragraph
putdocx text ("`tit'")
putdocx table `tn'=data(Model Level Has_children_men Has_children_women N_children_men N_children_women), varnames
putdocx paragraph
putdocx text ("From the three-level linear models. Country: share of the total variance between countries. Country-wave: share between countries and country-waves. ML0: no covariates; ML1 to ML3: residual, given the covariates of Table 5. `wl'.")
end

* prueba entre países = dentro del país (pm_c - pm_d) con los .ster de todos los modelos; guarda resultados/multinivel_dif.dta
capture program drop difcalc
program define difcalc
tempname HD
tempfile dif
postfile `HD' str3 wgt str3 met str8 outcome byte female byte model double(bc sc bd sd d se) using `dif'
foreach W of global PESOS {
foreach met in lin nl {
foreach o in parent nchild {
forvalues s=0/1 {
forvalues m=1/3 {
local f=cond("`met'"=="lin","resultados/ml/lin_`o'_`s'_`W'_`m'","resultados/ml/`o'_`s'_`W'_`m'")
capture confirm file "`f'.ster"
if _rc continue
estimates use "`f'"
if e(converged)!=1 continue
local k=cond("`met'"=="lin" & "`o'"=="parent",100,1)
quietly lincom pm_c-pm_d
post `HD' ("`W'") ("`met'") ("`o'") (`s') (`m') (`k'*_b[pm_c]) (`k'*_se[pm_c]) (`k'*_b[pm_d]) (`k'*_se[pm_d]) (`k'*r(estimate)) (`k'*r(se))
}
}
}
}
}
postclose `HD'
use `dif', clear
gen double z=d/se
gen double p=2*normal(-abs(z))
save "resultados/multinivel_dif.dta", replace
di as text _n ">>> Entre países (bc), dentro del país (bd) y diferencia (d)"
list met outcome female model bc sc bd sd d se p, sepby(met outcome) noobs
end

* tabla de la prueba en el documento abierto: met lin o nl
capture program drop difml
program define difml
args W met tit tn
local wl=cond("`W'"=="w","Weighted","Unweighted")
use "resultados/multinivel_dif.dta", clear
keep if wgt=="`W'" & met=="`met'"
foreach v in bc bd d {
local e=cond("`v'"=="bc","sc",cond("`v'"=="bd","sd","se"))
gen double p`v'=2*normal(-abs(`v'/`e'))
gen str3 g`v'=cond(p`v'<0.001,"***",cond(p`v'<0.01,"**",cond(p`v'<0.05,"*","")))
gen str24 c`v'=cond(met=="lin" & outcome=="parent",string(`v',"%6.2f")+g`v'+" ("+string(`e',"%5.2f")+")",string(`v',"%6.3f")+g`v'+" ("+string(`e',"%5.3f")+")")
}
gen str20 Outcome=cond(outcome=="parent","Has children","Number of children")
gen str6 Sex=cond(female,"Women","Men")
gen str4 Model="ML"+string(model)
gsort -outcome female model
gen byte fo=outcome!=outcome[_n-1]
gen byte fs=fo | female!=female[_n-1]
replace Outcome="" if !fo
replace Sex="" if !fs
rename (cbc cbd cd) (Between_countries Within_country Difference)
putdocx paragraph
putdocx text ("`tit'")
putdocx table `tn'=data(Outcome Sex Model Between_countries Within_country Difference), varnames
putdocx paragraph
local u=cond("`met'"=="lin","Linear models: percentage points (has children) and children (number of children). Models of Table R1.","Logit (has children) and Poisson (number of children): log-odds and log scale. Models of Table 5.")
putdocx text ("Between countries: coefficient of the country mean across waves. Within country: coefficient of the country-wave deviation from that mean. Difference: between minus within, Wald test of equality. Both are contextual coefficients, net of individual postmaterialism. `u' `wl'. Standard errors in parentheses. * p<0.05, ** p<0.01, *** p<0.001.")
end

* tablas de regresión completas en el documento abierto: met lin o nl, base datos con las etiquetas, l1 y l2 números de tabla
capture program drop fullml
program define fullml
args W met base l1 l2
use "`base'", clear
local st "postmat_z pm_c pm_d age age10 wave educ3 ed_c ed_d union employed livpar income _cons"
local L_postmat_z "Postmaterialism, individual"
local L_pm_c "Postmaterialism, country mean (between countries)"
local L_pm_d "Postmaterialism, country-wave deviation (within country)"
local L_age "Age (years)"
local L_age10 "Age (decades, centered at 40)"
local L_wave "Wave"
local L_educ3 "Education"
local L_ed_c "High education, country mean (10 pp)"
local L_ed_d "High education, country-wave deviation (10 pp)"
local L_union "Partnership"
local L_employed "Employed"
local L_livpar "Lives with parents"
local L_income "Subjective income"
local L__cons "Constant"
tempname HC
tempfile comp
postfile `HC' str8 outcome byte female byte model int ord str80 lab double(b se) byte est using `comp'
foreach o in parent nchild {
forvalues s=0/1 {
forvalues m=0/3 {
local f=cond("`met'"=="lin","resultados/ml/lin_`o'_`s'_`W'_`m'","resultados/ml/`o'_`s'_`W'_`m'")
capture confirm file "`f'.ster"
if _rc continue
estimates use "`f'"
local pre `"("`o'") (`s') (`m')"'
matrix B=e(b)
matrix V=e(V)
local nm: colfullnames B
local j=0
foreach t of local nm {
local ++j
local b=B[1,`j']
local se=sqrt(V[`j',`j'])
local eq=substr("`t'",1,strpos("`t'",":")-1)
local v=substr("`t'",strpos("`t'",":")+1,.)
if inlist("`eq'","lns1_1_1","lns2_1_1","lnsig_e") {
local k=cond("`eq'"=="lns1_1_1",1,cond("`eq'"=="lns2_1_1",2,3))
local lab: word `k' of "Variance: country" "Variance: country-wave" "Variance: individual"
post `HC' `pre' (9000+`k') ("`lab'") (exp(2*`b')) (2*exp(2*`b')*`se') (1)
continue
}
if strpos("`v'","var(_cons[country>cw])") {
post `HC' `pre' (9002) ("Variance: country-wave") (`b') (`se') (1)
continue
}
if strpos("`v'","var(_cons[country])") {
post `HC' `pre' (9001) ("Variance: country") (`b') (`se') (1)
continue
}
if regexm("`v'","^[0-9]*[bo]n?\.") continue
if strpos("`v'","#") {
local s1=substr("`v'",3,strpos("`v'","#")-3)
local q: list posof "`s1'" in st
local lab "`L_`s1'' squared"
local ord=`q'*100+50
}
else if regexm("`v'","^([0-9]+)\.(.+)$") {
local lev=regexs(1)
local s1=regexs(2)
local q: list posof "`s1'" in st
local vl: label (`s1') `lev'
local lab=cond(inlist("`s1'","employed","livpar"),"`L_`s1''","`L_`s1'': `vl'")
local ord=`q'*100+`lev'
}
else {
local q: list posof "`v'" in st
local lab "`L_`v''"
local ord=`q'*100
}
post `HC' `pre' (`ord') ("`lab'") (`b') (`se') (0)
}
matrix G=e(N_g)
post `HC' `pre' (9500) ("Log likelihood") (e(ll)) (.) (2)
post `HC' `pre' (9501) ("N") (e(N)) (.) (2)
post `HC' `pre' (9502) ("Countries") (G[1,1]) (.) (2)
post `HC' `pre' (9503) ("Country-waves") (G[1,2]) (.) (2)
}
}
}
postclose `HC'
use `comp', clear
gen double p=2*normal(-abs(b/se))
gen str3 sg=cond(est==0 & p<0.001,"***",cond(est==0 & p<0.01,"**",cond(est==0 & p<0.05,"*","")))
gen str20 c1=cond(abs(b)<0.001,string(b,"%9.5f"),cond(abs(b)<0.01,string(b,"%9.4f"),string(b,"%9.3f")))+sg
gen str20 c2="("+cond(se<0.001,string(se,"%9.5f"),cond(se<0.01,string(se,"%9.4f"),string(se,"%9.3f")))+")"
replace c1=string(b,"%12.1fc") if ord==9500
replace c1=string(b,"%12.0fc") if ord>9500
gen byte r=1
expand 2 if est<2, gen(dup)
replace r=2 if dup
gen str20 cell=cond(r==1,c1,c2)
replace lab="" if r==2
gen str4 col=string(female)+string(model)
keep outcome ord r lab col cell
reshape wide cell, i(outcome ord r lab) j(col) string
foreach c in 00 01 02 03 10 11 12 13 {
capture confirm variable cell`c'
if _rc gen str20 cell`c'=""
}
sort outcome ord r
rename (lab cell00 cell01 cell02 cell03 cell10 cell11 cell12 cell13) (Term Men_ML0 Men_ML1 Men_ML2 Men_ML3 Women_ML0 Women_ML1 Women_ML2 Women_ML3)
local wl=cond("`W'"=="w","Weighted","Unweighted")
local n=0
foreach o in parent nchild {
local ++n
local ln: word `n' of `l1' `l2'
if "`met'"=="lin" local tt: word `n' of "Has children: three-level linear probability model" "Number of children: three-level linear model"
else local tt: word `n' of "Has children: three-level logit" "Number of children: three-level Poisson"
if `n'>1 putdocx pagebreak
putdocx paragraph
putdocx text ("Table `ln'. `tt'")
putdocx table f`ln'=data(Term Men_ML0 Men_ML1 Men_ML2 Men_ML3 Women_ML0 Women_ML1 Women_ML2 Women_ML3) if outcome=="`o'", varnames
}
putdocx paragraph
if "`met'"=="lin" local u "Linear models estimated by REML (restricted log likelihood): has children in probability, number of children in children. Age in years. Variances of the random intercepts and individual variance."
else local u "Logit: log-odds, mvaghermite integration, age in years. Poisson: log of the expected number of children, Laplace integration, age in decades centered at 40 (same model as with age in years). Variances of the random intercepts on the log-odds and log scale."
putdocx text ("Individuals in country-waves in countries, random intercepts for country and country-wave. Coefficients with standard errors in parentheses. `u' Reference categories: first wave, low education, married, not employed, not living with parents. `wl'. * p<0.05, ** p<0.01, *** p<0.001.")
end

**# [3] DATOS: POSMATERIALISMO Y EDUCACION DEL PAIS
use "resultados/comparado_analitica.dta", clear
* misma escala que postmat_z (z sobre la muestra analítica), extendida a todos los de 18 a 59 con el índice
quietly summarize postmat12 if insample
gen double pz=(postmat12-r(mean))/r(sd)
gen byte edh=educ3==3 if !missing(educ3)
cwmean pz pm_cw
cwmean edh ed_cw
replace ed_cw=ed_cw*10
* promedio del país: cada país-ola de la muestra cuenta una vez
bysort cw: egen byte cwin=max(insample)
egen byte tcw=tag(cw) if cwin==1
foreach v in pm ed {
bysort country: egen double `v'_c=mean(cond(tcw==1,`v'_cw,.))
gen double `v'_d=`v'_cw-`v'_c
}
label var pm_c "Postmaterialism, country mean (individual SD)"
label var pm_d "Postmaterialism, country-wave deviation (individual SD)"
label var ed_c "High education, country mean (10 pp)"
label var ed_d "High education, country-wave deviation (10 pp)"

di as text _n ">>> Países, país-olas y países con dos o más olas"
egen byte tc=tag(country) if cwin==1
bysort country: egen int nw=total(tcw==1)
count if tc==1
count if tcw==1
count if tc==1 & nw>1
di as text _n ">>> Posmaterialismo y educación del país (DE individuales y decenas de puntos)"
summarize pm_c ed_c if tc==1
summarize pm_d ed_d if tcw==1 & nw>1
correlate pm_c ed_c if tc==1
correlate pm_d ed_d if tcw==1 & nw>1
quietly summarize pm_c if tc==1
global SDC: di %4.2f r(sd)
quietly summarize pm_d if tcw==1 & nw>1
global SDD: di %4.2f r(sd)

* edad en decenas centrada en 40 (mismo modelo que con la edad en años, mejor escala para el Poisson)
gen age10=(age-40)/10
keep if insample
keep country cw wave wt female age age10 parent nchild postmat_z pm_c pm_d ed_c ed_d educ3 union employed livpar income
compress
tempfile base
save `base'

global L0 ""
global L1 "c.postmat_z c.pm_c c.pm_d c.age10##c.age10 i.wave"
global L2 "$L1 i.educ3 c.ed_c c.ed_d"
global L3 "$L2 i.union i.employed i.livpar c.income"
local W1: word 1 of $PESOS

**# [4] LINEALES MULTINIVEL, PARA ROBUSTEZ (ML0 VACIO; ML1 A ML3 COMO M1 A M3, MAS EL POSMATERIALISMO Y EN ML2 LA EDUCACION DEL PAIS)
* coeficiente de pm_c y pm_d = efecto contextual (neto del individual); tot_c y tot_d = individual + contextual
if $LINEAL {
tempname HL
postfile `HL' str3 wgt str8 outcome byte female byte model str8 term double(b se a ase) byte conv long N int(nc ncw) using "resultados/multinivel_lineal.dta", replace
foreach W of global PESOS {
local wexp=cond("`W'"=="w","[pweight=wt]","")
local est=cond("`W'"=="w","mle","reml")
foreach o in parent nchild {
forvalues s=0/1 {
forvalues m=0/3 {
di as text _n ">>> Lineal: `o', female=`s', `W', ML`m'"
local sl=cond($PENDIENTE & `m'>0," postmat_z, covariance(unstructured)","")
capture noisily mixed `o' ${L`m'} if female==`s' `wexp' || country:`sl' || cw:, `est'
if _rc==1 exit 1
if _rc {
di as error "ML`m' lineal no corrió (`o', female=`s', `W')"
continue
}
estimates save "resultados/ml/lin_`o'_`s'_`W'_`m'", replace
if `m'==0 estat icc
postml `HL' `W' `o' `s' `m' 1
}
}
}
}
postclose `HL'
use `base', clear
}

**# [5] LOGIT Y POISSON MULTINIVEL (MISMOS MODELOS; AME CON LOS EFECTOS ALEATORIOS EN CERO)
if $NOLINEAL {
* con REUSAR, los modelos convergidos que ya están en resultados/multinivel.dta no se vuelven a correr
tempfile nuevo viejo
local hechos
capture confirm file "resultados/multinivel.dta"
if $REUSAR & !_rc {
use "resultados/multinivel.dta", clear
quietly keep if conv==1
gen key=wgt+"_"+outcome+"_"+string(female)+"_"+string(model)
quietly levelsof key, local(hechos) clean
drop key
save `viejo'
use `base', clear
}
tempname H
postfile `H' str3 wgt str8 outcome byte female byte model str8 term double(b se a ase) byte conv long N int(nc ncw) using `nuevo'
foreach W of global PESOS {
local wexp=cond("`W'"=="w","[pweight=wt]","")
foreach o in parent nchild {
local cmd=cond("`o'"=="parent","melogit","mepoisson")
local im=cond("`o'"=="parent","$INTM","$INTP")
local op=cond("`o'"=="parent","","$OPTP")
forvalues s=0/1 {
forvalues m=0/3 {
di as text _n ">>> `cmd': `o', female=`s', `W', ML`m'"
local k `W'_`o'_`s'_`m'
if `: list k in hechos' {
di as text "Ya está en resultados/multinivel.dta"
continue
}
local sl=cond($PENDIENTE & `m'>0," postmat_z, covariance(unstructured)","")
local re=0
capture confirm file "resultados/ml/`o'_`s'_`W'_`m'.ster"
if $REUSAR & !_rc {
estimates use "resultados/ml/`o'_`s'_`W'_`m'"
local re=e(converged)==1
}
if `re' {
estimates esample: if female==`s', replace
estimates replay
}
else {
capture noisily `cmd' `o' ${L`m'} if female==`s' `wexp' || country:`sl' || cw:, intmethod(`im') iterate($ITER) `op'
if _rc==1 exit 1
if _rc {
di as error "ML`m' no corrió (`o', female=`s', `W')"
continue
}
estimates save "resultados/ml/`o'_`s'_`W'_`m'", replace
}
if `m'==0 & "`o'"=="parent" estat icc
postml `H' `W' `o' `s' `m' 0
}
}
}
}
postclose `H'
use `nuevo', clear
capture append using `viejo'
save "resultados/multinivel.dta", replace
use `base', clear
}

**# [6] SALIDAS PRINCIPALES: LOGIT Y POISSON (CON LO GUARDADO)
* prueba entre países = dentro del país con los .ster (para principales y robustez)
if $PRINCIPALES | $ROBUSTEZ difcalc
if $PRINCIPALES {
* nivel de posmaterialismo (índice 0-5) por región: cada país, promedio de sus olas; cambio entre la primera y la última ola
use "resultados/comparado_analitica.dta", clear
keep if insample
quietly summarize postmat12
local sdi: di %4.2f r(sd)
collapse (mean) pm=postmat12 [aw=wt], by(region country wave)
bysort country (wave): gen double ch=pm[_N]-pm[1] if _N>1
collapse (mean) pm ch, by(region country)
tempfile pc pr
save `pc'
collapse (mean) m=pm ch (min) mn=pm (max) mx=pm (count) n=pm nch=ch, by(region)
decode region, gen(Region)
drop region
save `pr'
use `pc', clear
collapse (mean) m=pm ch (min) mn=pm (max) mx=pm (count) n=pm nch=ch
gen Region="All countries"
append using `pr'
gen str3 Countries=string(n)
gen str5 Mean=string(m,"%4.2f")
gen str11 Range=string(mn,"%4.2f")+"-"+string(mx,"%4.2f")
gen str12 Change=string(ch,"%5.2f")+" ["+string(nch)+"]"
putdocx clear
putdocx begin
putdocx paragraph
putdocx text ("Table 4. Postmaterialism by region")
putdocx table t4=data(Region Countries Mean Range Change), varnames
putdocx paragraph
putdocx text ("12-item postmaterialism index (0-5), people aged 18-59 in the analytic sample (individual SD: `sdi'). Mean and range of the country means; each country is the mean of its weighted country-wave means. Change: last minus first wave, countries with two or more waves (number in brackets).")
putdocx save "tablas/T4_postmat_levels.docx", replace
* figura: posmaterialismo por año, una línea por región (promedio de los países encuestados en cada ola, en el año promedio de la ola)
use "resultados/comparado_analitica.dta", clear
keep if insample
collapse (mean) pm=postmat12 [aw=wt], by(region country wave year)
collapse (mean) pm year, by(region wave)
sort region year
local cols `" "42 120 214" "235 104 52" "46 160 90" "200 50 60" "140 90 180" "160 110 60" "230 170 30" "'
local syms "O D T S X Oh Dh"
quietly levelsof region, local(rr)
local g
local leg
local i=0
foreach r of local rr {
local ++i
local c: word `i' of `cols'
local m: word `i' of `syms'
local lb: label (region) `r'
local g `"`g' (connected pm year if region==`r', lcolor("`c'") mcolor("`c'") msymbol(`m') lwidth(medthick))"'
local leg `"`leg' `i' "`lb'""'
}
twoway `g', ylabel(1(.5)3, angle(0) labsize(small) grid glcolor(gs14)) xlabel(1990(5)2020, labsize(small)) ytitle("Postmaterialism index (0-5)", size(small)) xtitle("") legend(order(`leg') cols(2) size(small) position(6) region(lcolor(white))) graphregion(color(white)) plotregion(color(white)) xsize(9) ysize(6)
graph export "figuras/F0_postmat_regions.png", replace width(2400)
putdocx clear
putdocx begin
tabml "resultados/multinivel.dta" `W1' "figuras/F5_multilevel.png" "Table 5. Individual and contextual association of postmaterialism with having children and number of children: three-level logit and Poisson models" "Has children: multilevel logit; number of children: multilevel Poisson. Average marginal effects with random effects set to zero, in percentage points (has children) and children (number of children); variances on the log-odds and log scale." t5
putdocx save "tablas/T5_multilevel.docx", replace
putdocx clear
putdocx begin
icctab `W1' "Table 6. Intraclass correlation by level" t6
putdocx save "tablas/T6_icc.docx", replace
putdocx clear
putdocx begin
difml `W1' nl "Table 7. Between-country and within-country association of country postmaterialism" t7
putdocx save "tablas/T7_between_within.docx", replace
putdocx clear
putdocx begin, landscape font("Calibri",8)
fullml `W1' nl "`base'" A1 A2
putdocx save "tablas/TA_multilevel_full.docx", replace
}

**# [7] ROBUSTEZ: LINEALES MULTINIVEL, APARTE (CON LO GUARDADO)
if $ROBUSTEZ {
putdocx clear
putdocx begin, font("Calibri",8)
putdocx paragraph, style(Heading1)
putdocx text ("Robustness: three-level linear models")
tabml "resultados/multinivel_lineal.dta" `W1' "figuras/R_multilevel_linear.png" "Table R1. Individual and contextual association of postmaterialism with having children and number of children: three-level linear models" "Has children: linear probability model; number of children: linear model. Coefficients in percentage points (has children) and children (number of children); variances on the probability and number-of-children scale." r1
putdocx pagebreak
difml `W1' lin "Table R2. Between-country and within-country association of country postmaterialism: linear models" r2
putdocx sectionbreak, landscape
fullml `W1' lin "`base'" R3 R4
putdocx save "tablas/R_multilevel_linear.docx", replace
}

log close ml
