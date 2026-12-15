# Encuesta Bicentenario UC

Análisis aparte para Chile con la Encuesta Bicentenario UC (2006-2014), con el mismo diseño que el análisis de la World Values Survey del [README principal](../README.md): mismas variables dependientes, modelos M1 a M3, AME, descomposición KHB, tempo por tramo de edad, hombres y mujeres de 18 a 59 años, con y sin ponderador. Los do-files son `construir_bicentenario.do` (arma la base) y `analisis_bicentenario.do`.

## Datos

Archivos anuales de 2006, 2008, 2009, 2011, 2012, 2013 y 2014 (las olas que preguntan por hijos). Disponible en [encuestabicentenario.uc.cl](https://encuestabicentenario.uc.cl). Las bases no están en el repositorio.

## Medidas

La Encuesta Bicentenario no incluye la batería de Inglehart, así que la réplica es conceptual: usa un índice de actitudes asociadas a la segunda transición demográfica. Es el promedio de los puntajes z de tres ítems: matrimonio homosexual, convivencia sin matrimonio y derecho al aborto (olas 2006, 2008, 2011, 2013 y 2014). La alternativa es usar solo el ítem de aborto, disponible en las 7 olas.

Diferencias con la WVS:
- En M3, nivel socioeconómico en vez de ingreso subjetivo.
- Pruebas de robustez propias: excluyendo 2014 y número de hijos con tope en 5.

## Resultados

**Figura 1. Valores familiares según si la persona tiene hijos**

![Índice de valores familiares por año, según tenencia de hijos](figuras/F1_values_by_parenthood_indice.png)

<sub>Fuente: elaboración propia a partir de la Encuesta Bicentenario UC, 2006-2014. Promedios ponderados del índice de valores familiares liberales (matrimonio homosexual, convivencia y aborto); hombres y mujeres de 18 a 59 años.</sub>

Promedio del índice de valores familiares liberales (z) en los años que lo tienen (2006, 2008, 2011, 2013 y 2014), con ponderador.
- Quienes no tienen hijos son más liberales en todos los años.
- Ambos grupos se liberalizan en el período, sobre todo entre 2011 y 2013.
- Entre las mujeres la brecha se cierra en 2014; entre los hombres se amplía hacia el final.
- Igual que en la WVS, la brecha es bruta y no descuenta la edad.

**Figura 2. Asociación por tramo de edad**

![AME de la medida de valores por tramo de edad](figuras/F2_tempo_age_indice_w.png)

<sub>Fuente: elaboración propia a partir de la Encuesta Bicentenario UC, 2006-2014. Efectos marginales promedio del modelo M2 (logit para tener hijos, Poisson para número de hijos) con interacción entre el índice de valores y tramo de edad; controles de edad, año de encuesta y educación. Estimaciones ponderadas, intervalos de confianza al 95%.</sub>

- Ninguna estimación por tramo de edad se distingue de cero, y las pruebas conjuntas tampoco son significativas (p entre 0,21 y 0,87).
- No se replica la asociación negativa de las mujeres de 18 a 24 años que aparece en la WVS: en Bicentenario esa estimación es positiva (+2,5 puntos) y no significativa.

Versión sin ponderar: [F2_tempo_age_indice_uw.png](figuras/F2_tempo_age_indice_uw.png).

**Figura 3. Robustez**

![AME de la medida de valores bajo especificaciones alternativas](figuras/F3_robustness_indice.png)

<sub>Fuente: elaboración propia a partir de la Encuesta Bicentenario UC, 2006-2014. Efectos marginales promedio de los modelos M2 (y M3 donde se indica), logit para tener hijos y Poisson para número de hijos, bajo especificaciones alternativas. Intervalos de confianza al 95%.</sub>

Misma lógica que la figura 3 de la WVS, con la medida de valores de Bicentenario.
- En la especificación principal ninguna estimación se distingue de cero. Hombres: 0,0 puntos en la probabilidad de tener hijos y +0,001 hijos. Mujeres: +0,8 puntos y −0,03 hijos.
- Solo dos de las 42 estimaciones son significativas al 5%, ambas en mujeres:
  - con M3 sin ponderar, la probabilidad de tener hijos (+1,3 puntos);
  - con la medida alternativa (solo aborto), el número de hijos (−0,06).
- En el número de hijos, las estimaciones de las mujeres son negativas en todas las especificaciones (entre −0,01 y −0,06), aunque casi nunca significativas.

**Vía por educación**

- La descomposición KHB del paso de M1 a M2 es negativa en los 8 casos (2 resultados, 2 sexos, con y sin ponderador) y significativa en 7.
- Antes de considerar la educación, la asociación negativa de las mujeres con el número de hijos es significativa (−3,9%). Más de la mitad se debe a diferencias educativas, y lo que queda deja de ser significativo.
- Al comparar personas con la misma educación, entre las mujeres la asociación con tener hijos se vuelve levemente positiva.

| Resultado | Sexo | Total, sin considerar educación | Neta de educación | Vía educación |
|---|---|---|---|---|
| Tener hijos | Hombres | −3,8% | +0,3% | −4,1%** |
| Tener hijos | Mujeres | −0,9% | +7,4% | −7,7%*** |
| N° de hijos | Hombres | −1,5% | +0,0% | −1,6%*** |
| N° de hijos | Mujeres | −3,9%** | −1,6% | −2,3%*** |

<sub>Fuente: elaboración propia a partir de la Encuesta Bicentenario UC (2006-2014). Descomposición KHB entre los modelos M1 (edad, edad al cuadrado y año de encuesta) y M2 (M1 + educación); logit para tener hijos y Poisson para número de hijos, con errores estándar robustos. Hombres y mujeres de 18 a 59 años, estimaciones ponderadas. * p<0,05, ** p<0,01, *** p<0,001.</sub>

## Notas de armonización

- En 2011 y 2012, la pregunta por número de hijos se salta a quienes no tienen hijos. Esos casos se codifican como 0; tienen el perfil de las personas sin hijos de 2008 y 2013.
- En 2014 solo se pregunta si tiene hijos (no cuántos) y no se pregunta la actividad del entrevistado. El empleo lleva una categoría "no preguntado" para 2014, que queda absorbida por el efecto fijo de esa ola.
- El archivo original de 2009 trae 249 filas vacías, que se eliminan.
- Educación (3 niveles) y situación de pareja (4 categorías) se armonizan con las mismas categorías que en la WVS.
- Las olas 2016 a 2023 no preguntan por hijos propios. 2024 sí pregunta y trae los ítems de valores, pero no se incluye en esta versión. 2025 pregunta por hijos pero no trae los ítems de valores.
