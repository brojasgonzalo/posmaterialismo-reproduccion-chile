# World Values Survey, Chile

Análisis aparte para Chile. La teoría de la segunda transición demográfica plantea que los valores orientados a la autonomía y la autorrealización compiten con tener hijos. Este análisis explora, de forma correlacional, si en Chile el posmaterialismo (en el sentido de Inglehart) se asocia con tener hijos y con cuántos hijos se tiene. Usa la World Values Survey (1990-2018), en hombres y mujeres de 18 a 59 años. El do-file es `analisis_wvs.do`. El mismo diseño se aplicó a todos los países de la WVS en el [README principal](../README.md).

## Datos

Las bases no están en el repositorio.

- **World Values Survey**, archivo longitudinal, Chile, olas 1990, 1996, 2000, 2006, 2012 y 2018. Disponible en [worldvaluessurvey.org](https://www.worldvaluessurvey.org).

## Medidas

**Variable explicativa.** El índice de posmaterialismo de 12 ítems (Y001, 0-5), estandarizado sobre la muestra analítica. El índice de 4 ítems (Y002) se usa como prueba de robustez.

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
| M3 | M2 + situación de pareja, empleo, vivir con los padres e ingreso subjetivo |

Las variables que se suman en M3 pueden ser consecuencia de tener hijos, por lo que M3 se lee como una asociación condicional y no como un modelo "con controles".

- **Comparación entre modelos.** Se reportan efectos marginales promedio (AME) y un modelo lineal de probabilidad. No se comparan odds ratios entre logit anidados, porque cambian de escala entre modelos (Mood, 2010). El paso de M2 a M3 se descompone con el método KHB (Karlson, Holm y Breen, 2012). Con el mismo método se mide el aporte de la educación, de dos formas: el paso de M1 a M2 (solo educación) y el paso completo de M1 a M3 (educación junto con el bloque de M3).
- **Tempo.** AME del posmaterialismo por tramo de edad (18-24, 25-29, 30-34, 35-39, 40-49 y 50-59).
- **Sexo.** Hombres y mujeres se estiman por separado. La diferencia entre ambos se prueba en un modelo conjunto totalmente interactuado con sexo.
- **Ponderación.** Todo se estima con y sin ponderador (sufijos `_w` y `_uw`). El ponderador se reescala a media 1 dentro de cada ola.
- **Olas.** Entran como efectos fijos.

Pruebas de robustez:
- sin ponderar
- modelo lineal
- excluyendo 1990
- edad en años simples
- efectos fijos de cohorte de nacimiento
- solo localidades de 20.000 habitantes o más
- edades de 25 a 59
- medida alternativa de valores
- M3 con y sin ponderar

## Resultados

**Figura 1. Posmaterialismo según si la persona tiene hijos**

![Índice de posmaterialismo por ola, según tenencia de hijos](figuras/F1_postmat_by_parenthood.png)

<sub>Fuente: elaboración propia a partir de la World Values Survey, Chile, olas 1990-2018. Promedios ponderados del índice de posmaterialismo de 12 ítems; hombres y mujeres de 18 a 59 años.</sub>

Promedio del índice de 12 ítems (0-5) en cada ola, entre quienes tienen hijos (línea continua) y quienes no (línea punteada), con ponderador.
- Entre los hombres, quienes no tienen hijos tienen un índice más alto en todas las olas. Entre las mujeres pasa lo mismo en todas las olas salvo 2012.
- La brecha es bruta: quienes no tienen hijos son en promedio más jóvenes, y la figura no descuenta la edad. Eso lo hacen los modelos.
- No hay una tendencia ascendente del posmaterialismo en el período: entre los hombres, el índice es más bajo en 2018 que en 1990.

**Figura 2. Asociación por tramo de edad**

![AME del posmaterialismo por tramo de edad](figuras/F2_tempo_age_w.png)

<sub>Fuente: elaboración propia a partir de la World Values Survey, Chile, 1990-2018. Efectos marginales promedio del modelo M2 (logit para tener hijos, Poisson para número de hijos) con interacción entre posmaterialismo y tramo de edad; controles de edad, ola y educación. Estimaciones ponderadas, intervalos de confianza al 95%.</sub>

AME por tramo de edad, de un modelo M2 que interactúa la medida de valores con el tramo de edad. Si el posmaterialismo atrasara la llegada de los hijos sin cambiar cuántos se tienen al final, se esperaría una asociación negativa en los tramos jóvenes que se apaga en los mayores.
- Solo dos estimaciones se distinguen de cero, ambas en mujeres.
  - Entre los 18 y 24 años, una desviación estándar más de posmaterialismo va con 5,4 puntos porcentuales menos de probabilidad de tener hijos (IC: −9,3 a −1,5).
  - Entre los 35 y 39 años, va con 0,14 hijos menos (IC: −0,26 a −0,01).
- Desde los 25 años, la asociación con tener hijos es prácticamente cero en ambos sexos.
- Las pruebas conjuntas de que la asociación cambia con la edad no son significativas (p entre 0,06 y 0,82). Con 24 estimaciones en la figura, que dos salgan significativas... puede deberse al azar.

Versión sin ponderar: [F2_tempo_age_uw.png](figuras/F2_tempo_age_uw.png).

**Figura 3. Robustez**

![AME del posmaterialismo bajo especificaciones alternativas](figuras/F3_robustness.png)

<sub>Fuente: elaboración propia a partir de la World Values Survey, Chile, 1990-2018. Efectos marginales promedio de los modelos M2 (y M3 donde se indica), logit para tener hijos y Poisson para número de hijos, bajo especificaciones alternativas. Intervalos de confianza al 95%.</sub>

Cada fila es una forma distinta de estimar M2; la primera es la especificación principal.
- Ninguna de las 44 estimaciones es significativa al 5%.
- Los intervalos descartan asociaciones grandes. Por cada desviación estándar, el efecto no pasa de unos ±2,5 puntos porcentuales en la probabilidad de tener hijos ni de alrededor de una décima de hijo.
- El resultado no depende del ponderador, de la forma del modelo, de incluir 1990, de cómo se controla la edad, de agregar la cohorte de nacimiento, de la cobertura urbana ni del índice usado.
- Entre las mujeres, la leve asociación negativa con tener hijos desaparece al excluir a las menores de 25 años, en línea con la figura 2.
- Las filas de M3 corren las estimaciones hacia valores positivos. Es el efecto de comparar personas con la misma situación de pareja (ver tabla T5).

## Conclusiones

**No hay una asociación robusta entre valores y comportamiento reproductivo.** El posmaterialismo no se asocia de forma consistente con tener hijos ni con cuántos se tienen. Las estimaciones principales están cerca de cero, y los intervalos descartan asociaciones grandes: a lo más unos 2,5 puntos porcentuales en la probabilidad de tener hijos y alrededor de una décima de hijo por cada desviación estándar.

**Las pocas señales que aparecen están en las mujeres.** Van en la dirección que plantea la segunda transición demográfica:
- Las mujeres de 18 a 24 años más posmaterialistas tienen menor probabilidad de tener hijos (−5,4 puntos porcentuales).
- Entre los hombres no hay señal.

**Pero son atisbos, no un hallazgo.**
- Casi nunca son significativos, y las pruebas conjuntas de variación por edad tampoco lo son.
- La señal se concentra en las más jóvenes y desaparece desde los 25 años. Si se confirmara, apuntaría a un tema de calendario (postergar los hijos) más que a no tenerlos.

**Lo estructural pesa mucho más que los valores.**
- La situación de pareja es por lejos el factor más asociado a tener hijos: las personas solteras tienen 2% (hombres) y 6% (mujeres) de las odds de quienes están casadas.
- Entre las mujeres, la educación alta reduce las odds de tener hijos a la mitad o menos.
- Al comparar personas con la misma situación de pareja, la asociación de los valores se corre hacia arriba. La descomposición KHB muestra que ese movimiento viene sobre todo de la soltería (63% del cambio en hombres y 84% en mujeres; en ellas el cambio es significativo). No significa que las personas posmaterialistas tengan más hijos: es el efecto de comparar dentro de una misma situación de pareja, que además puede ser consecuencia de tener hijos.

**Parte de la asociación negativa pasa por la educación.** Es el resultado más consistente del análisis: aparece en ambos sexos, en ambos resultados y con y sin ponderador.
- Las personas más posmaterialistas tienen más educación, y las más educadas tienen menos hijos. La descomposición KHB del paso de M1 a M2 muestra que esa vía es negativa y significativa en los 8 casos (2 resultados, 2 sexos, con y sin ponderador). Es más fuerte entre las mujeres.
- Antes de considerar la educación, la asociación negativa en las mujeres es significativa en un caso: tener hijos (−13,9% en las odds). Casi la mitad de esa asociación se debe a diferencias educativas, y lo que queda deja de ser significativo.
- Al comparar personas con la misma educación, la asociación de los valores queda cerca de cero y en ningún caso es significativa.
- En el paso completo de M1 a M3, la educación explica entre un quinto y dos quintos del cambio; el resto corresponde sobre todo a la situación de pareja.

| Resultado | Sexo | Total, sin considerar educación | Neta de educación | Vía educación |
|---|---|---|---|---|
| Tener hijos | Hombres | −1,7% | +3,0% | −4,6%*** |
| Tener hijos | Mujeres | −13,9%* | −7,8% | −6,5%*** |
| N° de hijos | Hombres | +0,8% | +1,9% | −1,1%*** |
| N° de hijos | Mujeres | −2,5% | −0,2% | −2,3%*** |

<sub>Fuente: elaboración propia a partir de la World Values Survey (Chile, 1990-2018). Descomposición KHB entre los modelos M1 (edad, edad al cuadrado y ola) y M2 (M1 + educación); logit para tener hijos y Poisson para número de hijos, con errores estándar robustos. Hombres y mujeres de 18 a 59 años, estimaciones ponderadas. * p<0,05, ** p<0,01, *** p<0,001.</sub>


Esta descomposición describe; no prueba mediación causal. Lo más plausible es que la educación anteceda tanto a los valores como a los hijos, y en ese caso hay que leerla como un factor de confusión.

los resultados son coherentes con la idea de que los valores operan a la sombra de las estructuras. En chile, quién tiene hijos y cuántos depende sobre todo de la situación de pareja y de la educación, y los valores aportan, a lo más, matices de calendario entre las mujeres jóvenes.

## Chile en la comparación internacional

Resultados de Chile dentro del análisis de todos los países ([README principal](../README.md)). Ahí el índice se estandariza sobre todos los países, así que las cifras no coinciden exactamente con las de arriba.

- **Tener hijos y número de hijos.** Chile está entre los países con la asociación más débil. Ninguna de sus cuatro estimaciones de M2 es significativa. En número de hijos de los hombres es positiva (+0,029; puesto 87 de 97, de más negativo a más positivo). El promedio de los países (0,8 a 1,2 puntos menos de probabilidad de tener hijos y 0,021 a 0,032 hijos menos por desviación estándar) cae dentro del rango que las estimaciones de Chile no alcanzaban a descartar.
- **Vía por educación.** En Chile es significativa en los cuatro casos. El resultado más consistente de Chile es un patrón general: la vía es negativa en 72 a 89 países según resultado y sexo, y significativa en 26 a 53.
- **Calendario.** La señal de las mujeres jóvenes en Chile está en línea con el patrón de todos los países, donde la asociación entre las mujeres es negativa hasta los 39 años y se apaga desde los 40.
- **Normas.** Chile tiene las tres medidas. Ideal y maternidad casi no se correlacionan (r = 0,06). En la maternidad es el país latinoamericano donde menos baja. En el deber es el tercero más negativo de la región y el cuarto de los 63, aunque su estimación es imprecisa (−7,3 puntos, e.e. 2,4). En el ideal y en el número de hijos está cerca de cero.

| | Necesita hijos (%) | Asociación | Deber (%) | Asociación |
|---|---|---|---|---|
| América Latina y el Caribe | 52 | −3,7*** [8] | 36 | −3,5*** [12] |
| Chile | 62 | −2,1* (−2,5) | 36 | −7,3** (−5,3) |

<sub>Fuente: elaboración propia a partir de la World Values Survey, archivo longitudinal, olas 1989-2022. Porcentajes: promedios ponderados. Asociación: cambio en puntos porcentuales por 1 DE de posmaterialismo, M2, hombres y mujeres, ponderado. América Latina: promedio regional de una meta-regresión de efectos aleatorios (REML), número de países entre corchetes. Chile: estimación propia y BLUP entre paréntesis. * p<0,05, ** p<0,01, *** p<0,001.</sub>

Chile está entre los países con la asociación más débil en el comportamiento y es el latinoamericano donde menos pesa en la norma de maternidad. Hoy, en cambio, es de los países donde el posmaterialismo más se asocia con rechazar el deber de tener hijos.

## Notas de armonización

- En 1990 no se preguntó el nivel educacional (X025R). Para esa ola se construye desde la edad a la que la persona terminó de estudiar (X023R): hasta 15 años es nivel bajo, de 16 a 20 medio y 21 o más alto. Los cortes se validaron contra X025R en las olas 1996-2012, que tienen ambas variables.
- Las muestras de 1990 a 2006 solo incluyen localidades de 20.000 habitantes o más; las de 2012 y 2018 incluyen localidades más pequeñas.
- El número de hijos tiene tope en "5 o más".
- El ponderador S017 vale 1 para todos los casos en 1990 y 2012.
