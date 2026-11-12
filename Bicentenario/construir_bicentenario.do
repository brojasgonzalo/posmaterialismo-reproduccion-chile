/*==============================================================================
  CONSTRUIR_BICENTENARIO.DO
  Base para replicar el análisis WVS con la Encuesta Bicentenario UC.

  Olas que preguntan por hijos: 2006, 2008, 2009, 2011, 2012 y 2013 (número de
  hijos) y 2014 (solo si tiene hijos). Hombres y mujeres de todas las edades;
  el filtro de edad se aplica en analisis_bicentenario.do.
  Las olas 2016-2023 no preguntan por hijos propios. 2024 sí pregunta (f37,
  f38) y trae los ítems de valores, pero se dejó fuera el 12-11-2026: deja un
  salto de diez años en la serie. 2025 pregunta por hijos pero no trae los
  ítems de valores.

  Se arma directo desde los archivos anuales y no desde bicentenario_panel.dta,
  porque ese panel:
    - deja como missing a quienes no tienen hijos en 2011 y 2012. La pregunta
      de número de hijos se salta a quienes no tienen. Verificado el 11-11-2026:
      esos casos tienen el perfil de las personas sin hijos de 2008 y 2013
      (edad media 32-35, 70-80% solteros sin pareja),
    - no armoniza educación ni estado civil (en 2006 la educación además quedó
      mal leída),
    - arrastra 249 filas vacías del archivo original de 2009.

  La Bicentenario no trae la batería de posmaterialismo de Inglehart en
  ninguna de estas olas. Para la réplica se guardan tres actitudes asociadas a
  la segunda transición demográfica (matrimonio homosexual, convivencia y
  aborto); cuál se usa se decide en analisis_bicentenario.do.

  Salida: datos/bicentenario_reproduccion.dta
==============================================================================*/

version 17
clear all
set more off

*=============================================================
**# [1] CONFIGURACION
*=============================================================
global SRC "C:\Users\gonza\Dropbox\Proyectos personales\01.- Desarrollo investigación\Quintero, Bustamante\Datos\Encuesta Bicentenario\Conjunto de datos"
global OUT "C:\Users\gonza\Dropbox\Proyectos personales\01.- Desarrollo investigación\Análisis masculinidades\Artículo\Bicentenario\datos"
capture mkdir "$OUT"

* Variables comunes que deja cada bloque anual
*   female age pond nchild parent educ_raw ecivil_raw activ_raw gse_raw
*   homo conviv aborto_raw
* Convenciones:
*   educ_raw   : escala 1-10 de Bicentenario (1-3 hasta básica completa,
*                4-5 media, 6 o más superior técnica o universitaria);
*                NS/NR a missing en cada ola
*   ecivil_raw : escala 1-8 (1 soltero sin pareja, 2 soltero con pareja,
*                3 casado, 4 vuelto a casar, 5 separado sin pareja,
*                6 separado con pareja, 7 viudo sin pareja, 8 viudo con pareja)
*   activ_raw  : 1-3 trabaja; 4-10 no trabaja
*   homo, conviv : 1-5, 5 = posición más liberal
*   aborto_raw : 1 bajo cualquier circunstancia, 2 solo en algunas, 3 en ninguna
local KEEP year female age pond nchild parent educ_raw ecivil_raw activ_raw gse_raw homo conviv aborto_raw


*=============================================================
**# [2] OLAS
*=============================================================

* ---------- 2006 (actitudes: 1 = muy en desacuerdo ... 5 = muy de acuerdo) ----------
use "$SRC/bicentenario_2006.dta", clear
gen int    year       = 2006
gen byte   female     = (sexo == 2) if inlist(sexo, 1, 2)
gen int    age        = edad
gen double pond       = pond_x
gen byte   nchild     = p7 if inrange(p7, 0, 30)
gen byte   parent     = .
gen byte   educ_raw   = p22a if inrange(p22a, 1, 9)        // 10 = NS/NR (en 2006 la escala llega a 9 = postgrado)
gen byte   ecivil_raw = p2 if inrange(p2, 1, 8)
gen byte   activ_raw  = p73_2 if inrange(p73_2, 1, 10)
gen byte   gse_raw    = gse_x if inrange(gse_x, 1, 5)       // 2006: 4 = DE
gen byte   homo       = p13g if inrange(p13g, 1, 5)          // frase liberal: queda igual
gen byte   conviv     = 6 - p13e if inrange(p13e, 1, 5)      // frase conservadora: se invierte
gen byte   aborto_raw = p14 if inrange(p14, 1, 3)
keep `KEEP'
tempfile y2006
save `y2006'

* ---------- 2008 (actitudes: 1 = muy de acuerdo ... 5 = muy en desacuerdo) ----------
use "$SRC/bicentenario_2008.dta", clear
gen int    year       = 2008
gen byte   female     = (q258 == 2) if inlist(q258, 1, 2)
gen int    age        = q260
gen double pond       = pond_x
gen byte   nchild     = q167 if inrange(q167, 0, 30)
gen byte   parent     = .
gen byte   educ_raw   = q159 if inrange(q159, 1, 10)         // 12 = NS/NR
gen byte   ecivil_raw = q160 if inrange(q160, 1, 8)
gen byte   activ_raw  = q178 if inrange(q178, 1, 10)
gen byte   gse_raw    = gse_x if inrange(gse_x, 1, 5)
gen byte   homo       = 6 - q20 if inrange(q20, 1, 5)        // frase liberal: se invierte
gen byte   conviv     = q18 if inrange(q18, 1, 5)            // frase conservadora: queda igual
gen byte   aborto_raw = q10 if inrange(q10, 1, 3)
keep `KEEP'
tempfile y2008
save `y2008'

* ---------- 2009 (sin ítems de homosexualidad ni convivencia) ----------
use "$SRC/bicentenario_2009.dta", clear
drop if missing(q189)                                        // 249 filas vacías en el archivo original
gen int    year       = 2009
gen byte   female     = (q189 == 2) if inlist(q189, 1, 2)
gen int    age        = q191
gen double pond       = pond_x if pond_x < 1e10
gen byte   nchild     = q1 if inrange(q1, 0, 30)
gen byte   parent     = .
gen byte   educ_raw   = q155 if inrange(q155, 1, 10)         // 99 = NS/NR
gen byte   ecivil_raw = q158 if inrange(q158, 1, 8)
gen byte   activ_raw  = q170 if inrange(q170, 1, 10)         // 11 = no aplica, 99 = NS/NR
gen byte   gse_raw    = gse_x if inrange(gse_x, 1, 5)
gen byte   homo       = .
gen byte   conviv     = .
gen byte   aborto_raw = q52 if inrange(q52, 1, 3)
keep `KEEP'
tempfile y2009
save `y2009'

* ---------- 2011 (actitudes: 1 = muy de acuerdo ... 5 = muy en desacuerdo) ----------
use "$SRC/bicentenario_2011.dta", clear
gen int    year       = 2011
gen byte   female     = (q219 == 2) if inlist(q219, 1, 2)
gen int    age        = q220
gen double pond       = pond_x
* q1 se salta a quienes no tienen hijos: el missing es 0 hijos (no hay código NS/NR)
gen byte   nchild     = q1 if inrange(q1, 1, 30)
replace    nchild     = 0 if missing(q1)
gen byte   parent     = .
gen byte   educ_raw   = q193 if inrange(q193, 1, 10)         // 12 = NS/NR
gen byte   ecivil_raw = q199 if inrange(q199, 1, 8)          // q199 tiene las 8 categorías; estadocivil viene agrupada
gen byte   activ_raw  = q200 if inrange(q200, 1, 10)         // q200 = entrevistado (q201 es otra persona del hogar)
gen byte   gse_raw    = gse_x if inrange(gse_x, 1, 5)
gen byte   homo       = 6 - q62 if inrange(q62, 1, 5)
gen byte   conviv     = q61 if inrange(q61, 1, 5)
gen byte   aborto_raw = q55 if inrange(q55, 1, 3)
keep `KEEP'
tempfile y2011
save `y2011'

* ---------- 2012 (sin ítems de homosexualidad ni convivencia) ----------
use "$SRC/bicentenario_2012.dta", clear
gen int    year       = 2012
gen byte   female     = (q236 == 2) if inlist(q236, 1, 2)
gen int    age        = q237
gen double pond       = pond_x
* q215 se salta a quienes no tienen hijos: el missing de sistema es 0 hijos; 99 (NS/NR) queda missing
gen byte   nchild     = q215 if inrange(q215, 1, 30)
replace    nchild     = 0 if missing(q215)
gen byte   parent     = .
gen byte   educ_raw   = q209 if inrange(q209, 1, 10)         // 99 = NS/NR
gen byte   ecivil_raw = q216 if inrange(q216, 1, 8)
gen byte   activ_raw  = q217 if inrange(q217, 1, 10)         // 11 = no aplica, 99 = NS/NR
gen byte   gse_raw    = gse_x if inrange(gse_x, 1, 5)
gen byte   homo       = .
gen byte   conviv     = .
gen byte   aborto_raw = q153 if inrange(q153, 1, 3)
keep `KEEP'
tempfile y2012
save `y2012'

* ---------- 2013 (actitudes: 1 = muy de acuerdo ... 5 = muy en desacuerdo) ----------
use "$SRC/bicentenario_2013.dta", clear
gen int    year       = 2013
gen byte   female     = (q250 == 2) if inlist(q250, 1, 2)
gen int    age        = q253
gen double pond       = pond_x
gen byte   nchild     = q222 if inrange(q222, 0, 30)         // 99 = NS/NR
gen byte   parent     = .
gen byte   educ_raw   = q217 if inrange(q217, 1, 10)         // 99 = NS/NR
gen byte   ecivil_raw = q224 if inrange(q224, 1, 8)          // 9 = NS/NR (88 casos)
gen byte   activ_raw  = q225 if inrange(q225, 1, 10)
gen byte   gse_raw    = gse_x if inrange(gse_x, 1, 5)
gen byte   homo       = 6 - q70 if inrange(q70, 1, 5)
gen byte   conviv     = q69 if inrange(q69, 1, 5)
gen byte   aborto_raw = q72 if inrange(q72, 1, 3)
keep `KEEP'
tempfile y2013
save `y2013'

* ---------- 2014 (solo "tiene hijos"; sin pregunta de actividad del entrevistado) ----------
use "$SRC/bicentenario_2014.dta", clear
gen int    year       = 2014
gen byte   female     = (sexo == 2) if inlist(sexo, 1, 2)
gen int    age        = edad
gen double pond       = pond_x
gen byte   nchild     = .
gen byte   parent     = (f1 == 1) if inlist(f1, 1, 2)
gen byte   educ_raw   = cp_1 if inrange(cp_1, 1, 10)         // 99 = NS/NR
gen byte   ecivil_raw = cp_3 if inrange(cp_3, 1, 8)          // 99 = NS/NR
gen byte   activ_raw  = .                                    // cp_5 es aporte al ingreso, no actividad
gen byte   gse_raw    = gse_x if inrange(gse_x, 1, 5)
gen byte   homo       = 6 - f23 if inrange(f23, 1, 5)
gen byte   conviv     = f24 if inrange(f24, 1, 5)
gen byte   aborto_raw = f28 if inrange(f28, 1, 3)
keep `KEEP'
tempfile y2014
save `y2014'


*=============================================================
**# [3] APILAR Y ARMONIZAR
*=============================================================

use `y2006', clear
foreach y in 2008 2009 2011 2012 2013 2014 {
    append using `y`y''
}

replace parent = (nchild > 0) if !missing(nchild)

* Educación en 3 niveles, equivalente a X025R de la WVS
gen byte educ3 = .
replace educ3 = 1 if inrange(educ_raw, 1, 3)
replace educ3 = 2 if inrange(educ_raw, 4, 5)
replace educ3 = 3 if inrange(educ_raw, 6, 10)

* Situación de pareja, mismas 4 categorías que en la WVS
gen byte union = .
replace union = 1 if inlist(ecivil_raw, 3, 4)
replace union = 2 if inlist(ecivil_raw, 2, 6, 8)
replace union = 3 if inlist(ecivil_raw, 5, 7)
replace union = 4 if ecivil_raw == 1

gen byte employed = inrange(activ_raw, 1, 3) if !missing(activ_raw)

* Nivel socioeconómico (asignado por el encuestador) en 3 grupos
gen byte gse3 = .
replace gse3 = 1 if inlist(gse_raw, 1, 2)
replace gse3 = 2 if gse_raw == 3
replace gse3 = 3 if inlist(gse_raw, 4, 5)

* Aborto: 3 = bajo cualquier circunstancia (más liberal), 1 = en ninguna
gen byte aborto_lib = 4 - aborto_raw if inrange(aborto_raw, 1, 3)

* Etiquetas (en inglés para las salidas del artículo)
label define female   0 "Men" 1 "Women"
label define educ3    1 "Low" 2 "Middle" 3 "High"
label define union    1 "Married" 2 "Cohabiting" 3 "Separated, divorced or widowed" 4 "Single, never married"
label define employed 0 "Not employed" 1 "Employed"
label define gse3     1 "High (ABC1-C2)" 2 "Middle (C3)" 3 "Low (D-E)"
label values female female
label values educ3 educ3
label values union union
label values employed employed
label values gse3 gse3

label var year       "Survey year"
label var female     "Women"
label var age        "Age"
label var pond       "Design weight (original)"
label var nchild     "Number of children"
label var parent     "Has children"
label var educ3      "Education"
label var union      "Union status"
label var employed   "Employment"
label var gse3       "Socioeconomic status (interviewer-coded)"
label var homo       "Same-sex couples should be able to marry (1-5, 5 = agree)"
label var conviv     "Cohabiting couples should marry when they have children (1-5, 5 = disagree)"
label var aborto_lib "Abortion should be a woman's right (1 = never, 2 = some circumstances, 3 = any)"
label var educ_raw   "Education, original scale"
label var ecivil_raw "Marital status, original scale"
label var activ_raw  "Main activity, original scale"
label var gse_raw    "Socioeconomic group, original"
label var aborto_raw "Abortion, original coding"

order year female age pond nchild parent educ3 union employed gse3 homo conviv aborto_lib
compress
save "$OUT/bicentenario_reproduccion.dta", replace

* Control rápido de cobertura por ola
tab year female
tabstat parent nchild homo conviv aborto_lib educ3 union employed gse3, by(year) stat(n) nototal
