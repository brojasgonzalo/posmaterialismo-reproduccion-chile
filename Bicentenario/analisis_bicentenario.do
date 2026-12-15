/*==============================================================================
  ANALISIS_BICENTENARIO.DO
  Réplica del análisis WVS (../WVS/analisis_wvs.do) con la Encuesta
  Bicentenario UC. Hombres y mujeres de 18 a 59 años.

  Correr antes: construir_bicentenario.do

  DIFERENCIAS CON LA WVS (todas por disponibilidad de datos)
  - Medida de valores: la Bicentenario no trae el índice de Inglehart. Se usa
    una medida de actitudes asociadas a la segunda transición demográfica,
    elegible en el bloque [1]:
      "indice" : promedio de z de matrimonio homosexual, convivencia y aborto
                 (olas 2006, 2008, 2011, 2013 y 2014)
      "aborto" : derecho al aborto, 3 categorías (las 7 olas)
    La otra medida entra como prueba de robustez.
  - Número de hijos: no existe en 2014 (solo "tiene hijos"), así que los
    modelos de conteo no usan 2014. No tiene tope (en la WVS el tope es 5);
    la robustez incluye una versión con tope en 5.
  - M3 = M2 + situación de pareja, empleo y nivel socioeconómico. No hay
    "vive con sus padres" ni ingreso subjetivo comparable. En 2014 no se
    preguntó la actividad del entrevistado: el empleo lleva una categoría
    "no preguntado (2014)", que queda absorbida por el efecto fijo de esa ola.
  - Efectos fijos de año de encuesta en vez de ola WVS.

  Todo lo demás sigue la misma lógica: AME en vez de comparar OR (Mood 2010),
  descomposición KHB de M2 a M3 (Karlson, Holm y Breen 2012), tempo por tramo
  de edad, hombres y mujeres por separado, con y sin ponderador.

  SALIDAS (en inglés): tablas/, figuras/, resultados/ y logs/
  Solo hay que revisar el bloque [1].
==============================================================================*/

version 17
clear all
set more off
set scheme s1color


*=============================================================
**# [1] CONFIGURACION
*=============================================================

* rutas en profile.do: ART (carpeta Artículo)
if "$ART"=="" {
di as error "Falta definir las rutas en profile.do"
exit 198
}
global ROOT "$ART/Bicentenario"

* Medida de valores principal: "indice" o "aborto"
global BICVAL "indice"

global EDADMIN 18
global EDADMAX 59

global C_MEN   "42 120 214"
global C_WOMEN "235 104 52"


*=============================================================
**# [2] PAQUETES, CARPETAS Y PROGRAMAS AUXILIARES
*=============================================================

foreach p in estout khb {
    capture which `p'
    if _rc ssc install `p', replace
}

cd "$ROOT"
foreach d in tablas figuras resultados logs {
    capture mkdir "`d'"
}
capture log close _all
log using "logs/analisis_bicentenario_$BICVAL.log", replace text name(bic)

capture program drop post_ame
program define post_ame
    args h outcome spec female wgt
    tempname T
    matrix `T' = r(table)
    local N = r(N)
    forvalues j = 1/`=colsof(`T')' {
        post `h' ("`outcome'") ("`spec'") (`j') (`female') ("`wgt'") ///
            (`T'[1,`j']) (`T'[2,`j']) (`T'[5,`j']) (`T'[6,`j']) (`T'[4,`j']) (`N')
    }
end

capture program drop robfit
program define robfit
    gettoken h   0 : 0
    gettoken ord 0 : 0
    gettoken fem 0 : 0
    gettoken out 0 : 0
    capture noisily `0'
    if _rc {
        di as error "  >> robfit: no se pudo estimar la especificación `ord' (`out', female = `fem')"
        exit
    }
    quietly margins, dydx($KEY)
    tempname T
    matrix `T' = r(table)
    post `h' ("`out'") (`ord') (`fem') (`T'[1,1]) (`T'[2,1]) (`T'[5,1]) (`T'[6,1]) (`T'[4,1]) (r(N))
end


*=============================================================
**# [3] PREPARACION DE DATOS
*=============================================================

use "datos/bicentenario_reproduccion.dta", clear

* Ponderador reescalado a media 1 dentro de cada año, antes de filtrar
bysort year: egen double _wmean = mean(pond)
gen double wt = pond / _wmean
drop _wmean
label var wt "Design weight (mean 1 within year)"

keep if inrange(age, $EDADMIN, $EDADMAX) & !missing(female)
gen int age2 = age * age

gen byte agegrp = .
replace agegrp = 1 if inrange(age, 18, 24)
replace agegrp = 2 if inrange(age, 25, 29)
replace agegrp = 3 if inrange(age, 30, 34)
replace agegrp = 4 if inrange(age, 35, 39)
replace agegrp = 5 if inrange(age, 40, 49)
replace agegrp = 6 if inrange(age, 50, 59)
replace agegrp = 7 if age >= 60 & !missing(age)
label define agegrp 1 "18-24" 2 "25-29" 3 "30-34" 4 "35-39" 5 "40-49" 6 "50-59" 7 "60+"
label values agegrp agegrp
label var agegrp "Age group"

gen int cohort10 = floor((year - age) / 10) * 10
label var cohort10 "Birth cohort (decade)"

* Empleo con categoría para 2014 (no preguntado)
gen byte empcat = employed
replace empcat = 2 if year == 2014
label define empcat 0 "Not employed" 1 "Employed" 2 "Not asked (2014)"
label values empcat empcat
label var empcat "Employment"

gen byte nchild5 = min(nchild, 5) if !missing(nchild)
label var nchild5 "Number of children (top-coded at 5)"

* Medidas de valores
foreach v in homo conviv aborto_lib {
    egen double z_`v' = std(`v')
}
egen double idx_raw = rowmean(z_homo z_conviv z_aborto_lib)
egen byte _nm = rowmiss(z_homo z_conviv z_aborto_lib)
replace idx_raw = . if _nm > 0
drop _nm

if "$BICVAL" == "indice" {
    gen double val_main = idx_raw
    gen double val_alt  = aborto_lib
    local vlab "Liberal family values (3-item index, z)"
    local alab "Support for abortion rights (z)"
}
else {
    gen double val_main = aborto_lib
    gen double val_alt  = idx_raw
    local vlab "Support for abortion rights (z)"
    local alab "Liberal family values (3-item index, z)"
}

* Muestras analíticas (la de conteo excluye 2014, que no tiene número de hijos)
gen byte insample = !missing(parent, val_main, age, year, female, educ3, union, empcat, gse3)
gen byte insample_n = insample & !missing(nchild)
label var insample   "Analytic sample, has children"
label var insample_n "Analytic sample, number of children"

egen double values_z = std(val_main) if insample
label var values_z "`vlab'"
egen double alt_z = std(val_alt) if insample
label var alt_z "`alab'"

* Dummies para KHB
quietly tab year if insample,  gen(yr_)
local nyr = r(r)
quietly tab educ3,  gen(ed_)
quietly tab union,  gen(un_)
quietly tab empcat, gen(em_)
quietly tab gse3,   gen(gs_)
label var ed_1 "Education: low"
label var ed_2 "Education: middle"
label var ed_3 "Education: high"
label var un_1 "Married"
label var un_2 "Cohabiting"
label var un_3 "Separated, divorced or widowed"
label var un_4 "Single, never married"
label var gs_1 "SES: high (ABC1-C2)"
label var gs_2 "SES: middle (C3)"
label var gs_3 "SES: low (D-E)"
local yrd ""
forvalues j = 2/`nyr' {
    local yrd "`yrd' yr_`j'"
}

compress
save "resultados/bic_analitica_$BICVAL.dta", replace

di as text _n ">>> Muestra analítica por año y sexo (has children)"
tab year female if insample
di as text _n ">>> Muestra analítica por año y sexo (number of children)"
tab year female if insample_n

global KEY   values_z
global X1    "c.age##c.age i.year"
global X2    "$X1 i.educ3"
global X3    "$X2 i.union i.empcat i.gse3"
* em_2 = empleado; la categoría "no preguntado" (em_3) coincide con el efecto fijo de 2014
global Z_KHB "un_2 un_3 un_4 em_2 gs_2 gs_3"
global C_KHB "age age2 `yrd' ed_2 ed_3"


*=============================================================
**# [4] DESCRIPTIVOS
*=============================================================

quietly count if insample & female == 0
local n0 = r(N)
quietly count if insample & female == 1
local n1 = r(N)

local dvars parent nchild homo conviv aborto_lib age ed_1 ed_2 ed_3 un_1 un_2 un_3 un_4 employed gs_1 gs_2 gs_3
est clear
forvalues s = 0/1 {
    estpost summarize `dvars' [aweight=wt] if insample & female == `s'
    est store D`s'
}
esttab D0 D1 using "tablas/T1_descriptives_$BICVAL.rtf", replace ///
    cells("mean(fmt(2)) sd(fmt(2))") mtitles("Men" "Women") label nonumbers nonotes ///
    title("Table B1. Descriptive statistics, analytic sample (Encuesta Bicentenario)") ///
    addnotes("Source: Encuesta Bicentenario UC, 2006-2014 (waves with fertility items). Ages $EDADMIN-$EDADMAX." ///
             "N: men = `n0', women = `n1'. Means and standard deviations weighted (design weight rescaled to mean 1 within year)." ///
             "Number of children not available in 2014; employment not asked in 2014.")

* Figura B1: medida de valores por año, con y sin hijos
preserve
    keep if insample
    collapse (mean) vm = values_z [aweight=wt], by(year female parent)
    twoway (connected vm year if parent == 1, lcolor(gs2) mcolor(gs2) msymbol(O) lwidth(medthick)) ///
           (connected vm year if parent == 0, lcolor(gs9) mcolor(gs9) msymbol(Oh) lpattern(dash) lwidth(medthick)), ///
        by(female, note("") graphregion(color(white)) legend(position(6))) ///
        xlabel(2006(2)2014, labsize(small)) ///
        ylabel(, labsize(small) angle(0) grid glcolor(gs14)) ///
        xtitle("Survey year", size(small)) ytitle("Mean of `vlab'", size(small)) ///
        legend(order(1 "Has children" 2 "No children") rows(1) size(small) region(lcolor(white))) ///
        plotregion(color(white)) xsize(9) ysize(4.5)
    graph export "figuras/F1_values_by_parenthood_$BICVAL.png", replace width(2000)
restore


*=============================================================
**# [5] MODELOS PRINCIPALES (con y sin ponderador)
*=============================================================

tempname HT
postfile `HT' str8 outcome str8 spec int grp byte female str3 wgt ///
    double(b se ll ul p) long N using "resultados/ame_tempo_$BICVAL.dta", replace

foreach W in w uw {

    if "`W'" == "w" {
        local wexp "[pweight=wt]"
        local wlab "weighted"
    }
    else {
        local wexp ""
        local wlab "unweighted"
    }
    est clear
    di as text _n(2) "==================== MODELOS `wlab' ===================="

    forvalues s = 0/1 {
        forvalues m = 1/3 {
            logit parent c.$KEY ${X`m'} `wexp' if insample & female == `s', vce(robust)
            est store L`m'_`s'
            margins, dydx($KEY) post
            est store AL`m'_`s'
            regress parent c.$KEY ${X`m'} `wexp' if insample & female == `s', vce(robust)
            est store R`m'_`s'

            poisson nchild c.$KEY ${X`m'} `wexp' if insample_n & female == `s', vce(robust)
            est store P`m'_`s'
            margins, dydx($KEY) post
            est store AP`m'_`s'

            tpoisson nchild c.$KEY ${X`m'} `wexp' if insample_n & female == `s' & nchild > 0, ll(0) vce(robust)
            est store T`m'_`s'
            margins, dydx($KEY) predict(cm) post
            est store AT`m'_`s'
        }
    }

    local mt `"mgroups("Men" "Women", pattern(1 0 0 1 0 0)) mtitles("M1" "M2" "M3" "M1" "M2" "M3")"'
    local common `"b(3) se(3) star(* 0.05 ** 0.01 *** 0.001) label nonotes nogaps keep($KEY) stats(N, fmt(%9.0fc) labels("N"))"'
    local spec_note "M1: age, age squared, year fixed effects. M2: M1 + education. M3: M2 + union status, employment, socioeconomic status."
    local se_note "Robust standard errors in parentheses. * p<0.05, ** p<0.01, *** p<0.001. Same analytic sample in M1-M3."

    esttab AL1_0 AL2_0 AL3_0 AL1_1 AL2_1 AL3_1 using "tablas/T2_parent_ame_${BICVAL}_`W'.rtf", replace `common' `mt' ///
        title("Table B2. `vlab' and the probability of having children: average marginal effects (`wlab')") ///
        addnotes("Average marginal effect of a 1 SD increase on Pr(has children), logit models." "`spec_note'" "`se_note'")
    esttab R1_0 R2_0 R3_0 R1_1 R2_1 R3_1 using "tablas/T2_parent_ame_${BICVAL}_`W'.rtf", append `common' `mt' ///
        title("Table B2 (cont.). Linear probability models (`wlab')") addnotes("`se_note'")

    esttab AP1_0 AP2_0 AP3_0 AP1_1 AP2_1 AP3_1 using "tablas/T3_nchild_ame_${BICVAL}_`W'.rtf", replace `common' `mt' ///
        title("Table B3. `vlab' and the number of children: average marginal effects (`wlab')") ///
        addnotes("Average marginal effect on the expected number of children, Poisson models. Excludes 2014." "`spec_note'" "`se_note'")

    esttab AT1_0 AT2_0 AT3_0 AT1_1 AT2_1 AT3_1 using "tablas/T4_nchild_parents_ame_${BICVAL}_`W'.rtf", replace `common' `mt' ///
        title("Table B4. `vlab' and the number of children among parents: average marginal effects (`wlab')") ///
        addnotes("Average marginal effect on E(children | children > 0), zero-truncated Poisson models. Excludes 2014." "`spec_note'" "`se_note'")

    local full `"b(3) se(3) star(* 0.05 ** 0.01 *** 0.001) label nonotes nogaps nobaselevels interaction(" x ") drop(_cons) indicate("Year fixed effects = *.year")"'
    esttab L1_0 L2_0 L3_0 L1_1 L2_1 L3_1 using "tablas/A1_logit_or_${BICVAL}_`W'.rtf", replace eform `full' `mt' ///
        stats(N r2_p, fmt(%9.0fc 3) labels("N" "Pseudo R-squared")) ///
        title("Table B-A1. Logit models of having children, odds ratios (`wlab')") addnotes("`se_note'")
    esttab P1_0 P2_0 P3_0 P1_1 P2_1 P3_1 using "tablas/A2_poisson_irr_${BICVAL}_`W'.rtf", replace eform `full' `mt' ///
        stats(N r2_p, fmt(%9.0fc 3) labels("N" "Pseudo R-squared")) ///
        title("Table B-A2. Poisson models of the number of children, incidence rate ratios (`wlab')") addnotes("`se_note'")
    esttab T1_0 T2_0 T3_0 T1_1 T2_1 T3_1 using "tablas/A3_tpoisson_irr_${BICVAL}_`W'.rtf", replace eform `full' `mt' ///
        stats(N, fmt(%9.0fc) labels("N")) ///
        title("Table B-A3. Zero-truncated Poisson models of the number of children among parents, incidence rate ratios (`wlab')") addnotes("`se_note'")

    * ---------- KHB ----------
    forvalues s = 0/1 {
        di as text _n "==== KHB logit parent, female = `s' (`wlab') ===="
        capture noisily khb logit parent $KEY || $Z_KHB `wexp' if insample & female == `s', ///
            concomitant($C_KHB) disentangle summary vce(robust)
        if !_rc est store K_par_`s'

        di as text _n "==== KHB logit parent en escala de AME, female = `s' (`wlab') ===="
        capture noisily khb logit parent $KEY || $Z_KHB `wexp' if insample & female == `s', ///
            concomitant($C_KHB) ape summary vce(robust)

        di as text _n "==== KHB poisson nchild, female = `s' (`wlab') ===="
        capture noisily khb poisson nchild $KEY || $Z_KHB `wexp' if insample_n & female == `s', ///
            concomitant($C_KHB) disentangle summary vce(robust)
        if !_rc est store K_nch_`s'
    }
    capture noisily esttab K_par_0 K_par_1 K_nch_0 K_nch_1 using "tablas/T5_khb_${BICVAL}_`W'.rtf", replace ///
        b(3) se(3) star(* 0.05 ** 0.01 *** 0.001) nonotes nogaps ///
        mtitles("Men: has children" "Women: has children" "Men: N children" "Women: N children") ///
        title("Table B5. KHB decomposition of the values coefficient between M2 (reduced) and M3 (full) (`wlab')") ///
        addnotes("Reduced: M2 with the M3 variables residualized on M2 covariates (Karlson, Holm and Breen 2012). Full: M3. Diff: share attributable to the M3 variables." ///
                 "Contribution of each variable in the log file (disentangle)." ///
                 "Robust standard errors in parentheses. * p<0.05, ** p<0.01, *** p<0.001.")

    * ---------- Tempo ----------
    forvalues s = 0/1 {
        logit parent c.$KEY##i.agegrp $X2 `wexp' if insample & female == `s', vce(robust)
        di as text ">>> ¿La asociación cambia con la edad? (parent, female = `s', `wlab')"
        testparm c.$KEY#i.agegrp
        margins, dydx($KEY) over(agegrp)
        post_ame `HT' parent tempo `s' `W'

        poisson nchild c.$KEY##i.agegrp $X2 `wexp' if insample_n & female == `s', vce(robust)
        di as text ">>> ¿La asociación cambia con la edad? (nchild, female = `s', `wlab')"
        testparm c.$KEY#i.agegrp
        margins, dydx($KEY) over(agegrp)
        post_ame `HT' nchild tempo `s' `W'
    }

    * ---------- Diferencia entre sexos (M2) ----------
    logit parent i.female##(c.$KEY c.age c.age#c.age i.year i.educ3) `wexp' if insample, vce(robust)
    margins r.female, dydx($KEY) post
    est store SDp
    poisson nchild i.female##(c.$KEY c.age c.age#c.age i.year i.educ3) `wexp' if insample_n, vce(robust)
    margins r.female, dydx($KEY) post
    est store SDn
    esttab SDp SDn using "tablas/T6_sexdiff_${BICVAL}_`W'.rtf", replace ///
        b(3) se(3) star(* 0.05 ** 0.01 *** 0.001) nonotes nogaps ///
        mtitles("Pr(has children)" "Number of children") ///
        title("Table B6. Women minus men: difference in the average marginal effect of `vlab', M2 (`wlab')") ///
        addnotes("Pooled model fully interacted with sex. Robust standard errors in parentheses. * p<0.05, ** p<0.01, *** p<0.001.")
}
postclose `HT'


*=============================================================
**# [6] FIGURA B2: TEMPO
*=============================================================

use "resultados/ame_tempo_$BICVAL.dta", clear
gen byte oc = cond(outcome == "parent", 1, 2)
label define oc 1 "Pr(has children)" 2 "Number of children"
label values oc oc
gen double x = grp + cond(female == 1, 0.14, -0.14)

foreach W in w uw {
    twoway (rcap ll ul x if female == 0 & wgt == "`W'", lcolor("$C_MEN") lwidth(medthin)) ///
           (scatter b x if female == 0 & wgt == "`W'", mcolor("$C_MEN") msymbol(O) msize(medsmall)) ///
           (rcap ll ul x if female == 1 & wgt == "`W'", lcolor("$C_WOMEN") lwidth(medthin)) ///
           (scatter b x if female == 1 & wgt == "`W'", mcolor("$C_WOMEN") msymbol(D) msize(medsmall)), ///
        by(oc, yrescale note("") graphregion(color(white)) legend(position(6))) ///
        yline(0, lcolor(gs10) lpattern(dash)) ///
        xlabel(1 "18-24" 2 "25-29" 3 "30-34" 4 "35-39" 5 "40-49" 6 "50-59", labsize(small) noticks) ///
        ylabel(, labsize(small) angle(0) grid glcolor(gs14)) ///
        xtitle("Age group", size(small)) ytitle("AME of values measure (1 SD)", size(small)) ///
        legend(order(2 "Men" 4 "Women") rows(1) size(small) region(lcolor(white))) ///
        plotregion(color(white)) xsize(9) ysize(4.5)
    graph export "figuras/F2_tempo_age_${BICVAL}_`W'.png", replace width(2000)
}


*=============================================================
**# [7] ROBUSTEZ
*=============================================================

use "resultados/bic_analitica_$BICVAL.dta", clear

capture program drop speclabels
program define speclabels
    label define spec 1 "Main (M2, weighted)" 2 "Unweighted" 3 "Linear model (LPM / OLS)" ///
        4 "Excluding 2014" 5 "Single-year age dummies" 6 "Adding birth-cohort fixed effects" ///
        7 "Ages 25-59" 8 "Alternative values measure" 9 "N children top-coded at 5" ///
        10 "M3, weighted" 11 "M3, unweighted", replace
    label values spec spec
end

tempname HR
postfile `HR' str8 outcome int spec byte female double(b se ll ul p) long N ///
    using "resultados/ame_robustness_$BICVAL.dta", replace

forvalues s = 0/1 {
    foreach o in parent nchild {
        if "`o'" == "parent" {
            local cmd logit
            local base "if insample & female == `s'"
        }
        else {
            local cmd poisson
            local base "if insample_n & female == `s'"
        }

        robfit `HR'  1 `s' `o' `cmd' `o' c.$KEY $X2 [pweight=wt] `base', vce(robust)
        robfit `HR'  2 `s' `o' `cmd' `o' c.$KEY $X2 `base', vce(robust)
        robfit `HR'  3 `s' `o' regress `o' c.$KEY $X2 [pweight=wt] `base', vce(robust)
        robfit `HR'  4 `s' `o' `cmd' `o' c.$KEY $X2 [pweight=wt] `base' & year != 2014, vce(robust)
        robfit `HR'  5 `s' `o' `cmd' `o' c.$KEY i.age i.year i.educ3 [pweight=wt] `base', vce(robust)
        robfit `HR'  6 `s' `o' `cmd' `o' c.$KEY $X2 i.cohort10 [pweight=wt] `base', vce(robust)
        robfit `HR'  7 `s' `o' `cmd' `o' c.$KEY $X2 [pweight=wt] `base' & age >= 25, vce(robust)
        preserve
            * Medida de valores alternativa: se reemplaza la variable clave solo aquí
            replace $KEY = alt_z
            robfit `HR'  8 `s' `o' `cmd' `o' c.$KEY $X2 [pweight=wt] `base', vce(robust)
        restore
        if "`o'" == "nchild" {
            robfit `HR'  9 `s' `o' poisson nchild5 c.$KEY $X2 [pweight=wt] `base', vce(robust)
        }
        robfit `HR' 10 `s' `o' `cmd' `o' c.$KEY $X3 [pweight=wt] `base', vce(robust)
        robfit `HR' 11 `s' `o' `cmd' `o' c.$KEY $X3 `base', vce(robust)
    }
}
postclose `HR'

* Tabla B-A4 (Word)
use "resultados/ame_robustness_$BICVAL.dta", clear
speclabels
decode spec, gen(specification)
gen str10 outc = cond(outcome == "parent", "Pr(has children)", "N children")
gen str24 cell = string(b, "%6.3f") + cond(p < 0.001, "***", cond(p < 0.01, "**", cond(p < 0.05, "*", ""))) ///
    + " (" + string(se, "%5.3f") + ")"
keep outc outcome spec specification female cell N
reshape wide cell N, i(outcome spec) j(female)
sort outcome spec
rename (outc cell0 N0 cell1 N1) (Outcome Men N_men Women N_women)
rename specification Specification
putdocx clear
putdocx begin
putdocx paragraph
putdocx text ("Table B-A4. Robustness: average marginal effect of the values measure (1 SD) under alternative specifications. Main measure: $BICVAL")
putdocx table t = data(Outcome Specification Men N_men Women N_women), varnames
putdocx paragraph
putdocx text ("Logit (has children) and Poisson (number of children) unless noted. Robust standard errors in parentheses. * p<0.05, ** p<0.01, *** p<0.001.")
putdocx save "tablas/A4_robustness_$BICVAL.docx", replace

* Figura B3
use "resultados/ame_robustness_$BICVAL.dta", clear
speclabels
gen byte oc = cond(outcome == "parent", 1, 2)
label define oc 1 "Pr(has children)" 2 "Number of children"
label values oc oc
gen double y = spec + cond(female == 1, 0.18, -0.18)
local yl ""
forvalues k = 1/11 {
    local yl `"`yl' `k' "`: label spec `k''""'
}
twoway (rcap ll ul y if female == 0, horizontal lcolor("$C_MEN") lwidth(medthin)) ///
       (scatter y b if female == 0, mcolor("$C_MEN") msymbol(O) msize(small)) ///
       (rcap ll ul y if female == 1, horizontal lcolor("$C_WOMEN") lwidth(medthin)) ///
       (scatter y b if female == 1, mcolor("$C_WOMEN") msymbol(D) msize(small)), ///
    by(oc, xrescale note("") graphregion(color(white)) legend(position(6))) ///
    xline(0, lcolor(gs10) lpattern(dash)) ///
    ylabel(`yl', angle(0) labsize(vsmall) noticks nogrid) yscale(reverse) ///
    xlabel(, labsize(small) grid glcolor(gs14)) ///
    ytitle("") xtitle("AME of values measure (1 SD)", size(small)) ///
    legend(order(2 "Men" 4 "Women") rows(1) size(small) region(lcolor(white))) ///
    plotregion(color(white)) xsize(10) ysize(5.5)
graph export "figuras/F3_robustness_$BICVAL.png", replace width(2200)


*=============================================================
**# [8] APORTE DE LA EDUCACION (KHB)
*  Mismas dos descomposiciones que en la WVS:
*    A: M1 -> M2, Z = educación
*    B: M1 -> M3, Z = educación + bloque de M3 (pareja, empleo, NSE)
*  Concomitantes: edad, edad al cuadrado y años de encuesta (M1).
*  Se puede correr solo, junto con el bloque [1]: carga la base analítica.
*=============================================================

cd "$ROOT"
use "resultados/bic_analitica_$BICVAL.dta", clear

unab YRS : yr_*
gettoken yr_base YRS : YRS
local C1 "age age2 `YRS'"
local ZA "ed_2 ed_3"
local ZB "ed_2 ed_3 un_2 un_3 un_4 em_2 gs_2 gs_3"

tempname HE
postfile `HE' str1 decomp str8 outcome str3 wgt byte female str40 term int ord ///
    double(b se pdiff pred) using "resultados/khb_educacion_$BICVAL.dta", replace

foreach W in w uw {
    if "`W'" == "w" local wexp "[pweight=wt]"
    else local wexp ""
    foreach o in parent nchild {
        if "`o'" == "parent" {
            local mod logit
            local smp insample
        }
        else {
            local mod poisson
            local smp insample_n
        }
        forvalues s = 0/1 {
            foreach D in A B {
                di as text _n "==== KHB educación: `D', `o', female = `s', `W' ===="
                capture noisily khb `mod' `o' values_z || `Z`D'' `wexp' if `smp' & female == `s', ///
                    concomitant(`C1') disentangle summary vce(robust)
                if _rc continue
                tempname B V DIS
                matrix `B' = e(b)
                matrix `V' = e(V)
                post `HE' ("`D'") ("`o'") ("`W'") (`s') ("Reduced") (1) (`B'[1,1]) (sqrt(`V'[1,1])) (.) (.)
                post `HE' ("`D'") ("`o'") ("`W'") (`s') ("Full")    (2) (`B'[1,2]) (sqrt(`V'[2,2])) (.) (.)
                post `HE' ("`D'") ("`o'") ("`W'") (`s') ("Diff")    (3) (`B'[1,3]) (sqrt(`V'[3,3])) (.) (e(pct_values_z))
                post `HE' ("`D'") ("`o'") ("`W'") (`s') ("Rescale") (4) (e(rescale_values_z)) (.) (.) (.)
                matrix `DIS' = e(disentangle)
                local zn : rownames `DIS'
                local k = 0
                foreach z of local zn {
                    local ++k
                    post `HE' ("`D'") ("`o'") ("`W'") (`s') ("`z'") (10 + `k') ///
                        (`DIS'[`k',1]) (`DIS'[`k',2]) (`DIS'[`k',3]) (`DIS'[`k',4])
                }
            }
        }
    }
}
postclose `HE'

* Tabla B-A5 (Word)
use "resultados/khb_educacion_$BICVAL.dta", clear
preserve
    keep if inlist(term, "ed_2", "ed_3")
    collapse (sum) b pdiff pred, by(decomp outcome wgt female)
    gen str40 term = "Education (middle + high)"
    gen int ord = 5
    gen double se = .
    tempfile edtot
    save `edtot'
restore
append using `edtot'

replace term = "Total association (reduced)"      if term == "Reduced"
replace term = "Net of Z (full)"                  if term == "Full"
replace term = "Difference attributable to Z"     if term == "Diff"
replace term = "Rescaling factor"                 if term == "Rescale"
replace term = "  Education: middle"              if term == "ed_2"
replace term = "  Education: high"                if term == "ed_3"
replace term = "  Cohabiting"                     if term == "un_2"
replace term = "  Separated, divorced or widowed" if term == "un_3"
replace term = "  Single, never married"          if term == "un_4"
replace term = "  Employed"                       if term == "em_2"
replace term = "  SES: middle (C3)"               if term == "gs_2"
replace term = "  SES: low (D-E)"                 if term == "gs_3"

gen str24 coef = string(b, "%6.3f") + cond(missing(se), "", " (" + string(se, "%5.3f") + ")")
replace coef = string(b, "%5.2f") if ord == 4
gen str10 sdiff = cond(missing(pdiff), "", string(pdiff, "%5.1f") + "%")
gen str10 stot  = cond(missing(pred),  "", string(pred,  "%5.1f") + "%")
keep decomp outcome wgt female term ord coef sdiff stot
reshape wide coef sdiff stot, i(decomp outcome wgt ord term) j(female)
rename (term coef0 sdiff0 stot0 coef1 sdiff1 stot1) ///
       (Term Men Men_pct_diff Men_pct_total Women Women_pct_diff Women_pct_total)
sort wgt outcome decomp ord

putdocx clear
putdocx begin
putdocx paragraph
putdocx text ("Table B-A5. Contribution of education to the change in the values coefficient: KHB decompositions (Encuesta Bicentenario, measure: $BICVAL)")
foreach W in w uw {
    foreach o in parent nchild {
        foreach D in A B {
            local tw = cond("`W'" == "w", "Weighted", "Unweighted")
            local to = cond("`o'" == "parent", "has children (logit)", "number of children (Poisson, excludes 2014)")
            local td = cond("`D'" == "A", "M1 to M2 (Z = education)", "M1 to M3 (Z = education + M3 block)")
            putdocx paragraph
            putdocx text ("`tw'. Outcome: `to'. Decomposition: `td'.")
            putdocx table t`W'`o'`D' = data(Term Men Men_pct_diff Men_pct_total Women Women_pct_diff Women_pct_total) ///
                if wgt == "`W'" & outcome == "`o'" & decomp == "`D'", varnames
        }
    }
}
putdocx paragraph
putdocx text ("Coefficients of the values measure (z); robust standard errors in parentheses. Concomitants in all decompositions: age, age squared and survey-year fixed effects. Reduced: total association, on the scale of the full model. Full: association net of Z. Difference = Reduced minus Full. pct_diff: each variable's share of the difference. pct_total: each variable's contribution as a percentage of the total association (on the Difference row, the whole difference as a percentage of the total). Rescaling factor: reduced coefficient divided by the coefficient of the model without Z; close to 1 is expected for Poisson. Employment reference: not employed; 2014 (not asked) is absorbed by the year fixed effect.")
putdocx save "tablas/A5_khb_education_$BICVAL.docx", replace

capture log close bic
