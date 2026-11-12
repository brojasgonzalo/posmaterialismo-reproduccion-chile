/*==============================================================================
  ANALISIS_WVS.DO
  Posmaterialismo y comportamiento reproductivo en Chile.
  World Values Survey, olas 1990, 1996, 2000, 2006, 2012 y 2018.
  Hombres y mujeres de 18 a 59 años.

  Versión artículo (con Andrés Biehl), noviembre 2026. Reemplaza el análisis
  del capítulo (Archivos finales/masculinidades.do), que queda como antecedente.

  DISEÑO
  - Variable explicativa: índice de posmaterialismo de Inglehart de 12 ítems
    (Y001, 0-5), estandarizado sobre la muestra analítica (postmat_z).
    El índice de 4 ítems (Y002) queda como prueba de robustez.
  - Variables dependientes:
      parent : tiene al menos un hijo (logit)
      nchild : número de hijos (Poisson con errores robustos, que es consistente
               para la media aunque haya subdispersión; X011 viene con tope en
               "5 o más")
      nchild si nchild > 0 : número de hijos entre quienes tienen (Poisson
               truncado en cero)
  - Secuencia de modelos, siempre sobre la misma muestra (requisito para
    comparar entre modelos):
      M1 = edad + edad al cuadrado + efectos fijos de ola
      M2 = M1 + educación (características previas a tener hijos)
      M3 = M2 + situación de pareja, empleo, vive con sus padres, ingreso
           subjetivo (variables que pueden ser consecuencia de tener hijos)
  - Se reportan efectos marginales promedio (AME). No se comparan OR entre
    modelos (Mood 2010). El cambio de M2 a M3 se descompone con KHB (Karlson,
    Holm y Breen 2012). El modelo lineal de probabilidad va como contraste.
  - Tempo: AME del posmaterialismo por tramo de edad.
  - Hombres y mujeres por separado. La diferencia entre sexos se prueba en un
    modelo conjunto totalmente interactuado.
  - Todo se estima dos veces: con ponderador (S017 reescalado a media 1 dentro
    de cada ola) y sin ponderar. Las salidas llevan sufijo _w o _uw.
  - Sin multinivel: 6 olas no alcanzan como unidades de nivel 2, así que las
    olas entran como efectos fijos.

  CAMBIOS RESPECTO DEL CAPÍTULO
  - Se recupera 1990. Se perdía porque X025R (educación) no se preguntó en esa
    ola. La educación de 1990 se arma desde X023R (edad al terminar de
    estudiar).
  - Se agregan mujeres.
  - Ponderador reescalado a media 1. Antes sumaba 1 por ola, lo que dejaba el
    log-likelihood, AIC y BIC sin interpretación.
  - No se reportan AIC ni BIC (con pweights la verosimilitud es pseudo).
  - Los efectos fijos de cohorte salen de la especificación principal y
    quedan como prueba de robustez.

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

* Carpeta de este do-file
global ROOT "C:\Users\gonza\Dropbox\Proyectos personales\01.- Desarrollo investigación\Análisis masculinidades\Artículo\WVS"

* Base WVS Chile (formato longitudinal)
global WVS "C:\Users\gonza\Dropbox\Proyectos personales\01.- Desarrollo investigación\Análisis masculinidades\Archivos finales\WVS_CL.dta"

* Rango de edad de la muestra
global EDADMIN 18
global EDADMAX 59

* Colores de las figuras (hombres azul, mujeres naranja)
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
log using "logs/analisis_wvs.log", replace text name(wvs)

* post_ame: guarda en un postfile los AME que deja -margins- en r(table).
* Una fila por columna de r(table); grp = número de columna.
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

* robfit: ajusta un modelo de robustez y guarda el AME de $KEY.
* Uso: robfit handle orden sexo outcome comando_completo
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

use "$WVS", clear
keep if COW_NUM == 155
gen int wave = S020
keep if inlist(wave, 1990, 1996, 2000, 2006, 2012, 2018)
label var wave "WVS wave"

* Ponderador: S017 reescalado a media 1 dentro de cada ola, calculado sobre
* toda la muestra de la ola antes de cualquier filtro. Cada ola pesa según su n.
* (S017 vale 1 para todos en 1990 y 2012; en 2018 llega a 19,9.)
bysort wave: egen double _wmean = mean(S017)
gen double wt = S017 / _wmean
drop _wmean
label var wt "Design weight (mean 1 within wave)"

* Sexo y edad
gen byte female = (X001 == 2) if inlist(X001, 1, 2)
label define female 0 "Men" 1 "Women"
label values female female
label var female "Women"

gen int age = X003 if X003 >= 0
keep if inrange(age, $EDADMIN, $EDADMAX) & !missing(female)
label var age "Age"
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

gen int cohort10 = floor(X002 / 10) * 10 if X002 > 0
label var cohort10 "Birth cohort (decade)"

* Variables dependientes
gen byte nchild = X011 if X011 >= 0
label var nchild "Number of children (top-coded at 5)"
gen byte parent = (nchild > 0) if !missing(nchild)
label var parent "Has children"

* Posmaterialismo
gen byte postmat12 = Y001 if inrange(Y001, 0, 5)
label var postmat12 "Postmaterialism index, 12 items (0-5)"
gen byte postmat4 = Y002 if inrange(Y002, 1, 3)
label define postmat4 1 "Materialist" 2 "Mixed" 3 "Postmaterialist"
label values postmat4 postmat4
label var postmat4 "Postmaterialism index, 4 items"

* Educación en 3 niveles
* 1996-2018: X025R. En 1990 X025R no se preguntó y se usa X023R (edad al
* terminar de estudiar). Cortes validados contra X025R en 1996-2012, olas que
* tienen ambas: hasta 15 años = bajo (53-89% bajo), 16-20 = medio (74-95%
* medio), 21 o más = alto (39-75% alto).
gen byte educ3 = X025R if inrange(X025R, 1, 3)
replace educ3 = 1 if wave == 1990 & inrange(X023R, 1, 4)
replace educ3 = 2 if wave == 1990 & inrange(X023R, 5, 9)
replace educ3 = 3 if wave == 1990 & X023R == 10
label define educ3 1 "Low" 2 "Middle" 3 "High"
label values educ3 educ3
label var educ3 "Education"

* Situación de pareja
gen byte union = .
replace union = 1 if X007 == 1
replace union = 2 if X007 == 2
replace union = 3 if inlist(X007, 3, 4, 5)
replace union = 4 if X007 == 6
label define union 1 "Married" 2 "Cohabiting" 3 "Separated, divorced or widowed" 4 "Single, never married"
label values union union
label var union "Union status"

* Empleo (1-3 = tiempo completo, parcial, independiente)
gen byte employed = inrange(X028, 1, 3) if inrange(X028, 1, 8)
label define employed 0 "Not employed" 1 "Employed"
label values employed employed
label var employed "Employment"

gen byte livpar = X026 if inlist(X026, 0, 1)
label define livpar 0 "No" 1 "Yes"
label values livpar livpar
label var livpar "Lives with parents"

gen byte income = X047_WVS if inrange(X047_WVS, 1, 10)
label var income "Subjective income scale (1-10)"

* Localidad de 20.000 habitantes o más (1990-2006 solo tienen localidades así)
gen byte city20k = (X049 >= 5) if inrange(X049, 1, 8)
label var city20k "Locality of 20,000+"

* Muestra analítica común a M1, M2 y M3
gen byte insample = !missing(parent, nchild, postmat12, age, wave, female, ///
                             educ3, union, employed, livpar, income)
label var insample "Analytic sample"

egen double postmat_z = std(postmat12) if insample
label var postmat_z "Postmaterialism (12-item index, z)"
egen double postmat4_z = std(postmat4) if insample
label var postmat4_z "Postmaterialism (4-item index, z)"

* Dummies para KHB (el comando no acepta notación de factores)
quietly tab wave,  gen(wv_)
quietly tab educ3, gen(ed_)
quietly tab union, gen(un_)
label var ed_1 "Education: low"
label var ed_2 "Education: middle"
label var ed_3 "Education: high"
label var un_1 "Married"
label var un_2 "Cohabiting"
label var un_3 "Separated, divorced or widowed"
label var un_4 "Single, never married"

keep wave wt female age age2 agegrp cohort10 nchild parent postmat12 postmat4 ///
     postmat_z postmat4_z educ3 union employed livpar income city20k insample ///
     wv_* ed_* un_*
compress
save "resultados/wvs_analitica.dta", replace

di as text _n ">>> Muestra analítica por ola y sexo"
tab wave female if insample

* Especificaciones
global KEY   postmat_z
global X1    "c.age##c.age i.wave"
global X2    "$X1 i.educ3"
global X3    "$X2 i.union i.employed i.livpar c.income"
global Z_KHB "un_2 un_3 un_4 employed livpar income"
global C_KHB "age age2 wv_2 wv_3 wv_4 wv_5 wv_6 ed_2 ed_3"


*=============================================================
**# [4] DESCRIPTIVOS
*=============================================================

quietly count if insample & female == 0
local n0 = r(N)
quietly count if insample & female == 1
local n1 = r(N)

local dvars parent nchild postmat12 age ed_1 ed_2 ed_3 un_1 un_2 un_3 un_4 employed livpar income
est clear
forvalues s = 0/1 {
    estpost summarize `dvars' [aweight=wt] if insample & female == `s'
    est store D`s'
}
esttab D0 D1 using "tablas/T1_descriptives.rtf", replace ///
    cells("mean(fmt(2)) sd(fmt(2))") mtitles("Men" "Women") label nonumbers nonotes ///
    title("Table 1. Descriptive statistics, analytic sample") ///
    addnotes("Source: World Values Survey, Chile, 1990-2018. Ages $EDADMIN-$EDADMAX." ///
             "N: men = `n0', women = `n1'. Means and standard deviations weighted (design weight rescaled to mean 1 within wave).")

* Figura 1: índice de posmaterialismo por ola, padres/madres vs. sin hijos
preserve
    keep if insample
    collapse (mean) pm = postmat12 [aweight=wt], by(wave female parent)
    twoway (connected pm wave if parent == 1, lcolor(gs2) mcolor(gs2) msymbol(O) lwidth(medthick)) ///
           (connected pm wave if parent == 0, lcolor(gs9) mcolor(gs9) msymbol(Oh) lpattern(dash) lwidth(medthick)), ///
        by(female, note("") graphregion(color(white)) legend(position(6))) ///
        xlabel(1990 1996 2000 2006 2012 2018, labsize(small)) ///
        ylabel(, labsize(small) angle(0) grid glcolor(gs14)) ///
        xtitle("WVS wave", size(small)) ytitle("Mean postmaterialism index (0-5)", size(small)) ///
        legend(order(1 "Has children" 2 "No children") rows(1) size(small) region(lcolor(white))) ///
        plotregion(color(white)) xsize(9) ysize(4.5)
    graph export "figuras/F1_postmat_by_parenthood.png", replace width(2000)
restore


*=============================================================
**# [5] MODELOS PRINCIPALES (con y sin ponderador)
*=============================================================

tempname HT
postfile `HT' str8 outcome str8 spec int grp byte female str3 wgt ///
    double(b se ll ul p) long N using "resultados/ame_tempo.dta", replace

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

    * ---------- (a), (b), (c): M1-M3 por sexo ----------
    forvalues s = 0/1 {
        forvalues m = 1/3 {
            * (a) Tiene hijos: logit, AME y modelo lineal de probabilidad
            logit parent c.$KEY ${X`m'} `wexp' if insample & female == `s', vce(robust)
            est store L`m'_`s'
            margins, dydx($KEY) post
            est store AL`m'_`s'
            regress parent c.$KEY ${X`m'} `wexp' if insample & female == `s', vce(robust)
            est store R`m'_`s'

            * (b) Número de hijos: Poisson
            poisson nchild c.$KEY ${X`m'} `wexp' if insample & female == `s', vce(robust)
            est store P`m'_`s'
            margins, dydx($KEY) post
            est store AP`m'_`s'

            * (c) Número de hijos entre quienes tienen: Poisson truncado en cero
            tpoisson nchild c.$KEY ${X`m'} `wexp' if insample & female == `s' & nchild > 0, ll(0) vce(robust)
            est store T`m'_`s'
            margins, dydx($KEY) predict(cm) post
            est store AT`m'_`s'
        }
    }

    local mt `"mgroups("Men" "Women", pattern(1 0 0 1 0 0)) mtitles("M1" "M2" "M3" "M1" "M2" "M3")"'
    local common `"b(3) se(3) star(* 0.05 ** 0.01 *** 0.001) label nonotes nogaps keep($KEY) stats(N, fmt(%9.0fc) labels("N"))"'
    local spec_note "M1: age, age squared, wave fixed effects. M2: M1 + education. M3: M2 + union status, employment, lives with parents, subjective income."
    local se_note "Robust standard errors in parentheses. * p<0.05, ** p<0.01, *** p<0.001. Same analytic sample in M1-M3."

    esttab AL1_0 AL2_0 AL3_0 AL1_1 AL2_1 AL3_1 using "tablas/T2_parent_ame_`W'.rtf", replace `common' `mt' ///
        title("Table 2. Postmaterialism and the probability of having children: average marginal effects (`wlab')") ///
        addnotes("Average marginal effect of a 1 SD increase in the postmaterialism index on Pr(has children), logit models." ///
                 "`spec_note'" "`se_note'")
    esttab R1_0 R2_0 R3_0 R1_1 R2_1 R3_1 using "tablas/T2_parent_ame_`W'.rtf", append `common' `mt' ///
        title("Table 2 (cont.). Linear probability models (`wlab')") ///
        addnotes("OLS coefficients of the postmaterialism index (z) on has children (0/1)." "`se_note'")

    esttab AP1_0 AP2_0 AP3_0 AP1_1 AP2_1 AP3_1 using "tablas/T3_nchild_ame_`W'.rtf", replace `common' `mt' ///
        title("Table 3. Postmaterialism and the number of children: average marginal effects (`wlab')") ///
        addnotes("Average marginal effect of a 1 SD increase in the postmaterialism index on the expected number of children, Poisson models." ///
                 "Number of children is top-coded at 5 in the WVS." "`spec_note'" "`se_note'")

    esttab AT1_0 AT2_0 AT3_0 AT1_1 AT2_1 AT3_1 using "tablas/T4_nchild_parents_ame_`W'.rtf", replace `common' `mt' ///
        title("Table 4. Postmaterialism and the number of children among parents: average marginal effects (`wlab')") ///
        addnotes("Average marginal effect on E(children | children > 0), zero-truncated Poisson models. Respondents with at least one child." ///
                 "`spec_note'" "`se_note'")

    * Tablas completas para el anexo
    local full `"b(3) se(3) star(* 0.05 ** 0.01 *** 0.001) label nonotes nogaps nobaselevels interaction(" x ") drop(_cons) indicate("Wave fixed effects = *.wave")"'
    esttab L1_0 L2_0 L3_0 L1_1 L2_1 L3_1 using "tablas/A1_logit_or_`W'.rtf", replace eform `full' `mt' ///
        stats(N r2_p, fmt(%9.0fc 3) labels("N" "Pseudo R-squared")) ///
        title("Table A1. Logit models of having children, odds ratios (`wlab')") addnotes("`se_note'")
    esttab P1_0 P2_0 P3_0 P1_1 P2_1 P3_1 using "tablas/A2_poisson_irr_`W'.rtf", replace eform `full' `mt' ///
        stats(N r2_p, fmt(%9.0fc 3) labels("N" "Pseudo R-squared")) ///
        title("Table A2. Poisson models of the number of children, incidence rate ratios (`wlab')") addnotes("`se_note'")
    esttab T1_0 T2_0 T3_0 T1_1 T2_1 T3_1 using "tablas/A3_tpoisson_irr_`W'.rtf", replace eform `full' `mt' ///
        stats(N, fmt(%9.0fc) labels("N")) ///
        title("Table A3. Zero-truncated Poisson models of the number of children among parents, incidence rate ratios (`wlab')") addnotes("`se_note'")

    * ---------- (d) KHB: cuánto del cambio M2 -> M3 se debe a las variables de M3 ----------
    forvalues s = 0/1 {
        di as text _n "==== KHB logit parent, female = `s' (`wlab') ===="
        capture noisily khb logit parent $KEY || $Z_KHB `wexp' if insample & female == `s', ///
            concomitant($C_KHB) disentangle summary vce(robust)
        if !_rc est store K_par_`s'

        di as text _n "==== KHB logit parent en escala de AME, female = `s' (`wlab') ===="
        capture noisily khb logit parent $KEY || $Z_KHB `wexp' if insample & female == `s', ///
            concomitant($C_KHB) ape summary vce(robust)

        di as text _n "==== KHB poisson nchild, female = `s' (`wlab') ===="
        capture noisily khb poisson nchild $KEY || $Z_KHB `wexp' if insample & female == `s', ///
            concomitant($C_KHB) disentangle summary vce(robust)
        if !_rc est store K_nch_`s'
    }
    capture noisily esttab K_par_0 K_par_1 K_nch_0 K_nch_1 using "tablas/T5_khb_`W'.rtf", replace ///
        b(3) se(3) star(* 0.05 ** 0.01 *** 0.001) nonotes nogaps ///
        mtitles("Men: has children" "Women: has children" "Men: N children" "Women: N children") ///
        title("Table 5. KHB decomposition of the postmaterialism coefficient between M2 (reduced) and M3 (full) (`wlab')") ///
        addnotes("Reduced: M2 with the M3 variables residualized on M2 covariates (Karlson, Holm and Breen 2012). Full: M3. Diff: share attributable to the M3 variables." ///
                 "Logit coefficients for has children; Poisson coefficients for number of children. Contribution of each variable in the log file (disentangle)." ///
                 "Robust standard errors in parentheses. * p<0.05, ** p<0.01, *** p<0.001.")

    * ---------- (e) Tempo: AME por tramo de edad (M2) ----------
    forvalues s = 0/1 {
        logit parent c.$KEY##i.agegrp $X2 `wexp' if insample & female == `s', vce(robust)
        di as text ">>> ¿La asociación cambia con la edad? (parent, female = `s', `wlab')"
        testparm c.$KEY#i.agegrp
        margins, dydx($KEY) over(agegrp)
        post_ame `HT' parent tempo `s' `W'

        poisson nchild c.$KEY##i.agegrp $X2 `wexp' if insample & female == `s', vce(robust)
        di as text ">>> ¿La asociación cambia con la edad? (nchild, female = `s', `wlab')"
        testparm c.$KEY#i.agegrp
        margins, dydx($KEY) over(agegrp)
        post_ame `HT' nchild tempo `s' `W'
    }

    * ---------- (f) Diferencia entre hombres y mujeres (M2, modelo conjunto) ----------
    logit parent i.female##(c.$KEY c.age c.age#c.age i.wave i.educ3) `wexp' if insample, vce(robust)
    margins r.female, dydx($KEY) post
    est store SDp
    poisson nchild i.female##(c.$KEY c.age c.age#c.age i.wave i.educ3) `wexp' if insample, vce(robust)
    margins r.female, dydx($KEY) post
    est store SDn
    esttab SDp SDn using "tablas/T6_sexdiff_`W'.rtf", replace ///
        b(3) se(3) star(* 0.05 ** 0.01 *** 0.001) nonotes nogaps ///
        mtitles("Pr(has children)" "Number of children") ///
        title("Table 6. Women minus men: difference in the average marginal effect of postmaterialism, M2 (`wlab')") ///
        addnotes("Pooled model fully interacted with sex. Robust standard errors in parentheses. * p<0.05, ** p<0.01, *** p<0.001.")
}
postclose `HT'


*=============================================================
**# [6] FIGURA 2: TEMPO (AME POR TRAMO DE EDAD)
*=============================================================

use "resultados/ame_tempo.dta", clear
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
        xtitle("Age group", size(small)) ytitle("AME of postmaterialism (1 SD)", size(small)) ///
        legend(order(2 "Men" 4 "Women") rows(1) size(small) region(lcolor(white))) ///
        plotregion(color(white)) xsize(9) ysize(4.5)
    graph export "figuras/F2_tempo_age_`W'.png", replace width(2000)
}


*=============================================================
**# [7] ROBUSTEZ: AME DE M2 BAJO ESPECIFICACIONES ALTERNATIVAS
*=============================================================

use "resultados/wvs_analitica.dta", clear

* Etiquetas de las especificaciones (se definen de nuevo cada vez que se carga
* la base de resultados, porque -use, clear- borra las etiquetas en memoria)
capture program drop speclabels
program define speclabels
    label define spec 1 "Main (M2, weighted)" 2 "Unweighted" 3 "Linear model (LPM / OLS)" ///
        4 "Excluding 1990" 5 "Single-year age dummies" 6 "Adding birth-cohort fixed effects" ///
        7 "Localities of 20,000+ only" 8 "Ages 25-59" 9 "4-item postmaterialism index" ///
        10 "M3, weighted" 11 "M3, unweighted", replace
    label values spec spec
end

tempname HR
postfile `HR' str8 outcome int spec byte female double(b se ll ul p) long N ///
    using "resultados/ame_robustness.dta", replace

forvalues s = 0/1 {
    foreach o in parent nchild {
        if "`o'" == "parent" local cmd logit
        else local cmd poisson
        local base "if insample & female == `s'"

        robfit `HR'  1 `s' `o' `cmd' `o' c.$KEY $X2 [pweight=wt] `base', vce(robust)
        robfit `HR'  2 `s' `o' `cmd' `o' c.$KEY $X2 `base', vce(robust)
        robfit `HR'  3 `s' `o' regress `o' c.$KEY $X2 [pweight=wt] `base', vce(robust)
        robfit `HR'  4 `s' `o' `cmd' `o' c.$KEY $X2 [pweight=wt] `base' & wave != 1990, vce(robust)
        robfit `HR'  5 `s' `o' `cmd' `o' c.$KEY i.age i.wave i.educ3 [pweight=wt] `base', vce(robust)
        robfit `HR'  6 `s' `o' `cmd' `o' c.$KEY $X2 i.cohort10 [pweight=wt] `base', vce(robust)
        robfit `HR'  7 `s' `o' `cmd' `o' c.$KEY $X2 [pweight=wt] `base' & city20k == 1, vce(robust)
        robfit `HR'  8 `s' `o' `cmd' `o' c.$KEY $X2 [pweight=wt] `base' & age >= 25, vce(robust)
        preserve
            * Índice de 4 ítems: se reemplaza la variable clave solo para esta especificación
            replace $KEY = postmat4_z
            robfit `HR'  9 `s' `o' `cmd' `o' c.$KEY $X2 [pweight=wt] `base', vce(robust)
        restore
        robfit `HR' 10 `s' `o' `cmd' `o' c.$KEY $X3 [pweight=wt] `base', vce(robust)
        robfit `HR' 11 `s' `o' `cmd' `o' c.$KEY $X3 `base', vce(robust)
    }
}
postclose `HR'

* Tabla A4 (Word)
use "resultados/ame_robustness.dta", clear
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
putdocx text ("Table A4. Robustness: average marginal effect of postmaterialism (1 SD) under alternative specifications")
putdocx table t = data(Outcome Specification Men N_men Women N_women), varnames
putdocx paragraph
putdocx text ("Logit (has children) and Poisson (number of children) unless noted. Robust standard errors in parentheses. * p<0.05, ** p<0.01, *** p<0.001.")
putdocx save "tablas/A4_robustness.docx", replace

* Figura 3
use "resultados/ame_robustness.dta", clear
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
    ytitle("") xtitle("AME of postmaterialism (1 SD)", size(small)) ///
    legend(order(2 "Men" 4 "Women") rows(1) size(small) region(lcolor(white))) ///
    plotregion(color(white)) xsize(10) ysize(5.5)
graph export "figuras/F3_robustness.png", replace width(2200)


*=============================================================
**# [8] APORTE DE LA EDUCACION (KHB)
*  Dos descomposiciones del coeficiente del posmaterialismo:
*    A: M1 -> M2, Z = educación
*       (¿cuánto cambia la asociación al comparar personas con la misma educación?)
*    B: M1 -> M3, Z = educación + bloque de M3
*       (del cambio total, ¿qué parte es educación y qué parte el resto?)
*  Concomitantes en ambas: edad, edad al cuadrado y olas (M1).
*  Para el número de hijos (Poisson) no hay reescalamiento; khb lo marca como
*  "experimental", pero la diferencia y sus componentes se leen igual.
*  Se puede correr solo, junto con el bloque [1]: carga la base analítica.
*=============================================================

cd "$ROOT"
use "resultados/wvs_analitica.dta", clear

local C1 "age age2 wv_2 wv_3 wv_4 wv_5 wv_6"
local ZA "ed_2 ed_3"
local ZB "ed_2 ed_3 un_2 un_3 un_4 employed livpar income"

tempname HE
postfile `HE' str1 decomp str8 outcome str3 wgt byte female str40 term int ord ///
    double(b se pdiff pred) using "resultados/khb_educacion.dta", replace

foreach W in w uw {
    if "`W'" == "w" local wexp "[pweight=wt]"
    else local wexp ""
    foreach o in parent nchild {
        if "`o'" == "parent" local mod logit
        else local mod poisson
        forvalues s = 0/1 {
            foreach D in A B {
                di as text _n "==== KHB educación: `D', `o', female = `s', `W' ===="
                capture noisily khb `mod' `o' postmat_z || `Z`D'' `wexp' if insample & female == `s', ///
                    concomitant(`C1') disentangle summary vce(robust)
                if _rc continue
                tempname B V DIS
                matrix `B' = e(b)
                matrix `V' = e(V)
                * Reduced, Full y Diff (en la fila Diff, pred = % de la asociación total)
                post `HE' ("`D'") ("`o'") ("`W'") (`s') ("Reduced") (1) (`B'[1,1]) (sqrt(`V'[1,1])) (.) (.)
                post `HE' ("`D'") ("`o'") ("`W'") (`s') ("Full")    (2) (`B'[1,2]) (sqrt(`V'[2,2])) (.) (.)
                post `HE' ("`D'") ("`o'") ("`W'") (`s') ("Diff")    (3) (`B'[1,3]) (sqrt(`V'[3,3])) (.) (e(pct_postmat_z))
                post `HE' ("`D'") ("`o'") ("`W'") (`s') ("Rescale") (4) (e(rescale_postmat_z)) (.) (.) (.)
                * Aporte de cada variable de Z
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

* Tabla A5 (Word)
use "resultados/khb_educacion.dta", clear
preserve
    * Educación en conjunto (medio + alto)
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
replace term = "  Employed"                       if term == "employed"
replace term = "  Lives with parents"             if term == "livpar"
replace term = "  Subjective income"              if term == "income"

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
putdocx text ("Table A5. Contribution of education to the change in the postmaterialism coefficient: KHB decompositions")
foreach W in w uw {
    foreach o in parent nchild {
        foreach D in A B {
            local tw = cond("`W'" == "w", "Weighted", "Unweighted")
            local to = cond("`o'" == "parent", "has children (logit)", "number of children (Poisson)")
            local td = cond("`D'" == "A", "M1 to M2 (Z = education)", "M1 to M3 (Z = education + M3 block)")
            putdocx paragraph
            putdocx text ("`tw'. Outcome: `to'. Decomposition: `td'.")
            putdocx table t`W'`o'`D' = data(Term Men Men_pct_diff Men_pct_total Women Women_pct_diff Women_pct_total) ///
                if wgt == "`W'" & outcome == "`o'" & decomp == "`D'", varnames
        }
    }
}
putdocx paragraph
putdocx text ("Coefficients of the postmaterialism index (z); robust standard errors in parentheses. Concomitants in all decompositions: age, age squared and wave fixed effects. Reduced: total association, on the scale of the full model. Full: association net of Z. Difference = Reduced minus Full. pct_diff: each variable's share of the difference. pct_total: each variable's contribution as a percentage of the total association (on the Difference row, the whole difference as a percentage of the total). Rescaling factor: reduced coefficient divided by the coefficient of the model without Z; close to 1 is expected for Poisson.")
putdocx save "tablas/A5_khb_education.docx", replace

capture log close wvs
