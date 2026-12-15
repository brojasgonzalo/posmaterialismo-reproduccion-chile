# Valores a la sombra de estructuras: Posmaterialismo y comportamiento reproductivo en Chile

## Idea general

La teoría de la segunda transición demográfica plantea que los valores orientados a la autonomía y la autorrealización compiten con tener hijos. Este análisis explora, de forma correlacional, si en Chile el posmaterialismo (en el sentido de Inglehart) se asocia con tener hijos y con cuántos hijos se tiene. La estimación principal usa la World Values Survey (1990-2018) y se replica con la Encuesta Bicentenario UC (2006-2014), en hombres y mujeres de 18 a 59 años.

## Datos

Las bases no están en el repositorio.

- **World Values Survey**, archivo longitudinal, Chile, olas 1990, 1996, 2000, 2006, 2012 y 2018. Disponible en [worldvaluessurvey.org](https://www.worldvaluessurvey.org).
- **Encuesta Bicentenario UC**, archivos anuales de 2006, 2008, 2009, 2011, 2012, 2013 y 2014 (las olas que preguntan por hijos). Disponible en [encuestabicentenario.uc.cl](https://encuestabicentenario.uc.cl).

## Medidas

**Variable explicativa.** En la WVS, el índice de posmaterialismo de 12 ítems (Y001, 0-5), estandarizado sobre la muestra analítica. El índice de 4 ítems (Y002) se usa como prueba de robustez.

La Encuesta Bicentenario no incluye la batería de Inglehart, así que la réplica es conceptual: usa un índice de actitudes asociadas a la segunda transición demográfica. Es el promedio de los puntajes z de tres ítems: matrimonio homosexual, convivencia sin matrimonio y derecho al aborto (olas 2006, 2008, 2011, 2013 y 2014). La alternativa es usar solo el ítem de aborto, disponible en las 7 olas. 

**Variables dependientes.**
- Tiene hijos (logit).
- Número de hijos (Poisson con errores robustos, consistente para la media aunque no se cumpla media = varianza).
- Número de hijos entre quienes tienen al menos uno (Poisson truncado en cero).

## Modelos

Tres modelos, siempre sobre la misma muestra:

| Modelo | Covariables |
|---|---|
| M1 | edad, edad al cuadrado, efectos fijos de ola |
| M2 | M1 + educación |
| M3 | M2 + situación de pareja, empleo, vivir con los padres e ingreso subjetivo (WVS) o nivel socioeconómico (Bicentenario) |

Las variables que se suman en M3 pueden ser consecuencia de tener hijos, por lo que M3 se lee como una asociación condicional y no como un modelo "con controles".

- **Comparación entre modelos.** Se reportan efectos marginales promedio (AME) y un modelo lineal de probabilidad. No se comparan odds ratios entre logit anidados, porque cambian de escala entre modelos (Mood, 2010). El paso de M2 a M3 se descompone con el método KHB (Karlson, Holm y Breen, 2012). Con el mismo método se mide el aporte de la educación, de dos formas: el paso de M1 a M2 (solo educación) y el paso completo de M1 a M3 (educación junto con el bloque de M3).
- **Tempo.** AME del posmaterialismo por tramo de edad (18-24, 25-29, 30-34, 35-39, 40-49 y 50-59).
- **Sexo.** Hombres y mujeres se estiman por separado. La diferencia entre ambos se prueba en un modelo conjunto totalmente interactuado con sexo.
- **Ponderación.** Todo se estima con y sin ponderador (sufijos `_w` y `_uw`). El ponderador se reescala a media 1 dentro de cada ola.
- **Olas.** Entran como efectos fijos.

Pruebas de robustez:
- sin ponderar
- modelo lineal
- excluyendo 1990 (WVS) o 2014 (Bicentenario)
- edad en años simples
- efectos fijos de cohorte de nacimiento
- solo localidades de 20.000 habitantes o más (WVS)
- edades de 25 a 59
- medida alternativa de valores
- número de hijos con tope en 5 (Bicentenario)
- M3 con y sin ponderar

## Resultados

### World Values Survey

**Figura 1. Posmaterialismo según si la persona tiene hijos**

![Índice de posmaterialismo por ola, según tenencia de hijos](WVS/figuras/F1_postmat_by_parenthood.png)

<sub>Fuente: elaboración propia a partir de la World Values Survey, Chile, olas 1990-2018. Promedios ponderados del índice de posmaterialismo de 12 ítems; hombres y mujeres de 18 a 59 años.</sub>

Promedio del índice de 12 ítems (0-5) en cada ola, entre quienes tienen hijos (línea continua) y quienes no (línea punteada), con ponderador.
- Entre los hombres, quienes no tienen hijos tienen un índice más alto en todas las olas. Entre las mujeres pasa lo mismo en todas las olas salvo 2012.
- La brecha es bruta: quienes no tienen hijos son en promedio más jóvenes, y la figura no descuenta la edad. Eso lo hacen los modelos.
- No hay una tendencia ascendente del posmaterialismo en el período: entre los hombres, el índice es más bajo en 2018 que en 1990.

**Figura 2. Asociación por tramo de edad**

![AME del posmaterialismo por tramo de edad](WVS/figuras/F2_tempo_age_w.png)

<sub>Fuente: elaboración propia a partir de la World Values Survey, Chile, 1990-2018. Efectos marginales promedio del modelo M2 (logit para tener hijos, Poisson para número de hijos) con interacción entre posmaterialismo y tramo de edad; controles de edad, ola y educación. Estimaciones ponderadas, intervalos de confianza al 95%.</sub>

AME por tramo de edad, de un modelo M2 que interactúa la medida de valores con el tramo de edad. Si el posmaterialismo atrasara la llegada de los hijos sin cambiar cuántos se tienen al final, se esperaría una asociación negativa en los tramos jóvenes que se apaga en los mayores.
- Solo dos estimaciones se distinguen de cero, ambas en mujeres.
  - Entre los 18 y 24 años, una desviación estándar más de posmaterialismo va con 5,4 puntos porcentuales menos de probabilidad de tener hijos (IC: −9,3 a −1,5).
  - Entre los 35 y 39 años, va con 0,14 hijos menos (IC: −0,26 a −0,01).
- Desde los 25 años, la asociación con tener hijos es prácticamente cero en ambos sexos.
- Las pruebas conjuntas de que la asociación cambia con la edad no son significativas (p entre 0,06 y 0,82). Con 24 estimaciones en la figura, que dos salgan significativas... puede deberse al azar.

Versión sin ponderar: [F2_tempo_age_uw.png](WVS/figuras/F2_tempo_age_uw.png).

**Figura 3. Robustez**

![AME del posmaterialismo bajo especificaciones alternativas](WVS/figuras/F3_robustness.png)

<sub>Fuente: elaboración propia a partir de la World Values Survey, Chile, 1990-2018. Efectos marginales promedio de los modelos M2 (y M3 donde se indica), logit para tener hijos y Poisson para número de hijos, bajo especificaciones alternativas. Intervalos de confianza al 95%.</sub>

Cada fila es una forma distinta de estimar M2; la primera es la especificación principal.
- Ninguna de las 44 estimaciones es significativa al 5%.
- Los intervalos descartan asociaciones grandes. Por cada desviación estándar, el efecto no pasa de unos ±2,5 puntos porcentuales en la probabilidad de tener hijos ni de alrededor de una décima de hijo.
- El resultado no depende del ponderador, de la forma del modelo, de incluir 1990, de cómo se controla la edad, de agregar la cohorte de nacimiento, de la cobertura urbana ni del índice usado.
- Entre las mujeres, la leve asociación negativa con tener hijos desaparece al excluir a las menores de 25 años, en línea con la figura 2.
- Las filas de M3 corren las estimaciones hacia valores positivos. Es el efecto de comparar personas con la misma situación de pareja (ver tabla T5).

### Encuesta Bicentenario

**Figura 1. Valores familiares según si la persona tiene hijos**

![Índice de valores familiares por año, según tenencia de hijos](Bicentenario/figuras/F1_values_by_parenthood_indice.png)

<sub>Fuente: elaboración propia a partir de la Encuesta Bicentenario UC, 2006-2014. Promedios ponderados del índice de valores familiares liberales (matrimonio homosexual, convivencia y aborto); hombres y mujeres de 18 a 59 años.</sub>

Promedio del índice de valores familiares liberales (z) en los años que lo tienen (2006, 2008, 2011, 2013 y 2014), con ponderador.
- Quienes no tienen hijos son más liberales en todos los años.
- Ambos grupos se liberalizan en el período, sobre todo entre 2011 y 2013.
- Entre las mujeres la brecha se cierra en 2014; entre los hombres se amplía hacia el final.
- Igual que en la WVS, la brecha es bruta y no descuenta la edad.

**Figura 2. Asociación por tramo de edad**

![AME de la medida de valores por tramo de edad](Bicentenario/figuras/F2_tempo_age_indice_w.png)

<sub>Fuente: elaboración propia a partir de la Encuesta Bicentenario UC, 2006-2014. Efectos marginales promedio del modelo M2 (logit para tener hijos, Poisson para número de hijos) con interacción entre el índice de valores y tramo de edad; controles de edad, año de encuesta y educación. Estimaciones ponderadas, intervalos de confianza al 95%.</sub>

- Ninguna estimación por tramo de edad se distingue de cero, y las pruebas conjuntas tampoco son significativas (p entre 0,21 y 0,87).
- No se replica la asociación negativa de las mujeres de 18 a 24 años que aparece en la WVS: en Bicentenario esa estimación es positiva (+2,5 puntos) y no significativa.

Versión sin ponderar: [F2_tempo_age_indice_uw.png](Bicentenario/figuras/F2_tempo_age_indice_uw.png).

**Figura 3. Robustez**

![AME de la medida de valores bajo especificaciones alternativas](Bicentenario/figuras/F3_robustness_indice.png)

<sub>Fuente: elaboración propia a partir de la Encuesta Bicentenario UC, 2006-2014. Efectos marginales promedio de los modelos M2 (y M3 donde se indica), logit para tener hijos y Poisson para número de hijos, bajo especificaciones alternativas. Intervalos de confianza al 95%.</sub>

Misma lógica que la figura 3 de la WVS, con la medida de valores de Bicentenario.
- En la especificación principal ninguna estimación se distingue de cero. Hombres: 0,0 puntos en la probabilidad de tener hijos y +0,001 hijos. Mujeres: +0,8 puntos y −0,03 hijos.
- Solo dos de las 42 estimaciones son significativas al 5%, ambas en mujeres:
  - con M3 sin ponderar, la probabilidad de tener hijos (+1,3 puntos);
  - con la medida alternativa (solo aborto), el número de hijos (−0,06).
- En el número de hijos, las estimaciones de las mujeres son negativas en todas las especificaciones (entre −0,01 y −0,06), aunque casi nunca significativas.

## Conclusiones

**No hay una asociación robusta entre valores y comportamiento reproductivo.** En ninguna de las dos encuestas el posmaterialismo (WVS) ni los valores familiares liberales (Bicentenario) se asocian de forma consistente con tener hijos o con cuántos se tienen. Las estimaciones principales están cerca de cero, y los intervalos descartan asociaciones grandes: a lo más unos 2,5 puntos porcentuales en la probabilidad de tener hijos y alrededor de una décima de hijo por cada desviación estándar.

**Las pocas señales que aparecen están en las mujeres.** Van en la dirección que plantea la segunda transición demográfica:
- En la WVS, las mujeres de 18 a 24 años más posmaterialistas tienen menor probabilidad de tener hijos (−5,4 puntos porcentuales).
- En Bicentenario, las estimaciones del número de hijos de las mujeres son negativas en todas las especificaciones.
- Entre los hombres no hay señal en ninguna de las dos bases.

**Pero son atisbos, no un hallazgo.**
- No se repiten en ambas encuestas: el resultado de las mujeres jóvenes de la WVS no aparece en Bicentenario.
- Casi nunca son significativos, y las pruebas conjuntas de variación por edad tampoco lo son.
- En la WVS la señal se concentra en las más jóvenes y desaparece desde los 25 años. Si se confirmara, apuntaría a un tema de calendario (postergar los hijos) más que a no tenerlos.

**Lo estructural pesa mucho más que los valores.**
- La situación de pareja es por lejos el factor más asociado a tener hijos: las personas solteras tienen entre 2% y 6% de las odds de quienes están casadas, en ambas bases y en ambos sexos.
- Entre las mujeres, la educación alta reduce las odds de tener hijos a la mitad o menos.
- Al comparar personas con la misma situación de pareja, la asociación de los valores se corre hacia arriba. En la WVS, la descomposición KHB muestra que ese movimiento viene sobre todo de la soltería (63% del cambio en hombres y 84% en mujeres; en ellas el cambio es significativo). No significa que las personas posmaterialistas tengan más hijos: es el efecto de comparar dentro de una misma situación de pareja, que además puede ser consecuencia de tener hijos.

**Parte de la asociación negativa pasa por la educación.** Es el resultado más consistente del análisis: aparece en ambas encuestas, en ambos sexos y con y sin ponderador.
- Las personas más posmaterialistas o más liberales tienen más educación, y las más educadas tienen menos hijos. La descomposición KHB del paso de M1 a M2 muestra que esa vía es negativa en los 16 casos (2 encuestas, 2 resultados, 2 sexos, con y sin ponderador) y significativa en 15. Es más fuerte entre las mujeres.
- Antes de considerar la educación, la asociación negativa en las mujeres es significativa en dos casos: tener hijos en la WVS (−13,9% en las odds) y número de hijos en Bicentenario (−3,9%). En ambos, alrededor de la mitad o más de esa asociación se debe a diferencias educativas, y lo que queda deja de ser significativo.
- Al comparar personas con la misma educación, la asociación de los valores queda cerca de cero y en ningún caso es significativa. En Bicentenario, entre las mujeres, incluso se vuelve levemente positiva.
- En el paso completo de M1 a M3, la educación explica entre un quinto y la mitad del cambio; el resto corresponde sobre todo a la situación de pareja.

| Encuesta | Resultado | Sexo | Total, sin considerar educación | Neta de educación | Vía educación |
|---|---|---|---|---|---|
| WVS | Tener hijos | Hombres | −1,7% | +3,0% | −4,6%*** |
| WVS | Tener hijos | Mujeres | −13,9%* | −7,8% | −6,5%*** |
| WVS | N° de hijos | Hombres | +0,8% | +1,9% | −1,1%*** |
| WVS | N° de hijos | Mujeres | −2,5% | −0,2% | −2,3%*** |
| Bicentenario | Tener hijos | Hombres | −3,8% | +0,3% | −4,1%** |
| Bicentenario | Tener hijos | Mujeres | −0,9% | +7,4% | −7,7%*** |
| Bicentenario | N° de hijos | Hombres | −1,5% | +0,0% | −1,6%*** |
| Bicentenario | N° de hijos | Mujeres | −3,9%** | −1,6% | −2,3%*** |

<sub>Fuente: elaboración propia a partir de la World Values Survey (Chile, 1990-2018) y la Encuesta Bicentenario UC (2006-2014). Descomposición KHB entre los modelos M1 (edad, edad al cuadrado y ola) y M2 (M1 + educación); logit para tener hijos y Poisson para número de hijos, con errores estándar robustos. Hombres y mujeres de 18 a 59 años, estimaciones ponderadas. * p<0,05, ** p<0,01, *** p<0,001.</sub>


Esta descomposición describe; no prueba mediación causal. Lo más plausible es que la educación anteceda tanto a los valores como a los hijos, y en ese caso hay que leerla como un factor de confusión.

los resultados son coherentes con la idea de que los valores operan a la sombra de las estructuras. En chile, quién tiene hijos y cuántos depende sobre todo de la situación de pareja y de la educación, y los valores aportan, a lo más, matices de calendario entre las mujeres jóvenes.

## Todos los países de la WVS

El mismo diseño se aplicó a todos los países de la WVS (archivo longitudinal, olas 1989-2022). Se estima país por país y se resume por región con meta-análisis de efectos aleatorios. Además se agregaron tres normas sobre los hijos que la WVS pregunta en distintos períodos. Los do-files están en [all_countries/](all_countries/): `analisis_comparado.do` (tener hijos y número de hijos), `normas_hijos.do` (normas) y `blups_continentes.do` (resumen por región).

### Tener hijos y número de hijos

97 países en hombres y 98 en mujeres. Mismos modelos M1 a M3 que en Chile.

- **Promedio de los países.** En M2, una desviación estándar más de posmaterialismo va con 0,8 puntos menos de probabilidad de tener hijos entre los hombres y 1,2 entre las mujeres, y con 0,021 y 0,032 hijos menos. Son asociaciones pequeñas pero distintas de cero, y caen dentro del rango que las estimaciones de Chile no alcanzaban a descartar.
- **De M1 a M3 la asociación se achica.** Entre las mujeres, en tener hijos pasa de −1,8 puntos (M1) a −1,2 (M2) y −0,4 (M3); en número de hijos, de −0,056 a −0,032 y −0,013. Sin ponderador los resultados son prácticamente iguales.
- **País por país, pocas estimaciones son significativas.** En M2, entre 13 y 26 países por resultado y sexo tienen una asociación negativa significativa, y a lo más 3 una positiva.
- **Regiones.** La asociación es más fuerte en Europa occidental y los países anglosajones (tener hijos: −2,2 puntos en hombres y −2,0 en mujeres) y en Medio Oriente y norte de África. En África subsahariana desaparece; entre los hombres incluso es positiva para tener hijos (+1,0 puntos). América Latina está cerca del promedio entre los hombres y algo por sobre él entre las mujeres.
- **Chile está entre los países con la asociación más débil.** Ninguna de sus cuatro estimaciones de M2 es significativa. En número de hijos de los hombres es positiva (+0,029; puesto 87 de 97, de más negativo a más positivo).
- **La vía por educación se repite en casi todas partes.** La descomposición KHB de M1 a M2 es negativa en 72 a 89 países según resultado y sexo, y significativa en 26 a 53, más a menudo entre las mujeres. En Chile es significativa en los cuatro casos. El resultado más consistente de Chile es un patrón general.
- **Calendario.** En un modelo conjunto con efectos fijos de país-ola, la asociación entre las mujeres es negativa hasta los 39 años y se apaga desde los 40 (tener hijos: −2,5 puntos entre los 18 y 24 años, −0,8 entre los 35 y 39, cero entre los 50 y 59). Entre los hombres es negativa entre los 25 y 39 años y se reduce después. El patrón apunta más a postergar los hijos que a no tenerlos, en línea con la señal de las mujeres jóvenes en Chile.
- **Características de los países.** En la meta-regresión de tener hijos, la asociación es más negativa donde hay más educación superior. Considerado eso, ni el nivel de posmaterialismo del país ni su fecundidad agregan. En número de hijos, las características de los países no explican nada.

**Figura 1. Asociación con el número de hijos por tramo de edad**

![AME del posmaterialismo sobre el número de hijos por tramo de edad, todos los países](all_countries/figuras/F4_tempo_regions_nchild.png)

<sub>Fuente: elaboración propia a partir de la World Values Survey, archivo longitudinal, olas 1989-2022. Efectos marginales promedio del posmaterialismo (1 DE) por tramo de edad; Poisson con efectos fijos de país-ola (Chile: de ola), edad, edad al cuadrado y educación. Hombres y mujeres de 18 a 59 años, estimaciones ponderadas, intervalos de confianza al 95%.</sub>

Otras figuras: estimaciones por país ([hijos, hombres](all_countries/figuras/F1_forest_parent_men.png), [hijos, mujeres](all_countries/figuras/F1_forest_parent_women.png), [n° de hijos, hombres](all_countries/figuras/F1_forest_nchild_men.png), [n° de hijos, mujeres](all_countries/figuras/F1_forest_nchild_women.png)), vía por educación ([hijos, hombres](all_countries/figuras/F3_khb_education_parent_men.png), [hijos, mujeres](all_countries/figuras/F3_khb_education_parent_women.png), [n° de hijos, hombres](all_countries/figuras/F3_khb_education_nchild_men.png), [n° de hijos, mujeres](all_countries/figuras/F3_khb_education_nchild_women.png)) y [tramos de edad para tener hijos](all_countries/figuras/F4_tempo_regions_parent.png). Tablas en [all_countries/tablas/](all_countries/tablas/) (T1 a T3, A1 y A2).

### Normas sobre los hijos

- **Antes (1989-2004):** ideal de hijos (D017, 0-10) y "una mujer necesita tener hijos para realizarse" (D019, sí o no).
- **Ahora (2017-2022):** "tener hijos es un deber con la sociedad" (D026_03), de acuerdo o muy de acuerdo.

63 países por medida, 38 con las tres; Chile está en todas. Hombres y mujeres juntos, M2, con sexo como control.

**Homologación.** Las medidas no forman una escala.
- Ideal y maternidad se preguntaron a las mismas personas, pero casi no se correlacionan (r = 0,09 dentro de cada país-ola; alfa = 0,17; en Chile r = 0,06).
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
- **Chile.** En la maternidad es el país latinoamericano donde menos baja. En el deber es el tercero más negativo de la región y el cuarto de los 63, aunque su estimación es imprecisa (−7,3 puntos, e.e. 2,4). En el ideal y en el número de hijos está cerca de cero.

| Región | Necesita hijos (%) | Asociación | Deber (%) | Asociación |
|---|---|---|---|---|
| América Latina y el Caribe | 52 | −3,7*** [8] | 36 | −3,5*** [12] |
| Europa occidental y anglosajones | 22 | −4,7*** [10] | 17 | −1,8* [9] |
| Europa postcomunista y Asia central | 77 | −1,8*** [22] | 48 | 0,0 [11] |
| Asia oriental | 63 | −3,0** [4] | 45 | −1,6 [7] |
| Asia del sur y sudeste | 86 | −1,5* [7] | 69 | −1,8* [11] |
| Medio Oriente y norte de África | 76 | −2,2** [7] | 68 | −0,6 [9] |
| África subsahariana | 73 | −2,8** [5] | 77 | −0,8 [4] |
| Chile | 62 | −2,1* (−2,5) | 36 | −7,3** (−5,3) |

<sub>Fuente: elaboración propia a partir de la World Values Survey, archivo longitudinal, olas 1989-2022. Porcentajes: promedio simple de los promedios ponderados de cada país. Asociación: cambio en puntos porcentuales por 1 DE de posmaterialismo, M2, hombres y mujeres, ponderado; promedio regional de una meta-regresión de efectos aleatorios (REML), número de países entre corchetes. Chile: estimación propia y BLUP entre paréntesis. * p<0,05, ** p<0,01, *** p<0,001.</sub>

**Figura 3. Asociación por región y país**

![AME del posmaterialismo por región, con el BLUP de cada país](all_countries/figuras/B_all.png)

<sub>Fuente: elaboración propia a partir de la World Values Survey, archivo longitudinal, olas 1989-2022. Efectos marginales promedio del posmaterialismo (1 DE), M2, hombres y mujeres de 18 a 59 años, ponderado. Rombos negros: promedio de la región en una meta-regresión de efectos aleatorios (REML), con intervalo de confianza al 95%. Puntos: BLUP de cada país, es decir, su estimación acercada al promedio de la región según su precisión.</sub>

Otras salidas: [AME antes y ahora por país](all_countries/figuras/H2_ame_before_now.png); tablas de homologación (TH), niveles (N1), asociación por región (N2 y N2b, esta última solo con los 38 países con las tres medidas), por país (A3) y BLUP (TB) en [all_countries/tablas/](all_countries/tablas/).

## Notas de armonización

**WVS**
- En 1990 no se preguntó el nivel educacional (X025R). Para esa ola se construye desde la edad a la que la persona terminó de estudiar (X023R): hasta 15 años es nivel bajo, de 16 a 20 medio y 21 o más alto. Los cortes se validaron contra X025R en las olas 1996-2012, que tienen ambas variables.
- Las muestras de 1990 a 2006 solo incluyen localidades de 20.000 habitantes o más; las de 2012 y 2018 incluyen localidades más pequeñas.
- El número de hijos tiene tope en "5 o más".
- El ponderador S017 vale 1 para todos los casos en 1990 y 2012.

**Encuesta Bicentenario**
- En 2011 y 2012, la pregunta por número de hijos se salta a quienes no tienen hijos. Esos casos se codifican como 0; tienen el perfil de las personas sin hijos de 2008 y 2013.
- En 2014 solo se pregunta si tiene hijos (no cuántos) y no se pregunta la actividad del entrevistado. El empleo lleva una categoría "no preguntado" para 2014, que queda absorbida por el efecto fijo de esa ola.
- El archivo original de 2009 trae 249 filas vacías, que se eliminan.
- Educación (3 niveles) y situación de pareja (4 categorías) se armonizan con las mismas categorías que en la WVS.
- Las olas 2016 a 2023 no preguntan por hijos propios. 2024 sí pregunta y trae los ítems de valores, pero no se incluye en esta versión. 2025 pregunta por hijos pero no trae los ítems de valores.

**Todos los países**
- Se usa el archivo longitudinal de la WVS (1981-2022, v5.0) sin la EVS, por lo que Europa occidental tiene pocos países.
- Olas 2 a 7 (1989-2022). Un país entra en cada resultado si tiene al menos 300 casos por sexo.
- El índice de posmaterialismo se estandariza sobre todos los países y olas, para que una desviación estándar sea la misma unidad en todos.
- El ponderador S017 se reescala a media 1 dentro de cada país-ola.
- En la ola 2, cuando falta X025R, la educación se arma desde X023R con los mismos cortes que en Chile 1990.
- Siete regiones: América Latina y el Caribe; Europa occidental y países anglosajones; Europa postcomunista y Asia central; Asia oriental; Asia del sur y sudeste; Medio Oriente y norte de África; África subsahariana.
