# Valores a la sombra de estructuras: Posmaterialismo y comportamiento reproductivo

## Problema y pregunta de investigación

La fecundidad cayó bajo el nivel de reemplazo en buena parte del mundo. La teoría de la segunda transición demográfica (STD) lo atribuye en parte a un cambio de valores, en el que la autonomía individual y la autorrealización compiten con tener hijos (van de Kaa, 1987; Lesthaeghe, 2010). Una forma de medir ese cambio es el posmaterialismo de Inglehart (1977, 1997). La evidencia que une valores y fecundidad es sobre todo agregada y muestra que los países más posmaterialistas tienen menos hijos. Queda por ver si la relación se mantiene al mirar a las personas, en muchos países a la vez, y una vez descontadas las condiciones materiales que la propia STD pone como precondición.

**Pregunta.** ¿Se asocia el posmaterialismo con el comportamiento reproductivo (tener hijos y el número de hijos) una vez consideradas las condiciones estructurales que lo enmarcan, y se sostiene esa relación en el conjunto de países del mundo? De forma complementaria, ¿se asocia con la normativa reproductiva?

El análisis es correlacional. Usa el archivo longitudinal de la World Values Survey (1989-2022), con hombres y mujeres de 18 a 59 años de 99 países.

## Antecedentes

### La propuesta de la segunda transición demográfica

La STD (Lesthaeghe y van de Kaa, 1986; van de Kaa, 1987; Lesthaeghe y Surkyn, 1988) describe un segundo descenso de la fecundidad, acompañado de la postergación del matrimonio y de los hijos, más convivencia y más rupturas. Su explicación es ideacional, ya que atribuye a la secularización y a los valores de autonomía y expresión personal que la pareja y los hijos pasen a ser una elección que compite con otros proyectos (Lesthaeghe, 2010, 2014). Con datos europeos, quienes conviven o no tienen hijos muestran orientaciones más seculares y posmaterialistas (Surkyn y Lesthaeghe, 2004).

La teoría implica asociaciones entre personas, con menos hijos entre las más posmaterialistas, entre sociedades, con menor fecundidad en las más posmaterialistas, y en el tiempo, con sociedades que reducen su fecundidad a medida que se vuelven más posmaterialistas. Las revisiones críticas señalan que buena parte del apoyo descansa en correlaciones entre países, que la dirección de la relación es difícil de establecer y que hay explicaciones alternativas centradas en la educación, el empleo femenino o la igualdad de género (Zaidi y Morgan, 2017; Esping-Andersen y Billari, 2015).

### El posmaterialismo

Inglehart (1971, 1977) planteó que en las sociedades industriales avanzadas las prioridades se desplazan desde metas materialistas, centradas en la seguridad económica y física, hacia metas posmaterialistas, centradas en la autoexpresión, la participación y la calidad de vida. El argumento combina dos hipótesis. Según la de escasez, las personas valoran más lo que les falta, y según la de socialización, las prioridades se forman en la juventud y cambian poco después. Las cohortes que crecieron con seguridad material serían más posmaterialistas que las anteriores, y el cambio avanzaría por reemplazo generacional, de forma lenta y desigual entre países (Inglehart, 1990, 1997; Inglehart y Welzel, 2005). La STD retoma esta idea y usa el posmaterialismo como una de sus medidas del cambio ideacional (Lesthaeghe y Surkyn, 1988).

Para medirlo, Inglehart pide a las personas elegir, entre varias metas para su país, cuáles deberían ser prioritarias. Unas son materialistas, como mantener el orden, combatir el alza de precios o asegurar el crecimiento económico, y otras posmaterialistas, como dar a la gente más participación en las decisiones o proteger la libertad de expresión. Mientras más metas posmaterialistas prioriza una persona, más posmaterialista es.

### El posmaterialismo en el mundo

En el índice de 12 ítems (0 a 5), el promedio de los países es 1,97. Europa occidental y los países anglosajones son los más posmaterialistas y Europa postcomunista la menos. Las diferencias entre países son menores que entre personas, con una desviación estándar de 0,38 en los promedios de país y de 1,18 en el índice individual. Dentro de los países el índice casi no cambia, ya que entre la primera y la última ola sube 0,04 puntos en promedio, y en América Latina, Europa occidental y África subsahariana baja.

**Figura 1. Posmaterialismo por año en cada región**

![Índice de posmaterialismo por año, una línea por región](all_countries/figuras/F0_postmat_regions.png)

<sub>Fuente: elaboración propia a partir de la World Values Survey, archivo longitudinal, olas 1989-2022. Índice de 12 ítems (0-5). Promedio de los países de cada región encuestados en cada ola (cada país, promedio ponderado), ubicado en el año promedio de la ola. El promedio cambia también según qué países entran en cada ola. Hombres y mujeres de 18 a 59 años.</sub>

## Metodología

### Datos

- **World Values Survey**, archivo longitudinal 1981-2022 (v5.0), olas 2 a 7 (1989-2022), sin la European Values Study (Europa occidental queda con pocos países). Disponible en [worldvaluessurvey.org](https://www.worldvaluessurvey.org). Las bases no están en el repositorio.
- Hombres y mujeres de 18 a 59 años. Un país entra si tiene al menos 300 casos por sexo. Los modelos multinivel incluyen 129.912 hombres (97 países, 260 país-olas) y 139.417 mujeres (98 países, 261 país-olas).
- El ponderador S017 se reescala a media 1 dentro de cada país-ola. En la ola 2, cuando falta el nivel educacional (X025R), se construye con la edad a la que terminó de estudiar (X023R), con hasta 15 años como nivel bajo, de 16 a 20 como medio y 21 o más como alto.
- Los países se agrupan en siete regiones (América Latina y el Caribe; Europa occidental y países anglosajones; Europa postcomunista y Asia central; Asia oriental; Asia del sur y sudeste; Medio Oriente y norte de África; África subsahariana).

Los do-files están en [all_countries/](all_countries/) y son `analisis_comparado.do` (país por país, meta-análisis y calendario), `normas_hijos.do` (normativa reproductiva), `blups_continentes.do` (resumen por región) y `multinivel.do` (modelos de tres niveles).

### Variables

| Tipo | Variable | Medición |
|---|---|---|
| Dependiente | Tempo | Tiene hijos, sí o no (X011) |
| Dependiente | Quantum | Número de hijos (X011) |
| Normativa reproductiva, 1989-2004 | Ideal de hijos | Número ideal de hijos, 0 a 10 (D017) |
| Normativa reproductiva, 1989-2004 | Maternidad | "Una mujer necesita tener hijos para realizarse", sí o no (D019) |
| Normativa reproductiva, 2017-2022 | Deber | "Tener hijos es un deber con la sociedad", de acuerdo o muy de acuerdo (D026_03) |
| Independiente | Posmaterialismo | Índice de 12 ítems (Y001, 0 a 5), estandarizado sobre todos los países y olas |
| Independiente, multinivel | Posmaterialismo del país | Promedio del país entre olas y desvío de cada ola respecto de ese promedio, en desviaciones estándar del índice individual |

El índice de posmaterialismo cuenta las metas posmaterialistas que la persona elige como primera o segunda prioridad en tres baterías de cuatro metas (Inglehart, 1990).

| Control | M1 | M2 | M3 |
|---|:---:|:---:|:---:|
| Edad y edad al cuadrado | ✓ | ✓ | ✓ |
| Ola | ✓ | ✓ | ✓ |
| Educación | | ✓ | ✓ |
| Porcentaje con educación alta del país, promedio y desvío (solo multinivel) | | ✓ | ✓ |
| Situación de pareja | | | ✓ |
| Empleo | | | ✓ |
| Vive con los padres | | | ✓ |
| Ingreso subjetivo | | | ✓ |

M3 se interpreta como una asociación condicional.

### Hipótesis

A partir de la STD y de sus críticas:

- **H1.** Las personas más posmaterialistas tienen menor probabilidad de tener hijos y menos hijos, sobre todo a edades jóvenes (postergación).
- **H2.** Esa asociación se debilita al considerar las condiciones estructurales, como la educación, que se asocia a la vez con más posmaterialismo y con menos hijos, y la situación de pareja y laboral.
- **H3.** Si la STD describe un proceso general, la asociación se observa en las distintas regiones del mundo y no solo en Europa occidental y los países anglosajones.
- **H4.** La asociación también aparece en el agregado, es decir, en los países más posmaterialistas se tienen menos hijos, más allá del posmaterialismo de cada persona, y lo mismo ocurre cuando un país se vuelve más posmaterialista entre olas.
- **H5.** El posmaterialismo se asocia con menor adhesión a una normativa reproductiva que hace de los hijos una necesidad o un deber.

Si los países más posmaterialistas tienen menos hijos pero el cambio entre olas no se asocia, la diferencia entre países reflejaría rasgos estables de los países más que el cambio de valores (Fairbrother, 2014).

### Modelos

**Modelo principal.** Multinivel de tres niveles, con personas en país-olas en países (Fairbrother, 2014), logit para tener hijos y Poisson para el número de hijos.

```math
\text{logit}\,\Pr(y_{ijt}=1)=\beta_0+\beta_1 PM_{ijt}+\gamma_B\,\overline{PM}_{j}+\gamma_W\,(\overline{PM}_{jt}-\overline{PM}_{j})+\mathbf{x}'_{ijt}\boldsymbol{\theta}+u_j+v_{jt}
```

En el Poisson, el lado izquierdo es $`\log E(n_{ijt})`$. Donde:

- $`i`$ es la persona, $`t`$ la ola y $`j`$ el país.
- $`PM_{ijt}`$ es el posmaterialismo individual, sin centrar.
- $`\overline{PM}_{j}`$ es el promedio del país entre olas y $`\gamma_B`$ la asociación entre países.
- $`\overline{PM}_{jt}-\overline{PM}_{j}`$ es el desvío de cada ola y $`\gamma_W`$ la asociación con el cambio dentro del país.
- $`\mathbf{x}_{ijt}`$ son los controles.
- $`u_j`$ y $`v_{jt}`$ son los interceptos aleatorios de país y de país-ola.

Se reportan efectos marginales promedio (AME) con los efectos aleatorios en cero y se prueba $`\gamma_B=\gamma_W`$. ML0 es el modelo vacío y ML1 a ML3 corresponden a M1 a M3. La correlación intraclase se calcula con los modelos lineales.

**País por país.** En cada país y por sexo se estiman M1 a M3 (logit y Poisson), con AME (Mood, 2010). Los AME se resumen con un meta-análisis de efectos aleatorios (REML) y una meta-regresión con la región y características del país calculadas con la WVS (posmaterialismo promedio, hijos de las mujeres de 40 a 59 años y porcentaje con educación alta), y se reportan los BLUP de cada país. El paso de M1 a M2 se descompone con KHB (Karlson, Holm y Breen, 2012).

**Calendario.** Modelo conjunto por sexo (M2) con efectos fijos de país-ola, errores agrupados por país e interacción entre el posmaterialismo y el tramo de edad (18-24, 25-29, 30-34, 35-39, 40-49 y 50-59).

**Normativa reproductiva.** País por país, M2 con hombres y mujeres juntos y sexo como control, resumida por región con meta-regresión.

Los análisis país por país se estiman con y sin ponderador y los multinivel sin ponderar. Los multinivel se repiten como modelos lineales para robustez ([tablas](all_countries/tablas/R_multilevel_linear.docx), [figura](all_countries/figuras/R_multilevel_linear.png)).

## Resultados

### Asociación individual

- **Pequeña y negativa.** En el promedio de los países (M2), una desviación estándar más de posmaterialismo va con 0,8 puntos menos de probabilidad de tener hijos entre los hombres y 1,2 entre las mujeres, y con 0,021 y 0,032 hijos menos. En el multinivel la magnitud es la misma (−0,9 y −1,3 puntos; −0,026 y −0,034 hijos).
- **Se achica de M1 a M3.** Entre las mujeres, en tener hijos pasa de −1,8 puntos (M1) a −1,2 (M2) y −0,4 (M3).
- **Pocos países por separado.** En M2, entre 13 y 26 países por resultado y sexo tienen una asociación negativa significativa, y a lo más 3 una positiva. Es más fuerte en Europa occidental y los países anglosajones y en Medio Oriente y norte de África, y desaparece en África subsahariana.
- **La educación acompaña la asociación en casi todas partes.** La descomposición KHB de M1 a M2 es negativa en 72 a 89 países y significativa en 26 a 53, más a menudo entre las mujeres.

### Entre países y dentro de los países

**Tabla 1. Posmaterialismo y comportamiento reproductivo, modelos de tres niveles**

| | (1)<br>Tener hijos<br>Hombres | (2)<br>Tener hijos<br>Mujeres | (3)<br>Número de hijos<br>Hombres | (4)<br>Número de hijos<br>Mujeres |
|---|:---:|:---:|:---:|:---:|
| ***ML1*** | | | | |
| Posmaterialismo individual | −1,21***<br>(0,11) | −1,89***<br>(0,11) | −0,041***<br>(0,004) | −0,058***<br>(0,004) |
| Promedio del país | −11,73***<br>(2,17) | −7,92**<br>(2,54) | −0,482***<br>(0,134) | −0,412**<br>(0,154) |
| Desvío de la ola | 0,78<br>(2,30) | −0,15<br>(2,33) | 0,019<br>(0,081) | 0,017<br>(0,081) |
| ***ML2*** | | | | |
| Posmaterialismo individual | −0,94***<br>(0,11) | −1,32***<br>(0,11) | −0,026***<br>(0,004) | −0,034***<br>(0,004) |
| Promedio del país | −10,95***<br>(2,13) | −6,18*<br>(2,42) | −0,465***<br>(0,129) | −0,345*<br>(0,141) |
| Desvío de la ola | 0,91<br>(2,23) | −0,63<br>(2,14) | 0,024<br>(0,080) | 0,007<br>(0,076) |
| ***ML3*** | | | | |
| Posmaterialismo individual | −0,37***<br>(0,08) | −0,42***<br>(0,08) | −0,015***<br>(0,004) | −0,013***<br>(0,004) |
| Promedio del país | −3,72**<br>(1,42) | −0,93<br>(1,70) | −0,277*<br>(0,123) | −0,214<br>(0,133) |
| Desvío de la ola | −1,49<br>(1,37) | −0,39<br>(1,48) | −0,016<br>(0,065) | 0,045<br>(0,067) |
| Modelo | Logit | Logit | Poisson | Poisson |
| Personas | 129.912 | 139.417 | 129.912 | 139.417 |
| Países | 97 | 98 | 97 | 98 |
| País-olas | 260 | 261 | 260 | 261 |

<sub>Fuente: elaboración propia a partir de la World Values Survey, archivo longitudinal, olas 1989-2022. Efectos marginales promedio de 1 DE del índice individual, en puntos porcentuales (1 y 2) y en número de hijos (3 y 4), con los efectos aleatorios en cero. Errores estándar entre paréntesis. ML1 controla edad, edad al cuadrado y ola, ML2 agrega la educación individual y del país, y ML3 agrega situación de pareja, empleo, vivir con los padres e ingreso subjetivo. Sin ponderar. * p<0,05, ** p<0,01, *** p<0,001. Tablas completas en [T5](all_countries/tablas/T5_multilevel.docx), [T7](all_countries/tablas/T7_between_within.docx) y [TA](all_countries/tablas/TA_multilevel_full.docx).</sub>

- **Entre países la asociación es mayor que entre personas.** Medida por una desviación estándar de los promedios de país (0,32 DE individuales), en ML2 equivale a −3,5 puntos en tener hijos entre los hombres y −2,0 entre las mujeres, frente a −0,9 y −1,3 de la asociación individual. La educación del país casi no la cambia.
- **El cambio dentro del país no se asocia con los hijos** en ningún modelo. La diferencia con la asociación entre países es significativa en ML1 en los cuatro casos, y en ML2 en los hombres y en el número de hijos de las mujeres. Esa estimación es imprecisa porque los países cambian poco entre olas.
- **La situación de pareja reduce la asociación entre países.** En ML3 baja a un tercio en los hombres y deja de ser significativa en las mujeres. Los hombres son la excepción, ya que la asociación se mantiene en tener hijos (−3,7 puntos) y en el número de hijos (−0,28).
- Los modelos lineales dan los mismos resultados.

**Figura 2. Asociación individual, entre países y con el cambio dentro del país**

![AME del posmaterialismo individual, entre países y dentro del país, modelos de tres niveles](all_countries/figuras/F5_multilevel.png)

<sub>Fuente: elaboración propia a partir de la World Values Survey, archivo longitudinal, olas 1989-2022. AME por 1 DE del índice individual (entre países, la DE de los promedios de país es 0,32), logit (tener hijos) y Poisson (número de hijos) de tres niveles, con los efectos aleatorios en cero. Hombres y mujeres de 18 a 59 años, sin ponderar, intervalos de confianza al 95%.</sub>

### Variación por nivel

**Tabla 2. Correlación intraclase por nivel**

| | Tener hijos<br>Hombres | Tener hijos<br>Mujeres | Número de hijos<br>Hombres | Número de hijos<br>Mujeres |
|---|:---:|:---:|:---:|:---:|
| ***ML0*** | | | | |
| País | 0,024 | 0,029 | 0,037 | 0,061 |
| País y ola | 0,043 | 0,046 | 0,063 | 0,081 |
| ***ML3*** | | | | |
| País | 0,025 | 0,037 | 0,105 | 0,114 |
| País y ola | 0,037 | 0,051 | 0,121 | 0,128 |

<sub>Fuente: elaboración propia a partir de la World Values Survey, archivo longitudinal, olas 1989-2022. Correlación intraclase de modelos lineales de tres niveles; en ML3, residual dados los controles. Sin ponderar. Tabla completa en [T6](all_countries/tablas/T6_icc.docx).</sub>

- Entre el 87% y el 96% de la variación está entre personas del mismo país y ola.
- De lo que varía entre contextos, casi todo es entre países, y la ola agrega entre 1 y 3 puntos.
- En el número de hijos, la parte del país sube al controlar la edad (de 4-6% a 10-11%), es decir, la estructura de edad tapaba parte de las diferencias entre países.

### Calendario

- Entre las mujeres la asociación es negativa hasta los 39 años y se apaga desde los 40 (en tener hijos, −2,5 puntos entre los 18 y 24 años, −0,8 entre los 35 y 39 y cero entre los 50 y 59). Entre los hombres es negativa entre los 25 y 39 años y se reduce después.
- El patrón se parece más a postergar los hijos que a no tenerlos.

**Figura 3. Asociación con el número de hijos por tramo de edad**

![AME del posmaterialismo sobre el número de hijos por tramo de edad, todos los países](all_countries/figuras/F4_tempo_regions_nchild.png)

<sub>Fuente: elaboración propia a partir de la World Values Survey, archivo longitudinal, olas 1989-2022. AME del posmaterialismo (1 DE) por tramo de edad; Poisson con efectos fijos de país-ola, edad, edad al cuadrado y educación. Hombres y mujeres de 18 a 59 años, ponderado, intervalos de confianza al 95%.</sub>

### Normativa reproductiva

63 países por medida, 38 con las tres. Las medidas no forman una escala, ya que ideal y maternidad casi no se correlacionan (r = 0,09) y el deber nunca se preguntó junto a ellas.

- En el promedio de los países, una desviación estándar más de posmaterialismo va con 2,7 puntos menos de acuerdo con que la mujer necesita hijos y 1,6 menos con que tener hijos es un deber. Con el ideal de hijos la asociación es mínima y positiva (+0,013 hijos).
- La asociación con la maternidad es negativa en todas las regiones, de 4,7 puntos en Europa occidental y los países anglosajones a 1,5-1,8 en Asia del sur y sudeste y en Europa postcomunista. Con el deber solo tres regiones se distinguen de cero.
- Entre países hay persistencia en los niveles (donde más se decía que la mujer necesita hijos es donde hoy más se dice que es un deber, r = 0,72), pero no en la asociación con el posmaterialismo (r = 0,20).

**Figura 4. Asociación con la normativa reproductiva por región y país**

![AME del posmaterialismo por región, con el BLUP de cada país](all_countries/figuras/B_all.png)

<sub>Fuente: elaboración propia a partir de la World Values Survey, archivo longitudinal, olas 1989-2022. AME del posmaterialismo (1 DE), M2, hombres y mujeres de 18 a 59 años, ponderado. Los rombos negros son el promedio de la región en una meta-regresión de efectos aleatorios (REML), con intervalo de confianza al 95%, y los puntos, el BLUP de cada país.</sub>

**Figura 5. Asociación con la maternidad por país**

![AME y BLUP del posmaterialismo sobre "una mujer necesita tener hijos para realizarse", por país y región](all_countries/figuras/BC_matern.png)

<sub>Fuente: elaboración propia a partir de la World Values Survey, archivo longitudinal, olas 1989-2004. AME del posmaterialismo (1 DE) sobre el acuerdo con que una mujer necesita tener hijos para realizarse, en puntos porcentuales, M2, hombres y mujeres de 18 a 59 años, ponderado. Los círculos vacíos son la estimación de cada país y los llenos, el BLUP, que acerca cada país al promedio de su región según su precisión. Países ordenados por el BLUP dentro de cada región.</sub>

Otras figuras y tablas están en [all_countries/figuras/](all_countries/figuras/) y [all_countries/tablas/](all_countries/tablas/), entre ellas el posmaterialismo por región (T4), las estimaciones por país (F1, A1), la vía por educación (F3, A2), los tramos de edad para tener hijos (F4), el meta-análisis y la meta-regresión (T2, T3), la normativa reproductiva por región y país (H1, H2, N1, N2, A3, TB), el BLUP de cada país en las otras medidas (BC) y la homologación de la normativa (TH).

## Conclusiones

En el conjunto de países, el posmaterialismo se asocia con el comportamiento reproductivo de forma negativa pero pequeña. Una desviación estándar más de posmaterialismo va con alrededor de un punto menos de probabilidad de tener hijos y unas centésimas de hijo menos, y en la mayoría de los países, por separado, la asociación no se distingue de cero. Entre las mujeres es negativa hasta los 39 años y se apaga desde los 40, un patrón más cercano a postergar los hijos que a no tenerlos (H1).

Las condiciones estructurales pesan más que los valores. La asociación se achica al considerar la educación, que acompaña a la vez a un mayor posmaterialismo y a tener menos hijos, y se acerca a cero al considerar la situación de pareja, el empleo y la vida con los padres (H2). Que estas condiciones se interpongan no contradice a la STD, ya que alude a uno de sus supuestos, el de las condiciones materiales como precondición para que los valores se expresen (Lesthaeghe y Surkyn, 1988; van de Kaa, 1987). Lo que los datos no respaldan es su versión más fuerte, según la cual el posmaterialismo, como orientación individual, inhibe la reproducción.

Los valores operan, pero no de forma transversal. La asociación es más fuerte en Europa occidental y los países anglosajones y en Medio Oriente y norte de África, y desaparece en África subsahariana (H3). En el agregado es mayor, porque los países más posmaterialistas tienen menos hijos más allá del posmaterialismo de cada persona, pero cuando un país se vuelve más posmaterialista entre olas no baja la probabilidad de tener hijos ni el número de hijos (H4). La diferencia entre países refleja entonces rasgos estables de los países más que el cambio de valores (Fairbrother, 2014), y también se reduce con las condiciones estructurales, a un tercio entre los hombres y por debajo de la significancia entre las mujeres. Los hombres son la excepción, con una asociación entre países que se mantiene.

El posmaterialismo se asocia con una normativa reproductiva menos exigente, que deja de hacer de los hijos una condición para la realización de la mujer o un deber con la sociedad, pero no con un menor número ideal de hijos (H5). Que cambie la normativa sin que cambie el ideal ni, en buena medida, el número de hijos, es coherente con una paternidad y una maternidad que se reformulan más que abandonarse.

La relación que los datos autorizan no es la asociación inhibitoria que la STD haría esperar, sino un vínculo débil, mediado por el terreno estructural que lo sostiene. Los valores dentro de las dinámicas reproductivas parecen operar a la sombra de las estructuras y se despliegan en los márgenes que ellas habilitan.

Los datos son transversales y no permiten establecer la dirección de las asociaciones. La situación de pareja y el empleo pueden ser precondición o consecuencia de tener hijos, y tener hijos mide un estado al momento de la encuesta, no el destino reproductivo. El cambio dentro de los países se estima con pocas olas y poca variación, y sin la European Values Study, Europa occidental queda con pocos países.

## Bibliografía

- Esping-Andersen, G., y Billari, F. C. (2015). Re-theorizing family demographics. *Population and Development Review*, 41(1), 1-31.
- Fairbrother, M. (2014). Two multilevel modeling techniques for analyzing comparative longitudinal survey datasets. *Political Science Research and Methods*, 2(1), 119-140.
- Inglehart, R. (1971). The silent revolution in Europe: Intergenerational change in post-industrial societies. *American Political Science Review*, 65(4), 991-1017.
- Inglehart, R. (1977). *The silent revolution: Changing values and political styles among Western publics*. Princeton University Press.
- Inglehart, R. (1990). *Culture shift in advanced industrial society*. Princeton University Press.
- Inglehart, R. (1997). *Modernization and postmodernization: Cultural, economic, and political change in 43 societies*. Princeton University Press.
- Inglehart, R., y Welzel, C. (2005). *Modernization, cultural change, and democracy: The human development sequence*. Cambridge University Press.
- Karlson, K. B., Holm, A., y Breen, R. (2012). Comparing regression coefficients between same-sample nested models using logit and probit: A new method. *Sociological Methodology*, 42(1), 286-313.
- Lesthaeghe, R. (2010). The unfolding story of the second demographic transition. *Population and Development Review*, 36(2), 211-251.
- Lesthaeghe, R. (2014). The second demographic transition: A concise overview of its development. *Proceedings of the National Academy of Sciences*, 111(51), 18112-18115.
- Lesthaeghe, R., y Surkyn, J. (1988). Cultural dynamics and economic theories of fertility change. *Population and Development Review*, 14(1), 1-45.
- Lesthaeghe, R., y van de Kaa, D. J. (1986). Twee demografische transities? En D. J. van de Kaa y R. Lesthaeghe (Eds.), *Bevolking: Groei en krimp*. Van Loghum Slaterus.
- Mood, C. (2010). Logistic regression: Why we cannot do what we think we can do, and what we can do about it. *European Sociological Review*, 26(1), 67-82.
- Surkyn, J., y Lesthaeghe, R. (2004). Value orientations and the second demographic transition (SDT) in Northern, Western and Southern Europe: An update. *Demographic Research*, Special Collection 3, 45-86.
- van de Kaa, D. J. (1987). Europe's second demographic transition. *Population Bulletin*, 42(1).
- Zaidi, B., y Morgan, S. P. (2017). The second demographic transition theory: A review and appraisal. *Annual Review of Sociology*, 43, 473-492.
