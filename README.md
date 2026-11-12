# Posmaterialismo y comportamiento reproductivo en Chile

## Idea general

La teoría de la segunda transición demográfica plantea que los valores orientados a la autonomía y la autorrealización compiten con tener hijos. Este análisis explora, de forma correlacional, si en Chile el posmaterialismo (en el sentido de Inglehart) se asocia con tener hijos y con cuántos hijos se tiene. La estimación principal usa la World Values Survey (1990-2018) y se replica con la Encuesta Bicentenario UC (2006-2014), en hombres y mujeres de 18 a 59 años.

## Datos

Las bases no están en el repositorio.

- **World Values Survey**, archivo longitudinal, Chile, olas 1990, 1996, 2000, 2006, 2012 y 2018. Disponible en [worldvaluessurvey.org](https://www.worldvaluessurvey.org).
- **Encuesta Bicentenario UC**, archivos anuales de 2006, 2008, 2009, 2011, 2012, 2013 y 2014 (las olas que preguntan por hijos). Disponible en [encuestabicentenario.uc.cl](https://encuestabicentenario.uc.cl).

## Estructura

```
WVS/
  analisis_wvs.do               análisis principal
  figuras/
  tablas/
Bicentenario/
  construir_bicentenario.do     arma la base desde los archivos anuales
  analisis_bicentenario.do      réplica del análisis WVS
  figuras/
  tablas/
```

## Medidas

**Variable explicativa.** En la WVS, el índice de posmaterialismo de 12 ítems (Y001, 0-5), estandarizado sobre la muestra analítica. El índice de 4 ítems (Y002) se usa como prueba de robustez.

La Encuesta Bicentenario no incluye la batería de Inglehart, así que la réplica es conceptual: usa un índice de actitudes asociadas a la segunda transición demográfica. Es el promedio de los puntajes z de tres ítems: matrimonio homosexual, convivencia sin matrimonio y derecho al aborto (olas 2006, 2008, 2011, 2013 y 2014). La alternativa es usar solo el ítem de aborto, disponible en las 7 olas. Se elige con `BICVAL` en el bloque [1], y la medida que no se elige entra como prueba de robustez.

**Variables dependientes.**
- Tiene hijos (logit).
- Número de hijos (Poisson con errores robustos, consistente para la media aunque no se cumpla media = varianza).
- Número de hijos entre quienes tienen al menos uno (Poisson truncado en cero).

## Modelos

Se estiman tres modelos, siempre sobre la misma muestra:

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

## Figuras

| Archivo | Contenido |
|---|---|
| `F1_postmat_by_parenthood.png` (WVS) / `F1_values_by_parenthood_indice.png` (Bicentenario) | Medida de valores por ola, según si la persona tiene hijos, hombres y mujeres |
| `F2_tempo_age_*.png` | AME de la medida de valores sobre tener hijos y sobre el número de hijos, por tramo de edad (`_w` ponderado, `_uw` sin ponderar) |
| `F3_robustness*.png` | AME de M2 bajo las especificaciones alternativas |

## Tablas

En Bicentenario los nombres llevan además el sufijo de la medida de valores (`_indice`).

| Archivo | Contenido |
|---|---|
| `T1_descriptives` | Descriptivos de la muestra analítica por sexo |
| `T2_parent_ame_*` | AME sobre tener hijos, M1 a M3, y modelo lineal de probabilidad |
| `T3_nchild_ame_*` | AME sobre el número de hijos (Poisson) |
| `T4_nchild_parents_ame_*` | AME sobre el número de hijos entre quienes tienen (Poisson truncado en cero) |
| `T5_khb_*` | Descomposición KHB del paso de M2 a M3 |
| `T6_sexdiff_*` | Diferencia entre mujeres y hombres en el AME (M2) |
| `A1` a `A3` | Coeficientes completos (odds ratios y razones de tasas) |
| `A4_robustness` | AME de M2 bajo las especificaciones alternativas |
| `A5_khb_education` | Aporte de la educación (KHB): pasos de M1 a M2 y de M1 a M3 |

Los sufijos `_w` y `_uw` indican estimación con y sin ponderador.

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

## Referencias

- Karlson, K. B., Holm, A., y Breen, R. (2012). Comparing regression coefficients between same-sample nested models using logit and probit: A new method. *Sociological Methodology*, 42(1), 286-313.
- Mood, C. (2010). Logistic regression: Why we cannot do what we think we can do, and what we can do about it. *European Sociological Review*, 26(1), 67-82.
- Santos Silva, J. M. C., y Tenreyro, S. (2006). The log of gravity. *The Review of Economics and Statistics*, 88(4), 641-658.
