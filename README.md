# Valores a la sombra de estructuras: Posmaterialismo y comportamiento reproductivo

## Problema y pregunta de investigación

La fecundidad cayó bajo el nivel de reemplazo en buena parte del mundo. La teoría de la segunda transición demográfica (STD) lo atribuye en parte a un cambio de valores: la autonomía individual y la autorrealización compiten con tener hijos (van de Kaa, 1987; Lesthaeghe, 2010). Una forma de medir ese cambio es el posmaterialismo de Inglehart (1977, 1997). La evidencia que une valores y fecundidad es sobre todo agregada: los países más posmaterialistas tienen menos hijos. Queda por ver si la relación se mantiene al mirar a las personas, en muchos países a la vez, y una vez descontadas las condiciones materiales que la propia STD pone como precondición.

**Pregunta.** ¿Se asocia el posmaterialismo con el comportamiento reproductivo (tener hijos y el número de hijos) una vez consideradas las condiciones estructurales que lo enmarcan, y se sostiene esa relación en el conjunto de países del mundo? De forma complementaria, ¿se asocia con las normas sobre los hijos?

El análisis es correlacional. Usa el archivo longitudinal de la World Values Survey (1989-2022), con hombres y mujeres de 18 a 59 años de 99 países. Para Chile se hicieron análisis aparte con la WVS ([WVS/](WVS/)) y con la Encuesta Bicentenario UC ([Bicentenario/](Bicentenario/)).

## Antecedentes

### La propuesta de la segunda transición demográfica

La STD (Lesthaeghe y van de Kaa, 1986; van de Kaa, 1987; Lesthaeghe y Surkyn, 1988) describe un segundo descenso de la fecundidad, acompañado de la postergación del matrimonio y de los hijos, más convivencia y más rupturas. Su explicación es ideacional: la secularización y los valores de autonomía y expresión personal hacen de la pareja y los hijos una elección que compite con otros proyectos (Lesthaeghe, 2010, 2014). Con datos europeos, quienes conviven o no tienen hijos muestran orientaciones más seculares y posmaterialistas (Surkyn y Lesthaeghe, 2004).

La teoría implica asociaciones en tres niveles: personas más posmaterialistas con menos hijos, sociedades más posmaterialistas con menor fecundidad y sociedades que reducen su fecundidad a medida que se vuelven más posmaterialistas. Las revisiones críticas señalan que buena parte del apoyo descansa en correlaciones entre países, que la dirección de la relación es difícil de establecer y que hay explicaciones alternativas centradas en la educación, el empleo femenino o la igualdad de género (Zaidi y Morgan, 2017; Esping-Andersen y Billari, 2015).

### El posmaterialismo en el mundo

En el índice de 12 ítems (0 a 5), el promedio de los países es 1,97. Europa occidental y los países anglosajones son los más posmaterialistas y Europa postcomunista la menos. Las diferencias entre países son menores que entre personas: la desviación estándar de los promedios de país es 0,38 y la individual 1,18. Dentro de los países el índice casi no cambia: entre la primera y la última ola sube 0,04 puntos en promedio, y en América Latina, Europa occidental y África subsahariana baja.

**Figura 1. Posmaterialismo por año en cada región**

![Índice de posmaterialismo por año, una línea por región](all_countries/figuras/F0_postmat_regions.png)

<sub>Fuente: elaboración propia a partir de la World Values Survey, archivo longitudinal, olas 1989-2022. Índice de 12 ítems (0-5). Promedio de los países de cada región encuestados en cada ola (cada país, promedio ponderado), ubicado en el año promedio de la ola. El promedio cambia también según qué países entran en cada ola. Hombres y mujeres de 18 a 59 años.</sub>


En Chile la asociación entre posmaterialismo y tener hijos fue nula y acotada, tanto en la WVS (1990-2018) como en la Encuesta Bicentenario, y no se replicó entre bases. Lo más consistente fue la educación, que se asocia a la vez con más posmaterialismo y con menos hijos ([WVS/](WVS/README.md), [Bicentenario/](Bicentenario/README.md)). Eso motivó llevar el diseño a todos los países de la WVS.

## Metodología

### Datos

- **World Values Survey**, archivo longitudinal 1981-2022 (v5.0), olas 2 a 7 (1989-2022), sin la EVS, por lo que Europa occidental tiene pocos países. Disponible en [worldvaluessurvey.org](https://www.worldvaluessurvey.org). Las bases no están en el repositorio.
- Hombres y mujeres de 18 a 59 años. Un país entra si tiene al menos 300 casos por sexo. En los modelos multinivel: 129.912 hombres (97 países, 260 país-olas) y 139.417 mujeres (98 países, 261 país-olas).
- El ponderador S017 se reescala a media 1 dentro de cada país-ola. En la ola 2, cuando falta el nivel educacional (X025R), se construye con la edad a la que terminó de estudiar (X023R): hasta 15 años bajo, de 16 a 20 medio, 21 o más alto.
- Siete regiones: América Latina y el Caribe; Europa occidental y países anglosajones; Europa postcomunista y Asia central; Asia oriental; Asia del sur y sudeste; Medio Oriente y norte de África; África subsahariana.

Do-files en [all_countries/](all_countries/): `analisis_comparado.do` (país por país, meta-análisis y calendario), `normas_hijos.do` (normas), `blups_continentes.do` (resumen por región) y `multinivel.do` (modelos de tres niveles).

### Variables

**Dependientes.**
- Tempo: tiene hijos (sí o no).
- Quantum: número de hijos.
- Normas sobre los hijos, que la WVS pregunta en distintos períodos. Antes (1989-2004): ideal de hijos (D017, 0-10) y "una mujer necesita tener hijos para realizarse" (D019, sí o no). Ahora (2017-2022): "tener hijos es un deber con la sociedad" (D026_03, de acuerdo o muy de acuerdo).

**Independiente.** Índice de posmaterialismo de 12 ítems (Y001, 0-5), estandarizado sobre todos los países y olas. En los modelos multinivel se agrega el posmaterialismo del país en dos partes: el promedio del país entre olas (diferencias entre países) y el desvío de cada ola respecto de ese promedio (cambio dentro del país), ambos en desviaciones estándar del índice individual.

**Controles.**

| Modelo | Covariables |
|---|---|
| M1 | edad, edad al cuadrado, ola |
| M2 | M1 + educación (en el multinivel, también el porcentaje con educación alta del país, en promedio y desvío) |
| M3 | M2 + situación de pareja, empleo, vivir con los padres e ingreso subjetivo |

Las variables de M3 pueden ser consecuencia de tener hijos, por lo que M3 se lee como una asociación condicional.

### Hipótesis

A partir de la STD y de sus críticas:

- **H1.** Las personas más posmaterialistas tienen menor probabilidad de tener hijos y menos hijos, sobre todo a edades jóvenes (postergación).
- **H2.** Esa asociación se debilita al considerar las condiciones estructurales: la educación, que se asocia a la vez con más posmaterialismo y con menos hijos, y la situación de pareja y laboral.
- **H3.** Si la STD describe un proceso general, la asociación se observa en las distintas regiones del mundo y no solo en Europa occidental y los países anglosajones.
- **H4.** La asociación también aparece en el agregado: en los países más posmaterialistas se tienen menos hijos, más allá del posmaterialismo de cada persona, y lo mismo ocurre cuando un país se vuelve más posmaterialista entre olas.
- **H5.** El posmaterialismo se asocia con menor adhesión a las normas que hacen de los hijos una necesidad o un deber.

Si los países más posmaterialistas tienen menos hijos pero el cambio entre olas no se asocia, la diferencia entre países reflejaría rasgos estables de los países más que el cambio de valores (Fairbrother, 2014).

### Modelos

**Modelo principal: multinivel de tres niveles.** Personas en país-olas en países (Fairbrother, 2014), con logit para tener hijos y Poisson para el número de hijos:

```math
\text{logit}\,\Pr(y_{ijt}=1)=\beta_0+\beta_1 PM_{ijt}+\gamma_B\,\overline{PM}_{j}+\gamma_W\,(\overline{PM}_{jt}-\overline{PM}_{j})+\mathbf{x}'_{ijt}\boldsymbol{\theta}+u_j+v_{jt}
```

En el Poisson, el lado izquierdo es $`\log E(n_{ijt})`$. Donde:

- $`i`$ es la persona, $`t`$ la ola y $`j`$ el país.
- $`PM_{ijt}`$ es el posmaterialismo de la persona.
- $`\overline{PM}_{j}`$ es el promedio del país entre olas; $`\gamma_B`$ es la asociación entre países.
- $`\overline{PM}_{jt}-\overline{PM}_{j}`$ es el desvío de cada ola respecto de ese promedio; $`\gamma_W`$ es la asociación con el cambio dentro del país.
- $`\mathbf{x}_{ijt}`$ son los controles de M1 a M3, incluida la ola.
- $`u_j`$ y $`v_{jt}`$ son los interceptos aleatorios de país y de país-ola.

Como $`PM_{ijt}`$ entra sin centrar, $`\gamma_B`$ y $`\gamma_W`$ son asociaciones contextuales, netas de la individual. Se reportan AME con los efectos aleatorios en cero y se prueba $`\gamma_B=\gamma_W`$. ML0 es el modelo vacío y ML1 a ML3 corresponden a M1 a M3. La correlación intraclase (la parte de la varianza que está entre países y entre país-olas) se calcula con los mismos modelos en versión lineal.

**País por país.** En cada país y por sexo se estiman M1 a M3 (logit y Poisson) y se reportan efectos marginales promedio (AME), que aquí se leen como asociaciones (Mood, 2010). Los AME de los países se resumen con un meta-análisis de efectos aleatorios (REML). Una meta-regresión agrega características del país calculadas con la misma WVS (posmaterialismo promedio, hijos de las mujeres de 40 a 59 años, porcentaje con educación alta) y la región, y los BLUP acercan la estimación de cada país al promedio de su región según su precisión. El paso de M1 a M2 se descompone con KHB (Karlson, Holm y Breen, 2012), como descripción y no como prueba de mediación.

**Calendario.** Un modelo conjunto por sexo (M2) con efectos fijos de país-ola y errores agrupados por país, que interactúa el posmaterialismo con el tramo de edad (18-24, 25-29, 30-34, 35-39, 40-49, 50-59).

**Normas.** País por país, M2 con hombres y mujeres juntos y sexo como control, resumidos por región con meta-regresión.

Los análisis país por país se estiman con y sin ponderador; los multinivel, sin ponderar. Como robustez, los multinivel se repiten como modelos lineales ([tablas](all_countries/tablas/R_multilevel_linear.docx), [figura](all_countries/figuras/R_multilevel_linear.png)).

## Resultados

### Asociación individual

- **Pequeña y negativa.** En el promedio de los países (M2), una desviación estándar más de posmaterialismo va con 0,8 puntos menos de probabilidad de tener hijos entre los hombres y 1,2 entre las mujeres, y con 0,021 y 0,032 hijos menos. En el multinivel la magnitud es la misma (−0,9 y −1,3 puntos; −0,026 y −0,034 hijos).
- **Se achica de M1 a M3.** Entre las mujeres, en tener hijos pasa de −1,8 puntos (M1) a −1,2 (M2) y −0,4 (M3).
- **Pocos países por separado.** En M2, entre 13 y 26 países por resultado y sexo tienen una asociación negativa significativa, y a lo más 3 una positiva. Es más fuerte en Europa occidental y los países anglosajones y en Medio Oriente y norte de África, y desaparece en África subsahariana.
- **La educación acompaña la asociación en casi todas partes.** La descomposición KHB de M1 a M2 es negativa en 72 a 89 países y significativa en 26 a 53, más a menudo entre las mujeres.

### Entre países y dentro de los países

| | Tener hijos, hombres | Tener hijos, mujeres | N° de hijos, hombres | N° de hijos, mujeres |
|---|---|---|---|---|
| **ML2** | | | | |
| Individual | −0,94*** | −1,32*** | −0,026*** | −0,034*** |
| Entre países | −10,95*** | −6,18* | −0,465*** | −0,345* |
| Cambio dentro del país | 0,91 | −0,63 | 0,024 | 0,007 |
| **ML3** | | | | |
| Individual | −0,37*** | −0,42*** | −0,015*** | −0,013*** |
| Entre países | −3,73** | −0,93 | −0,277* | −0,214 |
| Cambio dentro del país | −1,49 | −0,39 | −0,016 | 0,045 |

<sub>Fuente: elaboración propia a partir de la World Values Survey, archivo longitudinal, olas 1989-2022. AME por 1 DE del índice individual, en puntos porcentuales (tener hijos, logit de tres niveles) y en hijos (número de hijos, Poisson de tres niveles), con los efectos aleatorios en cero. Sin ponderar. * p<0,05, ** p<0,01, *** p<0,001. Tablas completas en [T5](all_countries/tablas/T5_multilevel.docx), [T7](all_countries/tablas/T7_between_within.docx) y [TA](all_countries/tablas/TA_multilevel_full.docx).</sub>

- **Entre países la asociación es mayor que entre personas.** Medida por una desviación estándar de los promedios de país (0,32 DE individuales), en ML2 equivale a −3,5 puntos en tener hijos entre los hombres y −2,0 entre las mujeres, frente a −0,9 y −1,3 de la asociación individual. La educación del país casi no la cambia.
- **El cambio dentro del país no se asocia con los hijos** en ningún modelo. La diferencia con la asociación entre países es significativa en ML1 en los cuatro casos, y en ML2 en los hombres y en el número de hijos de las mujeres. Como los países cambian poco entre olas, esa estimación es imprecisa.
- **La situación de pareja reduce la asociación entre países.** En ML3 baja a un tercio en los hombres y deja de ser significativa en las mujeres. Los hombres son la excepción: la asociación se mantiene en tener hijos (−3,7 puntos) y en el número de hijos (−0,28).
- Los modelos lineales dan los mismos resultados.

**Figura 2. Asociación individual, entre países y con el cambio dentro del país**

![AME del posmaterialismo individual, entre países y dentro del país, modelos de tres niveles](all_countries/figuras/F5_multilevel.png)

<sub>Fuente: elaboración propia a partir de la World Values Survey, archivo longitudinal, olas 1989-2022. AME por 1 DE del índice individual (entre países, la DE de los promedios de país es 0,32), logit (tener hijos) y Poisson (número de hijos) de tres niveles, con los efectos aleatorios en cero. Hombres y mujeres de 18 a 59 años, sin ponderar, intervalos de confianza al 95%.</sub>

### Variación por nivel

| | Tener hijos, hombres | Tener hijos, mujeres | N° de hijos, hombres | N° de hijos, mujeres |
|---|---|---|---|---|
| ML0, país | 0,024 | 0,029 | 0,037 | 0,061 |
| ML0, país y ola | 0,043 | 0,046 | 0,063 | 0,081 |
| ML3, país | 0,025 | 0,037 | 0,105 | 0,114 |
| ML3, país y ola | 0,037 | 0,051 | 0,121 | 0,128 |

<sub>Fuente: elaboración propia a partir de la World Values Survey, archivo longitudinal, olas 1989-2022. Correlación intraclase de modelos lineales de tres niveles; en ML3, residual dados los controles. Sin ponderar. Tabla completa en [T6](all_countries/tablas/T6_icc.docx).</sub>

- Entre el 87% y el 96% de la variación está entre personas del mismo país y ola.
- De lo que varía entre contextos, casi todo es entre países: la ola agrega entre 1 y 3 puntos.
- En el número de hijos, la parte del país sube al controlar la edad (de 4-6% a 10-11%): la estructura de edad tapaba parte de las diferencias entre países.

### Calendario

- Entre las mujeres la asociación es negativa hasta los 39 años y se apaga desde los 40 (tener hijos: −2,5 puntos entre los 18 y 24 años, −0,8 entre los 35 y 39, cero entre los 50 y 59). Entre los hombres es negativa entre los 25 y 39 años y se reduce después.
- El patrón se parece más a postergar los hijos que a no tenerlos.

**Figura 3. Asociación con el número de hijos por tramo de edad**

![AME del posmaterialismo sobre el número de hijos por tramo de edad, todos los países](all_countries/figuras/F4_tempo_regions_nchild.png)

<sub>Fuente: elaboración propia a partir de la World Values Survey, archivo longitudinal, olas 1989-2022. AME del posmaterialismo (1 DE) por tramo de edad; Poisson con efectos fijos de país-ola, edad, edad al cuadrado y educación. Hombres y mujeres de 18 a 59 años, ponderado, intervalos de confianza al 95%.</sub>

### Normas sobre los hijos

63 países por medida, 38 con las tres. Las medidas no forman una escala: ideal y maternidad casi no se correlacionan (r = 0,09) y el deber nunca se preguntó junto a ellas.

- En el promedio de los países, una desviación estándar más de posmaterialismo va con 2,7 puntos menos de acuerdo con que la mujer necesita hijos y 1,6 menos con que tener hijos es un deber. Con el ideal de hijos la asociación es mínima y positiva (+0,013 hijos).
- La asociación con la maternidad es negativa en todas las regiones, de 4,7 puntos en Europa occidental y los países anglosajones a 1,5-1,8 en Asia del sur y sudeste y en Europa postcomunista. Con el deber solo tres regiones se distinguen de cero.
- Entre países hay persistencia en los niveles (donde más se decía que la mujer necesita hijos es donde hoy más se dice que es un deber, r = 0,72), pero no en la asociación con el posmaterialismo (r = 0,20).

**Figura 4. Asociación con las normas por región y país**

![AME del posmaterialismo por región, con el BLUP de cada país](all_countries/figuras/B_all.png)

<sub>Fuente: elaboración propia a partir de la World Values Survey, archivo longitudinal, olas 1989-2022. AME del posmaterialismo (1 DE), M2, hombres y mujeres de 18 a 59 años, ponderado. Rombos negros: promedio de la región en una meta-regresión de efectos aleatorios (REML), con intervalo de confianza al 95%. Puntos: BLUP de cada país.</sub>

Otras figuras y tablas en [all_countries/figuras/](all_countries/figuras/) y [all_countries/tablas/](all_countries/tablas/): posmaterialismo por región (T4), estimaciones por país (F1, A1), vía por educación (F3, A2), tramos de edad para tener hijos (F4), meta-análisis y meta-regresión (T2, T3), normas por región y país (H1, H2, N1, N2, A3, TB) y homologación de las normas (TH).

## Conclusiones

[en desarrollo]

## Bibliografía

- Esping-Andersen, G., y Billari, F. C. (2015). Re-theorizing family demographics. *Population and Development Review*, 41(1), 1-31.
- Fairbrother, M. (2014). Two multilevel modeling techniques for analyzing comparative longitudinal survey datasets. *Political Science Research and Methods*, 2(1), 119-140.
- Inglehart, R. (1977). *The silent revolution: Changing values and political styles among Western publics*. Princeton University Press.
- Inglehart, R. (1997). *Modernization and postmodernization: Cultural, economic, and political change in 43 societies*. Princeton University Press.
- Karlson, K. B., Holm, A., y Breen, R. (2012). Comparing regression coefficients between same-sample nested models using logit and probit: A new method. *Sociological Methodology*, 42(1), 286-313.
- Lesthaeghe, R. (2010). The unfolding story of the second demographic transition. *Population and Development Review*, 36(2), 211-251.
- Lesthaeghe, R. (2014). The second demographic transition: A concise overview of its development. *Proceedings of the National Academy of Sciences*, 111(51), 18112-18115.
- Lesthaeghe, R., y Surkyn, J. (1988). Cultural dynamics and economic theories of fertility change. *Population and Development Review*, 14(1), 1-45.
- Lesthaeghe, R., y van de Kaa, D. J. (1986). Twee demografische transities? En D. J. van de Kaa y R. Lesthaeghe (Eds.), *Bevolking: Groei en krimp*. Van Loghum Slaterus.
- Mood, C. (2010). Logistic regression: Why we cannot do what we think we can do, and what we can do about it. *European Sociological Review*, 26(1), 67-82.
- Surkyn, J., y Lesthaeghe, R. (2004). Value orientations and the second demographic transition (SDT) in Northern, Western and Southern Europe: An update. *Demographic Research*, Special Collection 3, 45-86.
- van de Kaa, D. J. (1987). Europe's second demographic transition. *Population Bulletin*, 42(1).
- Zaidi, B., y Morgan, S. P. (2017). The second demographic transition theory: A review and appraisal. *Annual Review of Sociology*, 43, 473-492.
