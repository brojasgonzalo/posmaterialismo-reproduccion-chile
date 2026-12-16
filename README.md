# Valores a la sombra de estructuras: Posmaterialismo y comportamiento reproductivo

## Idea general

La teoría de la segunda transición demográfica plantea que los valores orientados a la autonomía y la autorrealización compiten con tener hijos. Este análisis explora, de forma correlacional, si en los países de la World Values Survey el posmaterialismo (en el sentido de Inglehart) se asocia con tener hijos, con cuántos hijos se tiene y con las normas sobre los hijos. Usa el archivo longitudinal de la WVS (1989-2022), en hombres y mujeres de 18 a 59 años. Para Chile se hicieron análisis aparte con la WVS ([WVS/](WVS/)) y con la Encuesta Bicentenario UC ([Bicentenario/](Bicentenario/)).

## Datos

Las bases no están en el repositorio.

- **World Values Survey**, archivo longitudinal 1981-2022 (v5.0), olas 2 a 7 (1989-2022). Disponible en [worldvaluessurvey.org](https://www.worldvaluessurvey.org).

Los do-files están en [all_countries/](all_countries/): `analisis_comparado.do` (tener hijos y número de hijos), `normas_hijos.do` (normas) y `blups_continentes.do` (resumen por región).

## Medidas

**Variable explicativa.** El índice de posmaterialismo de 12 ítems (Y001, 0-5), estandarizado sobre todos los países y olas, para que una desviación estándar sea la misma unidad en todos.

**Variables dependientes.**
- Tempo: Tiene hijos (logit).
- Quantum: Número de hijos (Poisson con errores robustos).
- Normas sobre los hijos, que la WVS pregunta en distintos períodos:
  - Antes (1989-2004): ideal de hijos (D017, 0-10; Poisson) y "una mujer necesita tener hijos para realizarse" (D019, sí o no; logit).
  - Ahora (2017-2022): "tener hijos es un deber con la sociedad" (D026_03), de acuerdo o muy de acuerdo (logit).

## Modelos

Tres modelos, estimados país por país y por sexo, siempre sobre la misma muestra:

| Modelo | Covariables |
|---|---|
| M1 | edad, edad al cuadrado, efectos fijos de ola |
| M2 | M1 + educación |
| M3 | M2 + situación de pareja, empleo, vivir con los padres e ingreso subjetivo |

Las variables que se suman en M3 pueden ser consecuencia de tener hijos, por lo que M3 se lee como una asociación condicional y no como un modelo "con controles".

- **Comparación entre modelos.** Se reportan efectos marginales promedio (AME). El aporte de la educación se mide con la descomposición KHB del paso de M1 a M2 (Karlson, Holm y Breen, 2012). La descomposición describe; no prueba mediación causal. Lo más plausible es que la educación anteceda tanto a los valores como a los hijos.
- **Resumen entre países.** Los AME de cada país se promedian con meta-análisis de efectos aleatorios (REML), en total y por región. Una meta-regresión prueba si la asociación varía con características del país calculadas con la misma WVS: posmaterialismo promedio, hijos de las mujeres de 40 a 59 años y porcentaje con educación alta. Los BLUP acercan la estimación de cada país al promedio de su región según su precisión.
- **Tempo.** Un modelo conjunto por sexo (M2) con efectos fijos de país-ola y errores agrupados por país, que interactúa el posmaterialismo con el tramo de edad (18-24, 25-29, 30-34, 35-39, 40-49 y 50-59). Se estima para todos los países y por región.
- **Normas.** Hombres y mujeres juntos, M2 con sexo como control.
- **Ponderación.** Todo se estima con y sin ponderador.

## Resultados

### Tener hijos y número de hijos

97 países en hombres y 98 en mujeres.

- **Promedio de los países.** En M2, una desviación estándar más de posmaterialismo va con 0,8 puntos menos de probabilidad de tener hijos entre los hombres y 1,2 entre las mujeres, y con 0,021 y 0,032 hijos menos. Son asociaciones pequeñas pero distintas de cero.
- **De M1 a M3 la asociación se achica.** Entre las mujeres, en tener hijos pasa de −1,8 puntos (M1) a −1,2 (M2) y −0,4 (M3); en número de hijos, de −0,056 a −0,032 y −0,013. Sin ponderador los resultados son prácticamente iguales.
- **País por país, pocas estimaciones son significativas.** En M2, entre 13 y 26 países por resultado y sexo tienen una asociación negativa significativa, y a lo más 3 una positiva.
- **Regiones.** La asociación es más fuerte en Europa occidental y los países anglosajones (tener hijos: −2,2 puntos en hombres y −2,0 en mujeres) y en Medio Oriente y norte de África. En África subsahariana desaparece; entre los hombres incluso es positiva para tener hijos (+1,0 puntos). América Latina está cerca del promedio entre los hombres y algo por sobre él entre las mujeres.
- **La vía por educación se repite en casi todas partes.** La descomposición KHB de M1 a M2 es negativa en 72 a 89 países según resultado y sexo, y significativa en 26 a 53, más a menudo entre las mujeres.
- **Calendario.** En el modelo conjunto, la asociación entre las mujeres es negativa hasta los 39 años y se apaga desde los 40 (tener hijos: −2,5 puntos entre los 18 y 24 años, −0,8 entre los 35 y 39, cero entre los 50 y 59). Entre los hombres es negativa entre los 25 y 39 años y se reduce después. El patrón apunta más a postergar los hijos que a no tenerlos.
- **Características de los países.** En la meta-regresión de tener hijos, la asociación es más negativa donde hay más educación superior. Considerado eso, ni el nivel de posmaterialismo del país ni su fecundidad agregan. En número de hijos, las características de los países no explican nada.

**Figura 1. Asociación con el número de hijos por tramo de edad**

![AME del posmaterialismo sobre el número de hijos por tramo de edad, todos los países](all_countries/figuras/F4_tempo_regions_nchild.png)

<sub>Fuente: elaboración propia a partir de la World Values Survey, archivo longitudinal, olas 1989-2022. Efectos marginales promedio del posmaterialismo (1 DE) por tramo de edad; Poisson con efectos fijos de país-ola (Chile: de ola), edad, edad al cuadrado y educación. Hombres y mujeres de 18 a 59 años, estimaciones ponderadas, intervalos de confianza al 95%.</sub>

Otras figuras: estimaciones por país ([hijos, hombres](all_countries/figuras/F1_forest_parent_men.png), [hijos, mujeres](all_countries/figuras/F1_forest_parent_women.png), [n° de hijos, hombres](all_countries/figuras/F1_forest_nchild_men.png), [n° de hijos, mujeres](all_countries/figuras/F1_forest_nchild_women.png)), vía por educación ([hijos, hombres](all_countries/figuras/F3_khb_education_parent_men.png), [hijos, mujeres](all_countries/figuras/F3_khb_education_parent_women.png), [n° de hijos, hombres](all_countries/figuras/F3_khb_education_nchild_men.png), [n° de hijos, mujeres](all_countries/figuras/F3_khb_education_nchild_women.png)) y [tramos de edad para tener hijos](all_countries/figuras/F4_tempo_regions_parent.png). Tablas en [all_countries/tablas/](all_countries/tablas/) (T1 a T3, A1 y A2).

### Normas sobre los hijos

63 países por medida, 38 con las tres.

**Homologación.** Las medidas no forman una escala.
- Ideal y maternidad se preguntaron a las mismas personas, pero casi no se correlacionan (r = 0,09 dentro de cada país-ola; alfa = 0,17).
- El deber nunca se preguntó junto con las otras dos. Comparadas con variables que están en ambos períodos, maternidad y deber tienen un perfil parecido (más religiosidad, menos acuerdo con el aborto y, en el deber, más apoyo a la mujer dueña de casa). El ideal de hijos se asocia sobre todo con los hijos propios (r = 0,26).
- Entre países la persistencia es alta: donde más se decía que la mujer necesita hijos es donde hoy más se dice que tener hijos es un deber (r = 0,72, 39 países).

**Figura 2. Maternidad antes y deber ahora, por país**

![Porcentaje que dice que la mujer necesita hijos (1989-2004) y que tener hijos es un deber (2017-2022), por país](all_countries/figuras/H1_levels_before_now.png)

<sub>Fuente: elaboración propia a partir de la World Values Survey, archivo longitudinal, olas 1989-2022. Promedios ponderados por país; hombres y mujeres de 18 a 59 años.</sub>

**Resultados.**
- En el promedio de los países, una desviación estándar más de posmaterialismo va con 2,7 puntos menos de acuerdo con que la mujer necesita hijos y 1,6 menos con que tener hijos es un deber. Con el ideal de hijos la asociación es mínima y positiva (+0,013 hijos); con el número de hijos, negativa (−0,027).
- La maternidad baja en todas las regiones, y las diferencias entre regiones son significativas (p = 0,003): de 4,7 puntos en Europa occidental y los países anglosajones a 1,5-1,8 en Asia del sur y sudeste y en Europa postcomunista. América Latina está en 3,7.
- En el deber solo tres regiones se distinguen de cero (América Latina, Europa occidental y anglosajones, y Asia del sur y sudeste), y las diferencias entre regiones no son significativas (p = 0,09). La dispersión entre países de una misma región (DE de 2,3 puntos) es del tamaño de las distancias entre regiones.
- Los países no mantienen su lugar de una asociación a otra: la asociación con la maternidad y la asociación con el deber no se correlacionan entre países (r = 0,20; p = 0,23; 38 países).

| Región | Necesita hijos (%) | Asociación | Deber (%) | Asociación |
|---|---|---|---|---|
| América Latina y el Caribe | 52 | −3,7*** [8] | 36 | −3,5*** [12] |
| Europa occidental y anglosajones | 22 | −4,7*** [10] | 17 | −1,8* [9] |
| Europa postcomunista y Asia central | 77 | −1,8*** [22] | 48 | 0,0 [11] |
| Asia oriental | 63 | −3,0** [4] | 45 | −1,6 [7] |
| Asia del sur y sudeste | 86 | −1,5* [7] | 69 | −1,8* [11] |
| Medio Oriente y norte de África | 76 | −2,2** [7] | 68 | −0,6 [9] |
| África subsahariana | 73 | −2,8** [5] | 77 | −0,8 [4] |

<sub>Fuente: elaboración propia a partir de la World Values Survey, archivo longitudinal, olas 1989-2022. Porcentajes: promedio simple de los promedios ponderados de cada país. Asociación: cambio en puntos porcentuales por 1 DE de posmaterialismo, M2, hombres y mujeres, ponderado; promedio regional de una meta-regresión de efectos aleatorios (REML), número de países entre corchetes. * p<0,05, ** p<0,01, *** p<0,001.</sub>

**Figura 3. Asociación por región y país**

![AME del posmaterialismo por región, con el BLUP de cada país](all_countries/figuras/B_all.png)

<sub>Fuente: elaboración propia a partir de la World Values Survey, archivo longitudinal, olas 1989-2022. Efectos marginales promedio del posmaterialismo (1 DE), M2, hombres y mujeres de 18 a 59 años, ponderado. Rombos negros: promedio de la región en una meta-regresión de efectos aleatorios (REML), con intervalo de confianza al 95%. Puntos: BLUP de cada país, es decir, su estimación acercada al promedio de la región según su precisión.</sub>

Otras salidas: [AME antes y ahora por país](all_countries/figuras/H2_ame_before_now.png); tablas de homologación (TH), niveles (N1), asociación por región (N2 y N2b, esta última solo con los 38 países con las tres medidas), por país (A3) y BLUP (TB) en [all_countries/tablas/](all_countries/tablas/).

### En conjunto

En casi todos los países, las personas más posmaterialistas tienen algo menos de hijos, pero la diferencia es pequeña y tiene tres rasgos: buena parte coincide con diferencias de educación, se concentra en las mujeres jóvenes y se apaga desde los 40 años, y casi desaparece al comparar personas con la misma situación de pareja. Se parece más a una postergación que a una renuncia a los hijos. Como la educación probablemente antecede tanto a los valores como a los hijos, su peso apunta a un origen común más que a un mecanismo. Es más marcado en Europa occidental y los países anglosajones y no aparece en África subsahariana. Donde el posmaterialismo marca una diferencia más clara es en las normas. En todas las regiones se asocia con rechazar que la mujer necesite hijos para realizarse, y en varias con rechazar que tener hijos sea un deber, pero no con querer menos hijos. Los valores parecen cambiar el sentido que se le da a la maternidad más que el tamaño de familia que se considera deseable. Entre un período y otro, los países mantienen su nivel en esas normas, pero no su lugar en la asociación con el posmaterialismo.

## Notas de armonización

- Se usa el archivo longitudinal de la WVS sin la EVS, por lo que Europa occidental tiene pocos países.
- Un país entra en cada resultado si tiene al menos 300 casos por sexo.
- El ponderador S017 se reescala a media 1 dentro de cada país-ola.
- En la ola 2, cuando falta el nivel educacional (X025R), se construye desde la edad a la que la persona terminó de estudiar (X023R): hasta 15 años es nivel bajo, de 16 a 20 medio y 21 o más alto.
- Siete regiones: América Latina y el Caribe; Europa occidental y países anglosajones; Europa postcomunista y Asia central; Asia oriental; Asia del sur y sudeste; Medio Oriente y norte de África; África subsahariana.
