-- Script generado desde: Analisis de nuevos comentarios - EXP.xlsx
-- 1. Agregar columna ultimo_comentario_pronatel (los registros fuera de la lista quedan en NULL)
ALTER TABLE public.observaciones
ADD COLUMN IF NOT EXISTS ultimo_comentario_pronatel TEXT;

-- 2. Cargar comentarios de Pronatel para los 1255 códigos de la lista
UPDATE public.observaciones AS o
SET ultimo_comentario_pronatel = v.comentario
FROM (VALUES
  ('H1-OC-100-141', 'Anderson Vasquez(GL-02584-2026)(10/11/2026): En dicha carta adjuntan fotografías del año 2024, en la cuales se observa que la parte superior de la puerta (Vista interna), no presenta caída

Anderson Vasquez (18/5/2026): Se realizó visita en campo, en la cual se observa que el portón tiene parte superior fija plana, la cual acumula agua pluvial (vista interna)
 
 Gustavo Roncal (14/04/2026) cartas GL-00472-2026/GNP: De la inspeccion en gabinete, se verifica acreditacion, Gilat presenta fotos en el cual se evidencia la puerta con buen acabado y operativo. Se levanta la observacion.
 
 
 Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.
 
 28/10/2025 Jaime Albarran: Se evalua la carta GL-2035-2025 y se verifica fotos del porton, sin embargo no se evidencia la subsanacion del porton el cuak tiene parte superior fija con diseño que acumula agua'),
  ('A-332', 'Anderson Vasquez(0055-2026-MTC/24.10-CSM)(16/11/2026): De la visita en campo, se evidenció que el ITM del rectificador es de 40 A
 Sin embargo, los planos ubicados al interior del T.G no se encuentran en buen estado'),
  ('A-337', 'Anderson Vasquez(0055-2026-MTC/24.10-CSM)(16/11/2026): De la visita en campo, se evidenció que en el plano asbuilt digital indica que el calibre del cable para la alimentación del rectificador es de 10 mm2. Asimismo, los planos ubicados al interior del TG, no se encuentran en buen estado
 
 Luis Cuzcano (21/07/26) carta GL-01657-2026/GNP:
 Plano presentado rev 0 se visualiza plano IE-07 seccion de conductor del CKTO Rectificador 10mm2.. 
 difiere del diagrama unifilar y lo instalado en campo.
 Pendiente actualizar plano, debe decir 6mm2.'),
  ('A-351', 'Anderson Vasquez(0055-2026-MTC/24.10-CSM)(16/11/2026): De la visita en campo, se evidenció que el mástil de acometida y los soportes de la escalerilla, no cuentan con conexión al SPAT'),
  ('H1-OC-25-309', 'Anderson Vasquez(0055-2026-MTC/24.10-CSM)(16/11/2026): De la visita en campo, se evidenció que el nodo no cuenta con tuberías de drenaje
 
 Ricardo Rosadio (08-01-2026): Gilat NO adjunta sustento en carta GL-2424-2025/GNP'),
  ('H1-OC-100-178', 'Anderson Vasquez (0055-2026-MTC/24.10-CSM)(30/11/2026): De la visita en campo, se evidenció que los esparragos para el anclaje de las bases de la torre, no cuentan con contratuercas'),
  ('H1-OC-100-191', 'Anderson Vasquez(GL-02584-2026)(17/12/2026): En dicha carta adjuntan fotografías con fecha anterior a la ultima visita realizada por el personal de PRONATEL (Informe  0055-2026-MTC/24.10-CSM). En dicha visita se evidenció que la observación aún no estaba subsanada

Anderson Vasquez (0055-2026-MTC/24.10-CSM)(30/11/2026): De la visita en campo, se evidenció que la puerta tiene parte fija con área que acumula agua pluvial(vista interior)
 
 Anderson Vasquez (17/5/2026): Se realizó visita en campo, en la cual se observa que la puerta tiene parte fija con área que acumula agua pluvial(vista interior)
 
 Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.
 
 28/10/2025 Jaime Albarran: Se evalua la carta GL-2035-2025 y se verifica:
 - Sustento aplicación 03 capas Pintura
 Sin embargo no se evidencia la subsanación de: "diseño de puerta tiene parte fija con área que acumula agua pluvial"'),
  ('H1-OC-100-195', 'Anderson Vasquez(GL-02584-2026)(17/12/2026): En dicha carta adjuntan fotografías con fecha anterior a la ultima visita realizada por el personal de PRONATEL (Informe  0055-2026-MTC/24.10-CSM). En dicha visita se evidenció que la observación aún no estaba subsanada

Anderson Vasquez (0055-2026-MTC/24.10-CSM)(30/11/2026): De la visita en campo, se evidenció que el espacio entre el muro del nodo de acceso con el nodo de transporte se encuentra sellado con sikaflex, en la cual se evidencia que se encuentra desprendida en algunos tramos
 
 Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.
 
 Sustento presentado no justifica la subsanación de observación indicada, no se ha instaladado flanche o plancha metalica.'),
  ('A-392', 'Anderson Vasquez (0055-2026-MTC/24.10-CSM)(28/11/2026): De la visita en campo, se evidenció que el cable de gestión del equipo rectificador, no cuenta con capucha ni etiqueta. Asimismo, no indica su categoria'),
  ('A-430', 'Anderson Vasquez (0055-2026-MTC/24.10-CSM)(28/11/2026): De la visita en campo, se evidenció que la escalerilla del shelter, no cuenta con conexión al SPAT'),
  ('A-432', 'Anderson Vasquez (0055-2026-MTC/24.10-CSM)(28/11/2026): De la visita en campo, se evidenció que los cables a tierra y de energía en las cajas de derivación del TG, se encuentran incompletas'),
  ('H1-OC-75-319', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-75-320', 'Anderson Vasquez (0055-2026-MTC/24.10-CSM)(28/11/2026): De la visita en campo, se evidenció que zonas con eflorscencia y el color de pintura no es tamizada
 
 Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-75-321', 'Anderson Vasquez (0055-2026-MTC/24.10-CSM)(28/11/2026): De la visita en campo, se evidenció que quiñes en los ladrillos
 
 Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-75-324', 'Anderson Vasquez (0055-2026-MTC/24.10-CSM)(28/11/2026): De la visita en campo, se evidenció que eflorescencia en las columnas, vigas y sobrecimientos
 
 19/01/2026 Luis Cuzcano, Mediante carta N° GL-02424-2025/GNP
 Presentan sustento técnico, en el cual, indican que la presencia de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
 Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.'),
  ('H1-OC-75-327', 'Anderson Vasquez (0055-2026-MTC/24.10-CSM)(28/11/2026): De la visita en campo, se evidenció tramos de la concertina en las cuales, el alambre galvanizado no se encuentra tensado
 
 Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-75-334', 'Anderson Vasquez (0055-2026-MTC/24.10-CSM)(28/11/2026): De la visita en campo, se evidenció que las tuberías de drenaje se encuentran ubicadas en el eje 1, mientras que en la lámina A-01 indica que deben estar en el eje A'),
  ('OCI-1379', 'Anderson Vasquez(GL-02584-2026)(17/12/2026): En dicha carta adjuntan sustento, mas no fotografías de subsanación

Anderson Vasquez (0055-2026-MTC/24.10-CSM)(28/11/2026): De la visita en campo, se evidenció que eflorescencia en muros, vigas, columnas y sobrecimientos del nodo (exterior e interior)
 
 Eduardo Tamariz - 3/11/2026 - Carta GL-2584-2026/GNP: Del documento acreditado (Sustento Técnico, noviembre 2025), se visualiza que el contratado sustenta la no intervención respecto al embolsamiento de la pintura, sin evidenciar su corrección. Dicho sustento no acredita la subsanación, toda vez que el embolsamiento corresponde a un defecto del acabado de la pintura. Se mantiene la observación.
 
 Anderson Vasquez (18/6/2026)(GL-01264-2026/GNP): En dicha carta adjuntan las mismas acreditaciones de la evaluación anterior
 
 16/01/2026 Luis Cuzcano, Mediante carta N° GL-02424-2025/GN.
 Presentan sustento técnico, en el cual, indican que la presencia de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
 Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.
 
 
 04/04/2025 Leslie Soto: Se revisa Carta GL-00699-2025/GNP, donde se verifica el Sustento Técnico presentado por la empresa operadora que acredita que la observación no afecta la funcionalidad de la red. Queda pendiente la evaluación por la DIOP para la subsanación de la observación.'),
  ('A-469', 'Luis Cuzcano (26/02/2026) se realizó evaluacion de acreditaciones remitidas mediante carta GL-0034-2026/GNP
Fotografias presentadas de fecha 10/01/2025 son anteriores a la visita de PRONATEL el 10/09/2025 donde detectaron etiquetado en el cableado de las barras borneras equipotenciales SGB, MGB, AGB y RF, se encuentran ilegibles.
Es necesario fotografias actualizadas.
Observacion se mantiene.

Anderson Vasquez(10/9/2025): Se realizó la visita en campo, donde se evidenció que el etiquetado en el cableado de las barras borneras equipotenciales SGB, MGB, AGB y RF, se encuentran ilegibles
 
 Luis Cuzcano (20/08/2025) se realizó evaluacion de acreditaciones remitidas mediante Link Block 06:
 * Fotografias georeferenciadas fechadas el 10/01/2025 de conductores en barras equipotenciales.
 Sin embargo se visualiza que la identificacion de los conductores en las barras MGB, SGB difieren de lo indicado en Diagrama Unifilar del SPAT.
 Por lo cual la observacion se mantiene..'),
  ('H1-OC-100-199', 'Anderson Vasquez(GL-02584-2026)(10/11/2026): En dicha carta adjuntan la misma acreditación enviada anteriormente en la carta GL-0472-2026/GNP

Anderson Vasquez (10/6/2026)(GL-01077-2026/GNP): En dicha carta adjuntan  protocolo de verticalidad y certificado de calibración
Sin embargo, no adjuntan panel fotográfico

Jaime Albarran 9/4/2026: Se revisa la carta GL-00472-2026/GNP y se verifica:
- Declaracion jurada por falta de Protocolo de verticalidad.
Sin embargo se reguiere el protocolo de verticaliad, certificado de calibracion de equipo y reporte fotografico'),
  ('H1-OC-100-221', 'Anderson Vasquez(GL-02102-2026)(5/10/2026): En dicha carta adjuntan fotografías con fecha 9/10/2024, en las cuales se aprecia el retoque de pintura en la torre.
Sin embargo, el personal de PRONATEL, realizó visita el día 10/9/2025, en la cual se observó daños en la pintura de la torre

Anderson Vasquez(10/9/2025): Se realizó la visita en campo, donde se evidenció que falta retoques de pintura en la torre'),
  ('H1-OC-75-393', 'Anderson Vasquez(GL-02584-2026)(9/11/2026): En dicha carta adjuntan la misma DJ enviado anteriormente en la carta GL-2035-2025/GNP

Anderson Vasquez (17/5/2026): Se realizó visita en campo, en la cual se observa que el portón cuenta con parte fija recta, en la cual acumala agua pluvial (vista interior)
 
 Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.
 
 27/10/2025 Jaime Albarran: Se evalua la carta GL-2035-2025 y se verifica plano de estrucutra y el informe de aplicación de 3 capas de pintura. Sin embargo no se evidencia subsanación de la parte fija del porton que acumula agua el cual es recto y no tiene caida
 
 Anderson Vasquez (10/9/2025):Se realizó la visita en campo, donde se evidencia que parte fija de portón es recto , no cuenta con caída'),
  ('H1-SP-75-29', 'Luis Cuzcano (30-03-2026) GL-0034-2026/GNP: Fotografias presentadas fechadas 11/08/2025 aun se visualiza el uso de conector de aluminio para realizar empalme de la bajante de puesta a tierra de RF.
Se solicita conectores de cobre tipo C por su baja resistencia y excelente conductividad, es ideal para realizar estas derivaciones de puesta  tierra.
Por lo expuesto la observacion se mantiene. 

Luis Cuzcano-30/10/2025 se realizo evaluacion de acreditacioens presentadas mediante carta N° GL-2035-2025/GNP.
Fotografias y video georeferenciados fechadas 11/08/25 del uso de conector de aluminio para realizar empalme de la bajante de puesta a tierra de RF.
Se solicita conectores de cobre tipo C por su baja resistencia y excelente conductividad, es ideal para realizar estas derivaciones de puesta  tierra.
Por lo expuesto la observacion se mantiene. 

Anderson Vasquez (10/9/2025) 0029-2025-MTC/24.10-CSM:Se realizó la visita en campo, donde se evidencia que cable a tierra de las baras RF se encuentra instalado.
 Sin embargo, no cuenta con conector tipo C'),
  ('A-543', 'Luis Cuzcano (21/07/26) carta GL-01657-2026/GNP:
Presentan carta de aprobacion de Estudio de Ingenieria, en dicho estudio se verifica en planos de IIEE, Diagrama unifilar de TG. Lamina IE-07 seccion de conductor del CKTO Luminaria y Tomacorriente 4mm2.. 
el cual difiere con la seccion del cableado instalado en campo.
Deberan presentar evidencia fotografica del cambio de cable en CKTO de luminarias y Tomacorriente.'),
  ('H1-SP-100-34', '17/08/2026 Mentor Chauca Carranza: Se evalua carta GL-01880-2026/GNP y se verifica que no se remitieron sustentos para el levantamiento de la observacion, por lo que la observacion se mantiene.

Anderson Vasquez (8/6/2026)(GL-01264-2026/GNP): En dicha carta adjuntan las mismas acreditaciones de la evaluación anterior

Anderson Vasquez (16/4/2026)(GL-00472-2026/GNP): En dicha carta adjuntan fotografías con fecha 15/01/2025, en las cuales se aprecia la conexión al SPAT de las escalerillas
Sin embargo, personal de PRONATEL, realizó visita en campo, el día 10/9/2025, en el cual indicó que faltan jumper para conexión en escalerilla. Asimismo se evidenció que un jumper no se encuentra conectado
Se requiere acreditaciones actuales

Anderson Vasquez (10/9/2025): Se realizó la visita en campo, donde se evidenció que faltan jumper para conexión en escalerilla. Asimismo se evidenció que un jumper no se encuentra conectado'),
  ('OCI-0954', 'Contratado presento como acreditacion pantallazos fechados el 22/11/2024 de las pruebas de velocidad del servicio de Internet en el IAO con los siguientes resultados:
* Latencia 11.2ms
* Velocidad del Internet(Upload 11.7 Mbps  y Download 9.77Mbps).
* TIA (Tasa de Incidencia de averias) NO APLICA para este etapa de inversion.
Sin embargo no presentan la prueba de Ping a una direccion, podria ser a google, para obtener la PERDIDA DE PAQUETES. 
Por lo expuesto la observacion se mantiene.'),
  ('OCI-0939', 'Contratado presento como acreditacion pantallazos de ping al IP de la IAO.
Via Terminal de monitoreo remoto de Pronatel, se accedio en fecha 01/04/2025 al gestor de los Acces point Cambium Network, en el  IAO AM-0041-IE01 SANTO TOMAS, se verifica estado ON LINE y cuenta con servicio de Internet.
Queda pendiente las pruebas de velocidad en el IAO.
* Latencia 
* Perdidad de paquetes 
* Velocidad del Internet Upload/Download.
* TIA (Tasa de Incidencia de averias) NO APLICA para este etapa de inversion.
Por lo expuesto la observacion se baja a menor.'),
  ('C-269', 'Alberto Llavilla 0043-2026-MTC/24.10 (supervision campo)  01/07/2026: se evidencio que cables en barra no cuentan con identificacion'),
  ('H1-OC-50-276', 'Alberto Llavilla 0043-2026-MTC/24.10 (Supervision campo) 01/07/2026: no presentan planos'),
  ('H1-OC-50-278', 'Alberto Llavilla 0043-2026-MTC/24.10 (Supervision campo) 01/07/2026: no presentan planos'),
  ('H1-OC-50-279', 'Alberto Llavilla 0043-2026-MTC/24.10 (Supervision campo) 01/07/2026: no presentan planos'),
  ('H1-OC-50-291', 'Alberto Llavilla 0043-2026-MTC/24.10 (Supervision campo) 01/07/2026: no presentan planos'),
  ('H1-OC-50-306', '01/09/2026 Alberto Llavilla GL-02102-2026/GNP: presentan fotos donde se evidencia la contratuerca instalada en las rejillas

Alberto Llavilla 0043-2026-MTC/24.10 (supervision campo)  01/07/2026: se evidencia que faltan contratuercas'),
  ('H1-OC-50-310', 'Alberto Llavilla 0043-2026-MTC/24.10 (supervision campo)  01/07/2026: no presentan planos'),
  ('H1-OC-50-326', 'Alberto Llavilla 0043-2026-MTC/24.10 (supervision campo)  01/07/2026: no presentan planos'),
  ('H1-OC-50-327', 'Alberto Llavilla 0043-2026-MTC/24.10 (supervision campo)  01/07/2026: no presentan planos'),
  ('H1-OC-50-328', 'Alberto Llavilla 0043-2026-MTC/24.10 (supervision campo)  01/07/2026: no presentan planos'),
  ('H1-OC-50-329', 'Alberto Llavilla 0043-2026-MTC/24.10 (supervision campo)  01/07/2026: no presentan planos'),
  ('H1-SF-100-18', 'Alberto Llavilla 0043-2026-MTC/24.10 (supervision campo)  01/07/2026: se evidencio que  sensor de puerta abierta en shelter no fue instalado'),
  ('H2-IAO-25-48', 'Anderson Vasquez(GL-02584-2026)(4/11/2026): En dicha carta adjuntan las mismas acreditaciones de la evaluación anterior

Anderson Vasquez (4/5/2026)(GL-01077-2026/GNP): En dicha carta adjuntan fotografías con fecha 23/1/2025, en las cuales se aprecia las pruebas de speed test respecto al INTRANET.
Sin embargo, no adjunta fotografías respecto a las pruebas de la velocidades de subida y bajada del INTERNET

Anderson Vasquez (9/7/2025): Se revisó el link del BLOQUE 1. Donde adjuntan fotografías de las pruebas de velocidad de INTRANET. Sin embargo,  no adjuntan acreditaciones de las pruebas de FTP

Jaime Albaran(22/3/2025):Se revisa la carta GL-00314-2025/GNP y se verifica valores de transmision de subida y bajada dentro del rango permitido
Sin embargo no se evidencia las pruebas de FTP(Intranet)'),
  ('H2-IAO-25-49', 'Anderson Vasquez(GL-02584-2026)(5/11/2026): En dicha carta adjuntan las mismas acreditaciones de la carta anterior evaluada

Anderson Vasquez (4/5/2026)(GL-01077-2026/GNP): En dicha carta adjuntan fotografías con fecha 23/1/2025, en las cuales se aprecia las pruebas de speed test respecto al INTRANET.
Sin embargo, no adjunta fotografías respecto a las pruebas de la velocidades de subida y bajada del INTERNET

Anderson Vasquez (9/7/2025): Se revisó el link del BLOQUE 1. Donde adjuntan fotografías de las pruebas de velocidad de INTRANET. Sin embargo,  no adjuntan acreditaciones de las pruebas de FTP

Jaime Albaran(22/3/2025):Se revisa la carta GL-00314-2025/GNP y se verifica valores de transmision de subida y bajada dentro del rango permitido
Sin embargo no se evidencia las pruebas de FTP(Intranet)'),
  ('A-642', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026: se evindecio que el equipo no se encuentra en funcionamiento'),
  ('A-646', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026: se evidencio que los cables en el tablero general no cuentan con etiqueta de identificacion'),
  ('A-650', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026: no se cuenta con etquetas en los cables (al interior de las cajas de paso) de ambos tomacorrientes, ambos reflectores y luz de emergencia'),
  ('A-657', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026: no se cuenta con etquetas en los cables (al interior de las cajas de paso) de ambos tomacorrientes, ambos reflectores y luz de emergencia'),
  ('A-658', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026: se evindecio los cables de tierra en barras, tienen las etiquetas en blanco'),
  ('H1-OC-100-284', '01/09/2026 Alberto Llavilla GL-02102-2026/GNP: presentan fotos y video del sellado de las juntas de dilatacion sin embargo tambien se aprecia que la pintura de los muros se esta desprendiendo, se requiere fotos de los muros pintados correctamente

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026:  se evidencio muros con embolsamiento y desprendimiento de pintura

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

Sonia Haro (02-01-25): Contratado no presenta evidencias de la aplicación de aditivo en los muros, columnas y vigas para mitigar el salitre agresivo a fin de garantizar que no reaparezca al poco tiempo, tampoco se evidencia el uso de una escobilla o lija para eliminar de manera correcta el salitre existente como parte del proceso de limpieza (solo presento evidencias del descaramiento de la pintura antigua y pintado).
Según el Contratado adjunto solo 02 fotos indicando que uso Isacrílico Emulsión selladora como aditivo de mitigación de salitre, tener en cuenta que según sus propiedades no es un producto mitigante del salitre, incluso en su ficha técnica una de las normas de aplicación indica que las superficies deben estar limpias libre de salitre, por consecuencia no es válido su uso como aditivo para eliminar el salitre.
(25-11-24 Sonia Haro): Se evidencio mediante video la subsanación del sellado de la junta entre ambos nodos para evitar filtraciones, sin embargo, no presenta evidencia alguna de la subsanación de la humedad de consideración que presentan los muros. (Contratado presento cronograma de trabajo firmado + informe de procedimiento).
19/07/2024 En campo se evidencio que la observacion aun esta pendiente por subsanar.'),
  ('H1-OC-100-285', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026:  se evidencio muros con embolsamiento y desprendimiento de pintura'),
  ('H1-OC-100-286', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan declaracion jurado donde indican que "Estos efectos principalmente son de carácter estético, asociados a las condiciones climáticas de la región del Amazonas, sin que ello comprometa la integridad estructural ni la funcionalidad de los elementos estructurales", sin embargo para la subsanacion de la observacion se requieren fotografias del correcto pintado de los muros del nodo por lo tanto se mantiene la observacion

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026:  se evidencio muros con embolsamiento y desprendimiento de pintura

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.'),
  ('H1-OC-100-300', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026:  no presentan plano de torre

11/06/2026 Jaime Albarran: Se evalua carta GL-01264-2026/GNP y se verifica contratista adjunta planos sin embargo para la verficacion de las estructuras metalicas se requiere fotografias de la torre segun lo solicitado en el medio de probatorio'),
  ('H1-OC-100-315', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026: se evindecioque el extintor se encuentra con fecha de vencimiento no vigente'),
  ('OCI-1375', 'Eduardo Tamariz - 3/11/2026 - Carta GL-2584-2026/GNP: Del documento acreditado (Sustento Técnico, noviembre 2025), se visualiza que el contratado sustenta la no intervención respecto al embolsamiento de la pintura, sin evidenciar su corrección. Dicho sustento no acredita la subsanación, toda vez que el embolsamiento corresponde a un defecto del acabado de la pintura. Se mantiene la observación.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026: se evidencio muros del nodo con embolsamiento y desprendimiento de pintura

Anderson Vasquez (18/6/2026)(GL-01264-2026/GNP): En dicha carta adjuntan las mismas acreditaciones de la evaluación anterior

16/01/2026 Luis Cuzcano, Mediante  carta N° GL-02424-2025/GN.
Presentan sustento técnico, en el cual, indican que la presencia  de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.


04/04/2025 Leslie Soto: Se revisa Carta GL-00699-2025/GNP, donde se verifica el Sustento Técnico  presentado por la empresa operadora que acredita que la observación no afecta la funcionalidad de la red. Queda pendiente la evaluación por la DIOP para la subsanación de la observación.'),
  ('A-1579', '8/09/2025 Alberto Llavilla (Supervisión Campo 030-2025-MTC/24.10-CSM): Se evidencio que als etiquetas en las barras no coinciden con los planos'),
  ('H1-OC-25-835', 'Ricardo Rosadio (08-01-2026): Gilat NO adjunta sustento en carta GL-2424-2025/GNP

Sustento fotografico adjuntado evidencia que aun esta pendiente la subsanacion de dicha observacion'),
  ('OCI-0805', '8/09/2025 Alberto Llavilla (Supervisión Campo 030-2025-MTC/24.10-CSM): Se evidencia humedad presente en cintura de muros internos y externos al nodo'),
  ('H3-HS-100-98', 'Luis Cuzcano (12/11/26)-(GL-02584-2026/GNP):
No presentan evidencia de subsanacion de la observacion que hace referencia a señalizacion de caja de paso de puesta a tierra.(detalle en reporte fotografico).

18/06/2026 Alberto Llavilla GL-01264-2026/GNP: adjuntan las mismas acreditaciones presentadas en la carta anterior, la obsrvacion se mantiene

7/7/2025 Alberto Llavilla: Presentan foto de los pozos y la parte baja del cableado que llega a los pozos pero no presentan la señalizacion en la caja de paso observada.'),
  ('OCI-0303', 'Informe 025-2023-MTC/24.10.04: Se mantiene la observación

Informe 017-2023-MTC/24.10.04: No se verifico, Gilat no proporciono llave del Shelter

Informe 356-2023-MTC/24.10: Se mantiene'),
  ('D-462', 'Anderson Vasquez (10/12/2025): Se realizó la visita en campo, donde se evidenció que las baterías no se encuentran rotuladas'),
  ('D-465', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('D-466', 'Anderson Vasquez (10/12/2025): Se realizó la visita en campo, donde se evidenció que las baterías no se encuentran rotuladas'),
  ('D-469', 'Anderson Vasquez (10/12/2025): Se realizó la visita en campo, donde se evidenció que los diagramas en tablero no cuenta con identificacion del nodo, tampoco tiene firma del especialista.'),
  ('D-470', 'Anderson Vasquez (10/12/2025): Se realizó la visita en campo, donde se evidenció que caja de paso de un reflector no es rectangular, como se indica en plano asbuilt'),
  ('D-472', 'Anderson Vasquez (10/12/2025): Se realizó la visita en campo, donde se evidenció que una luminaría se encuentra inoperativa y la otra fue hurtada'),
  ('D-474', 'Anderson Vasquez (10/12/2025): Se realizó la visita en campo, donde se evidenció que una luminaría se encuentra inoperativa y la otra fue hurtada'),
  ('D-477', 'Anderson Vasquez (10/12/2025): Se realizó la visita en campo, donde se evidenció que:
 *Barras RF, cuentan con grasa conductiva
 * Las dimensiones de la Barra SGB son 288*100*5 mm y tiene 32 agujeros. Lo cual concuerda con la lámina IE-O4
 Sin embargo, se observó que:
 * Barra rack al interior del shelter no figura en los planos de planta ni en el diagrama unifilar (barra rack se conecta a barra SGB). 
 
 Alberto Llavilla (17/03/2025): Presesntan fotos de las barras
 Sin embargo se obsesrva lo siguiente:
 No presentan planos para verificar que las ubicaciones de las barras coincidan con las fotos de campo'),
  ('D-478', 'Anderson Vasquez (10/12/2025): Se realizó la visita en campo, donde se evidenció que los aisladores de la barra MGB, se encuentra cortado'),
  ('D-479', 'Anderson Vasquez (10/12/2025): Se realizó la visita en campo, donde se evidenció que el cable a tierra del PT-3, indica como destino el pararrayos, conforme al plano unifilar.
 Sin embargo, se observó que:
 * El cable a tierra del PT-2, indica O: Barra MGB y D: Pozo 2 (Etiquetado es al reves). Asimimismo, según plano unifilar debería tener como destino la barra SGB
 * El cable a tierra del PT-1, no cuenta con etiquetado legible'),
  ('D-480', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('D-481', 'Anderson Vasquez (10/12/2025): Se realizó la visita en campo, donde se evidenció que:
 * El etiquetado en las barras SGB, MGB y AGB se encuentran deterioradas
 * Barra rack instalada al interior del shelter, no figura en los planos
 
 Alberto Llavilla (17/03/2025): Presesntan fotos de las barras
 Sin embargo se observa lo siguiente:
 No presentan planos para verificar que las etiquetas en los cables de las barras coincidan con las fotos de campo'),
  ('D-483', 'Anderson Vasquez (10/12/2025): Se realizó la visita en campo, donde se evidenció que:
 * El etiquetado en las barras SGB, MGB y AGB se encuentran deterioradas
 * Barra rack instalada al interior del shelter, no figura en los planos
 
 Alberto Llavilla (17/03/2025): Presesntan fotos de las barras
 Sin embargo se observa lo siguiente:
 No presentan planos para verificar que las etiquetas en los cables de las barras coincidan con las fotos de campo'),
  ('D-484', 'Anderson Vasquez (10/12/2025): Se realizó la visita en campo, donde se evidenció que el sensor de puerta abierta del shelter, no se encuentra instalado'),
  ('D-487', 'Anderson Vasquez (10/12/2025): Se realizó la visita en campo, donde se evidenció que el sensor de puerta abierta del shelter, no se encuentra instalado'),
  ('D-490', 'Anderson Vasquez (10/12/2025): Se realizó la visita en campo, donde se evidenció que:
 * El extintor de incendios cuenta con señaletica y su gabinete cuenta con conexión al SPAT
 * Se encuentra ubicado según el plano asbuilt
 Sin embargo, se observó que no se encuentra vigente'),
  ('H1-OC-25-896', 'Anderson Vasquez(GL-01880-2026)(3/9/2026): En dicha carta adjuntan protocolo de EPS más registro fotográfico de las pruebas, firmado por especialista el 20/5/2021.
Sin embargo, no adjuntan certificado de calibración del equipo de medición o en su defecto una declaración jurada

Anderson Vasquez (26/5/2026)(GL-01264-2026/GNP): En dicha carta adjuntan protocolo de prueba realizada, cuenta con evidencia fotográfica y se encuentra firmada por especialista.
Sin embargo, no adjuntan certificado de calibración del equipo de medición o en su defecto una declaración jurada

6/4/2026 Alberto Llavilla GL-00472-2026/GNP: presentan declaracion jurada indicando: 
"Que los protocolos de Espesor de Película Seca (EPS) fueron ejecutados previamente al montaje de torres, como parte del proceso de fabricación y control de calidad, verificando que los valores obtenidos se encontraban dentro de los rangos establecidos en las especificaciones aplicables.
Estos constituyen una verificación técnica previa a la puesta en servicio de las estructuras, encontrándose las torres en condición conforme al momento de su montaje. Que, debido al tiempo transcurrido desde la ejecución de esta documentación y a un traspapelado y/o extravío parcial de la documentación técnica generada durante la etapa de ejecución de obra, no contamos con esta documentación, sin que ello implique la no realización de los ensayos ni la no conformidad de las estructuras al momento de su instalación."
➜Sin embargo en el caso de que no exista un protocolo de las pruebas ejecutadas de medicion de eps se debe realizar nuevamente y presentar el protocolo con el certificado de calibracion del equipo utilizado, asi mismo si la pintura ya no se encuentra en optimas condiciones se debe realizar el pintado nuevamente y presentar evidencias

Anderson Vasquez (10/12/2025): Se realizó la visita en campo.
 Sin embargo, el contratista no presentó el protocolo de verificación de EPS
 
 Sonia Haro (GL-2800-2021): En protocolo indica numero de serie distinto a los certificados de calibraciónNo tiene firma de Supervisor de GilatSe requiere supervisión presencial'),
  ('H1-OC-25-899', 'Anderson Vasquez(GL-01880-2026)(3/9/2026): En dicha carta adjuntan protocolo de EPS más registro fotográfico de las pruebas, firmado por especialista el 20/5/2021.
Sin embargo, no adjuntan certificado de calibración del equipo de medición o en su defecto una declaración jurada

Anderson Vasquez (26/5/2026)(GL-01264-2026/GNP): En dicha carta adjuntan protocolo de prueba realizada, cuenta con evidencia fotográfica y se encuentra firmada por especialista.
Sin embargo, no adjuntan certificado de calibración del equipo de medición o en su defecto una declaración jurada

6/4/2026 Alberto Llavilla GL-00472-2026/GNP: presentan declaracion jurada indicando: 
"Que los protocolos de Espesor de Película Seca (EPS) fueron ejecutados previamente al montaje de torres, como parte del proceso de fabricación y control de calidad, verificando que los valores obtenidos se encontraban dentro de los rangos establecidos en las especificaciones aplicables.
Estos constituyen una verificación técnica previa a la puesta en servicio de las estructuras, encontrándose las torres en condición conforme al momento de su montaje. Que, debido al tiempo transcurrido desde la ejecución de esta documentación y a un traspapelado y/o extravío parcial de la documentación técnica generada durante la etapa de ejecución de obra, no contamos con esta documentación, sin que ello implique la no realización de los ensayos ni la no conformidad de las estructuras al momento de su instalación."
➜Sin embargo en el caso de que no exista un protocolo de las pruebas ejecutadas de medicion de eps se debe realizar nuevamente y presentar el protocolo con el certificado de calibracion del equipo utilizado, asi mismo si la pintura ya no se encuentra en optimas condiciones se debe realizar el pintado nuevamente y presentar evidencias

Anderson Vasquez (10/12/2025): Se realizó la visita en campo.
 Sin embargo, el contratista no presentó el protocolo de verificación de EPS
 
 Sonia Haro (GL-2800-2021): En protocolo indica numero de serie distinto a los certificados de calibraciónNo tiene firma de Supervisor de GilatSe requiere supervisión presencial'),
  ('H1-OC-25-900', 'Anderson Vasquez(GL-01880-2026)(3/9/2026): En dicha carta adjuntan protocolo de EPS más registro fotográfico de las pruebas, firmado por especialista el 20/5/2021.
Sin embargo, no adjuntan certificado de calibración del equipo de medición o en su defecto una declaración jurada

Anderson Vasquez (26/5/2026)(GL-01264-2026/GNP): En dicha carta adjuntan protocolo de prueba realizada, cuenta con evidencia fotográfica y se encuentra firmada por especialista.
Sin embargo, no adjuntan certificado de calibración del equipo de medición o en su defecto una declaración jurada

6/4/2026 Alberto Llavilla GL-00472-2026/GNP: presentan declaracion jurada indicando: 
"Que los protocolos de Espesor de Película Seca (EPS) fueron ejecutados previamente al montaje de torres, como parte del proceso de fabricación y control de calidad, verificando que los valores obtenidos se encontraban dentro de los rangos establecidos en las especificaciones aplicables.
Estos constituyen una verificación técnica previa a la puesta en servicio de las estructuras, encontrándose las torres en condición conforme al momento de su montaje. Que, debido al tiempo transcurrido desde la ejecución de esta documentación y a un traspapelado y/o extravío parcial de la documentación técnica generada durante la etapa de ejecución de obra, no contamos con esta documentación, sin que ello implique la no realización de los ensayos ni la no conformidad de las estructuras al momento de su instalación."
➜Sin embargo en el caso de que no exista un protocolo de las pruebas ejecutadas de medicion de eps se debe realizar nuevamente y presentar el protocolo con el certificado de calibracion del equipo utilizado, asi mismo si la pintura ya no se encuentra en optimas condiciones se debe realizar el pintado nuevamente y presentar evidencias

Anderson Vasquez (10/12/2025): Se realizó la visita en campo.
 Sin embargo, el contratista no presentó el protocolo de verificación de EPS
 
 Sonia Haro (GL-2800-2021): En protocolo indica numero de serie distinto a los certificados de calibraciónNo tiene firma de Supervisor de GilatSe requiere supervisión presencial'),
  ('H1-OC-25-901', 'Anderson Vasquez(GL-01880-2026)(3/9/2026): En dicha carta adjuntan protocolo de EPS más registro fotográfico de las pruebas, firmado por especialista el 20/5/2021.
Sin embargo, no adjuntan certificado de calibración del equipo de medición o en su defecto una declaración jurada

Anderson Vasquez (26/5/2026)(GL-01264-2026/GNP): En dicha carta adjuntan protocolo de prueba realizada, cuenta con evidencia fotográfica y se encuentra firmada por especialista.
Sin embargo, no adjuntan certificado de calibración del equipo de medición o en su defecto una declaración jurada

6/4/2026 Alberto Llavilla GL-00472-2026/GNP: presentan declaracion jurada indicando: 
"Que los protocolos de Espesor de Película Seca (EPS) fueron ejecutados previamente al montaje de torres, como parte del proceso de fabricación y control de calidad, verificando que los valores obtenidos se encontraban dentro de los rangos establecidos en las especificaciones aplicables.
Estos constituyen una verificación técnica previa a la puesta en servicio de las estructuras, encontrándose las torres en condición conforme al momento de su montaje. Que, debido al tiempo transcurrido desde la ejecución de esta documentación y a un traspapelado y/o extravío parcial de la documentación técnica generada durante la etapa de ejecución de obra, no contamos con esta documentación, sin que ello implique la no realización de los ensayos ni la no conformidad de las estructuras al momento de su instalación."
➜Sin embargo en el caso de que no exista un protocolo de las pruebas ejecutadas de medicion de eps se debe realizar nuevamente y presentar el protocolo con el certificado de calibracion del equipo utilizado, asi mismo si la pintura ya no se encuentra en optimas condiciones se debe realizar el pintado nuevamente y presentar evidencias

Anderson Vasquez (10/12/2025): Se realizó la visita en campo.
 Sin embargo, el contratista no presentó el protocolo de verificación de EPS
 
 Sonia Haro (GL-2800-2021): En protocolo indica numero de serie distinto a los certificados de calibraciónNo tiene firma de Supervisor de GilatSe requiere supervisión presencial'),
  ('H1-SF-100-31', 'Anderson Vasquez (10/12/2025): Se realizó la visita en campo, donde se evidenció que el sensor de puerta abierta del shelter, no se encuentra instalado.'),
  ('B-441', 'Jheferson Galoc 30/03/2025 a traves de las evidencias remitidas por el contratado se evidencia los niveles de RSS del enlace AM-0078-A01 Dir AM-0204-A01 (DL -55dBm UL -66dBm) y el enlace AM-0078-A01 Dir AM-0213-A01 (DL -50 dBm UL -60 dBm)

Luis Cuzcano 25/03/2025 Se evalua acreditacion de fecha 16/01/2025, se verifica que :
* Enlace PTP (AM-0078-A01 Dir AM-0204-A01)Jose Olaya, la capacidad de enlace Dowlink 19.5Mbps es inferior al valor de diseño(Link Budget_RADWIN PTP).
* No presentan acreditacion del enlace PTP (AM-0078-A01 Dir AM-0213-A01)La Florida.
Por lo expuesto la observacion se mantiene.

Se revisa acreditaciones fechadas el 24/12/2024, dashboard donde se visualiza niveles de señal de enlaces PMP AM-0078-CS01 y AM-0078- HS01, sin embargo observacion hace referencia a enlaces PTP(José Olaya (-85/-76dBm) y La Florida (-86/-81dBm) por lo que la observacion se mantiene.'),
  ('B-446', '11/12/2025 Alberto Llavilla (Supervisión campo): Se evidencio que el extintor no fue instalado, tampoco se encuentra el gabinete ni la señaletica (gabinete debe tener conexion a tierra)

Luis Cuzcano 09/03/2025 Presentan fotografias fechadas 07/02/2025 de extintor de CO2 5Lb instalado, vigente hasta Enero/2025
Sin embargo se observa lo siguiente:
Falta instalar gabinete para el extintor.
Falta instalacion de señaletica del extintor.
Por lo cual la observacion se mantiene.'),
  ('H1-OC-25-931', '11/12/025 Alberto Llavilla (Supervisión campo): Se evidencio que la puerta no cuenta con masilla en sus juntas de fabricacion

Sonia Haro GL-2800-2021: En el sustento fotografico adjuntado se visualice el embolsamiento de las juntas de la puerta metalica'),
  ('H1-OC-25-948', '11/12/025 Alberto Llavilla (Supervisión campo): Se debe presentar informe de construccion de la base de la torre

Sonia Haro GL-2800-2021: Falta adjuntar sustento fotografico del proceso de la instalacion del grouting en pedestales'),
  ('H1-OC-25-950', '11/12/025 Alberto Llavilla (Supervisión campo): Se debe realizar limpieza y nivelacion de la parte frontal del nodo.

Sonia Haro GL-2800-2021: En el sustento fotografico adjuntado aun se evidencia la acumulacion de residuos (lateral derecho)'),
  ('OCI-0138', 'Jheferson Galoc 29/01/2025 Mediante la carta GL-01068-2024 el contratado indica lo siguiente "NO APLICA / Es propio de la húmedad de la zona y no afecta la estructura. La limpieza corresponde a la etapa de operación" asimismo, no se evidencia que se haya remitido, a la DSP,  evidencia de la subsanación, por lo cual, de acuerdo a los argumentos planteados por el Contratado corresponde a la DIOP evaluar los argumentos

Informe 025-2023-MTC/24.10.04: No se pudo ingresar con llave proporcionada por GILAT

Informe 017-2023-MTC/24.10.04: Vegetacion sobre escalerilla no permite observar completmente

Informe 356-2023-MTC/24.10: falta limpieza'),
  ('OCI-0142', 'GL-01068-2024/GNP: Se verifica 2 fotos panoramicas en cual no se logra apreciar la subsanacion del anclaje a pedestal.

Informe 025-2023-MTC/24.10.04: No se pudo ingresar con llave proporcionada por GILAT

Informe 017-2023-MTC/24.10.04: Presentar planos de instalacion de escalerilla peatonal

Informe 356-2023-MTC/24.10: Presentar planos de instalacion de escalerilla peatonal'),
  ('OCI-0145', 'GL-01068-2024/GNP: Se verifica reporte fotografico con la subsanación de la limpieza del material organico al rededor del nodo. Asi mismo se requiere fotos y/o videos de la subsanacion del deficiente sistema de drenaje afectan las estructuras.

Informe 025-2023-MTC/24.10.04: No se pudo ingresar con llave proporcionada por GILAT

Informe 017-2023-MTC/24.10.04: Se observa vegetacion existente 

Informe 356-2023-MTC/24.10: Se observa vegetacion existente'),
  ('OCI-0146', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: Presentan protocolo de torque con fecha 03/07/2021 pero la supervision del OCI se realizo en el 2022 donde detectaron "pernos con longitud y ajustes diferentes" por lo tanto para la subanacion de la observacion se requiere realizar el correspondiente ajuste de pernos de la torre con torquimetro y presentar el protocolo con fecha actual, se mantiene la observacion

29/5/2026 Alberto Llavilla GL-01077-2026/GNP: presentan protocolo de torque con fecha 03/07/2021 pero la supervision se realizo en el 2022 por lo tanto el protocolo presentado no tienen validez, para la subsanacion se requieren acreditaciones actuales

9/4/2026 Alberto Llavilla GL-00472-2026/GNP: presentan declaracion jurada conde indican que: "no se cuenta con el Protocolo de Torque, debido a un traspapelado y/o extravío parcial de la documentación técnica generada durante la etapa de instalación", ademas durante la supervision se evidencio que existen pernos con longitud y ajustes diferentes. Contratuerca de anclaje de pedestales sin espaciamiento para ajustes con torquímetro, por lo tanto se requiere el prococolo con fecha actual y su respectivo certificado de calibracion

Con fecha 05.11.2024 se revisó la carta Carta GL-01068 2024/GNP donde el contratado remitio registro fotográfico, sin embargo se observa que no utilizaron el torquimetro.

Informe 025-2023-MTC/24.10.04: Se tiene pernos de igual tamaño
Contratado debe indicar como se realizará el ajuste en tuercas de pernos de anclaje

Informe 017-2023-MTC/24.10.04: Se tiene pernos de igual tamaño
Contratado debe indicar como se realizará el ajuste en tuercas de pernos de anclaje

Informe 356-2023-MTC/24.10: Se tiene pernos de igual tamaño
Contratado debe indicar como se realizará el ajuste en tuercas de pernos de anclaje'),
  ('H2-IAO-25-207', 'Se revisa la carta GL-00314-2025/GNP y se verifica las siguientes acreditaciones: 
1. Prueba de encendido y apagado 
2. Aplicativos ofimatica instalados 
4.  Cuenta de antivirus y firewall
Sin embargo no se evidencia las pruebas de scaneo e impresion'),
  ('H2-IAO-25-208', 'Anderson Vasquez(GL-02584-2026)(5/11/2026): En dicha carta adjuntan las mismas acreditaciones de la carta anterior evaluada

Anderson Vasquez (4/5/2026)(GL-01077-2026/GNP): En dicha carta adjuntan fotografías con fecha 21/1/2025, en las cuales se aprecia las pruebas de speed test respecto al INTRANET.
Sin embargo, no adjunta fotografías respecto a las pruebas de la velocidades de subida y bajada del INTERNET

Anderson Vasquez (10/7/2025): Se revisó el link del BLOQUE 1.  Donde adjuntan fotografías de las pruebas de speed test de INTRANET.
Sin embargo, no adjuntan pruebas de FTP

Jaime Albarran (22/3/2025): Se revisa la carta GL-00314-2025/GNP y se verifica valores de transmision de subida y bajada dentro del rango permitido
Sin embargo no se evidencia las pruebas de FTP(Intranet)'),
  ('H2-IAO-25-209', 'Luis Cuzcano(08/04/2025) mediante carta GL-0656-2025/GNP contratado presentó las sgtes acreditaciones:
* Constancia de fuerza mayor firmado por comisario de la comisaria de Jamalca, referente a que debido a la falta de espacio para la construccion de un SPAT, autoriza el uso de un pozo a tierra antiguo.
* Reporte fotografico de una instalacion Atipica de SPAT.
* En la instalacion, se visualiza un solo pozo a tierra PT-01 en el cual va conectada los equipos y el Pararrayos.
La solucion presentada no esta acorde a MDI y normativa vigente.'),
  ('H2-IAO-25-211', 'Anderson Vasquez(GL-02584-2026)(5/11/2026): En dicha carta adjuntan las mismas acreditaciones de la carta anterior evaluada

Anderson Vasquez (4/5/2026)(GL-01077-2026/GNP): En dicha carta adjuntan fotografías con fecha 21/1/2025, en las cuales se aprecia las pruebas de speed test respecto al INTRANET.
Sin embargo, no adjunta fotografías respecto a las pruebas de la velocidades de subida y bajada del INTERNET

Anderson Vasquez (10/7/2025): Se revisó el link del BLOQUE 1.  Donde adjuntan fotografías de las pruebas de speed test de INTRANET.
Sin embargo, no adjuntan pruebas de FTP

Jaime Albarran (22/3/2025): Mediante carta GL-0314-2025/GNP, se subsana las observaciones relacionada a la velocidad de intranet, pero no adjunto acreditaciones respecto a las pruebas de FTP'),
  ('C-721', '12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-740', '12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, sin energia en la zona baterias descargadas'),
  ('C-778', '12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-780', '12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, no hay energia en la zona AC 0 V'),
  ('C-781', '12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, no hay energia en la zona AC 0 V'),
  ('C-807', '12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-808', '12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, no se encuentra luminarias en patio'),
  ('C-809', '12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion,  luz de emergencia inopeativa'),
  ('C-810', '12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-816', '12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, instalacion de cableado de puesta a tierra de la barras equipotenciales SGB y MGB no esta de acuerdo a planos'),
  ('C-818', '12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que contratista no cuenta con escalera para verificar la identifiacion del cableado en cajas de paso de luminarias'),
  ('C-819', '12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, instalacion de cableado de puesta a tierra de la barras equipotenciales SGB y MGB no esta de acuerdo a planos'),
  ('C-825', '12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, instalacion de cableado puesta a tierra de las barras equipotenciales SGB y MGB no esta de acuerdo a planos'),
  ('C-832', '12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, no hay energia en la zona por corte'),
  ('C-833', '12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, no hay energia en la zona por corte'),
  ('H1-OC-25-964', 'Ricardo Rosadio (08-01-2026): Gilat NO adjunta sustento en carta GL-2424-2025/GNP

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion
 
 GL-2800-2021                        Sonia Haro: En el sustento fotografico adjunto se evidendencia patologias en la pintura de los muros (flurorecencia)'),
  ('H1-OC-25-965', 'Ricardo Rosadio (08-01-2026): Gilat NO adjunta sustento en carta GL-2424-2025/GNP

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion

 GL-2800-2021                        Sonia Haro:Falta sustento fotografico externa e interno del nodo'),
  ('H1-OC-25-966', 'Ricardo Rosadio (08-01-2026): Gilat NO adjunta sustento en carta GL-2424-2025/GNP

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion
 
GL-2800-2021                        Sonia Haro:  Falta realizar perforaciones a la tuberia de drenaje'),
  ('H1-OC-25-969', 'Ricardo Rosadio (08-01-2026): Gilat NO adjunta sustento en carta GL-2424-2025/GNP

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion

 GL-2800-2021 Sonia :HaroGilat NO adjunta sustento'),
  ('H2-IAO-100-48', 'Jaime Albarranh: Se revisa la Carta GL-00456-2025-GNP, y se verifica que la conexion de los cables de puesta a tierra que llegan al pozo no estan de acuerdo al MDI. Se mantiene observación

Anthony Barra: Se revisa la Carta GL-02006-2024-GNP, se encuentra que aun mantiene las siguientes observaciones sin subsanar:
 - Las bajantes de equipos no se encuentran identificados en SPAT.
 - No usan el conector adecuado para conectar tres bajantes de tierra de equipos.
 - Se encuentra cable sujeto o atado con plástico al perno del conector AB.'),
  ('C-878', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la luz de emergencia no funciona

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que luz de emergencia no funciona

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-879', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la luz de emergencia no funciona

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que luz de emergencia no funciona

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-884', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las cajas de los pozos a tierra son de PVC pero el plano IE-04 indica que son de concreto

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que las tapas de los pozos no se encuentran pintadas ademas los planos IE-03 y IE-04 idnican que la caja de registro de los pozos son de concreto cuadradas

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, cajas de registro no esta de acuerdo a planos'),
  ('C-888', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las etiquetas en los cables  que se conectan a las barras no se encuentran a corde a planos presentados, revisaro planos IE-03, IE-04 y IE-06

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que etiquetas en cables de barras no coinciden con planos presentados (IE-03, IE04, IE06)

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, etiquetado de barras equipotenciales es legible, sin embargo no esta de acuerdo a planos'),
  ('H1-OC-75-583', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los muros del nodo tienen presencia de embolsamiento y desprendimiento de pintura

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia humedad y desprendimiento de pintura en muros internos y externos del nodo

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, nodo pintado. sin embargo se observa huecos en los muros en la parte interior cerca al parlante y al exterior'),
  ('H1-OC-75-584', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los muros del nodo tienen presencia de embolsamiento y desprendimiento de pintura

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia humedad y desprendimiento de pintura en muros internos y externos del nodo

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-75-587', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las juntas entre los dados y sobrecimientos (de las barras borneras) se encuentran en mal estado

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que las juntas entre dados y sobrecimientos se ecuentra en mal estado

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-75-589', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que toda la concertina al rededor del nodo tiene presencia de oxido

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia toda la concertina con presencia de oxido

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-75-590', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que toda la concertina al rededor del nodo tiene presencia de oxido

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia toda la concertina con presencia de oxido

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-75-591', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que toda la concertina al rededor del nodo tiene presencia de oxido

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia toda la concertina con presencia de oxido

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-75-592', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que toda la concertina al rededor del nodo tiene presencia de oxido

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia toda la concertina con presencia de oxido

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-75-600', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la parte interna del nodo tiene maleza en toda su area, primero se requiere limpieza y posterior a esto realizar la medicion del espesor del ripio

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

01/09/2026 Alberto Llavilla GL-02102-2026/GNP: no presentan acreditaciones

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia excesp de vegetacion al interior del nodo primero limpiar y luego presentar medida del espesor del ripio

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-75-602', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no presentaron  planos de estructuras metalicas de la torre IM-01 al IM-10

01/09/2026 Alberto Llavilla GL-02102-2026/GNP: no presentan planos de torre

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: no presentan planos de torre

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-75-625', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que falta construir escaleras de ingreso al nodo segun se muestra en los planos de esctructuras y arquitectura

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que escalera de ingreso no fue construida

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-75-628', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el agua de lluvia se empoza en la parte posterior del nodo, no se ha construido un dren pluvial

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que no fue instalado dren frances en todo el contorno del nodo, se evidencia acumulacion de agua

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-SP-75-46', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el cable de puesta a tierra de las barras RF solo llega a la primera barra, se debe instalar la puesta a tierrra a las demas barras RF de la torre y luego instalar el tubo de proteccion en todo el recorrido del cable de puesta a tierra

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que falta instalar tubo de proteccion de cable de puesta a tierra de barras RF

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('OCI-0327', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que no fue mejorado el area donde se encuentra instalado el poste para evitar una caida futura del poste, se requiere instalar un dado de concreto al rededor del poste para asegurar su estabilidad 

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencio tu poste no cuenta con cimetnacio adecuada

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion

16/04/2025 Jaime Albarran: Se revisa acreditacionesde la carta GL-00698-2025/GNP  y se verifica capturas de pantalla de la camara exterior, asi mismo no se aprecia la cimentación de los postes

27/03/2025 Jaime Albarran: Se revisa acreditacioens de fecha 21/03/25 y se verifica capturas de pantalla de la camara exterior, asi mismo no se aprecia la cimentación de los postes

Con fecha 5.11.2024 se revisó la carta Carta GL-01068 2024/GNP donde el contratato remitio registro fotográfico, sin embargo la fotografía no evidencia una acción correctiva, ya que dicha fotografía fue obtenida en una fecha anterior a la visita de OCI.

Informe 025-2023-MTC/24.10.04: Se mantiene la observación

Informe 017-2023-MTC/24.10.04: Observación se mantiene

Informe 356-2023-MTC/24.10: No presento subsanación'),
  ('OCI-0333', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM:  La observación fue registrada durante la etapa de ejecución de obras civiles del nodo, cuando los elementos estructurales aún se encontraban en proceso constructivo. A la fecha, la construcción del nodo ha sido culminada en su totalidad, por lo que el acero de refuerzo se encuentra debidamente vaciado, recubierto y protegido conforme a las especificaciones técnicas, no existiendo fierro de construcción expuesto, sin embargo lo que si se logra visualizar es que todos los muros interno y externos del nodo tienen presencia de embolsamiento y descascaramiento de pintura, por lo tanto para la subsanacion de la observacion se requiere el correcto pintado de todo el nodo y presentar evidencia fotografica actualizada

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion

Carta GL-1068-2024/GNP: Se revisa la carta y se  verifica una foto de los fierros de construccion del 01 julio 2022. Sin embargo se requiere las evidencias de la subsanacion de que los fierros de construccion no esten  expuesto a deterioro.

(Jonathan Presentación) Con fecha 5.11 se revisó la carta Carta GL-01068 2024/GNP donde el contratato remitio registro fotográfico, sin embargo se requiere informe del proceso de subsanación.

Informe 025-2023-MTC/24.10.04: No presento informe del proceso de subsanación para su evaluación, es preciso mencionar que la observación se realizo durante el proceso constructivo del nodo, actualmente el nodo se encuentra culminado al 100%.

Informe 017-2023-MTC/24.10.04: No presento informe del proceso de subsanación para su evaluación, es preciso mencionar que la observación se realizo durante el proceso constructivo del nodo, actualmente el nodo se encuentra culminado al 100%.

Informe 356-2023-MTC/24.10: No presento subsanación'),
  ('OCI-0715', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que todos los muros interno y externos del nodo tienen presencia de embolsamiento y descascaramiento de pintura, por lo tanto para la subsanacion de la observacion se requiere el correcto pintado de todo el nodo y presentar evidencia fotografica actualizada 

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia humedad y desprendimiento de pintura en muros internos y externos del nodo

16/01/2026 Luis Cuzcano, Mediante  carta N° GL-02424-2025/GN.
Presentan sustento técnico, en el cual, indican que la presencia  de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('OCI-0716', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que la barra MGB no se encuentra correctamente adosada a la pared, se encuentra desprendida

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia barra sgb desprendida de la pared

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-974', 'Anderson Vasquez (0055-2026-MTC/24.10-CSM)(30/11/2026): De la visita en campo, se evidenció que la cerradura electromagnética se encuentra fijada correctamente
 Sin embargo, al intentar cerrar la puerta, no se libera el pestillo de la cerradura electromecánica para encajar en su contraplaca
 
 Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que no se puede enviar pulso para apertura, debido a que la cerradura mecanica electrica se encuentra averiada y la cerradura electromagnetica se encuentra desprendida
 
 12/01/2026 Alberto Llavilla GL-2024-2025: No presentan evidencias.
 
 7/01/2025 Jaime Albarran: Se revisa acreditaciones del 20 diciembre 2024 y se verifica un video de las pruebas de apertura remota sin audio. Sin embaro para este item tambien se necesita evidencias del gestor del NOC el registro de la apertura remota de la puerta'),
  ('C-975', 'Anderson Vasquez (0055-2026-MTC/24.10-CSM)(30/11/2026): De la visita en campo, se evidenció que las abolladuras en la puerta del sheter, se encuentran resanadas. 
 Sin embargo, no cuenta con buen acabado
 
 Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que el shelter presenta abolladuras, raspones y exceso de silicona para sellado'),
  ('C-976', 'Anderson Vasquez (0055-2026-MTC/24.10-CSM)(30/11/2026): De la visita en campo, se evidenció que:
 * Las abolladuras en la puerta del sheter, se encuentran resanadas. Sin embargo, no cuenta con buen acabado
 * Falta retoque de pintura en la parte posterior del shelter y retiro de patologias en alero del shelter
 
 Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que falta matenimiento de pintura'),
  ('C-977', 'Anderson Vasquez (0055-2026-MTC/24.10-CSM)(30/11/2026): De la visita en campo, se evidenció que se mantiene la observación
 
 Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que sellado excesivo'),
  ('C-979', 'Anderson Vasquez (0055-2026-MTC/24.10-CSM)(30/11/2026): De la visita en campo, se evidenció que la caja de pase metálica galvanizada instalada en la parte posterior del shelter, no es hermético. Asimismo, no se halló en los planos para verificar sus características
 
 Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que la caja de paso no figura en el plano asbuilt'),
  ('H1-OC-75-1039', 'Anderson Vasquez (0055-2026-MTC/24.10-CSM)(30/11/2026): De la visita en campo, se evidenció que las medidas de las columnas y vigas no son acorde al plano asbuilt de arquitectura'),
  ('H1-OC-75-1040', 'Anderson Vasquez (0055-2026-MTC/24.10-CSM)(30/11/2026): De la visita en campo, se evidenció que la altura libre de sobrecimiento (interior del nodo) varía. En el plano de arquitectura indica 0.20 cm
 
 Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que la altura libre de sobrecimientos fluctua entre 25 y 27 cm'),
  ('H1-OC-75-1054', 'Anderson Vasquez (0055-2026-MTC/24.10-CSM)(30/11/2026): De la visita en campo, se evidenció que la puerta no cuenta con tirador interno
 
 Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda. 
 
 Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que falta jalador interno'),
  ('H1-OC-75-1059', 'Anderson Vasquez (0055-2026-MTC/24.10-CSM)(30/11/2026): De la visita en campo, se evidenció que las tuberías de drenaje cuentan con agujeros y tapa final.
 Sin embargo, se observa que dichas tuberías fueron instaladas en el eje A, mientras que en la lámina A-03 indica que deben estar en el eje 1'),
  ('H1-OC-75-1080', 'Anderson Vasquez (0055-2026-MTC/24.10-CSM)(30/11/2026): De la visita en campo, se evidenció que el murete no cuenta con rejilla metálica
 
 Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda. 
 
 Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que el murete no cuenta con rejilla ni candado'),
  ('H1-OC-75-1082', 'Anderson Vasquez (0055-2026-MTC/24.10-CSM)(30/11/2026): De la visita en campo, se evidenció que el contorno del nodo, no cuenta con dren tipo frances
 
 Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que el exterior del nodo no cuenta con drenaje'),
  ('H1-OC-75-1084', 'Anderson Vasquez (0055-2026-MTC/24.10-CSM)(30/11/2026): De la visita en campo, se evidenció que el talud contiguo no cumple con el corte de 45°
 
 Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que el talud contiguo no cumple con el corte de 45°'),
  ('H1-SH-75-25', 'Anderson Vasquez (0055-2026-MTC/24.10-CSM)(30/11/2026): De la visita en campo, se evidenció que las abolladuras de la puerta del shetler( vista interna) se encuentra masillada.
 Sin embargo, no cuenta con buen acabado
 
 Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que la puerta del shelter presenta abolladuras (vista interna)'),
  ('A-1970', 'Anderson Vasquez (0055-2026-MTC/24.10-CSM)(29/11/2026): De la visita en campo, se evidenció que el ITM del medidor es de 16A
 
 Alberto Llavilla 0043-2026-MTC/24.10 (Supervision campo) 02/07/2026: se evindecio que ITM es de 16A'),
  ('A-1986', 'Alberto Llavilla 0043-2026-MTC/24.10 (Supervision campo) 02/07/2026: no se realizo medicion de los pozos a tierra
 
 Roger Vega (20/03/2025): Las acreditaciones presentadas no cuentan con la carpeta "Probatorio complementario". Se evaluaron los archivos cargados el dia 13/03/2025 donde presentan video con las mediciones del SPAT en 03 direcciones, con valores menores a 5 Ohmios + nuevo certificado de calibracion del telurometro con el cual se realizaron las pruebas el 9/03/2025. Sin embargo en el certificado de calibracion presetado (SGEF - 0068 - 2025), en el campo de Observaciones indica " Certificado sin firma digital y sello, carecen de validez", por lo que el documento no se considera valiado ya que la firma presentada no es "firma digital". Se mantiene la observacion.
 
 Anderson Vasquez (19/2/2025):Se revisó las acreditaciones del quinto grupo; en el cual se evidencia el protocolo de SPAT realizado por el Contratado, con el certificado de calibración del telurómetro . 
 Sin embargo, la observación persiste; debido a que el Contratado sólo realizó la medición en un solo ángulo, faltaría realizar las medidas en dos ángulos diferentes adicionales'),
  ('C-1020', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026: no presentaron planos'),
  ('C-1025', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026:  se evidencia que la puerta del shleter no tiene jumper de conexion a tierra (hacia barra masa del shelter)'),
  ('C-1032', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026: se evidencio que todos los cables del tablero no cuentan con etiqueta de identificacion'),
  ('C-1033', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026: se evidencio que todos los cables del tablero no cuentan con terminales'),
  ('C-1036', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026: se evidencio que tablero no cuenta con diagrama pictorico y unifilar'),
  ('C-1038', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026:  se evidencio que falta ordenar cables y etiquetarlos'),
  ('C-1041', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026:  se evidencio que uno de los reflectores y luz externa del shelter no funcionan'),
  ('C-1044', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026: presentan estudio de resistividad pero tapas de pozos sin identificacion, tapa de pozo 3 no cierra porque la varilla de cobre se encuentra sobresalida'),
  ('C-1045', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026: planos IE-03 y IE-04 indican que se debe instalar caja cuadrada de concreto pero en campo se evidencio cajas de pvc circulares'),
  ('C-1046', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026: se evidencio que los cables de puesta a tierra fueron cortados'),
  ('H1-OC-75-1105', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026:  se evidecia concertina y soporte de concertina desprendida del muro, toda la concertina del nodo se encuentra con oxido'),
  ('H1-SF-100-46', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026: se evidencio que el sensor final de carrera del nodo no fue instalado'),
  ('H1-SP-75-94', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026: Sistema de puesta a tierra vandalizado, no se realizo prueba de continuidad'),
  ('OCI-0567', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026:se evidencio que tubo metalico de parlante no cuenta con puesta a tierra y mastil de murete de medidor no cuenata con puesta a tierra'),
  ('OCI-0571', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 02/07/2026: se evidencio que re quiere limpieza al interior de los pozos'),
  ('C-1060', 'Anderson Vasquez(0055-2026-MTC/24.10-CSM)(16/11/2026): De la visita en campo, se evidenció que los planos ubicados al interior del T.G. no son asbuilt'),
  ('C-1063', 'Anderson Vasquez(0055-2026-MTC/24.10-CSM)(16/11/2026): De la visita en campo, se evidenció que sólo una luminaria se encuentra instalada y no se encuentra operativa'),
  ('C-1064', 'Anderson Vasquez(0055-2026-MTC/24.10-CSM)(16/11/2026): De la visita en campo, se evidenció que sólo una luminaria se encuentra instalada y no se encuentra operativa'),
  ('C-1067', 'Anderson Vasquez(0055-2026-MTC/24.10-CSM)(16/11/2026): De la visita en campo, se evidenció que sólo una luminaria se encuentra instalada y no se encuentra operativa'),
  ('C-1068', 'Anderson Vasquez(0055-2026-MTC/24.10-CSM)(16/11/2026): De la visita en campo, se evidenció que sólo una luminaria se encuentra instalada y no se encuentra operativa'),
  ('H1-OC-50-1019', 'Anderson Vasquez(0055-2026-MTC/24.10-CSM)(16/11/2026): De la visita en campo, se evidenció que el frontis del nodo mide 6.04 m y el lateral mide 6.05 m. Lo cual no está conforme a lo indicado en los planos asbuit'),
  ('H1-OC-50-1020', 'Anderson Vasquez(0055-2026-MTC/24.10-CSM)(16/11/2026): De la visita en campo, se evidenció:
 * Quiñes y rebabas en el tramo de muro ubicado sobre el eje A, entre los ejes 3 y 4
 * Rebabas en el tramo de muro ubicado sobre el eje 4, entre los ejes C y D'),
  ('H1-OC-50-1021', 'Anderson Vasquez(GL-02584-2026)(17/12/2026): En dicha carta adjuntan fotografías con fecha anterior a la ultima visita realizada por el personal de PRONATEL (Informe  0055-2026-MTC/24.10-CSM). En dicha visita se evidenció que la observación aún no estaba subsanada

Anderson Vasquez(0055-2026-MTC/24.10-CSM)(16/11/2026): De la visita en campo, se evidenció:
 * Mal acabado de tarrajeo en columna ubicada en el eje 1-A
 * Quiñe en el tarrajeo de la columna ubicada en el eje 1-B'),
  ('H1-OC-50-1022', 'Anderson Vasquez(GL-02584-2026)(17/12/2026): En dicha carta adjuntan fotografías con fecha anterior a la ultima visita realizada por el personal de PRONATEL (Informe  0055-2026-MTC/24.10-CSM). En dicha visita se evidenció que la observación aún no estaba subsanada

Anderson Vasquez(0055-2026-MTC/24.10-CSM)(16/11/2026): De la visita en campo, se evidenció mal acabado en el tarrajeo de columnas y vigas en el interior del nodo'),
  ('H1-OC-50-1023', 'Anderson Vasquez(GL-02584-2026)(17/12/2026): En dicha carta adjuntan fotografías con fecha anterior a la ultima visita realizada por el personal de PRONATEL (Informe  0055-2026-MTC/24.10-CSM). En dicha visita se evidenció que la observación aún no estaba subsanada

Anderson Vasquez(0055-2026-MTC/24.10-CSM)(16/11/2026): De la visita en campo, se evidenció que falta retoque de pintura en las vigas y sobrecimientos
 
 19/01/2026 Luis Cuzcano, Mediante carta N° GL-02424-2025/GN.
 Presentan sustento técnico, en el cual, indican que la presencia de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
 Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.'),
  ('H1-OC-50-1024', 'Anderson Vasquez(0055-2026-MTC/24.10-CSM)(16/11/2026): De la visita en campo, no se logró ubicar las tuberías de drenaje, según la indicación del plano asbuilt'),
  ('H1-OC-50-1025', 'Anderson Vasquez(0055-2026-MTC/24.10-CSM)(16/11/2026): De la visita en campo, se evidenció que:
 * Falta sellar juntas de dilatación entre columnas y losa de ingreso (Vista exterior del nodo)
 * Falta sellar junta de dilatación entre el sobrecimiento y losa de ingreso (vista interna del nodo)
 
 Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-50-1026', 'Anderson Vasquez(0055-2026-MTC/24.10-CSM)(16/11/2026): De la visita en campo, se evidenció que la concertina cuenta con 3 hilos de alambre
 Sin embargo, no se encuentran amarrados y tensados
 
 Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-50-1034', 'Anderson Vasquez(0055-2026-MTC/24.10-CSM)(16/11/2026): De la visita en campo, se evidenció que la losa de concreto del shelter mide 1.515*1.515 m.
 Sin embargo, en la lámina A-03 indica que dicha losa mide 1.50*1.50 m'),
  ('H1-OC-50-1035', 'Anderson Vasquez(0055-2026-MTC/24.10-CSM)(16/11/2026): De la visita en campo, se evidenció que la losa de concreto de ingreso mide 1.82*0.90 m.
 Sin embargo, en la lámina A-03, indica que dicha losa mide 1.50*1.0m'),
  ('H1-OC-50-1036', 'Anderson Vasquez(0055-2026-MTC/24.10-CSM)(16/11/2026): De la visita en campo, se evidenció que la escalerilla rack horizontal, se encuentra desnivelada'),
  ('H1-OC-50-1037', 'Anderson Vasquez(0055-2026-MTC/24.10-CSM)(16/11/2026): De la visita en campo, se evidenció que los pedestales de la torre, presentan quiñes en su tarrajeo'),
  ('H1-OC-50-1038', 'Anderson Vasquez(GL-02584-2026)(17/12/2026): En dicha carta adjuntan el mismo sustento presentado en la carta GL-00472-2026/GNP

Anderson Vasquez(0055-2026-MTC/24.10-CSM)(16/11/2026): De la visita en campo, se evidenció que han realizado pintado de la estructura de la torre. 
 Sin embargo, se observa pequeños agujeros. Asimismo, no se cuenta con equipo de medición del EPS
 
 Jaime Albarran 31/03/2026: Se revisa la carta GL-00472-2026/GNP y se verifica que el contratista sustento sobre el pintado de la torre el cual indica que no afectan a la estrucuralmente a la torre, sin embargo se requiere reporte fotografico donde se evidencie el correcto acabado de pintura de la torre.'),
  ('H1-OC-50-1049', 'Anderson Vasquez(0055-2026-MTC/24.10-CSM)(16/11/2026): De la visita en campo, se evidenció que el tarrajeo del murete presenta quiñes
 
 Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-100-707', 'Luis Cuzcano (17-04-2026) GL-0034-2026/GNP: En fotografias presentadas no se visualiza sellado de juntas de dilatacion en muro de contencion.
Observacion se mantiene.'),
  ('H1-OC-75-1672', 'Luis Cuzcano (10/11/26)-(GL-02584-2026/GNP):
Presentan mismo sustento técnico generico, enviado en carta anterior  N° GL-0161-2026/GNP.
Es necesario evidencia de subsanacion de observacion, que hace referencia a Embolsamiento de pintura en columnas y vigas.

Luis Cuzcano (13-04-2026), Mediante carta N° GL-0161-2026/GNP.
Presentan sustento técnico, en el cual, indican que la presencia de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.

10/12/2025 Alberto Llavilla (Suervision campo): Se evidencio embolsamiento de pintura en diferentes  colomunas y vigas del nodo'),
  ('H1-OC-75-1685', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-75-1697', 'Luis Cuzcano (10/11/26)-(GL-02584-2026/GNP):
Presentan informe que evidencia únicamente las tuberías de drenaje instaladas al interior del nodo. No obstante, la observación emitida está orientada a la falta de implementación del sistema de drenaje pluvial en el lateral derecho del nodo, sector que presenta un desnivel topográfico que favorece el empozamiento de aguas pluviales.
Cabe indicar que los planos topográficos TP-02 y TP-03 consideran la ejecución de un drenaje pluvial en dicha zona; sin embargo, durante la verificación en campo se constató que esta infraestructura no fue ejecutada, persistiendo la condición que origina la observación.

19/8/2026 Jaime Albarran: Se revisa la carta GL-01657-2026/GNP y se verifica que no se cargaron acreditaciones'),
  ('H1-SH-75-134', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('OCI-0588', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan foto del pozo 2, sin embargo para la subsanacion de la observacion se requiere foto del pozo 1 con el cable de puesta a tierra instalado, con etiqueta y grasa conductiva conectado a la barra bornera, ya que durante la ultima supervision en campo se evidencio cables de puesta a tierra cortados al interior del nodo, por lo tanto se mantiene la observacion.

10/12/2025 Alberto Llavilla (Suervision campo): Se evidencio que el cable de puesta a tierra del pozo 1 se encuentra cortado en el lado de la barra bornera (no se cuenta con barra bornera en el nodo)'),
  ('OCI-0591', 'Leslie Soto: Se revisa acreditaciones de fecha 03/04/2025 y se verifica fotos de la parte superior de la linea de vida así como la fijación al tramo final, sin embargo se corroborará con planos la completa instalación de los accesorios en campo.
Jaime Albarran:  Se revisa acreditacion de fecha 21/03/2025 y se verifica que solo se cargo 1 foto de la parte superior de la linea de vida, sin embargo se necesita mas evidencais fotograficas donde se pueda apreciar la fijación al tramo final.

Informe 027-2023-MTC/24.10.04:'),
  ('OCI-0592', '04/04/2025 Leslie Soto: Mediante el Informe N° I000157-2025-MTC/24-DIOP-CING, la DIOP presenta los resultados de la evaluación a la Carta GL-00675-2025/GNP, indicando lo siguiente:  "El Contratado presentó en su informe que el perno será optimizado en la etapa de operación. En ese sentido, se brinda opinión favorable al sustento con respecto al perno en el
pedestal de la torre, ya que no presenta un riesgo estructural porque ha sido ejecutado según lo aprobado en su Propuesta inicial. (...)" 

Por lo tanto, queda pendiente la subsanación de la observación en la etapa de operación.


Informe 027-2023-MTC/24.10.04'),
  ('A-3059', '5/10/2026 Alberto Llavilla GL-02102-2026/GNP: presentan planos donde se evidencia que las barras en campo no coinciden.
-Barra SGB tiene 14 agujeros pero en planos indica 32 agujeros y dimensiones mas grandes.
-Barra MGB tiene 14 agujeros pero en planos indica 18 agujeros y dimensiones mas grandes.
-Ubicacion de barras AGB y EGB no coincide con planos
-Barra EGB es de una sola fila de agujeros pero planos indican que tiene 2 filas de agujeros (10 agujeros en total)'),
  ('A-3063', '5/10/2026 Alberto Llavilla GL-02102-2026/GNP: presentan fotos de las etiquetas en las barras SGB y MGB los cuales no coinciden con planos presentados, recordar que los planos a actualizar son IE-03, IE-04 y IE-09'),
  ('H1-OC-25-1241', 'Luis Cuzcano (05/11/2026) : Se evalua carta GL-02584-2026/GNP: Contratado presenta Sustento técnico general.
Se requiere reporte fotografico actualizado donde se evidencie el correcto acabado de pintura y subsanacion de la ralladura detectada en la supervision.

Jaime Albarran 31/03/2026: Se revisa la carta GL-00472-2026/GNP y se verifica que el contratista sustento sobre el pintado de la torre el cual indica que no afectan a la estrucuralmente a la torre,  sin embargo se requiere reporte fotografico donde se evidencie el correcto acabado de pintura de la torre.
- Sin embargo se requiere las pruebas realizadas en campo con el equipo  para la validacion correspondientes 

Ricardo Rosadio (08-01-2026): Gilat NO adjunta sustento en carta GL-2424-2025/GNP

Se requiere adjuntar videos donde se visualice las mediciones en campo /Se requiere supervisió'),
  ('H3-HS-100-176', 'Luis Cuzcano (12/11/26)-(GL-02584-2026/GNP):
Presentan fotos y video del acceso a internet a tráves de la red CONECTA PRONATEL, sin embargo la observacion continua porque no adjunta las fotos, capturas de pantalla y el Croquis de las pruebas GMON.

7/7/2025 Alberto Llavilla: Presentan fotos y video del acceso a internet a tráves de la red CONECTA PRONATEL, sin embargo la observacion continua porque no adjunta las fotos, capturas de pantalla y el Croquis de las pruebas GMON.'),
  ('A-3123', '06/01/2026 Luis Cuzcano se realizo evaluacion de acreditaciones presentadas mediante carta N° GL-2424-2025/GNP.
No presentaron acreditaciones.

21/03/2025. Mentor Chauca: Se revisa acreditacion complementaria y se observa que la fotografia del equipo no es georeferenciada adicionalmente el las fotos georeferenciadas no existe alguna mostrando el nro de serie del equipo por lo cual el estado de OBSERVADO se mantiene
20/02/2025. Anderson Vasquez: Se revisó las acreditaciones del quinto grupo; en el cual se  evidencia que la medición del SPAT es menor  a los 5 ohmios. 
Sin embargo, la observación persiste; debido a que el contratado no adjuntó el certificado de calibración del equipo'),
  ('H1-SP-50-120', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('A-3178', '27/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
OBS se mantiene.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026: no presentan protocolo de aislamiento'),
  ('H1-OC-75-1729', '27/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
OBS se mantiene

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026:  se evidencia concertina con presencia de oxido'),
  ('H1-OC-75-1735', '27/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
OBS se mantiene

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026:  se evidencia que no se instalo tirador interno'),
  ('H1-OC-75-1738', '10/12/2026 Luis Cuzcano GL-02584-2026/GNP: Presentan la misma acreditacion de carta anterior  GL-0472-2026/GNP. Asimismo en visita al nodo el 27/11/26 se detecta pintura desprendiendose y masillado en mal estado.
OBS se mantiene.

27/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
OBS se mantiene

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026:  se evidencia puerta con presencia de oxido y mla pintada

Anderson Vasquez (14/4/2026)(GL-00472-2026/GNP): En dicha carta adjuntan sustento de la puerta en el cual indica: Se determina que los elementos están cumpliendo adecuadamente su función, sin representar riesgo para la operación de la infraestructura, por lo tanto, no es necesario ejecutar labores de mantenimiento o recubrimiento en las puertas de ingreso en este momento.
Sin embargo, se requiere fotos donde se muestre la subsanación respecto a la mejora del masillado de la puerta principal'),
  ('H1-OC-75-1768', '27/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
Se evidencia que la parte izquierda y posterior del nodo presenta un desnivel de aproximado de 1m,, es necesario Implementar sistema de drenaje para de evitar el empozamiento de aguas pluviales en el perímetro de nodo
OBS se mantiene

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026: se revidencia que la parte extgerna del nodo no tiene un dren pluvial paara evitar el el empozamiento de aguas de lluvia'),
  ('H1-SH-75-119', '27/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
Se evidencia que la chapa de la puerta del Shelter se encuentra en mal estado

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026:  se evidencia que la chapa de la puerta se encuentra en mal estado'),
  ('H1-SH-75-122', '27/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
Se evidencia que la chapa de la puerta del Shelter se encuentra en mal estado

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026:  se evidencia que la chapa de la puerta se encuentra en mal estado'),
  ('H1-SH-75-123', '27/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
Se evidencia que la chapa de la puerta del Shelter se encuentra en mal estado

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026:  se evidencia que la chapa de la puerta se encuentra en mal estado'),
  ('B-927', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que no fue instalado el tubo de proteccion del cable de pararrayo'),
  ('B-932', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el extintor se encuentra instalado pero tiene fecha de vencimiento no vigente'),
  ('B-933', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el extintor se encuentra instalado pero tiene fecha de vencimiento no vigente'),
  ('B-938', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logro validar el funcionamiento de los reflectores porque el nodo no cuenta con energia comercial'),
  ('B-940', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la luz de emergencia no se encuentra operativa'),
  ('B-941', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logro validar el funcionamiento de los reflectores porque el nodo no cuenta con energia comercial'),
  ('B-942', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la luz de emergencia no se encuentra operativa'),
  ('B-944', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que en los pozos 1 y 2 no tiene los cables de puesta a tierra instalados'),
  ('B-945', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los cables en las cajas de paso no tienen etiqueta de identificacion'),
  ('B-946', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las barras SGB y MGB no se encuentra intaladas ademas los cables de todos loss elementos metalicos fueron cortados'),
  ('B-948', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las coneciones en el tomacorrientes no cuenta con terminales'),
  ('B-949', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las tapas de los pozos se encuentran señalizadas pero no existen cables de puesta a tierra en los pozos 1 y 2'),
  ('B-950', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el cable de puesta a tierra del mastil de acometida se enceuntra instalado en el lado del mastil pero en el extrmo opuesto se encuentra cortado y no llega a la barra'),
  ('H1-OC-75-1784', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los muros se encuentran tarrajeado pintados sin embargo la pintura sse essta desprendiendo, se requiere pintado de todos los muros internos y externos

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-75-1786', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los muros se encuentran tarrajeado pintados sin embargo la pintura sse essta desprendiendo, se requiere pintado de todos los muros internos y externos'),
  ('H1-OC-75-1787', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los muros se encuentran tarrajeado pintados sin embargo la pintura sse essta desprendiendo, se requiere pintado de todos los muros internos y externos

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-75-1788', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los muros se encuentran tarrajeado pintados sin embargo la pintura sse essta desprendiendo, se requiere pintado de todos los muros internos y externos'),
  ('H1-OC-75-1790', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que todos los muros del nodo presentan embolsamiento y desprendiemiento de pintura

Jaime Albarran 8/4/2026: Se revisa la carta GL-00472-2026/GNP y se verifica fotos del año 2022 se requiere fotos actualizadas

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.'),
  ('C-1800', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, ese evidencio que el extintor se encuentra instalado y con fecha de vencimiento vigente sin embargo no cuenta con señaletica y gabinete, recordar que el gabinete debera tener conexion a tierra

12/01/2026 Alberto Llavilla GL-2424-2025: No presentan evidencias.
Se debe presentar:  Plano asbuilt para corroborar la ubicacion y fotografia de Extintor instalado con fecha de vencimiento vigente, el extintor instalado debe contar con señaletica y gabinete (gabinete debe tener puesta a tierra) 

3/03/2025 Anderson Vasquez: Se revisó las acreditaciones del séptimo grupo, en la cual se observa que el extintor instalado se encuentra vigente.
Sin embargo, la observación persiste; debido a que el extintor no cuenta con señalitica ni gabinete. Asimismo, el Contratado debe adjuntar plano asbuilt para verificar la ubicación de la instalación.'),
  ('C-1801', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, ese evidencio que el extintor se encuentra instalado y con fecha de vencimiento vigente sin embargo no cuenta con señaletica y gabinete, recordar que el gabinete debera tener conexion a tierra

12/01/2026 Alberto Llavilla GL-2424-2025: No presentan evidencias.
Se debe presentar:  Plano asbuilt para corroborar la ubicacion y fotografia de Extintor instalado con fecha de vencimiento vigente, el extintor instalado debe contar con señaletica y gabinete (gabinete debe tener puesta a tierra) 

3/03/2025 Anderson Vasquez: Se revisó las acreditaciones del séptimo grupo, en la cual se observa que el extintor instalado se encuentra vigente.
Sin embargo, la observación persiste; debido a que el extintor no cuenta con señalitica ni gabinete.'),
  ('C-1852', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los cables en las barras SGB, MGB y AGB esta cortado, los cable de las barras en el tablero general tmb se encuentran cortados'),
  ('H2-IAO-25-236', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('C-1923', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las cajas de paso de los reflectores y de la luz de emrgencia son de plactico, se debe cambiar por cajas con tapas metalicas'),
  ('C-1924', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los reflectores se encuentran mal instalados, esta colgando'),
  ('C-1925', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los reflectores se encuentran mal instalados, esta colgando'),
  ('C-1927', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que no se respeta el orden de ingreso/salida de cables al tablero genera según se indica en planos de instalaciones electricas'),
  ('C-1932', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que ls planos de instalaciones electricas no mustran las ubicacion de las barras equipotenciales'),
  ('C-1933', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las barras RF de la torre no fueron instaladas y tampoco existe cable de puesta a tierra'),
  ('C-1934', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los cables en las barras tienen las etiquetas en blanco'),
  ('C-1936', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el mastil de acometida no cuenta con puesta a tierra'),
  ('H1-OC-50-1919', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los muros se encuentran tarrajeados y pintados tal como indican los planos sin embargo los muros presentan moho y presprendimiento de pintura

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-50-1920', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los muros se encuentran tarrajeados y pintados tal como indican los planos sin embargo los muros presentan moho y presprendimiento de pintura

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-50-1921', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio agrietamiento longitudinal múltiple en la columna de concreto adyacente al marco metálico de la puerta, extendiéndose desde la base hacia la parte superior.

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-50-1922', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los muros se encuentran tarrajeados y pintados tal como indican los planos sin embargo los muros presentan moho y desprendimiento de pintura'),
  ('H1-OC-50-1923', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los muros se encuentran tarrajeados y pintados tal como indican los planos sin embargo los muros presentan moho y desprendimiento de pintura

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-50-1924', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los muros se encuentran tarrajeados y pintados tal como indican los planos sin embargo los muros presentan moho y desprendimiento de pintura

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-50-1925', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los muros se encuentran tarrajeados y pintados tal como indican los planos sin embargo los muros presentan moho y desprendimiento de pintura

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-50-1927', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la pintura no es uniforme en todo el porton de ingreso 

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-50-1928', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que pintado de la puerta de color gris uniforme en toda el area

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-50-1941', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que no fue construido un dren pluvial al rededor del nodo para evitar el empozamiento de aguas de lluvia'),
  ('H2-IAO-25-245', 'Anderson Vasquez(GL-02584-2026)(5/11/2026): En dicha carta adjuntan las mismas acreditaciones de la carta anterior evaluada

Anderson Vasquez (4/5/2026)(GL-01077-2026/GNP): En dicha carta adjuntan las mismas acreditaciones de la evaluación anterior.
Se mantiene la observación, debe presentan acreditaciones de la instalación de los aplicativos de ofimática(Word, excel y power point) con su licencia activa

Anderson Vasquez (10/7/2025): Se revisó el link del BLOQUE 1.  Donde adjuntan capturas de pantallas, con fecha 5/5/2023. Donde se evidencia que las PCs tienen instaladas antivirus defender.
Sin embargo, no presentan acreditaciones de los aplicativos de ofimática(Word, excel y power point) con su licencia activa

Jaime Albarran (21/3/2025): Se revisa la carta GL-00314-2025/GNP y se verifica las siguientes acreditaciones: 
1. Prueba de encendido y apagado 
2. Inicio de perfil
3. PC2, PC4 y PC5 cambiados 
4. Pruebas de scaneo e impresion
Sin embargo no se evidencia aplicativos ofimatica instalados y la cuenta de antivirus defender activada'),
  ('C-1954', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logro subir a la torre para verificar si las barras intermedia y superior cuentan con conexion a tierra'),
  ('C-1955', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logro subir a la torre para verificar la instalacion y etiquetado de los equipos outdoor'),
  ('C-1956', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logro acceder a los equipos para verificar la configuracion y ver los niveles de recepcion'),
  ('C-1960', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el extintor no se encuentra instalado en el nodo para la subsanacion de la observacion se requiere instalar el extintor cono su señaletica y gabinete, recordar que el gabinete debe tener conexion a tierra'),
  ('C-1964', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el extintor no se encuentra instalado en el nodo para la subsanacion de la observacion se requiere instalar el extintor cono su señaletica y gabinete, recordar que el gabinete debe tener conexion a tierra

15/12/2025 Alberto Llavilla (Supervision Campo): Se evidencio que no se instalo el extintor en el nodo, tampoco el gabinete y señaletica (gabinete debe tener conexion a tierra)

4/03/2025 Anderson Vasquez: Se revisó las acreditaciones del séptimo grupo, en la cual se observa que el extintor instalado se encuentra vigente.
Sin embargo, la observación persiste; debido a que el extintor no cuenta con señalitica ni gabinete. Asimismo, el Contratado debe adjuntar plano asbuilt para verificar la ubicación de la instalación.'),
  ('C-1965', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el extintor no se encuentra instalado en el nodo para la subsanacion de la observacion se requiere instalar el extintor cono su señaletica y gabinete, recordar que el gabinete debe tener conexion a tierra


15/12/2025 Alberto Llavilla (Supervision Campo): Se evidencio que no se instalo el extintor en el nodo, tampoco el gabinete y señaletica (gabinete debe tener conexion a tierra)

4/03/2025 Anderson Vasquez: Se revisó las acreditaciones del séptimo grupo, en la cual se observa que el extintor instalado se encuentra vigente.
Sin embargo, la observación persiste; debido a que el extintor no cuenta con señalitica ni gabinete.'),
  ('C-1972', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que no genera alarma las pruebas realizadas con el sensor de aniego

Anderson Vasquez (6/6/2026)(GL-01264-2026/GNP): En dicha carta adjuntan las mismas acreditaciones de la evaluación anterior

Anderson Vasquez (7/4/2026)(GL-00472-2026/GNP): En dicha carta adjuntan fotografías respecto a la visulaización de las cámaras
Sin embargo el item del protocolo solicita verificar en el gestor el registro de alarma sobre la prueba realizada en el nodo con el sensor de aniego. 

Jheferson Galoc 28/03/2025 mediante el gestor DSS se evidencia la integración del nodo y el reporte de alarmas 

Anderson Vasquez 11/03/2025 Se revisó las acreditaciones de la novena entrega, donde se verifica el registro de alarma sobre la prueba realizada en el nodo con el sensor de aniego.
Sin embargo, la observación persiste; debido a que el registro de alarma sobre la prueba realizada debe ser visualizada desde el NOC'),
  ('C-1989', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el mastil de acometida no cuenta con conexion a tierra'),
  ('C-1995', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio los diagramas pictorico y unifilar no cuentan con nombre del nodo y firma del especialista'),
  ('C-1997', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los reflectores no se encuentran instalados'),
  ('C-2009', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los planos presentadoss no fueron actualizados ya que la ubicacion de las barras no coincide con lo hallado en campo'),
  ('C-2011', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los planos presentadoss no fueron actualizados ya que la ubicacion de las barras no coincide con lo hallado en campo'),
  ('C-2071', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio el cable de puesta a tierra del mastil es de color negro y luego se empalma con un cable verdeamarill, ademas el cable verde amarillo esta saliendo por el mismo tubo por donde ingresa la aocmetida

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-75-1822', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo

19/8/2026 Jaime Albarran: Se revisa la carta GL-01657-2026/GNP y se verifica que no se cargaron acreditaciones'),
  ('H1-OC-75-1856', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que no fue implmentado un dren pluvial al rededor del nodo para evitar el empozamiento del agua de lluvia

Gustavo Roncal (07/05/2026) cartas  GL-01077-2026/GNP: De la inspeccion en gabinete se verifica acreditacion, Gilat presenta fotos que no evidencia la construccion de un sistema de drenaje para que evite el empozamiento del agua pluvial. Continua la observacion.

Sonia Haro (09-07-25): 
*Según las fotográficas adjuntadas no se evidencia un sistema de drenaje implementado al alrededor del nodo necesario para mitigar el empozamiento de aguas pluviales por el desnivel que tiene el nodo.'),
  ('H1-OC-75-1860', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('OCI-0812', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el extintor se encuentra instalado jutno con la señaletica y su gabinete pero el extinro no tiene fecha de vencimiento vigente

Contratado presento como acreditacion fotografias fechados 01/03/2025  se verifica:
* Instalacion de Extintor de CO2 5Lbs con gabinete y señaletica, vigencia a marzo/2026.
* Pozos a tierra con material adecuado.
Sin embargo con las acreditaciones presentadas resulta insuficiente para validar :
* Estado de Perno de conector AB de pozos.
* Instalacion de tuberias de cables de puesta a tierra en pozos. 
Por lo expuesto la observacion se mantiene.'),
  ('C-2150', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: no se presentan el registro desde el noc'),
  ('C-2155', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: no se logro verificar, llave no apertura la puerta del shelter'),
  ('C-2158', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: se evidencia que falta etiquetar cables de tierra en TG'),
  ('C-2170', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: se evidencia que cables que ingresan por tubo a TG no tienen el orden que indica los planos (IE-08)'),
  ('C-2171', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: se evidencia que empalmes de cables de reflectores en cajas de paso no cuentan con Cinta vulcanizante'),
  ('C-2175', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: se evidencia que plano de instalaciones electricas no muestra el detalle de las cajas de registro de los pozos a tierra'),
  ('C-2181', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: no se logro verificar, llave no apertura la puerta del shelter, ademas planos solo muestran una barra al interior del shelter, al interior debe existir 2 barras'),
  ('C-2183', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: se evidencia que planos no muestran el detalle de la barra EGB'),
  ('C-2186', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: se evidencia que etiquetas de cables en barras no coinciden con planos (IE-03, IE-04, IE-06)'),
  ('C-2192', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: no se logro verirficar la parte interna del murete del medidor'),
  ('H1-OC-50-1959', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: se evidencio muros con presencia de moho y descascaramiento de pintura'),
  ('H1-OC-50-1964', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: se evidencio exceso de vegetacion en el nodo, primero limpiar luevo verificar el espesor del ripio'),
  ('H1-OC-50-1976', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: se evidencio que no fue construido el dren pluvial al rededor del nodo, considerar que existe espacio libre al rededor del nodo segun plano A-01'),
  ('E-152', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que en la caja de paso debajo del tablero general existe un cable de tierra que no fue conectado a la barra SGB del TG'),
  ('C-2275', '27/09/2026 Alberto Llavilla 0049-2026-MTC/24.10-CSM: durante la supervision en campo no presentan protocolo de megado'),
  ('C-2278', '27/09/2026 Alberto Llavilla 0049-2026-MTC/24.10-CSM: durante la supervision en campo no presentaron estudio de resistividad

Luis Cuzcano (29-05-2026) GL-01077-2026/GNP:'),
  ('C-2420', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logor visualizar la varilla porque los pozos se encuentran llenos de agua

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: no presentan estudio de resistividad

Anderson Vasquez (8/4/2026)(GL-00161-2026/GNP): En dicha carta adjuntan Estudio de Resistividad y Certificado de calibracion del Telurometro utilizado.
Sin embargo, se observa lo siguiente:
*  No adjuntan fotografías de medición de la sección de los electrodos conforme lo solicita el item observado.

13/01/2026 Luis Cuzcano se realizo evaluacion de acreditaciones presentadas mediante carta N° GL-2424-2025/GNP.
Presentan Estudio de Resistividad.
Sin embargo no presentan acreditaciones referente a las mediciones de Seccion de las varillas de Pozos a Tierra, para poder validarlo con el estudio de Resistividad.
Observacion se mantiene'),
  ('C-2426', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logro visualizar los cables en los pozos porque estos se encuentran llenos de agua

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: se evidencia cables de tierra en pozos no cuenta identificación'),
  ('C-2429', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que falta jumper de conexion entre la escalerilla veritcal y las escalerillas horizontales

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: se evidencia que falta conexión a SPAT de escalerilla horizontal (parte exterior posterior del shelter)'),
  ('C-2435', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logro visualizar el cable de pararrayo en el pozo porque el pozo sen encuentra lleno de agua

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: no se puede verificar porque pozo esta con agua en su interior

Luis Cuzcano (29-05-2026) GL-01077-2026/GNP:
Es necesario video de continuidad entre el cable de pararrayos y la varilla del pozo.
Observacion se mantiene.

14/01/2026 Luis Cuzcano se realizo evaluacion de acreditaciones presentadas mediante carta N° GL-2424-2025/GNP.
Presentan las mismas fotografias de fecha 10/03/2025, es necesario video de continuidad entre el cable de pararrayos y la varilla del pozo.
Observacion se mantiene.

Jheferson Galoc 30/03/2025 de acuerdo con las fotografias del 10/03/2025 se evidencia la caja de registro del SPAT N° 3, sin embargo la grasa utilizada no permite visualizar de manera completa la correcta conexión del cable de pararrayos

5/03/2025 ALLAVILLA - Presentan fotos
Sin embargo se observa lo siguiente:
En las fotos presentadas no se aprecia la conecion del cable al pozo'),
  ('C-2436', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logro visualizar los cables en los pozos porque estos se encuentran llenos de agua

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: no se puede verificar porque pozo esta con agua en su interior

Jheferson Galoc 30/03/2025 de acuerdo con las fotografias del 10/03/2025 se evidencia la caja de registro del SPAT N° 3, sin embargo la grasa utilizada no permite visualizar de manera completa la correcta conexión del cable de pararrayos

5/03/2025 ALLAVILLA - Presentan fotos
Sin embargo se observa lo siguiente:
En las fotos presentadas no se aprecia la conecion del cable al pozo'),
  ('H1-OC-100-1100', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo

01/09/2026 Alberto Llavilla GL-01880-2026/GNP: no presentan acreditaciones

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: no presentan certificado de verticalidad de torre

Anderson Vasquez (10/6/2026)(GL-01077-2026/GNP): En dicha carta adjuntan  protocolo de verticalidad con panel fotográfico.
Sin embargo, no adjuntan certificado de calibración

Jaime Albarran 9/4/2026: Se revisa la carta GL-00472-2026/GNP y se verifica:
- Declaracion jurada por falta de Protocolo de verticalidad.
Sin embargo se reguiere el protocolo de verticaliad, certificado de calibracion de equipo y reporte fotografico'),
  ('H1-OC-100-1107', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que existe maleza en el exterior del nodo

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: se evidencia que flata limpieza de maleza en la parte exterior del nodo'),
  ('H1-OC-100-1112', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los muros del nodo tiene presencia de embolsamiento, desprendieminto y descascaramiento de pintura

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: se evidencia muros interno y externos con desprendimiento de pintura'),
  ('H1-OC-100-1113', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los muros del nodo tiene presencia de embolsamiento, desprendieminto y descascaramiento de pintura

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: se evidencia muros interno y externos con desprendimiento de pintura'),
  ('H1-OC-100-1114', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los muros del nodo tiene presencia de embolsamiento, desprendieminto y descascaramiento de pintura

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: se evidencia muros interno y externos con desprendimiento de pintura

Luis Cuzcano (13-04-2026), Mediante carta N° GL-0472-2026/GNP.
Presentan sustento técnico, en el cual, indican que la presencia de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.'),
  ('H1-OC-100-1127', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la parte superior de los soportes tiene orificios en su parte superior

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: se evidencia soportes de escalerillas sin tapas en la parte superior'),
  ('H1-OC-100-1133', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no presentaron planos de estructuras metalicas de la torre IM-01 al IM-10

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: no presentan planos de torre

11/06/2026 Jaime Albarran: Se evalua carta GL-01264-2026/GNP y se verifica contratista adjunta planos sin embargo para la verficacion de las estructuras metalicas se requiere fotografias de la torre segun lo solicitado en el medio de probatorio'),
  ('H1-OC-100-1136', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo,  se evidencio que se requiere retoques de pintura en distintas zonas donde existe presencia de quiñes y golpes

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: se evidencia torre con presencia de moho'),
  ('H1-OC-100-1147', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo,  se evidencio quela escalera del nodo no llega hasta el nivel de la carretera por lo cual el acceso a la escalera es peligroso

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: se evidencia que la escalera de ingreso al nodo no llega hasta el nivel de la carretera'),
  ('H1-OC-100-1148', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que existe excesod e vegetacion en la parte exterior del nodo

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: se evidencia que el acceso al nodo esta llno de vegetacion'),
  ('H1-OC-100-1149', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo,  se evidencio que no existe un dren pluvial en los alrededores del nodo para evitar el empozamiento de agua por luuvias ya que el nodo fue contruido por debajo del nivel de la carretera

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: se evidencia que no fue contrstruido el dren frances al rededor del nodo para evitar el empozamiento del agua'),
  ('H1-SP-100-132', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo,  se evidencio que las barandas no tiene conexion a tierra

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: se evidencia barandas sin puesta a tierra'),
  ('H1-SP-100-139', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la varilla del pozo 2 se encuentra a 25cm por debajo del nivel del piso terminado, corregir porque deberia estar a 15 cm

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: se evidencia varillas undidas y pozos con agua, varaillas deben estar a 15cm debajo del nivel del piso

Las varillas deben de cumplir con una altura libre de acuerdo a planos, segun el sustento adjuntado las varillas no cumplen con dicha altura libre generando que los conectores AB queden enterrados, no se presento evidencia de la subsanacion del aplomo de las varillas.'),
  ('H2-IAO-75-163', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H2-IAO-75-165', '12/08/2025 Jaime Albarran: Se revisa carta GL-01657-2026/GNP y se verifica que no presenta informe de subsanacion segun medio de probatoria aprobado. Se mantiene observación

Se revisa la carta GL-0312-2025 y se verfica que no se cargaron acreditaciones suficientes'),
  ('H2-IAO-75-167', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('C-2479', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logro subir a torre para realizar la verificacion del equipamiento instalado en la torre

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: no se logro subir a torre'),
  ('C-2480', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logro subir a torre para realizar la verificacion del equipamiento instalado en la torre

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: no se logro subir a torre'),
  ('C-2481', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logro subir a torre para realizar la verificacion del equipamiento instalado en la torre

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: no se logro subir a torre'),
  ('C-2484', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logro subir a torre para realizar la verificacion del equipamiento instalado en la torre

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: no se logro subir a torre'),
  ('C-2568', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logro realizar las pruebas de autonomia de las baterias

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: no se logro realizar la prueba de descarga de baterias.

Jheferson Galoc 29/03/2025 a traves de las capturas remitidas se evidencia una desconexión del fluido electrico comercial, asi mismo se evidencia que el banco de baterias asume la carga total del nodo pasando por un perioro de descarga, sin embargo la prueba requiere un periodo mas prolongado

Alberto llavilla 17/03/2025 Presentan 5 videos de 10 minutos cada uno donde indican la descasrga de baterias
Sin embargo se observa lo siguiente:
La informacion presentada esta desordenada, se tiene que ordenar cada 30 min un video donde se muestre el porcentaje de descarga de las baterias.
No se muestra las capturas de pantalla del porcentaje de descarga de baterias.'),
  ('H1-OC-75-1900', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el agua se empoza en los alrededores del nodo, falta implementar un dren pluvial

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 06/07/2026: se evidencia que no fue implementado el dren frances al redodor de todo la parte externa del nodo para evitar el empozamiernto de agua'),
  ('C-2731', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 03/07/2026: se evidencio que los pozos en el nodo con circulares y de pvc pero en planos electricos indica que son cajas cuadradas y de concreto'),
  ('C-2737', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 03/07/2026: se evidencio cables en pozo sin identificacion'),
  ('H1-OC-75-1921', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 03/07/2026: se evidencio que todos los muros, columnas, sobrecimientos tiene embolsamiento, salitre y desprendimiento de pintura'),
  ('H1-OC-75-1922', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 03/07/2026: se evidencio que todos los muros, columnas, sobrecimientos tiene embolsamiento, salitre y desprendimiento de pintura'),
  ('H1-OC-75-1923', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 03/07/2026: se evidencio que todos los muros, columnas, sobrecimientos tiene embolsamiento, salitre y desprendimiento de pintura'),
  ('H1-OC-75-1924', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 03/07/2026: se evidencio que todos los muros, columnas, sobrecimientos tiene embolsamiento, salitre y desprendimiento de pintura'),
  ('H1-OC-75-1925', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan declaracion jurado donde indican que "Estos efectos principalmente son de carácter estético, asociados a las condiciones climáticas de la región del Amazonas, sin que ello comprometa la integridad estructural ni la funcionalidad de los elementos estructurales", sin embargo para la subsanacion de la observacion se requieren fotografias del correcto pintado de los muros del nodo por lo tanto se mantiene la observacion

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 03/07/2026: se evidencio que todos los muros, columnas, sobrecimientos tiene embolsamiento, salitre y desprendimiento de pintura

Jaime Albarran 8/4/2026: Se revisa la carta GL-00472-2026/GNP y se verifica:
- Sustento de no intervencion o mantenimiento a los muros, columnas y vigas
Sin embargo se requiere fotos del nodo el cual se aprecie el estado de pintura sin imperfecciones

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.'),
  ('H1-OC-75-1926', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 03/07/2026: se evidencio quefalta sikaflex en juntas de dados de barras y sobrecimiento'),
  ('D-2360', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(29/9/2026): Se realizó la visita en campo, donde se evidenció que:
 * La barra MGB, mide 320*50*5 mm y 18 agujeros. conforme a la lámina IE-03 
 * La barra AGB, mide 200*50*5 mm y 10 agujeros, conforme a la lámina IE-03
 Sin embargo, se observa que:
 * En el plano de II.EE. indica que el shelter cuenta con una barra llamada EGB. Sin embargo, dicha barra no se encuentra instalada
 * La barra SGB, mide 330*100*5 mm y 32 agujeros. Sin embargo, en la lámina IE-03 indica que dicha barra mide 288*100*5 mm
 
 Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026: plano IE-03 no muestra el detalle de la barra EGB
 
 7/9/2025 Alberto Llavilla (Supervisión Campo 030-2025-MTC/24.10-CSM): Se evidencio que las barras al interior del shelter no estan correctamente representadas en los planos presentados. Barra AGB al interior del shelter no se encuentra representado correctamente el el detalle de planos'),
  ('H1-OC-75-1972', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(29/9/2026): Se realizó la visita en campo, donde se evidenció efloresencia o desprendimiento de pintura en los muros internos del nodo
 
 01/09/2026 Alberto Llavilla GL-02102-2026/GNP: No presentan acreditaciones
 
 Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026: se evidencia nodo ccon descascaramiento de pintura'),
  ('H1-OC-75-1976', 'Anderson Vasquez(GL-02584-2026)(9/11/2026): En dicha carta adjuntan el mismo sustento enviado anteriormente en la carta GL-00472-2026/GNP

Anderson Vasquez (0050-2026-MTC/24.10-CSM)(29/9/2026): Se realizó la visita en campo, donde se evidenció que la puerta presenta desprendimiento de masilla y pintura
 
 Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026: se evidencia pintura con presencia de oxido
 
 15/4/2026 Alberto Llavilla GL-00472-2026/GNP: presentan declaracion jurada donde indican que estos fenómenos de raspones, desprendimientos, oxido, golpes, etc, no implican necesariamente un compromiso en la estructura a corto ni mediano plazo, pues su incidencia es principalmente de orden estético, sin embargo se requiere evidencias de la subsanacion de la observacion
 
 7/9/2025 Alberto Llavilla (Supervisión Campo 030-2025-MTC/24.10-CSM): Se evidencio que la puerta de ingreso tiene la pintura descascarada y tambien tiene presencia de óxido'),
  ('H1-OC-75-1977', 'Anderson Vasquez(GL-02584-2026)(9/11/2026): En dicha carta adjuntan el mismo sustento enviado anteriormente en la carta GL-00472-2026/GNP

Anderson Vasquez (0050-2026-MTC/24.10-CSM)(29/9/2026): Se realizó la visita en campo, donde se evidenció que la puerta presenta desprendimiento de masilla y pintura
 
 Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026: se evidencia pintura con presencia de oxido
 
 Anderson Vasquez (14/4/2026)(GL-00472-2026/GNP): En dicha carta adjuntan sustento de la puerta en el cual indica: Se determina que los elementos están cumpliendo adecuadamente su función, sin representar riesgo para la operación de la infraestructura, por lo tanto, no es necesario ejecutar labores de mantenimiento o recubrimiento en las puertas de ingreso en este momento.
 Sin embargo, se requiere fotos donde se muestre la subsanación respecto a la mejora del masillado de la puerta principal'),
  ('D-2408', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026: se evidencia que no se instalo tope de puerta de shelter'),
  ('D-2423', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026: se evidencia que luz de emergencia no funciona'),
  ('D-2424', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026: se evidencia que luz de emergencia no funciona'),
  ('D-2425', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026: se evidencia que luz de emergencia no funciona'),
  ('D-2431', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026:  se evidencio barras no instaladas'),
  ('D-2432', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026:  se evidencio cables de pozos sin identificacion'),
  ('D-2433', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026:  se evidencio que cables en cajas de paso de tomacorrientes, reflectores y luz de emrgencia no cuentan con identificacion'),
  ('D-2434', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026:  se evidencio cables cortados de todos los elementos metalicos del nodo'),
  ('D-2435', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026:  se evidencio cables cortados de todos los elementos metalicos del nodo'),
  ('D-2436', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026:  se evidencio cables cortados de todos los elementos metalicos del nodo'),
  ('D-2437', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026:  se evidencio cables cortados de todos los elementos metalicos del nodo'),
  ('H1-OC-75-2030', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan fotografias de la limpieza externa del nodo con fecha del 10/10/2025, sin embargo durante la supervision realizada el 05/07/2026 se evidencio que la parate externa del nodo tiene exceso de vegetacion, para la subsanacion de la observacion se requieren fotos actuales por lo tanto la observacion se mantiene

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026: se evidencia que falta realizar limpieza de residuos en la parte extertna del nodo'),
  ('H1-OC-75-2057', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026:  se evidencio que cable de puesta a tierra de barras rf, fue cortado y le falta el tramo inicial'),
  ('H1-OC-75-2064', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026: se evidencia linea de vida con moho

4/6/2026 Jaime Albarran: Se revisa la carta GL-01264-2026/GNP y se verifica planos, sin embargo los aisladores instalados en campo no esta de acuerdo a planos'),
  ('H1-OC-75-2065', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026: se evidencia torre con presencia de moho'),
  ('H1-OC-75-2070', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan fotografias de la limpieza externa del nodo con fecha del 10/10/2025, sin embargo durante la supervision realizada el 05/07/2026 se evidencio que la parate externa del nodo tiene exceso de vegetacion, para la subsanacion de la observacion se requieren fotos actuales por lo tanto la observacion se mantiene


Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026: se evidencia residuos en los exteriores del nodo'),
  ('H1-OC-75-2079', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026:  se evidencio que no cuenta con dren pluvial al rededor de todo el nodo ademas de que existe una canlaizacion superior de agua de desague que se esta filtrando al nodo'),
  ('D-2492', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo

Luis Cuzcano (29-05-2026) GL-01077-2026/GNP:
Presentan acta de medicion de aislamiento y continuidad, el cual cuenta con observaciones:
- No cuenta con el total de fotografias de las mediciones.
- No cuenta con Certificado de Calibracion del Megometro.
- Fecha de firma 2021 es una años antes de la elaboracion del acta 2022.
Observacion se mantiene.'),
  ('D-2505', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que en la barra MGB se encuentra el cable cortado de la puesta a tierra del gabinete del extintor'),
  ('H1-OC-50-1989', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros se enceuntran tarrajeados y pintados tal como se indican en los planos de arquitectura sin embargo se observa que la pintura tantoninterna como externa se esta sescascarando para la subsanacion de la observacion se requiere el correcto pintado de todos los muros del nodo

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-50-1990', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros se enceuntran tarrajeados y pintados tal como se indican en los planos de arquitectura sin embargo se observa que la pintura tantoninterna como externa se esta sescascarando para la subsanacion de la observacion se requiere el correcto pintado de todos los muros del nodo

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-50-1991', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros se encuentran tarrajeados y pintados tal como se indican en los planos de arquitectura sin embargo se observa que la pintura tantoninterna como externa se esta sescascarando para la subsanacion de la observacion se requiere el correcto pintado de todos los muros del nodo'),
  ('H1-OC-50-1992', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros se enceuntran tarrajeados y pintados tal como se indican en los planos de arquitectura sin embargo se observa que la pintura tantoninterna como externa se esta sescascarando para la subsanacion de la observacion se requiere el correcto pintado de todos los muros del nodo

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-50-1993', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros se enceuntran tarrajeados y pintados tal como se indican en los planos de arquitectura sin embargo se observa que la pintura tantoninterna como externa se esta sescascarando para la subsanacion de la observacion se requiere el correcto pintado de todos los muros del nodo

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-50-1994', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros se enceuntran tarrajeados y pintados tal como se indican en los planos de arquitectura sin embargo se observa que la pintura tantoninterna como externa se esta sescascarando para la subsanacion de la observacion se requiere el correcto pintado de todos los muros del nodo

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-50-2001', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que se requiere retoque de pintura en distintas partes de la torre

Jaime Albarran 31/03/2026: Se revisa la carta GL-00472-2026/GNP y se verifica que el contratista sustento sobre el pintado de la torre el cual indica que no afectan a la estrucuralmente a la torre,  sin embargo se requiere reporte fotografico donde se evidencie el correcto acabado de pintura de la torre.'),
  ('H1-OC-50-2010', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las barandas no fueron instaladas en las escalers de ingreso al nodo

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-50-2011', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que no fue implementado un dren pluvial alrededor del nodo para evitar el empozamiento de agua'),
  ('D-2634', '18/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el mastil de acometida no cuenta con puesta a tierra

7/9/2025 Alberto Llavilla (Supervisión Campo 030-2025-MTC/24.10-CSM): Se evidencio que existen distintos cables de puesta a tierra de elementos metalicos del nodo se encuentran cortados'),
  ('D-2639', '18/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las barras RF en torre no cuentan con conexion a tierra

7/9/2025 Alberto Llavilla (Supervisión Campo 030-2025-MTC/24.10-CSM): Se evidencio que cable de puesta a tierra de las barras en torre se encuentra cortado. No se logro subir a torre para evidenciar la puesta a tierra de las antenas'),
  ('H1-SP-75-181', '18/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las barras de la torre no tiene conexion a tierra'),
  ('D-2693', '8/09/2025 Alberto Llavilla (Supervisión Campo 030-2025-MTC/24.10-CSM): Se evidencio que Ubicación de toma industrial del tablero no coincide con planos (IE-01, IE-04). Tablero en campo no cuenta con conmutador.'),
  ('D-2694', '8/09/2025 Alberto Llavilla (Supervisión Campo 030-2025-MTC/24.10-CSM): Se evidencio que Planos no muestran la altura del tablero. Altura del tablero 1.79m'),
  ('D-2712', '17/12/2025 Alberto Llavilla (Supervision Campo): Se evidencio los cables cortados en las barras equipotenciales

8/09/2025 Alberto Llavilla (Supervisión Campo 030-2025-MTC/24.10-CSM): Se evidencio cables cortados en las barras equipotenciales

26/03/2025 Alberto Llavilla GL-0651-2025/GNP: Se verificaron las etiquetas en campo con los planos.
 Sin embargo se observa lo siguiente:
 Barra MGB en campo tiene 5 conexiones a tierra pero en los planos solo se tiene 4 conexiones.
 Etiquetas en barra SGB en campo no coincide con planos presentados.
 
 Alberto Llavilla (20/2/2025): Adjuntan fotos de las barras
 Sin embargo se observa lo siguiente:
 Se debe presentar planos para validar si las etiquetas de cada cable coinciden con los planos.'),
  ('D-2714', '8/09/2025 Alberto Llavilla (Supervisión Campo 030-2025-MTC/24.10-CSM): Se evidencio cables cortados en las barras equipotenciales'),
  ('D-2715', '17/12/2025 Alberto Llavilla (Supervision Campo): Se evidencio los cables cortados en las barras equipotenciales

8/09/2025 Alberto Llavilla (Supervisión Campo 030-2025-MTC/24.10-CSM): Se evidencio cables cortados en las barras equipotenciales

26/03/2025 Alberto Llavilla GL-0651-2025/GNP: Se verificaron las etiquetas en campo con los planos.
 Sin embargo se observa lo siguiente:
 Barra MGB en campo tiene 5 conexiones a tierra pero en los planos solo se tiene 4 conexiones.
 Etiquetas en barra SGB en campo no coincide con planos presentados.
 
 Alberto Llavilla (20/2/2025): Adjuntan fotos de las barras
 Sin embargo se observa lo siguiente:
 Se debe presentar planos para validar si las etiquetas de cada cable coinciden con los planos.'),
  ('D-2764', '8/09/2025 Alberto Llavilla (Supervisión Campo 030-2025-MTC/24.10-CSM): Se evidencio que Puerta de ingreso a nodo se encuentra descuadrada, se debe empujar con demasiada fuerza para abrir o cerrar la puerta'),
  ('H1-OC-25-1285', '17/12/2025 Alberto Llavilla (Supervision Campo): Se evidencio que las bisagras se estan desprendiendo y tienen presencia de oxido 

sonia Haro GL-2800-2021:  Gilat NO adjunta sustento fotografico'),
  ('D-2799', '16/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que:
->Barra SGB 
En campo se evidencio con una conexion que se dirige a la barra rack pero en plano de instalaciones electricas no mustra esta conexion y en el plano se muestra una conexion hacia la carcasa del TG pero en campo no se encontro esta conexion.
->Barra MGB 
En planos se muestra una conexion hacia la barra MGB pero en campo no se ubico esta conexion, tambien en campo se muestra una puesta a tierra hacia el TG pero en planos no se ubico esta conexion.
En campo se evidencio una puesta a tierra hacia el pozo pero no indica que que numero de pozo.
->Para la subsanacion de la observacion se debe corregir en plano o campo cualquiera sea el caso y presentar las evidencias nuevamente, planos y registro fotografico (planos a corregir IE-03, IE-04 y IE-09)

16/12/2025 Alberto Llavilla (Supervision Campo): No presentan planos

16/12/2025 Alberto Llavilla Adjunta fotos y video
Sin embargo se observa lo siguiente:
Se debe presentar planos para validar la ubicacion de las barras y tambien si las dimensiones de las barras coinciden con los planos'),
  ('D-2803', '16/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los elementos metalicos cuentan con puesta a tierra y mastil de acometida tambien cuenta con puesta a tierra sin embargo falta actualizar el planos IE-04 con la ubicacion de la puesta a tierra del mastil de acometida y plano IE-012 con el detalle del jumper en las hojas de la puerta (en campo se evidencio que son de trenza de cable estañado)'),
  ('D-2819', '16/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el extintor se encuentra instalado con gabinete y señaletica pero no cuenta con fecha de vencimiento vigente, para la subsanacion de la osbervacion se requiere evidencia fotografica del extintor con fecha de vencimiento vigente.

16/12/2025 Alberto Llavilla (Supervision Campo): Se evidencio la instalacion del extintor pero este no cuenta con gabinete ni señaletica (gabinete debe contar con puest a tierra)

20/02/2025 Alberto Llavilla: Presentan evidencia fotografica dele extintor instalado
Sin embargo se observa lo siguiente:
No fue instalado la señaletica del extintor
No fue instalado el gabinete del extintor'),
  ('D-2824', '16/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio queel extintor se encuentra instalado con gabinete y señaletica pero no cuenta con fecha de vencimiento vigente, para la subsanacion de la osbervacion se requiere evidencia fotografica del extintor con fecha de vencimiento vigente.

16/12/2025 Alberto Llavilla (Supervision Campo): Se evidencio la instalacion del extintor pero este no cuenta con gabinete ni señaletica (gabinete debe contar con puest a tierra)

20/02/2025 Alberto Llavilla: Presentan evidencia fotografica dele extintor instalado
Sin embargo se observa lo siguiente:
No fue instalado la señaletica del extintor
No fue instalado el gabinete del extintor
No presentan planoss asbuilt actualizados'),
  ('D-2825', '16/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el extintor se encuentra instalado pero sin gabinete y señaletica ademas que la fecha de vencimiento no se encuentra vigente, para la subsanacion de la osbervacion se requiere evidencia fotografica del extintor instalado con fecha de vencimiento vigente, señalertica y gabinete (el gabinete se debe conectar a tierra por ser elemento metalico).

16/12/2025 Alberto Llavilla (Supervision Campo): Se evidencio la instalacion del extintor pero este no cuenta con gabinete ni señaletica (gabinete debe contar con puest a tierra)

20/02/2025 Alberto Llavilla: Presentan evidencia fotografica dele extintor instalado
Sin embargo se observa lo siguiente:
No fue instalado la señaletica del extintor
No fue instalado el gabinete del extintor'),
  ('D-2832', '16/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el extintor se encuentra instalado pero sin gabinete y señaletica ademas que la fecha de vencimiento no se encuentra vigente, para la subsanacion de la osbervacion se requiere evidencia fotografica del extintor instalado con fecha de vencimiento vigente, señalertica y gabinete (el gabinete se debe conectar a tierra por ser elemento metalico).

16/12/2025 Alberto Llavilla (Supervision Campo): Se evidencio la instalacion del extintor pero este no cuenta con gabinete ni señaletica (gabinete debe contar con puest a tierra)

20/02/2025 Alberto Llavilla: Presentan evidencia fotografica dele extintor instalado
Sin embargo se observa lo siguiente:
No fue instalado la señaletica del extintor
No fue instalado el gabinete del extintor'),
  ('D-2875', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencio cables en barras sin identificacion'),
  ('D-2876', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencio cables en barras sin identificacion'),
  ('D-2880', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan fotos de las etiquetas de los equipos en torre queda pendiente presentar fotos de la puesta a tierra de las barras RF de la torre por lo tanto la observacion se mantiene

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se eviencio que no existe puesta a tierra de barras RF

4/5/2026 Alberto Llavilla GL-01077-2026/GNP: presentan fotos de las etiquetas en los cables y odu sin embargo las barras en torre no se encuentran conectadas al sistema de puesta a tierra.

9/9/2025 Alberto Llavilla (Supervisión Campo 030-2025-MTC/24.10-CSM): Etiquetas se encuentran borrosas en la antenas en la torre. Barras de tierra no cuentan con cable de conexión a tierra.'),
  ('H1-OC-75-2144', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan declaracion jurada donde indican quue "se determina que los elementos están cumpliendo adecuadamente su función, sin representar riesgo para la operación de la infraestructura, por lo tanto, no es necesario ejecutar labores de mantenimiento o recubrimiento en las puertas de ingreso en este momento" ademas adjuntan fotos de la puerta pintada en diferentes fechas anteriores a la ultima supervision de campo, sin embargo durante la supervision realizada el 04/07/2026 se evidencio que la puerta tiene pressencia de oxido y deprendimiento de pintura, para la subsanacion de la observacion se requiere fotografias actuales, por lo tanto la observacion se mantiene.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia puerta con desprendimiento de pintura y oxido

15/4/2026 Alberto Llavilla GL-00472-2026/GNP: presentan declaracion jurada donde indican que estos fenómenos de raspones, desprendimientos, oxido, golpes, etc, no implican necesariamente un compromiso en la estructura a corto ni mediano plazo, pues su incidencia es principalmente de orden estético, sin embargo se requiere evidencias de la subsanacion de la observacion'),
  ('H1-OC-75-2178', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencio que no fue conjtruido un dren frances alrededor del n odo para evitar el empozamiento de agua'),
  ('D-2943', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los cables que se conectan a las barras no coinciden en cantidad y las etiquetas tampoco coinciden, para la subsanacion de la observación se requiere corregir los planos a corde a lo que esta en campo y presentar evidencia actualizada, tener en consideracion que los planos a ctualizar deben ser IE-03, IE-04 y IE-09'),
  ('D-2944', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las 3 barras RF en torre no cuentan con conexión a tierra'),
  ('D-2945', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los cables que se conectan a las barras no coinciden en cantidad y las etiquetas tampoco coinciden, para la subsanacion de la observación se requiere corregir los planos a corde a lo que esta en campo y presentar evidencia actualizada, tener en consideracion que los planos a ctualizar deben ser IE-03, IE-04 y IE-09'),
  ('D-2949', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las 3 barras RF en torre no cuentan con conexión a tierra'),
  ('D-2988', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las placas hidrobox se enceuntra en mla estado, para la subsanacion de la observacion se requiere el cambio y presentar evidencia fotografica'),
  ('D-2998', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo no se realizaron mediciones  los pozos a tierra por no contar con el instrumento, ademas el sistema de puesta a tierra se encuentra comprometido por la no instalacion de barras y cables de puesta a tierra

8/4/2026 Alberto Llavilla GL-00472-2026/GNP: Presentan videos con fecha 26/01/2025 de las mediciones de ohmiaje de los pozos sin embargo durante la supervision en campo con fecha 16/12/2025 se evidencio que el sistema de puesta a tierra estaba comprometido porque los cables de puesta a tierra fueron aparentemente sustraidos del nodo, por lo tanto se requiere primero la instalacion de todos los cables de puesta a tierra al interior del pozo y luego las mediciones de los pozos a tierra.

15/12/2025 Alberto Llavilla (Supervision Campo): No se realizaron mediciones al spat por falta de equipo, ademas no hay cables de puesta a tierra en pozos'),
  ('D-2999', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las barras MGB y SGB no se encuentran instaladas ademas los cables se encuentran cortados'),
  ('D-3000', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que en los pozos 1 y 2 no tienen instalado el cable de puesta a tierra, para la subsanacion de la observacion se requiere fotos actualizadas de los cables instalados con su etiqueta de identificacion'),
  ('D-3001', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo no se logro aperturar las cajas de de tomacorriente ya que ese sse enceuntra ne mal estado y los tornillos con oxido, tampoco se logro aperturar las cajas de paso de los reflectores (un reflector averiado) y luz de mergencia, para la subsanacion de la osbervacion se requiere la correccion de lo mencionado y presentar evidencia fotografica'),
  ('D-3002', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las barras MGB y SGB no se encuentran instaladas ademas los cables se encuentran cortados, las 3 barras de la torre tampoco tiene conexion a tierra'),
  ('D-3003', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las barras MGB y SGB no se encuentran instaladas ademas los cables se encuentran cortados'),
  ('D-3004', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el cable de pararrayo tiene grasa conductiva pero al realizar la prueba de continuidad no se obtuvo un resultado satisfactorio'),
  ('D-3005', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que en los pozos 1 y 2 no tienen instalado el cable de puesta a tierra, para la subsanacion de la observacion se requiere fotos actualizadas de los cables instalados con su etiqueta de identificacion'),
  ('D-3009', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo no se logro subir a torre para la verificacion de los equipos outdoor'),
  ('D-3010', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo no se logro subir a torre para la verificacion de los equipos outdoor'),
  ('D-3019', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el extintor se encuentra instalado pero la fecha de vencimiento no se encuentra vigente

Anderson Vasquez (6/6/2026)(GL-01264-2026/GNP): En dicha carta adjuntan las mismas acreditaciones de la evaluación anterior

Anderson Vasquez (1/4/2026)(GL-00472-2026/GNP): En dicha carta adjuntan plano asbuilt
Sin embargo, no adjuntan fotografías respecto a la instalación del extintor de incendios'),
  ('H1-OC-25-1321', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que la pintura de la puerta se encuentra en buenas condiciones

Jaime Albarran 31/03/2026: Se revisa la carta GL-00472-2026/GNP y se verifica que el contratista sustento sobre el pintado de la torre el cual indica que no afectan a la estrucuralmente a la torre,  sin embargo se requiere reporte fotografico donde se evidencie el correcto acabado de pintura de la torre.

15/12/2025 Alberto Llavilla (Supervision Campo): No presentan informe de procedimiento de pintura de torre

Sonia Haro GL-2800-2021: Sustento adjuntado obsoleto / Adjuntar fotos y videos donde se visualice el procimiento de pintado y mediciones /Se requiere supervisión presencial'),
  ('D-3044', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que la altura del TG es de 1.79m pero esta altura no se muestra en el plano IE-01, para la subsanacion de la osbervacion se requiere actualizar el plano IE-01 con la altura del TG y presentar nuevamente.'),
  ('D-3046', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los diagramas pictorico y unifilar se encuentran en mal estado ademas de no contar con firma del especialista y nombre del nodo'),
  ('D-3058', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las tapas de los pozos a tierra no cuentan con señalizacion.'),
  ('D-3059', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que la soldadura exotermica de la varilla con el cable de la malla se encuentra al final de la varilla sin embargo esto es incorrecto la soldadura se debe realizar a 51cm por debajo del nivel del suelo, por lo tanto para la subsanacion se requiere soldar la malla a la altura correcta y presentar evidencias fotograficas actualizadas'),
  ('D-3061', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que no existe cables de puesta a tierra y conector ABinstalado en los pozos a tierra'),
  ('D-3063', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los cables que se conectan a las barras se encuentran cortadas y sin etiqueta de identificacion, para la subsanacion de la observacion se requiere el cambio de todos los cables de puesta a tierra con su correspondiente etiquetado, presentar eviencia fotografica actualizada'),
  ('D-3064', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que no solo el mastil de acometida no cuenta con puesta a tierra, tambien todos los elementos metalicos del nodo tienen los cables de puesta a tierra cortados, para la subsanacion de la observacion se requiere el cambio de todos los cables cortados por otrs nuevos con sus recpectivas etiquetas y presentar evidencias fotograficas.'),
  ('D-3065', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los cables que se conectan a las barras se encuentran cortadas y sin etiqueta de identificacion, para la subsanacion de la observacion se requiere el cambio de todos los cables de puesta a tierra con su correspondiente etiquetado, presentar eviencia fotografica actualizada'),
  ('D-3066', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que no existe cables de puesta a tierra y conector AB instalado en los pozos a tierra'),
  ('D-3067', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que no existe cables de puesta a tierra y conector AB instalado en los pozos a tierra'),
  ('D-3069', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo no se logro subir a torre para verificar la instalacion de los equipos outdoor'),
  ('D-3071', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el extintor se encuentra instalado con fecha de vencimiento vigente sin embargo no cuenta con gabinete ni señaletica, para la subsanacion de la observacion se requiere evidencia fotografica actualizada con la señaletica y gabinete instalado, recordar que el gabinete debe tener conexion a tierra por ser un elemento metalico
Anderson Vasquez (GL-02424-2025/GNP)(15/1/2026): En dicha carta no adjuntaron acreditaciones para evaluar

Alberto Llavilla (27/2/2025): Presentan evidencia fotografica dele extintor instalado
Sin embargo se observa lo siguiente:
No fue instalado la señaletica del extintor
No fue instalado el gabinete del extintor'),
  ('D-3076', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el extintor se encuentra instalado con fecha de vencimiento vigente sin embargo no cuenta con gabinete ni señaletica, para la subsanacion de la observacion se requiere evidencia fotografica actualizada con la señaletica y gabinete instalado, recordar que el gabinete debe tener conexion a tierra por ser un elemento metalico

Anderson Vasquez (6/6/2026)(GL-01264-2026/GNP): En dicha carta adjuntan las mismas acreditaciones de la evaluación anterior

Anderson Vasquez (1/4/2026)(GL-00472-2026/GNP): En dicha carta adjuntan plano asbuilt
Sin embargo, no adjuntan fotografías respecto a la instalación del extintor de incendios'),
  ('D-3077', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el extintor se encuentra instalado con fecha de vencimiento vigente sin embargo no cuenta con gabinete ni señaletica, para la subsanacion de la observacion se requiere evidencia fotografica actualizada con la señaletica y gabinete instalado, recordar que el gabinete debe tener conexion a tierra por ser un elemento metalico

Anderson Vasquez (GL-02424-2025/GNP)(15/1/2026): En dicha carta no adjuntaron acreditaciones para evaluar

Alberto Llavilla (27/2/2025): Presentan evidencia fotografica dele extintor instalado
Sin embargo se observa lo siguiente:
No fue instalado la señaletica del extintor
No fue instalado el gabinete del extintor'),
  ('D-3087', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el extintor se encuentra instalado con fecha de vencimiento vigente sin embargo no cuenta con gabinete ni señaletica, para la subsanacion de la observacion se requiere evidencia fotografica actualizada con la señaletica y gabinete instalado, recordar que el gabinete debe tener conexion a tierra por ser un elemento metalico


Anderson Vasquez (GL-02424-2025/GNP)(15/1/2026): En dicha carta no adjuntaron acreditaciones para evaluar

Alberto Llavilla (27/2/2025):  Presentan evidencia fotografica dele extintor instalado
Sin embargo se observa lo siguiente:
No fue instalado la señaletica del extintor
No fue instalado el gabinete del extintor'),
  ('H1-OC-25-1335', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las columnas y vigas se encuentran tarrajeadas y pintadas, sin embargo se verifica que presenta descascaramiento yembolsamiento de pintura, para la subanacion del item se requiere el pintado correcto de las columnas y vigas y presentar evidencia fotografica actualzada.

Ricardo Rosadio (08-01-2026): Gilat NO adjunta sustento en carta GL-2424-2025/GNP

No se adjuntan sustento fotografico de las medicones realizadad en campo para poder revisar las medidas acotadas en los planos asbuilt'),
  ('H1-OC-25-1337', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros del nodo se encuentran tarrajeadas y pintados tal como se iondica en los planos de arquitectura, sin embargo se verifica que presenta salitre, hongos, descascaramiento y embolsamiento de pintura, para la subanacion del item se requiere el pintado correcto de todos los muros internos y externos del nodo y presentar evidencia fotografica actualzada.

Ricardo Rosadio (08-01-2026): Gilat NO adjunta sustento en carta GL-2424-2025/GNP

No se adjuntan sustento fotografico de las medicones realizadad en campo para poder revisar las medidas acotadas en los planos asbuilt'),
  ('H1-OC-25-1338', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros del nodo se encuentran tarrajeadas y pintados tal como se iondica en los planos de arquitectura, sin embargo se verifica que presenta salitre, hongos, descascaramiento y embolsamiento de pintura, para la subanacion del item se requiere el pintado correcto de todos los muros internos y externos del nodo y presentar evidencia fotografica actualzada.

Ricardo Rosadio (08-01-2026): Gilat NO adjunta sustento en carta GL-2424-2025/GNP

No se adjuntan sustento fotografico de las medicones realizadad en campo para poder revisar las medidas acotadas en los planos asbuilt'),
  ('H1-OC-25-1339', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros del nodo se encuentran tarrajeadas y pintados tal como se iondica en los planos de arquitectura, sin embargo se verifica que presenta salitre, hongos, descascaramiento y embolsamiento de pintura, para la subanacion del item se requiere el pintado correcto de todos los muros internos y externos del nodo y presentar evidencia fotografica actualzada.

Ricardo Rosadio (08-01-2026): Gilat NO adjunta sustento en carta GL-2424-2025/GNP

No se adjuntan sustento fotografico de las medicones realizadad en campo para poder revisar las medidas acotadas en los planos asbuilt'),
  ('H1-OC-25-1340', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros del nodo se encuentran tarrajeadas y pintados tal como se iondica en los planos de arquitectura, sin embargo se verifica que presenta salitre, hongos, descascaramiento y embolsamiento de pintura, para la subanacion del item se requiere el pintado correcto de todos los muros internos y externos del nodo y presentar evidencia fotografica actualzada.

Ricardo Rosadio (08-01-2026): Gilat NO adjunta sustento en carta GL-2424-2025/GNP

No se adjuntan sustento fotografico de las medicones realizadad en campo para poder revisar las medidas acotadas en los planos asbuilt'),
  ('H1-OC-25-1341', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros del nodo se encuentran tarrajeadas y pintados tal como se indica en los planos de arquitectura, sin embargo se verifica que presenta salitre, hongos, descascaramiento y embolsamiento de pintura, para la subanacion del item se requiere el pintado correcto de todos los muros internos y externos del nodo y presentar evidencia fotografica actualzada.

Ricardo Rosadio (08-01-2026): Gilat NO adjunta sustento en carta GL-2424-2025/GNP

No se adjuntan sustento fotografico de las medicones realizadad en campo para poder revisar las medidas acotadas en los planos asbuilt'),
  ('H1-OC-25-1342', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las columnas vigas y sobrecimientos se encuentran tarrajeadas y pintadas, sin embargo se verifica que presenta descascaramiento y embolsamiento de pintura, para la subanacion del item se requiere el pintado correcto de las columnas, vigas y sobrecimientos y presentar evidencia fotografica actualzada.

Ricardo Rosadio (08-01-2026): Gilat NO adjunta sustento en carta GL-2424-2025/GNP

Se muestra hongos en la parte inferior de sobrecimiento'),
  ('H1-OC-25-1358', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que existe una Talud contiguo a nodo sin espació de retiro, la altura aproximada es de 2 metros desde nivel de calle para, la subanacion de la observacion se requiere un sustento por parte de gilat el cual debe indicar los riesgos que implican y cuales fueron mitigados ademas se observa que como el nodo esta en la parte baja este tiene riesgo de empozamiento de agua y deslizamiento de tierras por el mismo Talud por lo tanto tambien se debe implementar un dren pluvial para evitar el riesgo de empozamiento de aguas.

Ricardo Rosadio (08-01-2026): Gilat NO adjunta sustento en carta GL-2424-2025/GNP

No se adjunta sustento que justifique la observacion asentada'),
  ('H1-SP-25-12', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo no se logro realizar las mediciones a los pozos a tierra por falta del instrumento de medicion

19/01/2026 Alberto Llavilla GL-2024-2025: No presentan evidencias para la subsanacion del item

14/12/2021 Sonia Haro GL-2800-2021: Gilat NO adjunta sustento'),
  ('B-963', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo

Anderson Vasquez (15/6/2026)(GL-01077-2026/GNP): En dicha carta adjuntan capturas de pantalla con fecha 28/2/2023, mientras que la supervisión se realizó el 4/7/2024.
Se requieren probatorios actuales

Anderson Vasquez (15/7/2025): Se revisó el link del BLOQUE 1. En las cuales adjuntan acreditaciones dashboard de enlaces PMP:
* AM-0212-CS01 RSS -58dBm. Capacidad de enlace Dowlink/Uplink 51.7 Mbps.
Sin embargo, han recortado el área donde aparece la fecha. Por lo tanto no se puede corroborar si dicha acreditación es actual o de fechas anteriores

26/03/2025. Mentor Chauca: Se realiza la supervison en campo y se verifica que la IAO AM-0212-CS01 sigue con el enlace caido por lo que el estado de OBSERVADO se mantiene.
24/02/2025 Luis Cuzcano:  Se evalua acreditacion de fecha 16/01/2025, dashboard de enlaces PMP:
* AM-0208-IE01 RSS -57dBm. Capacidad de enlace 51.7Mbps
* AM-0212-CS01 RSS -79dBm. Capacidad de enlace Dowlink/Uplink 37.3/23.8Mbps.
* AM-0208-IE02 RSS -69 dBm
Se verifica que el IAO AM-0212-CS01 tiene los valores de RSS y Capacidad de enlace no cumplen con el protocolo.

Luis Cuzcano-Se revisa acreditaciones fechadas el 24/12/2024, dashboard donde se visualiza niveles de señal de enlace PTP (AM-0197-A01 dir AM-0208-A01) con RSS de -51/52dBm, cumple con valores segun diseño LinkBudget de PTA del Proyecto. 
Sin embargo queda pendiente acreditaciones con respecto a la parte 2 de la observacion, que hace mencion al enlace PMP AM-0208-IE01, AM-0208-IE02 y AM-0212-CS01 APAGADOS por lo que la observacion se mantiene.'),
  ('B-984', '18/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: durante la supervision en campo se evidencio que las conexiones en las barras MGB y SGB no coinciden con los planos presentados en campo, la cantidad de conexiones difiere y tambien las etiquetas'),
  ('H1-SP-25-13', '18/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo no se realizo meidciones a los pozos a tierra por falta del instrumento

12/12/2025 Alberto Llavilla (Supervision Campo): No se realizo medicion de los pozos a tierra por falta de equipos

Sonia Haro (GL-2800-2021): Gilat NO adjunta sustento'),
  ('H2-COB-25-9', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('D-3106', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo

Luis Cuzcano (29-05-2026) GL-01077-2026/GNP:
Presentan acta de medicion de aislamiento y continuidad, sin embargo no 
presentan documentacion referente a la calibracion del Megometro. 
Observacion se mantiene.'),
  ('D-3125', '18/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que mastil de acometida no cuenta con puesta a tierra, las barras RF en torre tampoco cuentan con puesta a tierra (se encontro cable cortado)'),
  ('D-3130', '18/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las barras RF en torre no cuentan con puesta a tierra (se encontro cable cortado)'),
  ('D-3132', '18/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los cables el extintor se encuentra instalado pero con fecha de vencimiento no vigente, ademas no cuenta con señaletica y gabinete (recordar que gabinete a isntalar debe contar con puesta a tierra)

Adjuntan fotos y video del extintor vigente instalado
Sin embargo se observa lo siguiente:
No fue instalado el gabinete del extintor (debe contar con puesta a tierra) , tampoco fue instalado la señaletica'),
  ('D-3137', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

18/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los cables el extintor se encuentra instalado pero con fecha de vencimiento no vigente, ademas no cuenta con señaletica y gabinete (recordar que gabinete a isntalar debe contar con puesta a tierra)

Anderson Vasquez (6/6/2026)(GL-01264-2026/GNP): En dicha carta adjuntan las mismas acreditaciones de la evaluación anterior

Anderson Vasquez (1/4/2026)(GL-00472-2026/GNP): En dicha carta adjuntan plano asbuilt
Sin embargo, no adjuntan fotografías respecto a la instalación del extintor de incendios'),
  ('D-3138', '18/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los cables el extintor se encuentra instalado pero con fecha de vencimiento no vigente, ademas no cuenta con señaletica y gabinete (recordar que gabinete a isntalar debe contar con puesta a tierra)

Adjuntan fotos y video del extintor vigente instalado
Sin embargo se observa lo siguiente:
No fue instalado el gabinete del extintor (debe contar con puesta a tierra) , tampoco fue instalado la señaletica'),
  ('D-3145', '18/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los cables el extintor se encuentra instalado pero con fecha de vencimiento no vigente, ademas no cuenta con señaletica y gabinete (recordar que gabinete a isntalar debe contar con puesta a tierra)

Adjuntan fotos y video del extintor vigente instalado
Sin embargo se observa lo siguiente:
No fue instalado el gabinete del extintor (debe contar con puesta a tierra) , tampoco fue instalado la señaletica'),
  ('H1-OC-50-2070', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

18/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que torre requiere retoques de pintura en distintas zonas y tambien requiere limpieza ya que tiene moho en disttintas partes

Jaime Albarran 31/03/2026: Se revisa la carta GL-00472-2026/GNP y se verifica que el contratista sustento sobre el pintado de la torre el cual indica que no afectan a la estrucuralmente a la torre,  sin embargo se requiere reporte fotografico donde se evidencie el correcto acabado de pintura de la torre.'),
  ('H2-IAO-25-272', 'Anderson Vasquez(GL-02584-2026)(5/11/2026): En dicha carta adjuntan las mismas acreditaciones de la carta anterior evaluada

Anderson Vasquez (4/5/2026)(GL-01077-2026/GNP): En dicha carta no adjuntan acreditaciones respecto al voltaje en la institución abonada

Anderson Vasquez (10/7/2025): Se revisó el link del BLOQUE 1. Sin embargo, no adjuntan acreditaciones respecto al voltaje en la institución abonada

Jaime Albarran (18/3/2025): Se revisa la carta GL-00314-2025/GNP y se verifica las sigientes acreditaciones:
- Bajante de pararrayo instalados
-Tapas de la caja egistro rotuladas
Sin embargo no se muestra acreditaciones de la siguiente observación: 1. Los valores de tensión se encuentran en el rango permisible según CNE +-7.5% de caída de tensión en zona rural. Se mantiene observacion'),
  ('H2-IAO-25-273', 'Anderson Vasquez(GL-02584-2026)(5/11/2026): En dicha carta adjuntan las mismas acreditaciones de la carta anterior evaluada

Anderson Vasquez (4/5/2026)(GL-01077-2026/GNP): En dicha carta adjuntan las mismas acreditaciones de la evaluación anterior.
Se mantiene la observación, debe presentan acreditaciones de la instalación de los aplicativos de ofimática(Word, excel y power point) con su licencia activa

Anderson Vasquez (10/7/2025): Se revisó el link del BLOQUE 1.  Donde adjuntan capturas de pantallas, con fecha 7/8/2023. Donde se evidencia que las PCs tienen instaladas antivirus defender.
Sin embargo, no presentan acreditaciones de los aplicativos de ofimática(Word, excel y power point) con su licencia activa

Jaime Albarran (21/3/2025): Se revisa la carta GL-00314-2025/GNP y se verifica las siguientes acreditaciones: 
1. Prueba de encendido y apagado 
2. Inicio de perfil
3. PC2, PC3, PC4 y PC5 cambiados 
4. Pruebas de scaneo e impresion
Sin embargo no se evidencia aplicativos ofimatica instalados y la cuenta de antivirus defender activada'),
  ('B-1000', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidencio que el extitor se encuentra instalado pero la fecha de vencimiento no se encuentra vigente

16/12/2025 Alberto Llavilla (Supervision Campo): Extintor se encuentra instalado peor no cuenta con gabinete ni con señaletica (gabinete debe contar con conexion a tierra

03/2025 Anderson Vasquez: Se revisó las acreditaciones de la octava entrega, donde se verificó que el extintor instalado se encuentra vigente.
Sin embargo, la observación persiste; debido a que el extintor no cuenta con señalitica ni gabinete'),
  ('B-1001', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidencio que el tubo de proteccion del cable del sensor de 90°, se encuentra visible sobre el nivel del ripio'),
  ('B-1003', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidencio que el extitor se encuentra instalado pero la fecha de vencimiento no se encuentra vigente'),
  ('B-1007', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidencio varios tubos de proteccion del los cables los cuales se encuentra visibles sobre el nivel del ripio'),
  ('B-1008', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidencio que los reflectores no se encuentran instalados en el nodo'),
  ('B-1010', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidencio que la luz de emergencia no se encuentra instalado en el nodo'),
  ('B-1011', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidencio que la luz de emergencia no se encuentra instalado en el nodo'),
  ('B-1012', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidencio que los reflectores no se encuentran instalados en el nodo'),
  ('B-1013', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidencio que la luz de emergencia no se encuentra instalado en el nodo'),
  ('B-1015', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidencio que los pozos no cuentan con cables de puesta a tierra instalados'),
  ('B-1016', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidencio que los cables en la caja de paso del tablero general no cuentan con etiquetas de identificacion, tampoco tienen etiquetas los cables en las cajas de paso de los tomacorrietnes, reflectores y luz de emergencia'),
  ('B-1017', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidencio que las barras SGB y MGB no se encuentran instaladas, ademas las barras RF no cuentan con conexion a tierra'),
  ('B-1019', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidencio que los cables en la caja de paso del tablero general no cuentan con etiquetas de identificacion, tampoco tienen etiquetas los cables en las cajas de paso de los tomacorrietnes, reflectores y luz de emergencia'),
  ('B-1020', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidencio que la soldadura exotermica se encuentra en la parte superior de la varillas para la subsanacion de la observacion se requiere que esta soldadura se encuentre a 50cm por debajo del nivel del suelo'),
  ('B-1021', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidencio que los pozos 2 y 3 no tienen los cables de puesta a tierra instalados'),
  ('B-1022', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidencio que el mastil de acometida no tiene puesta a tierra ademas el mastil se encuentra asegurado con cinta aislante al mastil y el ingreso del cable no se encuentra sellado'),
  ('B-1023', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidencio que el murete se encuentra dañado y tiene desprendimiento de tarrajeo'),
  ('B-994', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logro acceder a los quipos nokia para verificar la configuracion y niveles de recepcion de los enlaces PTP

Jheferson Galoc 30/03/2025 a traves de las evidencias remitidas por el contratado se evidencia los niveles de RSS del enlace AM-0078-A01 Dir AM-0213-A01 (DL -50 dBm UL -60 dBm)

Luis Cuzcano 25/03/2025 presentan como acreditacion pantallazo de dashboard  fechado el 20/03/2025 del enlace PTP (AM-0078-A01 Dir AM-0213-A01) con nivel de recepción -78dBm valor menor al Nivel de Rx -51.4dBm establecido en el Link Budget RAWIN PTP. Optimizar el enlace y enviar nuevamente los probatorios.
Por lo cual la observacion se mantiene.'),
  ('B-999', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidencio que el extitor se encuentra instalado pero la fecha de vencimiento no se encuentra vigente'),
  ('H1-OC-25-1387', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidencio que los muros del nodo cuentan con tarrajeo y pintura, conforme a lo indicado en los planos de arquitectura; sin embargo, se evidencia desprendimiento de pintura, para la subsanacion de la observacion se requiere el correcto pintado de los muros y presentar evidencia fotografica

16/12/2025 Alberto Llavilla (Supervision Campo): No presentan planos

Sonia Haro GL-2800-2021: Gilat NO adjunta sustento'),
  ('H1-OC-25-1388', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidencio que los muros del nodo cuentan con tarrajeo y pintura, conforme a lo indicado en los planos de arquitectura; sin embargo, se evidencia desprendimiento de pintura, para la subsanacion de la observacion se requiere el correcto pintado de los muros y presentar evidencia fotografica

16/12/2025 Alberto Llavilla (Supervision Campo): No presentan planos para verificar si indican tarrajeo de los muros. Pintura se esta desprendiendo en todas las paredes del nodo

Sonia Haro GL-2800-2021: No se adjunta sustento fotografico de las medidad reales en campo, para poder validar los planos asbuilt adjuntados'),
  ('H1-OC-25-1389', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidencio que los muros del nodo cuentan con tarrajeo y pintura, conforme a lo indicado en los planos de arquitectura; sin embargo, se evidencia desprendimiento de pintura, para la subsanacion de la observacion se requiere el correcto pintado de los muros y presentar evidencia fotografica

16/12/2025 Alberto Llavilla (Supervision Campo): No presentan planos para verificar si indican tarrajeo de los muros. Pintura se esta desprendiendo en todas las paredes del nodo

Sonia Haro GL-2800-2021: No se adjunta sustento fotografico de las medidad reales en campo, para poder validar los planos asbuilt adjuntados'),
  ('H1-OC-25-1390', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidencio que los muros del nodo cuentan con tarrajeo y pintura, conforme a lo indicado en los planos de arquitectura; sin embargo, se evidencia desprendimiento de pintura, para la subsanacion de la observacion se requiere el correcto pintado de los muros y presentar evidencia fotografica

16/12/2025 Alberto Llavilla (Supervision Campo): No presentan planos para verificar si indican tarrajeo de los muros. Pintura se esta desprendiendo en todas las paredes del nodo

Sonia Haro GL-2800-2021: No se adjunta sustento fotografico de las medidad reales en campo, para poder validar los planos asbuilt adjuntados'),
  ('H1-OC-25-1391', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidencio que los muros del nodo cuentan con tarrajeo y pintura, conforme a lo indicado en los planos de arquitectura; sin embargo, se evidencia desprendimiento de pintura, para la subsanacion de la observacion se requiere el correcto pintado de los muros y presentar evidencia fotografica

16/12/2025 Alberto Llavilla (Supervision Campo): No presentan planos para verificar si indican tarrajeo de los muros. Pintura se esta desprendiendo en todas las paredes del nodo

Sonia Haro GL-2800-2021: No se adjunta sustento fotografico de las medidad reales en campo, para poder validar los planos asbuilt adjuntados'),
  ('H1-OC-25-1392', '19/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidencio que los muros del nodo cuentan con tarrajeo y pintura, conforme a lo indicado en los planos de arquitectura; sin embargo, se evidencia desprendimiento de pintura, para la subsanacion de la observacion se requiere el correcto pintado de los muros y presentar evidencia fotografica

16/12/2025 Alberto Llavilla (Supervision Campo): No presentan planos para verificar si indican tarrajeo de los muros. Pintura se esta desprendiendo en todas las paredes del nodo

Sonia Haro GL-2800-2021: No se adjunta sustento fotografico de las medidad reales en campo, para poder validar los planos asbuilt adjuntados'),
  ('D-3157', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que la pintura del shelter se encuentra en buen estado para la subsanacion de la osbervacion solo se requiere la limpieza externa e interna del shelter por suciedad y moho.'),
  ('D-3171', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('D-3187', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo no se ecnontro la barra SGB instalada.'),
  ('D-3190', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los cables de puesta a tierra que se conectan en las barras se encuentran cortados, para la subsanacion de la observacion se requiere el cambio de cables y presntar evidencia fotografica actualizada'),
  ('D-3191', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los cables de puesta a tierra de distintos elementos metalicos se encuentran cortados, para la subsanacion de la osbrvacion se requiere el cambio de cables y presentar evidencia fotografica actualizada'),
  ('D-3192', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los cables de puesta a tierra que se conectan en las barras se encuentran cortados, para la subsanacion de la osbrvacion se requiere el cambio de cables y presntar evidencia fotografica actualizada'),
  ('D-3203', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('D-3204', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('D-3206', 'Eduardo Tamariz - 3/11/2026 - Carta GL-2584-2026/GNP: El contratado adjunta las mismas acreditaciones evaluadas en las cartas anteriores (GL-01264-2026/GNP y GL-00472-2026/GNP), consistentes en fotografía del router de fecha anterior a la observación, plano asbuilt de instalaciones eléctricas e informe de instalación del router. No se presentan probatorios actuales que evidencien la subsanación. Se mantiene la observación.

Anderson Vasquez (15/6/2026)(GL-01264-2026/GNP): En dicha carta adjuntan las mismas acreditaciones de la evaluación anterior
Se requieren probatorios actuales

Anderson Vasquez (30/3/2026)(GL-00472-2026/GNP): En dicha carta adjuntan:
* Fotografía del router con fecha 8/6/2022, anterior a la observación
* Plano asbuilt de instalaciónes electricas
* Informe de instalación del router
Se mantiene la observación'),
  ('D-3212', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el extintor se encuentra instalado pero no tiene fecha de vencimiento no vigente, gabinete tampoco cuenta con puesta a tierra.

Anderson Vasquez (6/6/2026)(GL-01264-2026/GNP): En dicha carta adjuntan las mismas acreditaciones de la evaluación anterior

Anderson Vasquez (1/4/2026)(GL-00472-2026/GNP): En dicha carta adjuntan plano asbuilt
Sin embargo, no adjuntan fotografías respecto a la instalación del extintor de incendios'),
  ('H1-OC-50-2092', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros se encuentran tarrajeados y pintados acorde a lo que indican los planos de arquitectura sin embargo para la subanacion de la observacion se requiere el correcto pintado de los muros ya que estos presentan descascaramiento de pintura

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-50-2093', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros se encuentran tarrajeados y pintados acorde a lo que indican los planos de arquitectura sin embargo para la subanacion de la observacion se requiere el correcto pintado de los muros ya que estos presentan descascaramiento de pintura

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-50-2094', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros se enceuntran tarrajeado y pintados acorde a lo que indican los planos de arquitectura sin embargo para la subanacion de la observacion se requiere el correcto pintado de los muros ya que estos presentan descascaramiento de pintura'),
  ('H1-OC-50-2095', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros se encuentran tarrajeados y pintados acorde a lo que indican los planos de arquitectura sin embargo para la subanacion de la observacion se requiere el correcto pintado de los muros ya que estos presentan descascaramiento de pintura

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-50-2096', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros se encuentran tarrajeados y pintados acorde a lo que indican los planos de arquitectura sin embargo para la subanacion de la observacion se requiere el correcto pintado de los muros ya que estos presentan descascaramiento de pintura

19/01/2026 Luis Cuzcano, Mediante carta N° GL-02424-2025/GNP
Presentan sustento técnico, en el cual, indican que la presencia de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.'),
  ('H1-SP-50-125', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el sistema de puesta a tierra se encuentra implementado pero este fue vulnerado ya que se encontraron cables de puest a tierra cortados y barras sgb instalada, por lo tanto para la subsanacion de la osbervacion sse requiere las correcciones de lo mencionado y presentar evidencia fotografica actualizada

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('OCI-0025', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros tienen presencia de descascaramiento de pintura, para la subsanacion de la osbervacion se requiere pintar los muros y presentar evidencias fotograficas actuaizadas

19/06/2026 Alberto Llavilla GL-01264-2026/GNP: no presentan acreditaciones

16/01/2026 Luis Cuzcano, Mediante  carta N° GL-02424-2025/GN.
Presentan sustento técnico, en el cual, indican que la presencia  de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.

Con fecha 05.11.2014 se reviso la Carta GL-01068 2024/GNP donde el contratado remitio registro fotográfico, sin embargo se requiere fotos adicionales para su revisión.

Informe 025-2023-MTC/24.10.04: Se mantiene

Informe 017-2023-MTC/24.10.04: Se mantiene

Informe 356-2023-MTC/24.10: Muros exteriores con desprendimiento de pintura'),
  ('OCI-0026', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que la losa de concreto tiene presencia de moho asi como la escaleriall metalica en la parte posterior, para la subsanacion de la obsrvacion se requiere limpiza y presentar evidencia fotografica actualizada

Con fecha 05.11.2014 se reviso la Carta GL-01068 2024/GNP donde el contratado remitio registro fotográfico, sin embargo se requiere fotos adicionales para su revisión.

Informe 025-2023-MTC/24.10.04: No se pudo ingresar con llave proporcionada por GILAT

Informe 017-2023-MTC/24.10.04: No se pudo ingresar con llave proporcionada por GILAT

Informe 356-2023-MTC/24.10: Se mantiene'),
  ('OCI-0027', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las columas y vigas tienen fisuras, tamvien se evidencia que se aplico una pintura blanco sobre la ya existente pintura gris, para la subsnacion de la osbervacion se requiere el resane de las fisuras y el pintado correcto de las vigas y columnas.

04/04/2025 Leslie Soto: Mediante el Informe N° I000157-2025-MTC/24-DIOP-CING, la DIOP presenta los resultados de la evaluación a la Carta GL-00675-2025/GNP, indicando lo siguiente: "El Contratado presentó en su informe que la fisura superficial será resanada en la etapa de operación. En ese sentido, se brinda opinión favorable al sustento con respecto a la fisura ya que no tiene impacto estructural, no presenta riesgo ni afecta en la funcionalidad del nodo. (...)" 

Por lo tanto, queda pendiente la subsanación de la observación en la etapa de operación.

Jaime albarran 30/01/2025  GL-01068-2024/GNP: Se verifica 3 fotos que no son nitidas. Se requiere fotos y/o videos con el proceso de la subsanacion. Se mantiene observación

Informe 025-2023-MTC/24.10.04: No se pudo ingresar con llave proporcionada por GILAT

Informe 017-2023-MTC/24.10.04: No se pudo ingresar con llave proporcionada por GILAT

Informe 356-2023-MTC/24.10: Se mantiene'),
  ('OCI-0028', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que existe vegetacion al interior y en los alrededores de la parte externa del nodo, tampoco se contruyo un cuneta de drenaje pluvial para evitar el empozamiento de agua ya que nodo se encuentra en una pendiente.

04/04/2025 Leslie Soto: Mediante el Informe N° I000157-2025-MTC/24-DIOP-CING, la DIOP presenta los resultados de la evaluación a la Carta GL-00675-2025/GNP, indicando lo siguiente: " El Contratado presentó en su informe que la observación del drenaje pluvial alrededor del nodo no aplica. En ese sentido, se brinda opinión favorable al sustento con respecto al drenaje pluvial ya que según su Estudio de Mecánica de Suelos, el nodo no presenta niveles de agua que pueda afectar la estructura ni la funcionalidad de la misma. (...)"

Por lo tanto queda pendiente la subsanación de la observación en campo de acuerdo a los Planos As Builts presentados. 

Jheferson Galoc 29/01/2025 Mediante la carta GL-01068-2024 el contratado indica lo siguiente "NO APLICA / No hay empozamiento de agua y se tiene desnivel del terreno natural, la estructura del nodo no se ve afectada. Se adjuntará planos aprobados en la PTD" asimismo, no se evidencia que se haya remitido, a la DSP,  evidencia de la subsanación, por lo cual, de acuerdo a los argumentos planteados por el Contratado corresponde a la DIOP evaluar los argumentos

Informe 025-2023-MTC/24.10.04: Se mantiene

Informe 017-2023-MTC/24.10.04: Se mantiene

Informe 356-2023-MTC/24.10: Se mantiene'),
  ('OCI-0035', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los pernos de los soportes de las barrqas se encuentran correctamente ajustados, sin embargo no se econtro la barra SGB instalada, para la subsanacion de la observacion se requiere evidencia fotografica actualizada de la barra instalada

15/4/2025 Jaime Albarran: Se revisa acreditaciones del carta GL-00698-2025/GNP y se verifica evidencias de fotos y videos del mantenimiento del cable de pararrayo. Sin embargo la observacion hace referencia a la Sulfatación y pernos sin ajuste de la barra de puesta a tierra de la pared, se recomienda revisar el informe 016-2022-OCI.

26/03/2025 Jaime Albarran: Se revisa acreditaciones de fecha 01/04/2025 y se verifica evidencias de fotos y videos del mantenimiento del cable de pararrayo. Sin embargo la observacion hace referencia a la Sulfatación y pernos sin ajuste de la barra de puesta a tierra de la pared, se recomienda revisar el informe 016-2022-OCI.
* 24/01/2025-GL-02873-2024/GNP Fotografias fechadas el 20/09/2024 insuficientes, debido a la grasa conductiva negra y en abundancia, no permite visualizar el estado y ajuste de los pernos en las barras equipotenciales de puesta a tierra

Con fecha 05.11.2014 se reviso la Carta GL-01068 2024/GNP donde el contratado remitio registro fotográfico, sin embargo se requiere fotos adicionales para su revisión.

Informe 025-2023-MTC/24.10.04: No se pudo ingresar con llave proporcionada por GILAT

Informe 017-2023-MTC/24.10.04: No se pudo ingresar con llave proporcionada por GILAT

Informe 356-2023-MTC/24.10: Se mantiene'),
  ('OCI-0037', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los pernos de los soportes de las barrqas se encuentran correctamente ajustados, sin embargo no se econtro la barra SGB instalada, para la subsanacion de la observacion se requiere evidencia fotografica actualizada de la barra instalada

* 24/01/2025-GL-02873-2024/GNP Fotografias fechadas el 20/09/2024 insuficientes, debido a la grasa conductiva negra y en abundancia, no permite visualizar el estado y ajuste de los pernos en las barras equipotenciales de puesta a tierra. 
Informe 025-2023-MTC/24.10.04: No se pudo ingresar con llave proporcionada por GILAT

Informe 017-2023-MTC/24.10.04: No se pudo ingresar con llave proporcionada por GILAT

Informe 356-2023-MTC/24.10: Falta ajuste de pernos anclados a pared
* 24/01/2025-GL-02873-2024/GNP Fotografias fechadas el 20/09/2024 insuficientes, debido a la grasa conductiva negra y en abundancia, no permite visualizar el estado y ajuste de los pernos en las barras equipotenciales de puesta a tierra.'),
  ('OCI-0041', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros tienen presencia de descascaramiento de pintura, para la subsanacion de la osbervacion se requiere pintar los muros y presentar evidencias fotograficas actuaizadas

19/06/2026 Alberto Llavilla GL-01264-2026/GNP: adjuntan las mismas acreditaciones presentadas en la carta anterior, la observacion se mantiene.

16/01/2026 Luis Cuzcano, Mediante  carta N° GL-02424-2025/GN.
Presentan sustento técnico, en el cual, indican que la presencia  de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.

GL-01068-2024/GNP: Se verifica solo 2 fotos nitidas y una fotos que no es nitida. Se requiere mas fotos y/o video de la subsanacion deel desprendimiento de pintura en los muros exteriores e  interiores, vigas y columnas. Se mantiene información.

Informe 025-2023-MTC/24.10.04: Muros exteriores con desprendimiento de pintura

Informe 017-2023-MTC/24.10.04: Muros exteriores con desprendimiento de pintura

Informe 356-2023-MTC/24.10: Muros exteriores con desprendimiento de pintura'),
  ('H2-IAO-50-1', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H3-HS-100-148', 'Luis Cuzcano (12/11/26)-(GL-02584-2026/GNP):
Presentan Capturas de pantalla de las pruebas de espeedtest con valores de jitter menores a 15 ms pero se requiere fotos de las con las coordenadas, nombre del hotspot y fecha de las pruebas

7/7/2025 Alberto Llavilla: Presentan Capturas de pantalla de las pruebas de espeedtest con valores de jitter menores a 15 ms pero se requiere fotos de las con las coordenadas, nombre del hotspot y fecha de las pruebas'),
  ('D-3233', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que la puerta del shelter tien descascarameinto de pintura y oxido , el shelter tambien tiene pintura desprendida y la chapa no funciona.'),
  ('D-3234', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que la puerta del shelter tien descascarameinto de pintura y oxido , el shelter tambien tiene pintura desprendida y la chapa no funciona.'),
  ('D-3239', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que la luminaria interna no fue instalada'),
  ('D-3246', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el diagrama pictorico y unifilar no tienen firma del especialista y no tienen el nombre del nodo'),
  ('D-3248', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que faltan instalar cables de puesta a tierra en las barra MGB y SGB del tablero general.'),
  ('D-3249', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las peustas a tierra del mandily carcasa se conectan a la barra SGB del TG sin embargo esta barra SBG del TG no se conecta a la barra SGB principal porque esta no se encuentra instalada en el nodo.'),
  ('D-3263', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las tapas de los pozos 1 y 3 no se encuentran correctamente pintadas y señalizadas'),
  ('D-3264', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las barras MGB y SGB no se encuentran instaladas en el nodo'),
  ('D-3265', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los cables en los pozos 1 y 2 no cuentan con etiqueta de identificacion, ademas que los cables estan cortados'),
  ('D-3267', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que la barra SGB y MGB no se encuentran instaladas'),
  ('D-3268', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los cables de puesta a tierra de distintos elementos metalicos fueron cortados, para la subsanacion de la observacion se requiere evidencia fotografica actualizada de la puesta a tierra de todos los elementos metalicos del nodo'),
  ('D-3270', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que la barra SGB y MGB no se encuentran instaladas'),
  ('D-3271', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio la insalacion de grapas en elos 3 pozos sin embargo en el pozo 1 el cable de puesta a tierra que se conecta con la grapa se encuentra cortado y en el pozo 2 no hay cable de puesta a tierra'),
  ('D-3272', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campose evidencio que la soldadura exotermica se enceuntra al final de la varilla de cobre sin embargo dicha soludadura deberia estar por debajo de los 50 cm del nivel del suelo.'),
  ('D-3274', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('D-3275', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('D-3276', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('D-3277', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('H1-OC-25-1416', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros se encuentran tarrajeado y pintados acorde a los planos de arquitecturan presentados sin embargo la pintura tiene presencia de embolsamiento y descascaramiento, se debe corregir el pintado en la parte interna y externa y presentar evidencias fotograficas actualizadas

15/12/2025 Alberto Llavilla (Supervision Campo): No se realizaron medidas por falta de herramientas, tampoco presentaron planos para validar si indica tarrajeo de muros en el nodo.

Sonia Haro GL-2800-2021: No se adjuntan sustento fotografico de las medicones realizadad en campo para poder revisar las medidas acotadas en los planos asbuilt'),
  ('H1-OC-25-1417', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros se encuentran tarrajeado y pintados acorde a los planos de arquitecturan presentados sin embargo la pintura tiene presencia de embolsamiento y descascaramiento, se debe corregir el pintado en la parte interna y externa y presentar evidencias fotograficas actualizadas


15/12/2025 Alberto Llavilla (Supervision Campo): No se realizaron medidas por falta de herramientas, tampoco presentaron planos para validar si indica tarrajeo de muros en el nodo.

Sonia Haro GL-2800-2021:No se adjuntan sustento fotografico de las medicones realizadad en campo para poder revisar las medidas acotadas en los planos asbuilt'),
  ('H1-OC-25-1418', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros se encuentran tarrajeado y pintados acorde a los planos de arquitecturan presentados sin embargo la pintura tiene presencia de embolsamiento y descascaramiento, se debe corregir el pintado en la parte interna y externa y presentar evidencias fotograficas actualizadas


15/12/2025 Alberto Llavilla (Supervision Campo): No se realizaron medidas por falta de herramientas, tampoco presentaron planos para validar si indica tarrajeo de muros en el nodo.

Sonia Haro GL-2800-2021:No se adjuntan sustento fotografico de las medicones realizadad en campo para poder revisar las medidas acotadas en los planos asbuilt'),
  ('H1-OC-25-1419', '15/12/2025 Alberto Llavilla (Supervision Campo): No se realizaron medidas por falta de herramientas, tampoco presentaron planos para validar si indica tarrajeo de muros en el nodo.

Sonia Haro GL-2800-2021:No se adjuntan sustento fotografico de las medicones realizadad en campo para poder revisar las medidas acotadas en los planos asbuilt'),
  ('H1-OC-25-1420', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros se encuentran tarrajeado y pintados acorde a los planos de arquitecturan presentados sin embargo la pintura tiene presencia de embolsamiento y descascaramiento, se debe corregir el pintado en la parte interna y externa y presentar evidencias fotograficas actualizadas

15/12/2025 Alberto Llavilla (Supervision Campo): No se realizaron medidas por falta de herramientas, tampoco presentaron planos para validar si indica tarrajeo de muros en el nodo.

Sonia Haro GL-2800-2021:No se adjuntan sustento fotografico de las medicones realizadad en campo para poder revisar las medidas acotadas en los planos asbuilt'),
  ('H1-OC-25-1425', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio vegetacion al interior del nodo el cual no deja verificar el emnripiado uniforme por lo tanto para la subsanacion de la observaion se requiere la limpieza del nodo y la posterior medicion del espesor del ripio y rpesentar evidenfia fotografica actualizada


15/12/2025 Alberto Llavilla (Supervision Campo): No se logro verificar el ripio por exceso de vegetacion al interior del nodo 

Sonia Haro GL-2800-2021:Muestra espesor menor a 10cm'),
  ('H1-SH-25-265', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que la puerta se encuentra en mal estado y la chapa no funciona


15/12/2025 Alberto Llavilla (Supervision Campo): Se evidencio hermeticidad del shelter

Sonia Haro GL-2800-2021:Gilat NO adjunta sustento'),
  ('OCI-0044', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que la parte externa del nodo tiene vegetacion y desmonte esto ocasiona el empozamiento de agua en el frontis.

Jheferson Galoc 29/01/2025 Mediante la carta GL-01068-2024 el contratado indica lo siguiente "NO APLICA / No hay empozamiento de agua y se tiene desnivel del terreno natural, la estructura del nodo no se ve afectada. Se adjuntará planos aprobados en la PTD" asimismo, no se evidencia que se haya remitido, a la DSP,  evidencia de la subsanación, por lo cual, de acuerdo a los argumentos planteados por el Contratado corresponde a la DIOP evaluar los argumentos

Informe 025-2023-MTC/24.10.04: Se mantiene.
 - Se encuentra Shelter Vandalizado, puerta forzada, doblada y abierta, cables cortados sin equipos al interior, puerta principal forzada por dentro.

Informe 017-2023-MTC/24.10.04: Se mantiene

Informe 356-2023-MTC/24.10: Se evidencia el crecimiento de materia orgánica alrededor del Nodo, falta de cuneta para el drenaje pluvial.'),
  ('OCI-0053', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el interior del nodo tiene presencia de vegetacion

Jheferson Galoc 29/01/2025 Mediante la carta GL-01068-2024 el contratado indica lo siguiente "NO APLICA / Es propio del tiempo que tiene instalado el nodo, la limpieza corresponde a la etapa de operación" asimismo, no se evidencia que se haya remitido, a la DSP,  evidencia de la subsanación, por lo cual, de acuerdo a los argumentos planteados por el Contratado corresponde a la DIOP evaluar los argumentos

Informe 025-2023-MTC/24.10.04: Se mantiene.
 - Se encuentra Shelter Vandalizado, puerta forzada, doblada y abierta, cables cortados sin equipos al interior, puerta principal forzada por dentro.

Informe 017-2023-MTC/24.10.04: Se mantiene

Informe 356-2023-MTC/24.10: Se evidencia presencia de material organico (plantas) en el interior del Nodo.'),
  ('OCI-0059', '17/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros se encuentran tarrajeado y pintados acorde a los planos de arquitecturan presentados sin embargo la pintura tiene presencia de embolsamiento y descascaramiento, se debe corregir el pintado en la parte interna y externa y presentar evidencias fotograficas actualizadas


Jheferson Galoc 29/01/2025 Mediante la carta GL-01068-2024 el contratado indica lo siguiente "NO APLICA / Corresponde a la etapa de mantenimiento" asimismo, no se evidencia que se haya remitido, a la DSP,  evidencia de la subsanación, por lo cual, de acuerdo a los argumentos planteados por el Contratado corresponde a la DIOP evaluar los argumentos

Informe 025-2023-MTC/24.10.04: Se mantiene.
 - Se encuentra Shelter Vandalizado, puerta forzada, doblada y abierta, cables cortados sin equipos al interior, puerta principal forzada por dentro.

Informe 017-2023-MTC/24.10.04: Se mantiene

Informe 356-2023-MTC/24.10: Se mantiene'),
  ('B-1056', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los cables en la barra MGB no cuentan con etiqueta de identificacion y la barra SGB no se cnuentra instalada'),
  ('H1-OC-50-2123', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros del nodo se encuentran tarrajeado y pintados segun lo que se indica en los planos de arquitectura sin embargo todos los muros tanto interna como externamente presentans descascaramiento de la pintura, para la subsanacion de la observacion se requiere el correcto pintado de los muros'),
  ('H1-OC-50-2124', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros del nodo se encuentran tarrajeado y pintados segun lo que se indica en los planos de arquitectura sin embargo todos los muros tanto interna como externamente presentan descascaramiento de la pintura, para la subsanacion de la observacion se requiere el correcto pintado de los muros'),
  ('H1-OC-50-2125', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros del nodo se encuentran tarrajeado y pintados segun lo que se indica en los planos de arquitectura sin embargo todos los muros tanto interna como externamente presentan descascaramiento de la pintura, para la subsanacion de la observacion se requiere el correcto pintado de los muros'),
  ('H1-OC-50-2126', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros del nodo se encuentran tarrajeado y pintados segun lo que se indica en los planos de arquitectura sin embargo todos los muros tanto interna como externamente presentan descascaramiento de la pintura, para la subsanacion de la observacion se requiere el correcto pintado de los muros'),
  ('H1-OC-50-2127', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo no se lograron ubicar las tuberias de drenaje'),
  ('H1-SP-50-126', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el sistema de puesta a tierra se encuentra instalado sin embargo este fue vulnerado porque no cuenta con la barra SGB y AGB instaladas y la barra MGB se encuentra incorrectamente instalada, las 3 barrass RF tanpoco tienen conexion a tierra.

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('OCI-1346', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que la tuberia metalica del parlante no cuenta con puesta a tierra'),
  ('OCI-1349', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('H3-HS-100-199', 'Luis Cuzcano (12/11/26)-(GL-02584-2026/GNP): Presentan fotos de la etiqueta en el cable de acometida al interior del gabinete pero no presentan fotos de etiquetado de los cables en la barra de tierra instalado fuera del gabinete.

18/06/2026 Alberto Llavilla GL-01264-2026/GNP: adjuntan las mismas acreditaciones presentadas en la carta anterior, la obsrvacion se mantiene

7/7/2025 Alberto Llavilla: Presentan fotos de la etiqueta en el cable de acometida al interior del gabinete pero no presentan fotos de etiquetado de los cables en la barra de tierra afuera del tablero'),
  ('B-1084', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el sextintor si se encuentra instalado pero la fecha de vencimiento no se encuentra vigente'),
  ('B-1085', '06/01/2026 Luis Cuzcano se realizo evaluacion de acreditaciones presentadas mediante carta N° GL-2424-2025/GNP.
No presentan acreditacion

20/02/2025 Anderson Vasquez Se revisó las acreditaciones del quinto grupo; en el cual se  evidencia la instalación del extintor (vigente) con su gabinete y señalítica.
Sin embago, la observación persiste; ya que  el gabinete no cuenta con conexión al SPAT.'),
  ('B-1087', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el sextintor si se encuentra instalado pero la fecha de vencimiento no se encuentra vigente'),
  ('B-1101', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los cables en las cajas de paso de tomacorrientes, reflectores y luz de emergencia no cuentan con etiquetas de identificacion'),
  ('B-1102', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que no fueron instaladas las barras SGB y MGB y los cables se encuentran cortados'),
  ('H1-OC-75-2195', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las juntas de dilatacion entre los dados se encuentran pintados, para la subsanacion de la osbervacion se requiere aplicar sikaflex en toda la junta y pressentar evidencia fotografica actualizada

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-75-2202', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el terreno al interior del nodo tiene presencia de hundimiento en distintas zonas, en los 3 pozos y en dado de la escalerilla para subir a la torre'),
  ('H1-OC-75-2203', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el terreno al interior del nodo tiene presencia de hundimiento en distintas zonas, en los 3 pozos y en dado de la escalerilla para subir a la torre

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-75-2204', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que existe vegetacion al interior del nodo

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-SP-75-190', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que no existe continuidad entre los pozos a tierra

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('OCI-1339', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que todos los elementos metalicos del nodo no cuentan con puesta a tierra, los cables se encuentran cortados y no hay barras instaladas'),
  ('OCI-1341', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que no existe cables de puesta a tierra en los pozos 1 y 2'),
  ('OCI-1344', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('A-3240', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el sensor de puerta abierta no fue instalado en el shelter'),
  ('H1-OC-50-2154', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('H1-OC-50-2175', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('H1-OC-50-2181', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logro acceder a la parte posterior del nodo porque los costados del no se encuentran cercados por los vecinos'),
  ('H1-OC-50-2182', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('H1-SF-100-67', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el sensor de puerta abierta no fue instalado en el shelter'),
  ('B-1113', '26/03/2025. Mentor Chauca: Se realiza la supervision en campo y se verifica la instalacion de cable acerado que va desde el pozo a tierra para pararrayos al tetrapuntal instalado en el mastil superior de la torre, sin embargo según los planos presentados falta tubo de PVC y sujetador en la llegada del cable acerado al tetrapuntal, por lo que el estado de OBSERVADO se mantiene'),
  ('H1-OC-75-2241', 'Anderson Vasquez(GL-02102-2026)(14/9/2026): En dicha carta adjuntan un block de notas, en el cual indican que la observación se encuentra en proceso de subsanación

Anderson Vasquez(GL-02102-2026)(14/9/2026): En dicha carta adjuntan:
* Fotografías con fecha 30/10/2025, en las cuales se aprecia la verificación de la nivelación de la losa del shelter con el uso de nivel de mano
Sin embargo adjuntan informe fotográfico constructivo del nodo EL VALOR. Asimismo, no adjuntan ensayo de calidad'),
  ('H1-OC-75-2246', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-75-2247', 'Luis Cuzcano (10/11/26)-(GL-02584-2026/GNP):
Acreditacion no corresponde a la observacion.

Luis Cuzcano (30/06/26) carta GL-01264-2026/GNP:
No presentan planos de Cimentacion de Torre, asi mismo no presentan  reporte del proceso constructivo de grouteado
Por lo expuesto la observacion se mantiene.'),
  ('H1-OC-100-1230', '25/08/2026 Jaime Albarran: Se revisa la carta GL-01880-2026/GNP y se verifica que en los planos cargados como acreditaciones no indica la medida de la base de la montante 21x21 cm


11/06/2026 Jaime Albarran: Se evalua carta GL-01264-2026/GNP y se verifica contratista adjunta planos sin embargo no muestra la media de la base de la montante. Asimismo, se requiere fotografias de la base con las medidas para validar en el plano'),
  ('H1-OC-100-1232', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-100-1245', 'Anderson Vasquez(GL-02584-2026)(10/11/2026): En dicha carta adjuntan la misma acreditación enviada anteriormente en la carta GL-01764-2026/GNP

19/01/2026. Juan Chinchay. La observación se mantiene. Nuevo diseño No está aprobado por la DIOP.

Carlos Príncipe (13/10/2025): Con Carta GL-01764-2025/GNP  del 19/08/2025,  el contratado presenta lo siguiente:
 - ADJUNTARON PLANOS DE ARQUITECTURA EN PDF,  LAMINA  - 01 A LA LAMINA - 08.
 - UN VIDEO DE 1 MIN. DE DURACION EXPLICANDO PORQUE NO CONSTRUYERON EL CANAL  DE TIERRA EXTERIOR PERIMETRAL, QUE SEGÚN PLANOS ES EN LA PARTE FRONTAL Y PARTE DE LOS LATRALES.
 - LA OBSERVACIÓN DEBERA SER SUSTENTADA A LA DIOP.'),
  ('H1-SP-100-143', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: Presentan fotos del pozo sin embargo la observacion hace referecia a que falta un splitbolt en el cable de pararrayo en la parte donde termina la proteccion del tubo de PVC (a 1.80m de altura), por lo tanto la observacion se mantiene


4/5/2026 Alberto Llavilla GL-01077-2026/GNP: Presentan fotos del pozo sin embargo la observacion hace referecia a que falta un splitbolt en el cable de pararrayo en la parte donde termina la proteccion del tubo de PVC (a 1.80m de altura), la observacion se mantiene

19/01/2026 Alberto Llavilla GL-2024-2025:  La observacion hace referecia a que falta un splitbolt en el cable de pararrayo en la parte donde termina la proteccion del tubo de PVC, la observacion se mantiene


Luis Cuzcano (11/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('H1-SP-100-144', 'Luis Cuzcano (11/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('H1-SP-100-145', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: Presentan fotos donde se evidencia que no fue instalado el tubo de proteccion de las barras RF en torre por lo tanto la observacion se mantiene

4/5/2026 Alberto Llavilla GL-01077-2026/GNP: Presentan fotos de las barras RF en la torre, pero la observacion indica que no fue instalado el tubo de pvc que protege el cable de puesta a tierra de las 3 barras RF en torre, el tubo debe proteger todo el recorrido del cable de puesta tierra hasta la ultima barra RF

19/01/2026 Alberto Llavilla GL-2024-2025: Presentan fotos de las barras RF en la torre, pero la observacion indica que no fue instalado el tubo de pvc que protege el cable de puesta a tierra de las 3 barras RF en torre, el tubo debe proteger todo el recorrido del cable de puesta tierra hasta la ultima barra RF

Luis Cuzcano (11/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('C-2803', 'Luis Cuzcano (10/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('C-2813', 'Anderson Vasquez (12/12/2025): Se realizó la visita en campo, donde se evidenció que:
 * Tubería corrugada metálica, no hace uso de prensaestopa
 * Cables de energía no se encuentran etiquetados
 
 
 Luis Cuzcano (10/09/25)
 Visita en campo:
 Se mantiene observacion.'),
  ('C-2816', 'Luis Cuzcano (10/09/25)
Visita en campo:
Se mantiene observacion.

Alberto Llavilla 20/3/2024 Presentan fotos, protocolo de continuidad y certificado de calibracion
Sin embargo se observa lo siguiente:
Se debe presentar videos de las mediciones de continuidad y aislamiento por cada circuito, en le video se debe mostrar el valor obtenido en la medicion, a que circuito se le esta haciendo la medicion, que lineas se estan uilizando en la medicion y el modelo y numero de serie del equipo utilizado para las pruebas.'),
  ('C-2826', 'Anderson Vasquez (3/6/2026)(GL-01077-2026/GNP): En dicha carta adjuntan las mismas acreditaciones de la evaluación anterior

Anderson Vasquez (6/5/2026)(GL-01077-2026/GNP): En dicha carta adjuntan fotografías con fecha  anterior a la ultima visita en campo

Luis Cuzcano (10/09/25)
Visita en campo:
Sensor de puerta abierta no se encuentra instalado 
Se mantiene observacion.

15/8/2025 Jaime Albarran: Se revisa acreditaciones y se verifica planos asbuilt de seguridad . 
Sin embargo para la validacion de la instalacion en el plano se debe presentar fotografias del equipo de seguridad instalado'),
  ('C-2842', 'Anderson Vasquez (12/12/2025): Se realizó la visita en campo, donde se evidenció que la luminaria interna del shelter, se encuentra inoperativa
 
 Luis Cuzcano (10/09/25)
  Visita en campo:
  Se mantiene observacion'),
  ('C-2865', '13/08/2026 Jaime Albarran: Se revisa carta GL-01657-2026/GNP y se verfica fotografia del año 2024 y la visita se realizo en set 2025 se requiere fotos actualizadas

Luis Cuzcano (10/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('C-2871', 'Luis Cuzcano (10/09/25)
Visita en campo:
Tomacorriente en shelter no se encuentra instalado
Se mantiene observacion,'),
  ('C-2872', 'Luis Cuzcano (10/09/25)
Visita en campo:
Tomacorriente en shelter no se encuentra instalado
Se mantiene observacion,'),
  ('C-2873', 'Luis Cuzcano (10/09/25)
Visita en campo:
Tomacorriente en shelter no se encuentra instalado
Se mantiene observacion,'),
  ('C-2886', 'Luis Cuzcano (10/09/25)
Visita en campo:
Actualizar planos respecto a barra EGB
Se mantiene observacion,'),
  ('C-2891', 'Luis Cuzcano (10/09/25)
Visita en campo:
No se pudo medir continuidad entre los pozos a tierra.
Se mantiene observacion, 

18/03/2025 ALLAVILLA - Adjuntan fotos
Sin embargo se observa lo siguiente:
No presentan fotos de la medicion de continuidad entre los pozos

6/3/2025 AVASQUEZ - Se revisó las acreditaciones de la octava entrega, donde se verificó la instalación del SPAT
Sin embargo, la observación persiste; debido a que no adjuntan acreditaciones para verificar la interconexión de pozos de puesta a tierra (Solicitado en el item 6.12)'),
  ('C-2895', 'Luis Cuzcano (10/09/25)
 Visita en campo:
Tuberias de barras MGB y SGB no se encuentran ordenadas
Se mantiene observacion,'),
  ('H1-OC-25-1460', 'Anderson Vasquez (12/12/2025): Se realizó la visita en campo, donde se evidenció que la puerta cuenta con base metálica para chapa y jalador.
 Sin embargo, en el plano asbuilt no contemplan esos detalles
 
 Luis Cuzcano (10/09/25)
 Visita en campo:
 Plano no contempla detalle de puerta.
 Se mantiene observacion.
 
 Sonia Haro GL-2800-2021 Puerta no tiene tubo central segun diseño de proyecto'),
  ('H1-OC-25-1462', 'Anderson Vasquez (12/12/2025): Se realizó la visita en campo, donde se evidenció que la puerta cuenta con bocina y picaporte.
 Sin embargo, el plano asbuilt no contempla detalle de puerta.
 
 Luis Cuzcano (10/09/25)
 Visita en campo:
 Plano no contempla detalle de puerta.
 Se mantiene observacion.
 
 Sonia Haro GL-2800-2021 Puerta no tiene tubo central segun diseño de proyecto'),
  ('H1-OC-25-1469', 'Anderson Vasquez (12/12/2025): Se realizó la visita en campo, donde se evidenció que:
 * Las escalerillas horizontales y verticales,no se encuentran aplomadas ni niveladas
 * Escalerilla horizontal, no cuenta con terminal tipo C
 * Instalación de jotas incompletas. Las jotas instaladas no cuentan con contratuercas
 
 Luis Cuzcano (10/09/25)
 Visita en campo:
 Escalerillas no se encuentra niveladas y le falta perneria.
 Se mantiene observacion, 
 
 Sonia Haro GL-2800-2021 Falta terminal en CNo muestra en fotos nivel sobre escalerilla'),
  ('H1-OC-25-1473', 'Luis Cuzcano (05/11/2026) : Se evalua carta GL-02584-2026/GNP: Contratado presenta
- Protocolo de torque
- Certificado de calibración 
Sin embargo se requiere fotografias actualizadas de la perneria, tuerca/contratuerca, linea de vida, escalera peatonal y escalerillas, para ser validados con los planos

01/06/2026 Jaime Albarran: Se evalua carta GL-01264-2026/GNP y se verifica que el contratistra presenta:
- Protocolo de torque
- Certificado de calibración 
Sin embargo se requiere fotografias actualizadas de la perneria, tuerca/contratuerca, linea de vida, escalera peatonal y rack para ser validados con los planos

Anderson Vasquez (12/12/2025): Se realizó la visita en campo, donde se evidenció que falta contratuercas en escalera peatonal y escalerillas
 
 
 Luis Cuzcano (10/09/25)
 Visita en campo:
 Escalerillas no se encuentra niveladas y le falta perneria.
 Se mantiene observacion,
 
 Sonia Haro GL-2800-2021 Mostrar plano donde se muestre el detalle de fijacion de la escalera peatonal'),
  ('H1-OC-25-1474', 'Luis Cuzcano (05/11/2026) : Se evalua carta GL-02584-2026/GNP: Contratado presenta documentos del termino de la contrucion del nodo año 2024 se requiere fotos actualizads del retoque de pintura de la torre y el informe de procedimiento de pintado

01/06/2026 Jaime Albarran: Se evalua carta GL-01264-2026/GNP y se verifica que el contratista presenta documentos del termino de la contrucion del nodo año 2024 se requiere fotos actualizads del retoque de pintura de la torre y el informe de procedimiento de pintado


Jaime Albarran 31/03/2026: Se revisa la carta GL-00472-2026/GNP y se verifica que el contratista sustento sobre el pintado de la torre el cual indica que no afectan a la estrucuralmente a la torre,  sin embargo se requiere reporte fotografico donde se evidencie el correcto acabado de pintura de la torre.
Anderson Vasquez (12/12/2025): Se realizó la visita en campo, donde se evidenció que falta retoque de pintutra en torre
 
 Luis Cuzcano (10/09/25)
 Visita en campo:
 Se mantiene observacion
 
 Sonia Haro GL-2800-2021 Se requiere adjuntar videos donde se visualice los trabajos de retoque de pintura y mediciones /Se requiere supervisión presencial'),
  ('H1-OC-25-1483', 'Anderson Vasquez (12/12/2025): Se realizó la visita en campo, donde se evidenció que
 * Falta retoque de pintura en los puntos de fijación de la rejilla
 * Murete presenta quiñes
 * Rejilla se encuentra doblada
 
 Luis Cuzcano (10/09/25)
 Visita en campo:
 Se mantiene observacion
 
 Sonia Haro GL-2800-2021 No muestra foto del nicho para medidor'),
  ('H1-SH-25-268', 'Jaime Albarran 27/11/2026: Se revisa la carta GL-02584-2026/GNP y se verifica que no se cargaron acreditaciones

Anderson Vasquez (29/4/2026)(GL-01077-2026/GNP): En dicha carta adjuntan fotografías con fecha 18/7/2024, en la cual no se verifica que el  gabinete este firmemente sujeto al piso, continua la observación.

Willian Paitan (26/03/2026) GL-00472-2026/GNP: presento una fotografia, en el cual no se verifica que el  gabinete este firmemente sujeto al piso, continua la observación.

Anderson Vasquez (12/12/2025): Se realizó la visita en campo, donde se evidenció que el shelter solo cuenta con dos pernos de anclaje instalados(Vista izquierda-frontal)
 
 Luis Cuzcano (10/09/25)
 Visita en campo:
 Faltan 2 pernos de anclaje a la losa y 1 no se puede visualizar.
 Se mantiene observacion
 
 Sonia Haro 14/12/2021 No muestra fotos de fijacion'),
  ('H1-SH-25-271', 'Jaime Albarran 27/11/2026: Se revisa la carta GL-02584-2026/GNP y se verifica que no se cargaron acreditaciones

Anderson Vasquez (29/4/2026)(GL-01077-2026/GNP): En dicha carta adjuntan fotografías con fecha 18/7/2024, la cual  no corresponde a la observación, a ello en la supervisión realizada se evidenció lo siguiente:
*Algunos cables de puesta a tierra, no estan conectados la barra interna del shelter
 * Incorrecta conexión de terminales en los cables a tierra a la llegada de la barra interna del shelter.

Willian Paitan (26/03/2026) GL-00472-2026/GNP: presento una fotografia la cual no corresponde a la observación, a ello en la supervisión realizada se evidenció lo siguiente:
*Algunos cables de puesta a tierra, no estan conectados la barra interna del shelter
 * Incorrecta conexión de terminales en los cables a tierra a la llegada de la barra interna del shelter.

Anderson Vasquez (12/12/2025): Se realizó la visita en campo, donde se evidenció que:
 * Algunos cables de puesta a tierra, no estan conectados la barra interna del shelter
 * Incorrecta conexión de terminales en los cables a tierra a la llegada de la barra interna del shelter
 
 Luis Cuzcano (10/09/25)
 Visita en campo:
 Se mantiene observacion, barra de tierra de shelter no tiene puesta a tierra.
 
 Sonia Haro 14/12/2021 No se muestra en foto la barra de Shelter'),
  ('H1-SH-25-276', 'Jaime Albarran 27/11/2026: Se revisa la carta GL-02584-2026/GNP y se verifica que no se cargaron acreditaciones

Anderson Vasquez (29/4/2026)(GL-01077-2026/GNP): En dicha carta adjuntan fotografías con fecha 18/7/2024, la cual  no corresponde a la observación señalada, a ello en la supervisión realizada se evidenció que todos los accesos para el ingreso de cables al shelter, se encuentran sellados, sin embargo, no cuenta con el sensor de puerta abierta instalado.

Willian Paitan (26/03/2026) GL-00472-2026/GNP: presento una fotografia la cual no corresponde a la observación señalada, a ello en la supervisión realizada se evidenció que todos los accesos para el ingreso de cables al shelter, se encuentran sellados, sin embargo, no cuenta con el sensor de puerta abierta instalado.

Anderson Vasquez (12/12/2025): Se realizó la visita en campo, donde se evidenció que todos los accesos para el ingreso de cables al shelter, se encuentran sellados
 Sin embargo, no cuenta con el sensor de puerta abierta instalado
 
 Luis Cuzcano (10/09/25)
 Visita en campo:
 Shelter no tiene instalado sensor de final de carrera
 Se mantiene observacion, 
 
 Sonia Haro 14/12/2021 Se muestra ingreso de cable en proceso'),
  ('C-2903', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-2914', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, gabinete presenta corrosion y hay agua en el interior, si  se ha instalado señalitica
 
 20/3/2024        Alberto Llavilla (GL-0786-2025/GNP): Adjuntan fotos del extintor vigente instalado
 Sin embargo se observa lo siguiente:
 No fue instalado el gabinete del extintor (debe contar con puesta a tierra) , tampoco fue instalado la señaletica'),
  ('C-2935', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-2936', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-2937', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-1256', 'Anderson Vasquez(GL-02584-2026)(10/11/2026): En dicha carta adjuntan la misma acreditación enviada anteriormente en la carta GL-0161-2026/GNP

26/05/2026 Alberto Llavilla GL-01077-2026/GNP: adjunan las mismas acreditaciones presentadas en la carta anterior

Anderson Vasquez (16/4/2026)(GL-00161-2026/GNP): En dicha carta adjuntan declaracion jurada de espesor de pelicula seca, firmado por el Ing Jhonatan Fernandez Rodriguez,en el cual indica que las torres del proyecto cumplieron con las especificaciones técnicas, controles de calidad y protocolos de medición de espesor de película seca (EPS) exigidos, cualquier observación posterior obedece a condiciones ambientales y al tiempo de servicio, siendo los futuros retoques parte del mantenimiento periódico programable
Sin embargo, se requiere las pruebas realizadas en campo con el equipo  para la validacion correspondiente'),
  ('H1-OC-100-1277', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-1279', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan declaracion jurada donde Gilat indica que "Que, debido al tiempo transcurrido desde la ejecución de esta documentación y a un traspapelado y/o extravío parcial de la documentación técnica generada durante la etapa de ejecución de obra, no contamos con esta documentación" sin embargo para la subsanacion de la observacion se requiere el protocolo de EPS on fotografias de las pruebas realizadas, por lo tanto se mantiene la observacion

26/05/2026 Alberto Llavilla GL-01077-2026/GNP: adjunan las mismas acreditaciones presentadas en la carta anterior


Anderson Vasquez (16/4/2026)(GL-00472-2026/GNP): En dicha carta adjuntan declaracion jurada de espesor de pelicula seca, firmado por el Ing Jhonatan Fernandez Rodriguez,en el cual indica que las torres del proyecto cumplieron con las especificaciones técnicas, controles de calidad y protocolos de medición de espesor de película seca (EPS) exigidos, cualquier observación posterior obedece a condiciones ambientales y al tiempo de servicio, siendo los futuros retoques parte del mantenimiento periódico programable
Sin embargo, se requiere las pruebas realizadas en campo con el equipo  para la validacion correspondiente

13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-1280', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan declaracion jurada donde Gilat indica que "Que, debido al tiempo transcurrido desde la ejecución de esta documentación y a un traspapelado y/o extravío parcial de la documentación técnica generada durante la etapa de ejecución de obra, no contamos con esta documentación" sin embargo para la subsanacion de la observacion se requiere el protocolo de EPS on fotografias de las pruebas realizadas, por lo tanto se mantiene la observacion

26/05/2026 Alberto Llavilla GL-01077-2026/GNP: adjunan las mismas acreditaciones presentadas en la carta anterior


Anderson Vasquez (16/4/2026)(GL-00472-2026/GNP): En dicha carta adjuntan declaracion jurada de espesor de pelicula seca, firmado por el Ing Jhonatan Fernandez Rodriguez,en el cual indica que las torres del proyecto cumplieron con las especificaciones técnicas, controles de calidad y protocolos de medición de espesor de película seca (EPS) exigidos, cualquier observación posterior obedece a condiciones ambientales y al tiempo de servicio, siendo los futuros retoques parte del mantenimiento periódico programable
Sin embargo, se requiere las pruebas realizadas en campo con el equipo  para la validacion correspondiente

13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-1290', 'Luis Cuzcano (31/07/26)-(GL/01657-2026/GNP):
Acreditacion no corresponde a la observacion.

Gustavo Roncal (05/05/2026) cartas  GL-01077-2026/GNP: De la inspeccion en gabinete se verifica acreditacion, Gilat presenta escritura publica contrato compra venta e independizacion, falta plano de la servidumbre. Continua la observacion.


13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-1294', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, gabinete presenta corrosion y hay agua en el interior, si  se ha instalado señalitica'),
  ('C-2964', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia extintor instalado pero con efcha de vencimiento no vigente

Luis Cuzcano (12/09/25)
Visita en campo:
Falta instalar extintor 
Se mantiene observacion,'),
  ('C-2971', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia alero de shelter con moho

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('C-2978', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia cable de acometida rada con cinta aislante y sin templador

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('C-2979', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia bateiras y modulos sin identifiicacion

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('C-2980', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia bateiras y modulos sin identifiicacion

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('C-2982', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que todos los cables del TG no cuentan con identificacion

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('C-2983', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que los cables del TG no cuentan con terminales

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('C-2987', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que los cables en las cajas de paso de los reflectores, tomacorrientes y luz de emergencia no cuentan con identificacion

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('C-2990', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que los empalmes debajo del tablero no cuentan con cinta vulcanizante

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('C-2991', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia luz de emergencia no operativo

Luis Cuzcano (12/09/25)
Visita en campo:
Modelo de  luz de emergenciano es el aprobado en la PTA
Se mantiene observacion,'),
  ('C-2992', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia luz de emergencia no operativo

Luis Cuzcano (12/09/25)
Visita en campo:
Modelo de  luz de emergenciano es el aprobado en la PTA
Se mantiene observacion,'),
  ('C-2997', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que tapas no cuentan con identificacion, ademas plano IE-04 idnica que son cajas de paso de concreto cuadradas y en campo se encontro de pvc

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('C-2998', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que todas las barras no coinciden con el detalle de los planos IE-03, IE.04

Luis Cuzcano (12/09/25)
 Visita en campo:
Falta etiquetado en barras.
 Se mantiene observacion,'),
  ('C-2999', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que los cables en las cajas de paso de los reflectores, tomacorrientes y luz de emergencia no cuentan con identificacion'),
  ('C-3000', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que los cables en las barras no tiene identificacion

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion, falta etiquetado'),
  ('C-3001', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia mastil de acometida sin puesta a tierra

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('C-3002', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que los cables en las barras no tiene identificacion

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('C-3003', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia acometida está fijado al mástil con cinta aislante

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('C-3004', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia medidor no cuenta con rejilla

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('H1-OC-75-2283', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencio concertina con oxido
Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('H1-OC-75-2285', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencio que no se instalo tirador interno en porton de ingreso

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('H1-OC-75-2287', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencio candados no instalados

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('H1-OC-75-2293', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan declaracion jurada donde indican que "no afectan estructuralmente a la torre debido a que la protección principal está garantizada por el  galvanizado en caliente, el cual continúa cumpliendo su función anticorrosiva" sin embargo para la subsanacion de la observacion se requiere evidencia fotografica actualizada de la torre con la pintura en buen estado

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencio que falta retoques de pintura de torre 

Jaime Albarran 31/03/2026: Se revisa la carta GL-00472-2026/GNP y se verifica que el contratista sustento sobre el pintado de la torre el cual indica que no afectan a la estrucuralmente a la torre,  sin embargo se requiere reporte fotografico donde se evidencie el correcto acabado de pintura de la torre.

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('H1-OC-75-2294', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan planos de cimentacion de torre sin embargo para subsanar la observacion se requieren los planos completos de estructuras metalicas de torre IM-01 al IM-10, por lo tanto se mantiene la observacion


Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: no presentan planos de torre

22/06/2026 Alberto Llavilla GL-01264-2026/GNP: presentan planos de cimientos de torre y de instalaciones electricas, sin embargo se requiere el planos de estructuras de torre de 30m

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('H1-OC-75-2303', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencio que falta rejilla y candado, falta sujeción de tubo con mastil y sujecion de cable de acometida

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('H1-OC-75-2306', 'Luis Cuzcano (10/11/26)-(GL-02584-2026/GNP):
presenta, plano de cimentacion, estudio de mecanica de suelos EMS y memoria de cálculo de la cimentacion de la torre.
Sin embargo dichos documentos presentan  incongruencia en las medidas de la cimentacion de la torre, en la memoria de calculo dice 3.80x3.80m y en el plano dice 3.90x3.90m., en la EMS dice 4.20x4.20m. Continua la observacion

Gustavo Roncal (15/04/2026) cartas  GL-00472-2026/GNP: De la inspeccion en gabinete, se verifica acreditacion, Gilat presenta, plano de cimentacion, estudio de mecanica de suelos EMS y memoria de cálculo de la cimentacion de la torre que no esta firmado por un ingeniero especialista, se ha encontrado  incongruencia en las medidas de la cimentacion de la torre, en la memoria de calculo dice 3.80x3.80m y en el plano dice 3.90x3.90m., en la EMS dice 4.20x4.20m. Continua la observacion.'),
  ('H1-OC-75-2308', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que dren frances no fue construido al rededor del nodo para evitar el empozamiento de agua'),
  ('H1-SP-75-195', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que falta jumpers en escalerillas'),
  ('OCI-0727', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia todo la aprte exterior del nodo con vegetacion

Luis Cuzcano (12/09/25)
Visita en campo:
Se mantiene observacion'),
  ('OCI-0728', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que no se aprecia la tuberia de proteccion del cable de pararrayo que se encuentra bajo tierra.

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('OCI-0731', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que pernos de anclaje se encuentra próximo a la estructura metálica, dificultando mantenimientos con ajuste de torquímetro.

Luis Cuzcano (12/09/25)
Visita en campo:
Se mantiene observacion

04/04/2025 Leslie Soto: Mediante el Informe N° I000157-2025-MTC/24-DIOP-CING, la DIOP presenta los resultados de la evaluación a la Carta GL-00688-2025/GNP, indicando lo siguiente: "El Contratado presentó en su informe que la observación será corregida en la etapa de operación. En ese sentido, se brinda opinión favorable al sustento con respecto al perno en el pedestal de la torre, ya que no presenta un riesgo estructural porque ha sido ejecutado según lo aprobado en su Propuesta inicial. (..)"
Por lo tanto queda pendiente la subsanación de la observación en la etapa de operación.

25/03/2025 Luis Cuzcano: Contratado presento como acreditacion fotografias fechadas al 16/03/2025  se verifica :
* Instalacion de pernos completos mas de 3 hilos libres.
* Instalacion de arandelas de presión en pernos de soporte de placas de torre.
Sin embargo falta sustento técnico referente a la observacion que indica "perno de anclaje se encuentra próximo a la estructura metálica dificultando mantenimientos con ajuste de torquimetro".
Por lo cual la observacion se mantiene.'),
  ('C-3017', '19/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
OBS se mantiene

Jheferson Galoc 29/03/2025 a traves de la medición remota se evidencio que la temperatura de shelter se encuentra dentro de los rangos permitidos, sin embargo, la observación corresponde  a que a pesar de estar con rangos dentro de lo aceptado, el equipo de manera local presenta alarma de alta temperatura, por lo cual se requiere corregir el parametro de alarma

18/03/2025 ALLAVILLA - Adjuntan foto de la temperatura en el rectificador
Sin embargo se obsesrva lo siguiente:
Se mantiente la obseracion mencionada lineas abajo, se sigue mostrando una alarma de "HT ALARM" cuando la temperatura es de 21.5 °C.
No presentan evidencias de la temperatura desde el gestor en el NOC

13/2/2025 AVASQUEZ - Se revisó las acreditaciones del cuarto grupo; en el cual se  evidencia en el display del A.A. la alarma hight temperature, cuando se tiene una lectura de 23.2°C. Sin embargo, esta alarma deberia darse fuera del rango de 10°C-26°C'),
  ('C-3052', '17/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
Luminaria exterior de Shelter averiada.

Anderson Vasquez (14/12/2025): Se realizó la visita en campo, donde se evidenció que el equipo de luminaria externa del shelter, no cuenta con tubo fluoresecente'),
  ('C-3057', '17/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
Se realizó la visita en campo, donde se evidenció que:
 * El cable de acometida y su tubería no está sujetado al mástil con abrazaderas metálicas
 * El mástil, no cuenta con conexión al SPAT
 * Cuello de ganso, no se encuentra sellado.

Anderson Vasquez (14/12/2025): Se realizó la visita en campo, donde se evidenció que:
 * El cable de acometida y su tubería no está sujetado al mástil con abrazaderas metálicas
 * El mástil, no cuenta con conexión al SPAT
 * Cuello de ganso, no se encuentra sellado'),
  ('H1-OC-100-1309', '17/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU:
Solo se visualiza una tuberia de drenaje en lado isquierdo del nodo., plano de planta debe estar dibujado.'),
  ('H1-OC-100-1325', '11/12/2026 Luis Cuzcano GL-02584-2026/GNP: Presentan el mismo sustento enviado en carta GL-0472-2026/GNP.. Asimismo en reciente visita al nodo el 17/11/26 se realizaron mediciones de EPS en estructuras diagonales, arrojaron valores menores a 8mils.
OBS se mantiene.

17/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
Se realizo pruebas de EPS estructuras diagonales arrojan valores menores a 8mils

Jaime Albarran 31/03/2026: Se revisa la carta GL-00472-2026/GNP y se verifica que el contratista sustento sobre el pintado de la torre el cual indica que no afectan a la estrucuralmente a la torre,  sin embargo se requiere reporte fotografico donde se evidencie el correcto acabado de pintura de la torre.'),
  ('H1-OC-100-1338', '17/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
Se mantiene obs.'),
  ('H1-OC-100-1339', '17/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
Tuberias de puesta a tierra de concertina estan embebidas en columna, no se puede vizualisar la integridad de las tuberias.

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-100-1340', '17/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
Obra esta terminada, es necesario informe tecnico para la subsanacion.

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-SP-100-148', '17/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
OBS se mantiene.

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H3-HS-100-75', 'Luis Cuzcano (11/11/26)-(GL-02584-2026/GNP):
Presentan fotos al interior del gabinete pero no presentan fotos de conector blindado de los cables sftp

18/06/2026 Alberto Llavilla GL-01264-2026/GNP: adjuntan las mismas acreditaciones presentadas en la carta anterior, la obsrvacion se mantiene

7/7/2025 Alberto Llavilla: Presentan fotos al interior del gabinete pero no presentan fotos de conector blindado de los cables sftp'),
  ('A-3279', '28/09/2026 Alberto Llavilla 0049-2026-MTC/24.10-CSM: durante la supervision en campo se evidencio que nodo no cuenta con barras MGB y SGB'),
  ('A-3282', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan una foto de una barra con fecha de junio del 2024 sin embargo durante la ultima supervision en setiembre del 2026 se evidencio que los cables de las barras MGB y SGB no se encuentra instalados por robo en el nodo, para la subsanacion de la observacion se requiere fotos actuales donde se aprecie los cobles instalados en las barras con sus etiquetas por lo tanto la observacion se mantiene

28/09/2026 Alberto Llavilla 0049-2026-MTC/24.10-CSM: durante la supervision en campo se evidencio cables de puesta a tierra cortados barras MGB y SGB 

26/06/2026 Alberto Llavilla GL-01264-2026/GNP: adjuntan las mismas acreditaciones presentadas en la carta anterior, la observacion se mantien.

08/01/2026 Luis Cuzcano se realizo evaluacion de acreditaciones presentadas mediante carta N° GL-2424-2025/GNP.
Presentan fotografia de una sola barra, es necesario de todas las barras + Planos As Built de Instalaciones Electricas para validar.
Por lo expuesto la observacion se mantiene.'),
  ('A-3284', '28/09/2026 Alberto Llavilla 0049-2026-MTC/24.10-CSM: durante la supervision en campo se evidencio cables de puesta a tierra de diferente elementos metalicos cortados.'),
  ('A-3285', '28/09/2026 Alberto Llavilla 0049-2026-MTC/24.10-CSM: durante la supervision en campo se evidencio cables de puesta a tierra cortados barras MGB y SGB'),
  ('H1-OC-50-2206', '28/09/2026 Alberto Llavilla 0049-2026-MTC/24.10-CSM: durante la supervision en campo se evidencio que el area interna del nodo es irregular, el terreno se esta asentando.'),
  ('H1-OC-50-2212', '28/09/2026 Alberto Llavilla 0049-2026-MTC/24.10-CSM: durante la supervision en campo se evidencio que escalerillas no tienen arriostre, tampoco tienen terminal C, tal como se indica en el plano E-07

Anderson Vasquez(GL-02102-2026)(8/9/2026): En dicha carta adjuntan fotografías con fecha 26/11/2025, en las cuales se aprecia la losa del shelter,  los dados de la escalerilla peatonal y rack.
Sin embargo, la observación se mantiene, debido a que:
* No adjuntan fotografías panorámicas de la escalerilla rack para verificar la instalación conforme al plano asbuilt
* No adjuntan fotografías del terminal tipo C, en la escalerilla'),
  ('C-3096', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 07/07/2026: no se logro subir a torre para verificar

Luis Cuzcano (10/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('C-3139', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencio barras no instaladas

Luis Cuzcano (10/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('C-3142', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 05/07/2026:  se evidencia que barras no se encuentran instaladas

Luis Cuzcano (10/09/25)
 Visita en campo:
Etiquetado incorrecto y se requiere presintos tipo banderilla
Se mantiene observacion,'),
  ('H1-OC-75-2322', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan declaracion jurado donde indican que "Estos efectos principalmente son de carácter estético, asociados a las condiciones climáticas de la región del Amazonas, sin que ello comprometa la integridad estructural ni la funcionalidad de los elementos estructurales", sin embargo para la subsanacion de la observacion se requieren fotografias del correcto pintado de los muros del nodo por lo tanto se mantiene la observacion

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 07/07/2026:  se evidencia que muros tienen presencia de embolsamiento y descascaramiento de pintura

Luis Cuzcano (13-04-2026), Mediante carta N° GL-0161-2026/GNP.
Presentan sustento técnico, en el cual, indican que la presencia de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.


Anderson Vasquez (14/12/2025): Se realizó la visita en campo, donde se evidenció que falta uniformizar pintura en los muros
 
 Luis Cuzcano (10/09/25)
  Visita en campo:
  Se mantiene observacion'),
  ('H1-OC-75-2323', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan declaracion jurado donde indican que "Estos efectos principalmente son de carácter estético, asociados a las condiciones climáticas de la región del Amazonas, sin que ello comprometa la integridad estructural ni la funcionalidad de los elementos estructurales", sin embargo para la subsanacion de la observacion se requieren fotografias del correcto pintado de los muros del nodo por lo tanto se mantiene la observacion

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 07/07/2026:  se evidencia que muros tienen presencia de embolsamiento y descascaramiento de pintura

Luis Cuzcano (13-04-2026), Mediante carta N° GL-0161-2026/GNP.
Presentan sustento técnico, en el cual, indican que la presencia de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.

Anderson Vasquez (14/12/2025): Se realizó la visita en campo, donde se evidenció que las columnas, vigas y sobrecimientos presentan eflorescencia y desprendimiento de pintura
 
 Luis Cuzcano (10/09/25)
  Visita en campo:
  Se mantiene observacion'),
  ('H1-OC-75-2324', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 07/07/2026: se evidencia que partes de la puerta falta pintado

Luis Cuzcano (10/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('H1-OC-75-2334', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 07/07/2026:  no presentan plano de implementacion de torre

11/06/2026 Jaime Albarran: Se evalua carta GL-01264-2026/GNP y se verifica contratista adjunta planos sin embargo para la verficacion de las estructuras metalicas se requiere fotografias de la torre segun lo solicitado en el medio de probatorio'),
  ('H1-SH-75-151', 'Jaime Albarran 27/11/2026: Se revisa la carta GL-02584-2026/GNP y se verifica que no se cargaron acreditaciones

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que pestillo de chapa del shelter no funciona correctamente, se traba

4/5/2026 Alberto Llavilla GL-01077-2026/GNP: presentan las mismas evidencias de la carta anterior. La observacion se mantiene

17/4/2026 Alberto Llavilla GL-00472-2026/GNP:presentan fotos del shelter pero para la subsanacion de la observacion se debe presentar un video donde se evidencie que la puerta del shelter cierra y abre correctamente.

Anderson Vasquez (14/12/2025): Se realizó la visita en campo, donde se evidenció que la puerta del shelter, no se puede cerrar'),
  ('H1-SP-75-197', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 07/07/2026: se evidencia que falta instalar tubo de proteccional cable de puesgta a tierra de barras RF en torre

Luis Cuzcano (10/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('OCI-0599', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencio que las paredes pintadas en buen estado pero tambien se evidencio tubos conduit sin puesta a tierra

Luis Cuzcano (10/09/25)
Visita en campo:
Se mantiene observacion

Informe 027-2023-MTC/24.10.04:'),
  ('OCI-0601', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 07/07/2026:  se evidencia que al rededor del nodo no exixte un dren pluvial para evitar la acumulacion de agua

04/04/2025 Leslie Soto: Mediante el Informe N° I000157-2025-MTC/24-DIOP-CING, la DIOP presenta los resultados de la evaluación a la Carta GL-00675-2025/GNP, indicando lo siguiente: "El Contratado presentó en su informe que la observación del drenaje pluvial alrededor del nodo no aplica. En ese sentido, se brinda opinión favorable al sustento con respecto al drenaje pluvial ya que según su Estudio de Mecánica de Suelos, el nodo no presenta niveles de agua que pueda afectar la estructura ni la funcionalidad de la misma.(...)"

Por lo tanto queda pendiente la subsanación de la observación en campo de acuerdo a los Planos As Builts presentados. 

Informe 027-2023-MTC/24.10.04'),
  ('C-3195', '29/09/2026 Alberto Llavilla 0049-2026-MTC/24.10-CSM: durante la supervision en campo se evidencio que barras SGB y MGB no se encuentran instaladas

Luis Cuzcano (13/09/25)
 Visita en campo:
Barras equipotenciales en patio, fueron hurtados
Se mantiene observacion,'),
  ('C-3196', '29/09/2026 Alberto Llavilla 0049-2026-MTC/24.10-CSM: durante la supervision en campo se evidencio que barras SGB y MGB no se encuentran instaladas

Luis Cuzcano (13/09/25)
 Visita en campo:
Barras equipotenciales en patio, fueron hurtados
Se mantiene observacion,'),
  ('H1-OC-75-2383', '29/09/2026 Alberto Llavilla 0049-2026-MTC/24.10-CSM: durante la supervision en campo se evidencio que soportes de escalerillas se encuentran embebidos en dados, actualizar planos E-07

Luis Cuzcano (13/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('H1-SP-75-208', '29/09/2026 Alberto Llavilla 0049-2026-MTC/24.10-CSM: durante la supervision en campo se evidencio cable de puesta a tierra de barras RF no instalado, cuando se instale el cable se debe colocar tubo de proteccion

Luis Cuzcano (13/09/25)
 Visita en campo:
No cuenta con tuberia y cable de puesta a tierra hurtado.
 Se mantiene observacion,'),
  ('C-3252', '16/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU: 
Barras equipotenciales en patio hurtadas

Luis Cuzcano (14/09/25)
 Visita en campo:
Barras equipotenciales en patio hurtadas
Se mantiene observacion'),
  ('C-3253', '16/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU: 
Barras equipotenciales en patio hurtadas

Luis Cuzcano (14/09/25)
 Visita en campo:
Barras equipotenciales en patio hurtadas
Se mantiene observacion'),
  ('H1-OC-100-1380', '14/12/2026 Luis Cuzcano N° GL-02584-2026/GNP: Presentan  informe tecnico de sustento de aplicacion de 3 capas de pintura de la puerta, Gilat debe envia sustento probatorio area de acumulacion de agua en puerta. Continua la observacion. 

16/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU:  Se realizó la visita en campo, donde se evidenció que área fija de puerta tiene espacio con respecto a puerta, este espacio no tiene caída
Gilat debe envia sustento probatorio area de acumulacion de agua en puerta. Continua la observacion.

Gustavo Roncal (16/04/2026) cartas  GL-00161-2026/GNP: De la inspeccion en gabinete, se verifica acreditacion, Gilat presenta  informe tecnico de sustento de aplicacion de 3 capas de pintura de la puerta, Gilat debe envia sustento probatorio area de acumulacion de agua en puerta. Continua la observacion.

Anderson Vasquez (15/12/2025): Se realizó la visita en campo, donde se evidenció que área fija de puerta tiene espacio con respecto a puerta, este espacio no tiene caída
 
 Luis Cuzcano (14/09/25)
 Visita en campo:
 Se mantiene observacion.
 
 Alberto Llavilla 15/8/2025 Requiere analisis de especialista civil'),
  ('H1-SP-100-155', '12/12/2026 Luis Cuzcano GL-02584-2026/GNP: Presentan evidencia fechada 13/01/2025 de subsanacion. Sin embargo en reciente visita al nodo el 16/11/2026  se evidenció que cables a tierra a la llegada de las borneras RF, han sido hurtadas.

16/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU:
 Se realizó la visita en campo, donde se evidenció que cables a tierra a la llegada de las borneras RF, han sido hurtadas

4/5/2026 Alberto Llavilla GL-01077-2026/GNP: presentan video donde se aprecia que la torre no cuenta con cable de puesta a tierra de las barras y tampoco cuenta con barras

Anderson Vasquez (15/12/2025): Se realizó la visita en campo, donde se evidenció que cables a tierra a la llegada de las borneras RF, han sido hurtadas
 
 Luis Cuzcano (14/09/25)
 Visita en campo:
 Se mantiene observacion, no tiene puesta a tierra'),
  ('B-1138', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el extintor no fue instalado, tampoco la señaletica y el gabinete, recordar que el gabinete debe terner conexion a tierra'),
  ('B-1148', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logro visualizar los empalmes en la caja de paso debajo del tablero, se debe corregir las conexiones considerando que el TG  no tiene ITMs y los cables estan desordenados y coenctadoss directamente a la red principal'),
  ('B-1154', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los cables en las cajas de paso de los reflectores no se encuentran conectados, ya que los reflectores no se enceuntran instalados, para validar la observacion se requeire la instalacion de reflectores y etiquetados de los cables'),
  ('B-1155', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las barras MGB y SGB nose enceuntran instaladas y los cables fueron cortados al igual que en la barra AGB y la barra rack al interior del shelter'),
  ('B-1156', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio no se logro revisar las conexiones en los tomacorrientes e interruptores porque reflectores no se encuentran instalados, adema el TG no tiene los ITMs instalados y las conexiones de los circuitos fueron coenctados directamente a la red principal'),
  ('H1-OC-75-2419', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los acabados de la juntas de los dados y losa de ingreso se encuentra en mal estado'),
  ('H1-OC-75-2420', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que no hay quiñes en los muros pero la pintura se esta desprendiendo, se requiere pintado de todos los muros

19/8/2026 Jaime Albarran: Se revisa la carta GL-01657-2026/GNP y se verifica acreditaciones presentadas tienen fecha 21/01/2023 sin embargo la supervision se realizo el 12/3/2023 se requiere fotos del levantamiento de observacion actualizada'),
  ('H1-OC-75-2425', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que la cerradura electrica se encuentra instalada pero no funciona'),
  ('H1-OC-75-2427', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el nodo esta cuvierto de pasto por lo que no se puede verificar la pendiente hacia las tuberias de drenaje'),
  ('H1-SP-75-209', '22/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo no se realizaron pruebas de continuidad a los pozos a tierra

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('B-1196', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció que los cables a tierra de los pozos, han sido hurtados'),
  ('B-1197', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció que los cables a tierra ubicados al interior de las cajas de pase no se encuentran etiquetadas'),
  ('B-1198', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció que los cables a tierra y las barras borneras han sido hurtadas'),
  ('B-1199', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció que falta ordenamiento y etiquetado de cables en la parte posterior del powercore'),
  ('B-1201', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció que los cables a tierra en el PT-01 y PT-02, fueron hurtados'),
  ('H1-OC-50-2235', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció que el tarrajeo de los sobrecimientos (vista exterior) presentan desprendimiento'),
  ('H1-OC-50-2236', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció que el tarrajeo del sobrecimiento (Vista interior) presenta desprendimiento y mal acabado 
 * Tarrajeo de las columnas (vista interior) presenta mal acabado y daños en su estructura'),
  ('H1-OC-50-2237', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció efloresencia en los muros de ladrillo
 
 19/01/2026 Luis Cuzcano, Mediante carta N° GL-02424-2025/GNP
 Presentan sustento técnico, en el cual, indican que la presencia de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
 Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.'),
  ('H1-OC-50-2238', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció efloresencia en columnas, vigas y sobrecimientos
 
 19/01/2026 Luis Cuzcano, Mediante carta N° GL-02424-2025/GNP
 Presentan sustento técnico, en el cual, indican que la presencia de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
 Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.'),
  ('H1-OC-50-2239', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció que solo un alambre (superior) se encuentra amarrado en su recorrido por la concertina
 
 Anderson Vasquez(GL-02102-2026)(9/9/2026): En dicha carta adjuntan block de notas, en el cual indican que la observación se encuentra en proceso de subsanación'),
  ('H1-OC-50-2241', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció que existe espacio libre considerable entre la losa de concreto de ingreso y la puerta
 
 01/09/2026 Alberto Llavilla GL-02102-2026/GNP: no presentan acreditaciones'),
  ('H1-OC-50-2242', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció que la puerta no cuenta con tirador interno
 
 01/09/2026 Alberto Llavilla GL-02102-2026/GNP: no presentan acreditaciones'),
  ('H1-OC-50-2244', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció que la puerta principal requiere retoque de pintura
 
 01/09/2026 Alberto Llavilla GL-02102-2026/GNP: no presentan acreditaciones'),
  ('H1-OC-50-2246', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció que existe asentamiento de terreno en los contornos de los pozos a tierra'),
  ('H1-OC-50-2247', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció que existe asentamiento de terreno en los contornos de los pozos a tierra'),
  ('H1-OC-50-2248', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció que desprendimiento de tarrajeo en la losa de de concreto de ingreso 
 
 Anderson Vasquez(GL-02102-2026)(9/9/2026): En dicha carta adjuntan block de notas, en el cual indican que la observación se encuentra en proceso de subsanación'),
  ('H1-OC-50-2249', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció que: 
 * El dado de concreto para la escalera peatonal, no cuenta con buen acabado
 * Deterioro severo en los dados de concreto para los soportes de la escalerilla rack
 
 Anderson Vasquez(GL-02102-2026)(9/9/2026): En dicha carta adjuntan block de notas, en el cual indican que la observación se encuentra en proceso de subsanación'),
  ('H1-OC-50-2251', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció que: 
 * El dado de concreto para la escalera peatonal, no cuenta con buen acabado
 * Deterioro severo en los dados de concreto para los soportes de la escalerilla rack
 
 Anderson Vasquez(GL-02102-2026)(9/9/2026): En dicha carta adjuntan block de notas, en el cual indican que la observación se encuentra en proceso de subsanación'),
  ('H1-OC-50-2252', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció que: 
 * El dado de concreto para la escalera peatonal, no cuenta con buen acabado
 * Deterioro severo en los dados de concreto para los soportes de la escalerilla rack'),
  ('H1-OC-50-2253', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció que falta contratuercas en el soporte de escalerilla rack y existe presencia de óxido'),
  ('H1-OC-50-2259', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció que los pernos no cuentan con 3 hilos libres y no cuentan con contratuerca'),
  ('H1-OC-50-2262', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció que: 
 * El dado de concreto para la escalera peatonal, no cuenta con buen acabado
 * Deterioro severo en los dados de concreto para los soportes de la escalerilla rack'),
  ('H1-OC-50-2275', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció que los pernos de anclaje de la cámra exterior a la plancha metálica son de 1/4", conforme a lo indicado en la lámina E-10
 Sin embargo, no cuenta con contratuercas'),
  ('H1-SH-50-89', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció que no existe la barra observada (hurto). Falta conexión al SPAT del shelter'),
  ('H1-SH-50-90', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció que la observación se mantiene'),
  ('H1-SH-50-92', 'Anderson Vasquez (0050-2026-MTC/24.10-CSM)(26/9/2026): Se realizó la visita en campo, donde se evidenció que el chasis del equipo de A.A.se encuentra conectado a una barra interna del shelter
 Sin embargo, el chasis del shelter, no se encuentra conectado a la barra SGB (Hurto)'),
  ('H3-HS-100-125', '24/03/2025 Eduardo: Se reduce la criticidad, ya que los equipos robados han sido reinstalados, excepto las baterías. El contratado adjunta el correo de despacho y el cronograma de instalación de las baterías.
Luis Cuzcano 14/03/2025 se avaluó acreditaciones fechados el 26/02/2025 en fotografias de visualiza instalacion de:
* Antena suscriptora Radwin.
* Pararrayos tipo Franklin tetrapuntal.
* Access Point Alcatel-Lucent.
* UPS Kaise 1.8KVA.
* Router Mikrotik.
* Poe.
Sin embargo no están instalados las baterias externas del UPS.
Por lo que la observacion se mantiene.'),
  ('H3-HS-100-134', 'Luis Cuzcano (12/11/26)-(GL-02584-2026/GNP):
Presentan fotografias fechadas 26/02/2025 de la navegacion en internet pero no presentan fotos de las pruebas de speedtest

7/7/2025 Alberto Llavilla: Presentan fotos de la navegacion en internet pero no presentan fotos de las pruebas de speedtest'),
  ('A-3324', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Anderson Vasquez (11/9/2025) 0029-2025-MTC/24.10-CSM: Se realizó la visita en campo. Donde se evidenció que el cable de acometida no cuenta con tubería de PVC y el mastíl no cuenta con conexión al SPAT'),
  ('A-3326', 'Anderson Vasquez (11/9/2025): Se realizó la visita en campo. Donde se evidenció que el equipo de luz de emergencia no se encuentra instalado'),
  ('A-3327', 'Anderson Vasquez (11/9/2025): Se realizó la visita en campo. Donde se evidenció que el equipo de luz de emergencia no se encuentra instalado'),
  ('A-3329', 'Anderson Vasquez (11/9/2025): Se realizó la visita en campo. Donde se evidenció que el equipo de luz de emergencia no se encuentra instalado'),
  ('A-3334', 'Anderson Vasquez (11/9/2025): Se realizó la visita en campo. Donde se evidenció que las barras borneras equipotenciales han sido hurtadas'),
  ('A-3335', 'Anderson Vasquez (11/9/2025): Se realizó la visita en campo. Donde se evidenció que el ITM del medidor es de 16A'),
  ('A-3340', 'Anderson Vasquez (1/4/2026)(GL-00472-2026/GNP): En dicha carta adjuntan fotografías de la instalación de los equipos de seguridad.
Sin embargo, no adjuntan fotografías respecto a la instalación del extintor de incendios

Anderson Vasquez (11/9/2025): Se realizó la visita en campo. Donde se evidenció que el extintor se encuentra ubicado según se indica en el plano asbuil, cuenta con señaletica y su gabinete se encuentra conectado al SPAT.
 Sin embargo, se observa que el extintor de incendios no se encuentra vigente
 
 Anderson Vasquez (19/08/2025): Se revisó las acreditaciones adjuntas en el BLOCK 06, en la cual presentan fotografías con fecha 16/05/2024. En las cuales se observa que el extintor de incendios, cuenta con señalética y su gabinete se encuentra conectado al SPAT.
 Sin embargo, no adjuntan fotografías para verificar la vigencia del extintor de incendios y la medida de la altura del gabinete'),
  ('H1-OC-75-2461', 'Anderson Vasquez (11/9/2025): Se realizó la visita en campo. Donde se evidenció quefalta instalar el terminal "C" en la escalerilla horizontal'),
  ('H1-OC-75-2462', '22/06/2026 Alberto Llavilla GL-01264-2026/GNP: presentan planos de la torre pero no presentan planos de cimentacion de torre y fotos de las dimensiones de los pedestales a corde a planos'),
  ('H1-OC-75-2463', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Anderson Vasquez (11/9/2025): Se realizó la visita en campo. Donde se evidenció que la pintura de la torre presenta desprendimientos y daños'),
  ('H1-OC-75-2464', '22/06/2026 Alberto Llavilla GL-01264-2026/GNP: presentan planos de la torre y de instalaciones electricas pero en los planos presentados no se muestra  las dimensiones de la losa soporte de la escalerilla peatonal tampoco presentan fotos de las dimensiones de la losa soporte de la escalerilla peatonal'),
  ('H1-SP-75-210', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan video y fotos de continuidad con fecha 23/08/2025 del pararrayo hacia el pozo, sin embargo durante la supervision en campo del 11/09/2026 se evidencio la inexistencia de cables a tierra en los pozos por lo tanto, para la subsanacion de la observacion se requiere lo siguiente:
➜Instalar cables en el sistema de puesta a tierra y realizar la medicion de continuidad entre todos los pozos del nodo
➜Los videos y fotos de las pruebas de continuidad a presentar debe ser con fecha actual

4/5/2026 Alberto Llavilla GL-01077-2026/GNP: presentan video de continuidad con fecha 23/08/2025 del pararrayo hacia el pozo, sin embargo durante la supervision en campo del 11/09/2026 se evidencio la inexistencia de cables a tierra en los pozos por lo tanto, se requiere:
➜La medicion de continuidad tambien se debe realizar entre todos los pozos del nodo
➜Los videos de continuidad a presentar debe ser con fecha actual

9/4/2026 Alberto Llavilla GL-00472-2026/GNP: presentan video de continuidad con fecha 23/08/2025 del pararrayo hacia el pozo, sin embargo durante la supervision en campo del 11/09/2026 se evidencio la inexistencia de cables a tierra en los pozos por lo tanto, se requiere:
➜La medicion de continuidad tambien se debe realizar entre todos los pozos del nodo
➜Los videos de continuidad a presentar debe ser con fecha actual

19/01/2026 Alberto Llavilla GL-2024-2025: Presentan fotos del mes de agosto pero en setiembre se realizo la supervision donde se evidencio la falta de cables por hurto, presentar fotos actualizadas.

23/10/2025 Alberto Llavilla GL-2035-2025/GNP: Presentan fotos del mes de agosto pero en setiembre se realizo la supervision donde se evidencio la falta de cables por hurto, presentar fotos actualizadas.

Anderson Vasquez (11/9/2025) 0029-2025-MTC/24.10-CSM: Se realizó la visita en campo. Donde se evidenció quelos cables a tierra en los pozos a tierra, fueron hurtados'),
  ('H3-HS-100-430', 'Anderson Vasquez(GL-02584-2026)(12/11/2026): En dicha carta adjuntan las mismas fotografías enviadas en la carta anterior

7/7/2025 Alberto Llavilla: Presentan fotos sueltas.
La observacion continua y se requiere que se ordene las fotos por los 4 puntos y el punto central, y el croquis de la plaza donde se realizo las mediciones, segun lo requerido en el protocolo'),
  ('B-1210', '23/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio queel cable de pararrayos no cuenta con tubo de proteccion

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que el cable acerado no se encuentra protegido'),
  ('B-1211', '23/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logro acceder al router para verificar la configuracion de los enlaces PTP

Jheferson Galoc 27/03/2025: mediante las acreditaciones remitidas se evidencia que los niveles de los enlaces PTP, son los sigueintes:
 -AM-0233 - AM-0216 (DL RSS -65 dBm UL RSS -54 dBm) con un Trouput peak de ( DL 103 Mbps UL 107 Mbps)
 -AM-0233 - AM-0273 (DL RSS -67 dBm UL RSS -58 dBm) con un Trouput peak de ( DL 89 Mbps UL 107 Mbps)
 -AM-0233 - AM-0274 (DL RSS -43.9 dBm UL RSS -42.7 dBm)'),
  ('B-1216', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

23/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el extintor no fue instalado

Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que no se encuentra extintor instalado
 
 4/5/2026 Alberto Llavilla GL-01077-2026/GNP: presentan fotos del extintor instalado con fecha 12/2/2025 pero durante la supervision en campo el 11/12/2025 no se encontro el extintor. Presentar fotos actuales del extintor instalado con gabinete, señaletica y conexion a tierra del gabinete.
 
 11/12/2025 Alberto Llavilla (Supervision Campo): Se evidencio que el extintor no fue instalado'),
  ('B-1220', '23/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la parte interna de la puerta del shelter presenta perforaciones, y el marco presenta desprendimiento de pintura

Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que falta aplicar pintura en las planchas del shelter'),
  ('H1-OC-75-2485', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('H1-OC-75-2486', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('H1-OC-75-2487', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('H1-OC-75-2488', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('H1-OC-75-2489', '23/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los epdestales de la torre tienen presencia de hongos'),
  ('H1-OC-75-2490', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('H1-OC-75-2492', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('H1-OC-75-2494', '23/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el nodo tiene exceso de vegetacion interior por lo tanto primero se requiere la limpieza total para luego realizar la medicion de espesor del ripio

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que:
 * El nivel de ripio no es uniforme 
 * El contorno del PT-3, presenta hundimiento'),
  ('H1-OC-75-2496', '23/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que no fue instalado el terminal C segun se indica en planos de estructuras E-11A

Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que falta instalar el terminal tipo C'),
  ('H1-OC-75-2499', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

23/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las dimensiones de los pedestales se encuentran acorde a planos

Jaime Albarran: 31/3/2026: Se revisa la carta GL-00472-2026/GNP y se verifica las siguientes acreditaciones:
 - Sustento sobre desplante, dimenciones y acero
 Sin embargo mencionado sustento no presenta el detalle de la implementacion, solo indica que fue de acuerdo a planos'),
  ('H1-OC-75-2501', '23/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no presentan planos de estructuras metalicas de la torre

11/06/2026 Jaime Albarran: Se evalua carta GL-01264-2026/GNP y se verifica contratista adjunta planos sin embargo para la verficacion de las estructuras metalicas se requiere fotografias de la torre segun lo solicitado en el medio de probatorio'),
  ('H1-OC-75-2502', '23/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la torre requiere retoques de pintura en zonas donde presenta golpes y quiñes

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que falta retoque de pintura en torre'),
  ('H1-OC-75-2503', '23/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no presentan planos de estructuras metalicas de la torre

22/06/2026 Alberto Llavilla GL-01264-2026/GNP: presentan planos de la torre y de instalaciones electricas pero en los planos presentados no se muestra las dimensiones de la losa soporte de la escalerilla peatonal tampoco presentan fotos de las dimensiones de la losa soporte de la escalerilla peatonal'),
  ('H1-OC-75-2504', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('H1-OC-75-2515', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('H1-OC-75-2524', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('H1-OC-75-2528', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('H1-SH-75-167', '23/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la parte interna de la puerta del shelter presenta perforaciones, y el marco presenta desprendimiento de pintura

Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que la cerradura del shelter se encuentra averiada, no se pudo aperturar la puerta'),
  ('H1-SP-75-211', '23/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio queel cable de pararrayos no cuenta con tubo de proteccion

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que el cable a tierra que debe subir por la torre hacia barras RF, se encuentra cortado'),
  ('H1-SP-75-212', '23/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las barras RF de la torre no tienen conexion a tierra

Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que el cable a tierra que debe subir por la torre hacia barras RF, se encuentra cortado'),
  ('H1-SP-75-213', '23/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las barras RF de la torre no tienen conexion a tierra

Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que el cable a tierra que debe subir por la torre hacia barras RF, se encuentra cortado'),
  ('H1-SP-75-214', '23/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que lfalta un jumper entre la escalerilla vertical y la horizontal pegada al suelo de la losa

Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que falta jumpers en escalerilla horizontal sujetada a la losa del shelter'),
  ('H1-SP-75-215', '23/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el jumper de coenxion de la escalerilla vertical con la horizontal tieen conectores de doble ojo pero solo se esta utilizando un ojo enca da conector

Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que falta fijar terminal de doble ojo en escalerilla'),
  ('H1-SP-75-216', '23/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las barras RF no tienen grasa conductiva

Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que las barras RF, no se encuentran engrasadas'),
  ('OCI-0821', '23/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los pernos de la torre fueron ajustadoss sin embargo para la validacion se requiere la prueba de torque ya que fue instalada una contratuera y los pernos fueron reajustados

Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que los pernos en la base de la torre, no cuenta con marca de torque
 
 Contratado presento como acreditacion fotografias fechadas al 28/02/2025 se verifica :
 * Pernos de la base de la torre, cuentan con sus respectivas tuercas y contratuercas.
 * Video de ajuste de la tuercas y contratuercas de los pernos de base de la torre, mediante una llave inglesa.
 Sin embargo la observacion hace referencia a la falta de torque, por lo que, para verificar el apriete adecuado, es necesario el uso del TORQUIMETRO. 
 Por lo expuesto la observacion se baja a menor.'),
  ('OCI-0822', '23/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los pozos tienen grasa coductiva sin embargo el el pozo 3 se tiene el conector AB partido, y el cable de pararrayos esta amarrado con alambre a la varilla, se requiere el cambio del conector AB

Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que los conectores AB, en los pozos a tierra se encuentran oxidados y/o rotos'),
  ('OCI-0824', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

23/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los muros internos y externos presentan embolsamiento y desprendimiento de pintura

Anderson Vasquez(0044-2026-MTC/24.10-CSM)(5/7/2026): Se realizó la visita en campo, donde se observó que los muros, vigas, columnas y sobrecimientos presentan desprendimiento de pintura (Interior y exterior del nodo)
 
 29/5/2026 Alberto Llavilla GL-01077-2026/GNP: presentan fotos del nodo con fecha del 24/02/2023 de las paredes pintadas del nodo, sin embargo la supevision se realizo en 13/09/2023 por lo tanto las fotos presentadas no tienen validez, para la subsanacion se requieren fotos actuales
 
 Alberto Llavilla 21/3/2026 GL-00161-2026/GNP: presentan sustento tecnico donde indica que: "las estructuras (muros, murete, vigas y columnas) presentan manifestaciones superficiales tales como moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura. Estos efectos principalmente son de carácter estético, asociados a las condiciones climáticas de la región del Amazonas, sin que ello comprometa la integridad estructural ni la funcionalidad de los elementos estructurales" sin embargo no presentan evidencias de la correccion de la observacion.
 
 11/12/2025 Alberto Llavilla (Supervision Campo): Se evidencio el deterioro de la pintura interna y externa de todas las pardes, columnas y vigas del nodo'),
  ('H2-IAO-50-12', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-100-1400', '27/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros del nodo tiene presencia de eflorescencia salina y desprendimiento de pintura

Anderson Vasquez (17/12/2025): Se realizó la visita en campo, donde se evidenció que los muros al interior del nodo, presentan eflorescencia
 
 Anderson Vasquez (11/09/2025): Se realizó la visita en campo, donde se evidenció muros con presencia de salitre y en proceso de efluorescencia ( Interior y extrior del nodo)'),
  ('H1-OC-100-1402', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

27/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros del nodo tiene presencia de eflorescencia salina y desprendimiento de pintura

Luis Cuzcano (17/04/26) mediante carta GL-0161-2026/GNP: 
Presentan sustento técnico, en el cual, indican que la presencia de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.

Anderson Vasquez (17/12/2025): Se realizó la visita en campo, donde se evidenció que:
 *Falta aplicar pintura en zona de resane en columna interior del nodo
 * Viga exterior del nodo, presenta eflorescencia
 
 Anderson Vasquez (11/09/2025): Se realizó la visita en campo, donde se evidenció que falta aplicar pintura en columna'),
  ('H1-OC-100-1403', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

27/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los muros del nodo tiene presencia de eflorescencia salina y desprendimiento de pintura

Luis Cuzcano (17/04/26) mediante carta GL-0161-2026/GNP: 
Presentan sustento técnico, en el cual, indican que la presencia de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.


Anderson Vasquez (17/12/2025): Se realizó la visita en campo, donde se evidenció que:
 *Falta aplicar pintura en zona de resane en columna interior del nodo
 * Viga exterior del nodo, presenta eflorescencia
 
 Anderson Vasquez (11/09/2025): Se realizó la visita en campo, donde se evidenció que viga interior y exterior presenta efluorescencia'),
  ('H1-OC-100-1422', '27/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el soporte de la escalerilla se encuentra embebido en el dado de conreto pero en plano E-07 indica que debe estar adosado mediante pernos de anclaje'),
  ('H1-OC-100-1428', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

GL-01878-2024/GNP: Se adjunta fotos del proceso, sin embargo falta fotos panorámicas donde se visualicen los 03 pedestales con la partida culminada a fin de verificar el que el acabado final no tenga ningun tipo de patologia, sustento presentado solo evidencian fotos el proceso de aplicacion de 02 pedestales.'),
  ('H1-OC-100-1445', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('B-1257', '21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio existen cables no identificados en disyuntores del rectificador , bornes de batería no cuenta con mica de protección'),
  ('B-1266', '21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la luminaria externa del shelter no fue instalada

Anderson Vasquez (11/12/2025): Se realizó la visita en campo, donde se evidenció que:
 * El equipo de luminaria externa no cuenta con fluorescente 
 * El interruptor del shelter, no se encuentra fijado ni armado'),
  ('B-1273', '21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los reflectores no se encuentran conectados al circuito de limuniarias, instalacion incompleta


Anderson Vasquez (11/12/2025): Se realizó la visita en campo, donde se evidenció que las luminarias no se encuentran conectadas al sistema de alumbrado'),
  ('B-1274', '21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los reflectores no se encuentran conectados al circuito de limuniarias, instalacion incompleta

Anderson Vasquez (11/12/2025): Se realizó la visita en campo, donde se evidenció que las luminarias no se encuentran conectadas al sistema de alumbrado'),
  ('B-1276', '21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que la luz de emergencia no se encuentra instalada

Anderson Vasquez (11/12/2025): Se realizó la visita en campo, donde se evidenció que el equipo de luz de emergencia, no se encuentra instalado'),
  ('B-1277', '21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la luz de emergencia no se encuentra instalada

Anderson Vasquez (11/12/2025): Se realizó la visita en campo, donde se evidenció que el equipo de luz de emergencia, no se encuentra instalado'),
  ('B-1278', '21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los reflectores no se encuentran conectados al circuito de limuniarias, instalacion incompleta'),
  ('B-1279', '21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la luz de emergencia no se encuentra instalada

Anderson Vasquez (11/12/2025): Se realizó la visita en campo, donde se evidenció que el equipo de luz de emergencia, no se encuentra instalado'),
  ('B-1282', '21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los reflectores no se encuentran conectados al circuito de limuniarias, instalacion incompleta, no hay cables los cuales etiquetar'),
  ('B-1287', '21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la caja de paso debajo del TG no cuenta con sus pernos completos'),
  ('H1-OC-100-1459', '21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que lla zona donde esta la escalera requiere limpieza de la vegetacion existente y nivelado del area donde empieza la escalera

29/5/2026 Alberto Llavilla GL-01077-2026/GNP: presentan fotos donde se evidencia que la escalera de acceso construido y tres peldaños de piedra (las cuales algunas se encuentran inestables), conforme al plano E-02b.
 Sin embargo, dichos peldaños de piedras, no llega a terreno plano; existe un desnivel hacia el terreno plano

Anderson Vasquez (11/12/2025): Se realizó la visita en campo, donde se evidenció la escalera de acceso construido y tres peldaños de piedra(Las cuales algunas se encuentran inestables), conforme al plano E-02b.
 Sin embargo, dicho peldaño de piedras, no llega a terreno plano; existe un desnivel hacia el terreno plano'),
  ('H1-OC-100-1466', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('H1-OC-100-1479', '21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las medidas tomadas en campo  (86x1.71) de la losa de ingreso no coinciden con el plano de estructura E-02'),
  ('H1-OC-100-1480', '21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el terminal tipo c no fue instalado

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-100-1482', '21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los soprotes de las escalerillas no tiene sus accesorios completos'),
  ('H1-OC-100-1483', '21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los soprotes de las escalerillas no tiene sus accesorios completos'),
  ('H1-OC-100-1488', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el dado de soporte de la escalerilla de la torre tiene medidas a corde a planos presentados

Anderson Vasquez (17/6/2026)(GL-01264-2026/GNP): En dicha carta no adjuntan el plano de estructura

Anderson Vasquez (11/12/2025): Se realizó la visita en campo, donde se evidenció que la altura de la escalera peatonal incluyendo el solado es 50 cm. Lo cual no está conforme al plano E-04
 
 Se adjunto informe fotográfico, así mismo en la supervisión realizada 16-07-24 se verifico en campo que la losa cumple con la profundidad de acuerdo a planos (40cm+5cm de solado), quedando pendiente dar el acabado pulido.'),
  ('H1-OC-100-1491', '21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se evidencio desmonte en los alredores del nodo pero si exceso de vegetacion

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-100-1505', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que lla zona donde esta la escalera requiere limpieza de la vegetacion existente y nivelado del area donde empieza la escalera

Gustavo Roncal (16/04/2026) cartas  GL-00472-2026/GNP: De la inspeccion en gabinete, se verifica acreditacion, Gilat presenta escritura publica, gilat debe presentar un informe con planos y fotos, que tenga acceso Peatonal, que garantice la servidumbre de paso al nodo (paso de personas, fibra optica / energia). Continua la observacion.

Anderson Vasquez (11/12/2025): Se realizó la visita en campo, donde se evidenció la escalera de acceso construido y tres peldaños de piedra(Las cuales algunas se encuentran inestables), conforme al plano E-02b.
 Sin embargo, dicho peldaño de piedras, no llega a terreno plano; existe un desnivel hacia el terreno plano
 
 (16/7/2024). Según el informe adjuntado se continúa evidenciando que la escalera de acceso no conecta directamente con la trocha existente, es preciso mencionar que durante la supervisión se evidencio que solo se habilitaron tres gradas de pirca las cuales son inestables causando riesgo de caídas.'),
  ('H1-OC-100-1507', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que lla zona donde esta la escalera requiere limpieza de la vegetacion existente y nivelado del area donde empieza la escalera

Gustavo Roncal (16/04/2026) cartas  GL-00472-2026/GNP: De la inspeccion en gabinete, se verifica acreditacion, Gilat presenta escritura publica, gilat debe presentar un informe con planos y fotos, que tenga acceso Peatonal, que garantice la servidumbre de paso al nodo (paso de personas, fibra optica / energia). Continua la observacion.


Anderson Vasquez (11/12/2025): Se realizó la visita en campo, donde se evidenció la escalera de acceso construido y tres peldaños de piedra(Las cuales algunas se encuentran inestables), conforme al plano E-02b.
 Sin embargo, dicho peldaño de piedras, no llega a terreno plano; existe un desnivel hacia el terreno plano'),
  ('H1-OC-100-1510', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('H1-OC-100-1515', '21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los reflectores no se encuentran conectados al circuito de limuniarias, instalacion incompleta

Anderson Vasquez (11/12/2025): Se realizó la visita en campo, donde se evidenció que:
 * Las cajas de pase, no cuentan con sus respectivas tapas herméticas
 * Los reflectores no se encuentran conectados al circuito de luminarias
 * El equipo de luz de emergencia no se encuentra instalado
 * La tapa del tomacorriente hidrobox, se encuentra roto'),
  ('H1-OC-100-1519', '21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el tomacorrientes externo se encuentra dañado, se requiere cambio

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('C-3333', '27/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: durante la supervision en campo, se evidencio que elextintor se encuentra instalado pero no tiene fecha de vencimiento vigente, tampoco tiene señaletica y gabinete, recoerdar que el gabinete debe tener conexion a tierra'),
  ('C-3334', '27/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: durante la supervision en campo, se evidencio que elextintor se encuentra instalado pero no tiene fecha de vencimiento vigente, tampoco tiene señaletica y gabinete, recoerdar que el gabinete debe tener conexion a tierra'),
  ('C-3336', '21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: durante la supervision en campo, se evidencio que los lectores de tarjeta RFID no funcionan'),
  ('C-3337', '27/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: durante la supervision en campo, se evidencio que los lectores de tarjeta RFID no funcionan'),
  ('C-3338', '27/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: durante la supervision en campo, se evidencio que los lectores de tarjeta RFID no funcionan'),
  ('C-3356', '27/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: durante la supervision en campo, se evidencio que los 3 pozos tienen agua en su interior por lo cual no se puede verificar la identificacion de los cables de puesta a tierra'),
  ('C-3358', '27/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: durante la supervision en campo, se evidencio que las barras MGB y SGB tienen candtidad de conexiones las cuales difieren con los planos presentados, ademas las etiqueetas estan en blanco, corregir en campo y en planos IE-03, IE-04 y IE-05'),
  ('H1-OC-50-2282', '27/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: durante la supervision en campo, se evidencio que falta aplicar pintura en diversas areas del porton de ingreso y tambien sobre las masillas aplicadas en las juntas de fabricacion, ademas el tirador interno no se encuentra insstalado

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-50-2286', '27/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: durante la supervision en campo, se evidencio que las dimensiones de la losa de ingreso es de 0.86x1.60m, actualizar plano de estructuras con las medidas correctas'),
  ('C-3387', 'Anderson Vasquez (11/12/2025): Se realizó la visita en campo, donde se evidenció que las cajas de registro para los pozos a tierra, son de PVC. 
 Sin embargo, en la lámina IE-04, indica que deben ser de concreto'),
  ('H1-OC-75-2547', 'Anderson Vasquez(GL-02584-2026)(10/11/2026): En dicha carta adjuntan las mismas fotografías enviadas anteriormente en la carta GL-00472-2026/GNP

Anderson Vasquez (15/4/2026)(GL-00472-2026/GNP): En dicha carta adjuntan fotografías con fecha 28/2/2025.
Sin embargo, el personal de PRONATEL realizó visita en campo el día 11/12/2025, en la cual observó que se mantenía la observación
Se requiere fotografías actuales

Anderson Vasquez (11/12/2025): Se realizó la visita en campo, donde se evidenció que el tarrajeo de sobrecimiento exterior y columnas interiores se presentan quiñes y agujeros'),
  ('H1-OC-75-2548', 'Anderson Vasquez(GL-02584-2026)(10/11/2026): En dicha carta adjuntan el mismo sustento enviado anteriormente en la carta GL-0161-2026/GNP

Anderson Vasquez (15/4/2026)(GL-00161-2026/GNP): En dicha carta el contratado presenta sustento técnico, en el cual indican que la presencia de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura; son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. en esa linea el contratado concluye que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
Sin embargo, sin perjuicio de que dichas patologías no comprometan la estabilidad estructural de los elementos, corresponde la ejecución de acciones correctivas, como resanes localizados, tratamiento superficial y reposición del acabado de pintura, o los que el contratado considere a fin de restituir las condiciones mínimas de terminación y protección de las superficies.

Anderson Vasquez (11/12/2025): Se realizó la visita en campo, donde se evidenció que los muros, sobrecimientos y vigas, presentan eflorescencia'),
  ('H1-OC-75-2549', 'Anderson Vasquez(GL-02584-2026)(10/11/2026): En dicha carta adjuntan las mismas fotografías enviadas anteriormente en la carta GL-00472-2026/GNP

Anderson Vasquez (15/4/2026)(GL-00472-2026/GNP): En dicha carta adjuntan fotografías con fecha 28/2/2025.
Sin embargo, el personal de PRONATEL realizó visita en campo el día 11/12/2025, en la cual observó que se mantenía la observación
Se requiere fotografías actuales

Anderson Vasquez (11/12/2025): Se realizó la visita en campo, donde se evidenció que los muros, sobrecimientos y vigas, presentan eflorescencia'),
  ('H1-OC-75-2553', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('B-1306', '20/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los niveles de recepcion del AM-0239-CS01 se encuentran alarmados

Jheferson Galoc 27/03/2025 para el analisis se ha tenido en cuenta que la supervisión de cumplimiento del sistema de conexión de ultima milla se ejecuto el 09/07/2024 ,  de acuerdo a las capturas remitidas se puede concluir que la IAO AM-0239-IE01 brindo servicios de telecomunicaciones en fechas posteriores a las mismas

Alberto Llavilla 12/03/2025 Adjuntan capturas de pantalla
Sin embargo se observa lo siguiente:
El enlace PMP hacia AM-0239-IE01 caido (en OFF), continua igual'),
  ('B-1310', '26/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el extintor se encuentra instalado pero no cuenta con fecha de vencimiento vigente


06/01/2026 Luis Cuzcano se realizo evaluacion de acreditaciones presentadas mediante carta N° GL-2424-2025/GNP.
No presentan acreditacion

Anderson Vasquez (12/9/2025): Se realizó la visita en campo, donde se evidenció que:
 * El extintor se encuentra ubicado según el plano
 * Señaletica se encuentra ilegible
 * Extintor se encuentra vencido
 
 
 Anderson Vasquez (6/3/2025): Se revisó las acreditaciones de la octava entrega, donde se verificó la instalación del extintor en el cual se evidencia la señalítica y su gabinete.
 Sin embargo, la observación persiste; debido a que no acreditan fotografías para verificar si el extintor se encuentra vigente. Asimismo, el Contratado debe adjuntar plano asbuilt para corroborar la ubicación de la instalación'),
  ('B-1311', '26/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el extintor se encuentra instalado pero no cuenta con fecha de vencimiento vigente

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Anderson Vasquez (12/9/2025): Se realizó la visita en campo, donde se evidenció que:
 * El extintor se encuentra ubicado según el plano
 * Señaletica se encuentra ilegible
 * Extintor se encuentra vencido'),
  ('B-1312', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

26/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el extintor se encuentra instalado pero no tiene fecha de vencimiento vigente

Anderson Vasquez (3/6/2026)(GL-01077-2026/GNP): En dicha carta adjuntan las mismas acreditaciones de la evaluación anterior

Anderson Vasquez (7/5/2026)(GL-01077-2026/GNP): En dicha carta adjuntan fotografías con fecha 22/02/2025, de la instalación del extintor de incendios.
 Sin embargo, no presentan fotografías de la fecha de su vencimiento

Anderson Vasquez (12/9/2025): Se realizó la visita en campo, donde se evidenció que el extintor de incendios, está vencido
 
 Anderson Vasquez (20/08/2025): Se revisó las acreditaciones adjuntas en el BLOCK 07, en la cual presentanfotografías con fecha 22/02/2025, de la instalación del extintor de incendios.
 Sin embargo, no presentan fotografías de la fecha de su vencimiento'),
  ('B-1315', '26/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la luminaria externa no se encuentra instalada

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Anderson Vasquez (12/9/2025): Se realizó la visita en campo, donde se evidenció que no se tiene fluorescente'),
  ('H1-OC-75-2585', '26/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que en el frontis del nodo tiene empozamirento de agua y vegetacion, se requiere limpieza y adecuar correctamente el acceso al nodo'),
  ('H1-OC-75-2586', '26/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que en el frontis del nodo tiene empozamirento de agua y vegetacion, se requiere limpieza y adecuar correctamente el acceso al nodo'),
  ('H1-OC-75-2588', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('H1-OC-75-2593', '26/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que que la pintura en todos los muros del nodo tiene presencia de salitre y descascaramiento de pintura

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Anderson Vasquez (12/9/2025): Se realizó la visita en campo, donde se evidenció que la columna de la puerta de ingreso, presenta fisuras'),
  ('H1-OC-75-2594', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

26/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que que la pintura en todos los muros del nodo tiene presencia de salitre y descascaramiento de pintura

Luis Cuzcano (15-04-2026), Mediante carta N° GL-0472-2026/GNP.
Presentan sustento técnico, en el cual, indican que la presencia de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.


Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

Anderson Vasquez (12/9/2025): Se realizó la visita en campo, donde se evidenció que los muros presentan eflouresecencia'),
  ('H1-OC-75-2595', '26/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que que la pintura en todos los muros del nodo tiene presencia de salitre y descascaramiento de pintura

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Anderson Vasquez (12/9/2025): Se realizó la visita en campo, donde se evidenció que los muros presentan eflouresecencia'),
  ('H1-OC-75-2596', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

26/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la pintura en todos los muros del nodo tiene presencia de salitre y descascaramiento de pintura

Luis Cuzcano (15-04-2026), Mediante carta N° GL-0472-2026/GNP.
Presentan sustento técnico, en el cual, indican que la presencia de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

Anderson Vasquez (12/9/2025): Se realizó la visita en campo, donde se evidenció que la pintura en sobrecimientos, no es uniforme y presenta humedad'),
  ('H1-OC-75-2599', '26/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el alambre no fue entorchado a la concertina

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-75-2612', '26/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las escalerillas rack no se encuentran en la posicion correcta segun se indica en los planos de estructuras, ademas la esscalerilla horizontal no se conecta con el area de subida de cables de la torre, tambien solo se tiene un soporte de escalerilla horizontal pero en plano se muesstran 2 soportes'),
  ('H1-OC-75-2613', '26/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que falta instalar el terminal tipo C en la escalerilla horizontal segun se plasma en el detalle "TERMINAL DE ESCALERILLA RACK" en el plano de estructuras E-07

Anderson Vasquez (12/9/2025): Se realizó la visita en campo, donde se evidenció que la escalerilla horizontal, no cuenta con terminal tipo "C"'),
  ('H1-OC-75-2615', '26/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que falta instalar el arriostre L en el soporte de escalerilla, segun se indica en el plano E-07'),
  ('H1-OC-75-2616', '26/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el soporte de la escalerilla se encuentra embebido en el dado de conreto pero en plano E-07 indica que debe estar adosado mediante pernos de anclaje'),
  ('H1-OC-75-2620', '26/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los pernos de la torre no cuentan con 3 hilos libres segun se indica en los planos de estructurass metalicas de la torre

Anderson Vasquez (12/9/2025): Se realizó la visita en campo, donde se evidenció que pernería de torre no cuenta con tres hilos libres'),
  ('H1-OC-75-2635', '26/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que en el frontis del nodo tiene empozamirento de agua y vegetacion, se requiere limpieza y adecuar correctamente el acceso al nodo'),
  ('H1-OC-75-2636', '26/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la parte externa del nodo no cuenta con un dren pluvial y se evidencia empozamiento de agua'),
  ('H1-OC-75-2637', '26/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que en el frontis del nodo tiene empozamirento de agua y vegetacion, se requiere limpieza y adecuar correctamente el acceso al nodo'),
  ('H1-OC-75-2638', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo

Anderson Vasquez (12/9/2025): Se realizó la visita en campo, donde se evidenció que angulo de corte al lado del nodo no es de 45°'),
  ('H1-SH-75-5', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

26/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la manija del shelter sse encuentra averiada

Anderson Vasquez (8/6/2026)(GL-01077-2026/GNP): En dicha carta adjuntan las mismas acreditaciones de la evaluación anterior

Anderson Vasquez (4/5/2026)(GL-01077-2026/GNP): En dicha carta adjuntan fotografías con fecha 8/2/2023, en las cuales se aprecia las salidas de los cables a tierra.
Sin embargo, la observación inical hace referencia a la falta de accesorios en la chapa del shelter

Anderson Vasquez 0029-2025-MTC/24.10-CSM (12/9/2025): Se realizó la visita en campo, donde se evidenció que la chapa del shelter se encuentra averiada
 
 15/8/2025 Jaime Albarran: Se revisa acreditaiones y se verifica que las acreditaciones no corresponden a la observacion'),
  ('H1-SP-75-220', '26/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el cable de puesta a tierra de las barras RF no tiene tubo de proteccion de inicio a fin

Anderson Vasquez (12/9/2025): Se realizó la visita en campo, donde se evidenció que cable a tierrra que conecta a las barras RF, no cuentan con tubería PVC'),
  ('H1-SP-75-221', '26/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el cable de puesta a tierra de las barras RF no tiene tubo de proteccion de inicio a fin

Anderson Vasquez (12/9/2025): Se realizó la visita en campo, donde se evidenció que cable a tierrra que conecta a las barras RF, no cuentan con tubería PVC'),
  ('A-3349', '21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los reflectores no funcionan y no se encuentran correctamente instalados

Anderson Vasquez (17/12/2025): Se realizó la visita en campo, donde se evidenció que la luminaria interna del shelter, se encuentra inoperativa'),
  ('A-3355', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el ITM del medidor es de 32 A debe ser de 40 o superior

Anderson Vasquez (17/12/2025): Se realizó la visita en campo, donde se evidenció que el ITM del rectificador, instalado en el T.G. es de 32A.
 Sin embargo, el ITM del rectificador, instalado en el power core. es de 40A.'),
  ('A-3368', '21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el ITM del medidor es de 32 A debe ser de 40 o superior

Anderson Vasquez (17/12/2025): Se realizó la visita en campo, donde se evidenció que el ITM instalado en el murete es de 16A'),
  ('H1-OC-75-2654', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: presentan  escritura publica de compraventa sin embargo se requiere planos de servidumbre de paso donde se pueda verificar el camino de acceso al nodo el cual se une con la trocha carrozable

29/5/2026 Alberto Llavilla GL-01077-2026/GNP: presentan  escritura publica de compraventa pero no presentan fotos del derecho de servidubre de acceso al nodo'),
  ('H1-OC-75-2658', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('H1-OC-75-2663', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los muros internos y exgternos pressentan hongos, y desprendimiento de pintura


Luis Cuzcano (13-04-2026), Mediante carta N° GL-0161-2026/GNP.
Presentan sustento técnico, en el cual, indican que la presencia de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.

Anderson Vasquez (17/12/2025): Se realizó la visita en campo, donde se evidenció que la aplicación de pintura en los muros, no es uniforme'),
  ('H1-OC-75-2664', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los muros internos y exgternos pressentan hongos, y desprendimiento de pintura

Luis Cuzcano (13-04-2026), Mediante carta N° GL-0472-2026/GNP: Presentan fotografias fechadas 29/03/2023, sin embargo de vicita en campo  el 17/12/2025  se evidenció que las columnas, sobrecimientos y vigas (vista interna y externa al nodo), presentan eflorescencia.
Observacion se mantiene. 

Anderson Vasquez (17/12/2025): Se realizó la visita en campo, donde se evidenció que las columnas, sobrecimientos y vigas (vista interna y externa al nodo), presentan eflorescencia'),
  ('H1-OC-75-2675', '21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que no fue instalado las platinas de union de las escalerilla horizontal con vertical'),
  ('H1-OC-75-2699', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio no fue contruido un dren pluvial en los alrededores del nodo para evitar el empozamiento de aguas de lluvia

19/8/2026 Jaime Albarran: Se revisa la carta GL-01657-2026/GNP y se verifica que no se cargaron acreditaciones'),
  ('H1-SP-75-224', '21/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se realizo mediciones a los pozos por falta del instrumento'),
  ('C-3407', 'Anderson Vasquez (12/12/2025): Se realizó la visita en campo. 
 Sin embargo, el contratista no contaba con telurometro
 
 6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, contratista no cuenta con telurometro
  Roger Vega (12/03/2025): Presentaron en la carpeta "Probatorio complementario" certificado de calibracion del Telurometro y fotos con número de serie del telurometro que figura en el certificado. Sin embargo las fotos que presentan no estan georeferenciadas, por lo que no evidencian que equipo sea el usado en campo. se mantiene la observacion.
  
  Alberto Llavilla (20/2/2025):
  Alberto Llavilla (20/2/2025): Adjuntan video de las mediciones:
  Sin embargo se observa lo siguiente:
  No presentan certificado de calibracion del equipo utilizado para realizar la medicion de los pozos'),
  ('C-3410', '6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-3411', '6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): De acuerdo a la evaluacion en campo se verifica que el contratista no cuenta con equipamiento para subir a la torre para veriificar si terminales de cables SFTP y Cableado de RF no cuentan material sellante'),
  ('C-3418', '6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, BATERIAS DESCARGADAS 63% POR CORTE DE ENERGIA EN LA ZONA , NO PERMITE REALIZAR PRUEBAS DE AUTONOMIA
 
 GL-0786-2025/GNP                20/3/2024        Anderson Vasquez:Se revisó las acreditaciones adjuntas en el grupo 13, donde presentan video donde se muestra el cambio de bateria inoperativa e indican que la prueba de autonomía de las baterias se realizará desde el NOC (Testeo).
 Sin embargo, la prueba de autonomía de baterias se debe realizar en el nodo y adjuntar el data log de las 4 horas de descarga ( Corriente rectificador = 0 A / Tnsn Alterna = 0V), bajando previamente el ITM de la energía comercial'),
  ('C-3423', '6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, no hay extintor'),
  ('C-3424', '6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, no hay extintor'),
  ('C-3431', '6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, no hay extintor'),
  ('C-3457', 'Anderson Vasquez (12/12/2025): Se realizó la visita en campo. 
 Sin embargo, el contratista no contaba con telurometro
 
 6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, contratista no cuenta con telurometro
 
 Roger Vega (12/03/2025): Presentaron en la carpeta "Probatorio complementario" certificado de calibracion del Telurometro y fotos con número de serie del telurometro que figura en el certificado. Sin embargo las fotos que presentan no estan georeferenciadas, por lo que no evidencian que equipo sea el usado en campo. se mantiene la observacion.
  
  Alberto Llavilla (20/2/2025):
  Alberto Llavilla (20/2/2025):Adjuntan video de las mediciones:
  Sin embargo se observa lo siguiente:
  No presentan certificado de calibracion del equipo utilizado para realizar la medicion de los pozos'),
  ('C-3460', '6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, cables identificados en barra equipotencial no esta de acuerdo a planos'),
  ('C-3461', '6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-3463', '6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, cables de puesta a tierra en barras no esta conectado de acuerdo a planos'),
  ('H1-OC-25-1494', 'Anderson Vasquez (12/12/2025): Se realizó la visita en campo, donde se evidenció que la cerradura mecánica eléctrica, no cuenta con base metálica
 
 6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion
  
 GL-2800-2021 Sonia Haro: Sustento adjuntado no corresponde a la observacion asentada'),
  ('H1-OC-25-1495', 'Anderson Vasquez (12/12/2025): Se realizó la visita en campo, donde se evidenció que
 * Falta sellado de juntas
 * Falta mejorar el acabado de la soldadura de entre juntas
 
 6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion
  GL-2800-2021 Sonia Haro:Falta sellar juntar'),
  ('H1-OC-25-1496', 'Luis Cuzcano (05/11/2026) : Se evalua carta GL-02584-2026/GNP: Contratado presenta sustento general sobre el pintado de la torre el cual indica que no afectan a la estrucuralmente a la torre,  sin embargo se requiere reporte fotografico actualizado, donde se evidencie el correcto acabado de pintura de la torre.

Jaime Albarran 31/03/2026: Se revisa la carta GL-00472-2026/GNP y se verifica que el contratista sustento sobre el pintado de la torre el cual indica que no afectan a la estrucuralmente a la torre,  sin embargo se requiere reporte fotografico donde se evidencie el correcto acabado de pintura de la torre.

Anderson Vasquez (12/12/2025): Se realizó la visita en campo, donde se evidenció que falta retoque de pintura en la torre
 
 6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion
  
  GL-2800-2021 Sonia Haro:Se requiere adjuntar videos donde se visualice los trabajos de retoque de pintura y mediciones /Se requiere supervisión presencial'),
  ('H1-SP-25-15', 'Anderson Vasquez (12/12/2025): Se realizó la visita en campo. 
 Sin embargo, el contratista no contaba con telurometro
 
 6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Sin equipo para medición 
 
  
  GL-2800-2021 Sonia Haro 14/12/2021:Se requiere sustento de videos interrumpidos de la medicion desde el inicio (tendido de cables, colocacion de picas, conexionado a pozos y lectura de medidas / se requiere visita presencial'),
  ('H2-IAO-75-220', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Jaime Albarran (1/4/2025) GL-02102-2026/GNP No adjunto acreditaciones'),
  ('C-3481', '5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verfica que continua la observacion de la altura del tubo de proteccion de pararrayo'),
  ('C-3484', 'Anderson Vasquez (16/12/2025): Se realizó la visita en campo.
 Sin embargo, el contratista no contaba con telurómetro
 
 5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verfica que el contratista no cuenta con telurometro
 
 Roger Vega (12/03/2025): Presentaron en la carpeta "Probatorio complementario" certificado de calibracion del Telurometro y fotos con número de serie del telurometro que figura en el certificado. Sin embargo las fotos que presentan no estan georeferenciadas, por lo que no evidencian que equipo sea el usado en campo. se mantiene la observacion.
  
  Alberto Llavilla (20/2/2025): Adjuntan video de las mediciones:
  Sin embargo se observa lo siguiente:
  No presentan certificado de calibracion del equipo utilizado para realizar la medicion de los pozos'),
  ('C-3486', '5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verfica que el contratista no cuenta con instrumentos para la medición'),
  ('C-3488', '5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verfica que contratista dispone de personal para subir a la torre'),
  ('C-3489', '5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verfica que contratista dispone de personal para subir a la torre'),
  ('C-3490', '5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verfica que contratista dispone de personal para subir a la torre'),
  ('C-3491', '5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verfica que contratista dispone de personal para subir a la torre'),
  ('C-3500', '5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verfica baterias se encuentran a 72% de carga. Asi mismo la bateria nro de serie JCO4GHAT5FCOO85 se encuentra alarmada'),
  ('C-3505', '5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verfica planos asbuilt, sin embargo no se verfica la instalación del extintor'),
  ('C-3506', '5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verfica que no se ha instalado extintor'),
  ('C-3513', '5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verfica: 
 4.2.1.1. Conectividad hacia la direccion IP del controlador IP 10.63.33.35 (Subsanado)
 
 Sin embargo se mantiene las siguientes observaciones correspondientes al Item del Protocolo 4.2.1:
 4.2.1.4. Contratista no cuenta con spray para las pruebas del sensor de humo (Obs. se mantiene)
 4.2.1.6. No se ha instalado extintor en el Nodo (Obs. se mantiene)'),
  ('C-3516', '5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verfica desde el NOC
 4.3.1.1. Forma grafica de la controladora de seguridad en el gestor desde el NOC (Subsanado)
 
 Sin embargo falta continua pendiente lo siguiente
 4.3.1.4 . Falta verificar en el Gestor del NOC el registro de alarma del sensor de humo (Obs. se mantiene)'),
  ('C-3518', '5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verfica que no se puede realizar las pruebas desde el NOC debido a que la cerradura electromagnetica y pulsador de emergencia se encuentra inoperativo'),
  ('C-3531', '5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verfica que la acometida no cuenta con soporteria según CNE'),
  ('C-3558', '5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verfica que enciende la luminaria cerca de la puerta, sin embargo la luminaria al costado del shelter se encuentra con el cable cortado'),
  ('C-3562', '5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verfica cableado solo cuenta con cinta aislante'),
  ('C-3572', 'Anderson Vasquez (16/12/2025): Se realizó la visita en campo.
 Sin embargo, el contratista no contaba con telurómetro
 
 5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica contratista no cuenta con telurometro
  
  Roger Vega (12/03/2025): Presentaron en la carpeta "Probatorio complementario" certificado de calibracion del Telurometro y fotos con número de serie del telurometro que figura en el certificado. Sin embargo las fotos que presentan no estan georeferenciadas, por lo que no evidencian que equipo sea el usado en campo. se mantiene la observacion.
  
  Alberto Llavilla (20/2/2025):
  Alberto Llavilla (20/2/2025): Adjuntan video de las mediciones:
  Sin embargo se observa lo siguiente:
  No presentan certificado de calibracion del equipo utilizado para realizar la medicion de los pozos'),
  ('C-3573', '5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica barras intstalacion de cables de barra SGB y MGB no coincide con planos asbuilt IE-03 IE-09, Asi mismo no se cuenta con personal para validar la instalacion correcta de las barras en la torre'),
  ('C-3577', '5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica cables de barra equipotencial se encuentran identificadas, sin embargo no se encuentra de acuerdo a planos'),
  ('C-3580', '5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica cables de barra equipotencial se encuentran identificadas, sin embargo no se encuentra de acuerdo a planos'),
  ('C-3581', 'Anderson Vasquez (16/12/2025): Se realizó la visita en campo.
 Sin embargo, el contratista no contaba con telurómetro
 
 5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo, contratista no cuenta con telurometro
  
  Roger Vega (12/03/2025): Presentaron en la carpeta "Probatorio complementario" certificado de calibracion del Telurometro y fotos con número de serie del telurometro que figura en el certificado. Sin embargo las fotos que presentan no estan georeferenciadas, por lo que no evidencian que equipo sea el usado en campo. se mantiene la observacion.
  
  Alberto Llavilla (20/2/2025):
  Alberto Llavilla (20/2/2025): Adjuntan video de las mediciones:
  Sin embargo se observa lo siguiente:
  No presentan certificado de calibracion del equipo utilizado para realizar la medicion de los pozos'),
  ('C-3583', 'Anderson Vasquez (16/12/2025): Se realizó la visita en campo.
 Sin embargo, el contratista no contaba con telurómetro
 
 5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo, contratista no cuenta con telurometro
  
  Roger Vega (12/03/2025): Presentaron en la carpeta "Probatorio complementario" certificado de calibracion del Telurometro y fotos con número de serie del telurometro que figura en el certificado. Sin embargo las fotos que presentan no estan georeferenciadas, por lo que no evidencian que equipo sea el usado en campo. se mantiene la observacion.
  
  Alberto Llavilla (20/2/2025):Alberto Llavilla (20/2/2025): Adjuntan video de las mediciones:
  Sin embargo se observa lo siguiente:
  No presentan certificado de calibracion del equipo utilizado para realizar la medicion de los pozos'),
  ('H1-OC-25-1508', 'Anderson Vasquez (16/12/2025): Se realizó la visita en campo, donde se evidenció que la cerradura mecánica eléctrica no cuenta con base metálica
 
 5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verfica que el tirador cuenta con base metalica, sin embargo falta base metalica a la chapa
 
  Sonia Haro GL-2800-2021: Sustento adjuntado no corresponde a la observacion asentada'),
  ('H1-OC-25-1509', 'Anderson Vasquez (16/12/2025): Se realizó la visita en campo, donde se evidenció que:
 * Las juntas con masilla, presentan rajaduras y desprendimiento
 * Falta mejorar el acabado de soldadura en juntas
 
 5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verfica:
  -Sellado con masilla de la juntas parte exterior, sin embargo se observa que hay partes que presenta rajaduras en la juntas.
  - Falta mejorar el acabado de soldadura en las juntas
  
  Sonia Haro GL-2800-2021: Falta sustento fotografico de la parte exterior de la puerta metalica'),
  ('H1-OC-25-1510', 'Anderson Vasquez (16/12/2025): Se realizó la visita en campo, donde se evidenció que falta retoque de pintura en la torre
 
 5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verfica que la torre sigue presentando rayaduras
  
  Sonia Haro GL-2800-2021: Sustento adjuntado obsoleto / Adjuntar videos donde se visualice el retoque de pinturs y mediciones /Se requiere supervisión presencial'),
  ('H1-SP-25-16', 'Anderson Vasquez (16/12/2025): Se realizó la visita en campo.
 Sin embargo, el contratista no contaba con telurómetro
 
 5/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Sin equipo para medición 
  
 14/12/2021 Sonia Haro:Se requiere sustento de videos interrumpidos de la medicion desde el inicio (tendido de cables, colocacion de picas, conexionado a pozos y lectura de medidas / se requiere visita presencial NO se aadjunto certificado de calibracion'),
  ('C-3621', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencio extintor con fecha de vencimiento no vigente

6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, extintor sin marca ni especiificaciones'),
  ('C-3651', '6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observación, contratisca no cuenta con vernier para validar la varilla de 3/4 x 2.40 segun estudio de resitividad'),
  ('C-3655', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencio cables cortados en la barra mgb

6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, se encontro barras con el cableado cortado'),
  ('C-3657', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencio que gabinete de extintor no cuenta con  puesta a tierra, barra RF tampoco tiene conexion a tierra, tubo conduit de parlante no tiene conexion a tierra.

24/06/2026 Alberto Llavilla GL-01264-2026/GNP: no presentan acreditaciones

13/01/2026 Luis Cuzcano se realizo evaluacion de acreditaciones presentadas mediante carta N° GL-2424-2025/GNP.
Presentan carta N° I002668-2025-MTC/24.DIOP de presentacion del Estudio de Ingenieria de la Red de Acceso del PR-Amazonas.
Sin embargo no presentan fotografias de subsanacion del Item observado referente a (Puesta a tierra de todo elemento metálico no energizado (puertas, Escaleras peatonal, de Torre,shelter, soporte de escalerilla, concertina) de acuerdo a plano Asbuilt de puesta a tierra).
Asimismo de la visita en campo el 06/09/2025 se detecto cable de tierra de la torre y barras equipotenciales se encuentran cortados.
Por lo expuesto la observacion se mantiene. 


6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, cable de tierra de la torre y barras equipotenciales se encuentran cortados'),
  ('C-3658', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencio cables cortados en la barra mgb

6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica, cable de tierra de la torre y barras equipotenciales se encuentran cortados'),
  ('C-3659', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: no se realizo medicion de ohmieaje de los pozos a tierra

14/01/2026 Luis Cuzcano se realizo evaluacion de acreditaciones presentadas mediante carta N° GL-2424-2025/GNP.
No presentan acreditaciones.

6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, contratista sin telurometro 
 
 Roger Vega (12/03/2025): Presentaron en la carpeta "Probatorio complementario" certificado de calibracion del Telurometro y fotos con número de serie del telurometro que figura en el certificado. Sin embargo las fotos que presentan no estan georeferenciadas, por lo que no evidencian que equipo sea el usado en campo. se mantiene la observacion.
 
 Alberto Llavilla (20/2/2025):
 
 Anderson Vasquez (13/2/2025): Se revisó las acreditaciones del cuarto grupo; en el cual se evidencia que la medición del SPAT es menor a los 5 ohmios. Sin embargo, la observación persiste, debido a que el contratado no adjuntó el certificado de calibración del equipo'),
  ('C-3661', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: no se realizo medicion de ohmieaje de los pozos a tierra

14/01/2026 Luis Cuzcano se realizo evaluacion de acreditaciones presentadas mediante carta N° GL-2424-2025/GNP.
No presentan acreditaciones

6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observación
 
 Roger Vega (12/03/2025): Presentaron en la carpeta "Probatorio complementario" certificado de calibracion del Telurometro y fotos con número de serie del telurometro que figura en el certificado. Sin embargo las fotos que presentan no estan georeferenciadas, por lo que no evidencian que equipo sea el usado en campo. se mantiene la observacion.
 
 Anderson Vasquez (13/2/2025): Se revisó las acreditaciones del cuarto grupo; en el cual se evidencia que la medición del SPAT es menor a los 5 ohmios. Sin embargo, la observación persiste, debido a que el contratado no adjuntó el certificado de calibración del equipo'),
  ('H1-OC-100-1536', '6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-1538', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencio que losa no tiene juntas con columas y sobrecimiento

6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-1545', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencio que falta tirador interno


6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-1546', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencio pintura descascarandose


6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-1551', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que falta terminal tipo C en escalerillas

6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-1552', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencio que falta instalar jumper entre escalerillas horizontales y verticalr, tambien entres soportes


6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-1560', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia cable linea de vida con oxido

6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-1561', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan planos desactualizados (IE-05) donde se verifica que los ailadores del cable de pararrayo de la torre son ceramicos pero durante la supervision en campo se evidencio aisladores plasticos se mantiene la observacion hasta que presenten planos actualizados.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que los ailadores instalados en campo no coinciden con lo que indica el planos IE-05 (plano indica aisladores ceramicos)


22/06/2026 Alberto Llavilla GL-01264-2026/GNP: presentan planos donde se evidencia nque no fue actualizado el tipo de aislador instalado para el cablde de pararrayo

6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-1562', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan declaracion jurada donde indican que "no afectan estructuralmente a la torre debido a que la protección principal está garantizada por el  galvanizado en caliente, el cual continúa cumpliendo su función anticorrosiva" sin embargo para la subsanacion de la observacion se requiere evidencia fotografica actualizada de la torre con la pintura en buen estado

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que requiere retoque de pintura


Jaime Albarran 31/03/2026: Se revisa la carta GL-00472-2026/GNP y se verifica que el contratista sustento sobre el pintado de la torre el cual indica que no afectan a la estrucuralmente a la torre,  sin embargo se requiere reporte fotografico donde se evidencie el correcto acabado de pintura de la torre.
6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-1573', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencio soporte de camara se esta desprendiendo de la pared


6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-SP-100-165', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencio que no existe cable de puesta a tierra de barras RF

6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, no hay cable de cobre se encontro cortado'),
  ('H1-SP-100-166', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencio que no existe cable de puesta a tierra de barras RF

6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, no hay cable de cobre se encontro cortado'),
  ('H1-SP-100-167', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencio que falta instalar jumpers entre escalerillas

6/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, no hay jumper en escalerilla'),
  ('C-3674', '12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, contratista no cuenta personal para subir a la torre'),
  ('C-3675', '12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, contratista no cuenta personal para subir a la torre'),
  ('C-3692', '12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, no se puede hacer pruebas cerradura electromagnetica averiada'),
  ('C-3693', '12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, no se puede hacer pruebas cerradura electromagnetica averiada'),
  ('C-3701', '01/12/2026 Jaime Albarran: Se evalua carta GL-02584-2026/GNP y se verifica acreditaciones presentadas corresponde carta GL-2424-2025/GNP, e visualiza el uso de cinta aislante como elemento de sujecion de la acometida al mastil.

Jaime Albarran 10/4/2026: Se revisa la carta GL-00472-2026/GNP y se verifica fotos desactualizadas corresponden año 2025, ser requiere fotos actualizadas posterior a la ultima evaluacion 13/01/2026


13/01/2026 Luis Cuzcano se realizo evaluacion de acreditaciones presentadas mediante carta N° GL-2424-2025/GNP.
En fotografias presentadas aun se visualiza el uso de cinta aislante como elemento de sujecion de la acometida al mastil.
Observacion se mantiene.

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que falta asegurar con cintillos el cable al mastil'),
  ('C-3750', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que ailsadores de cable de pararrayos instalados no coinciden con plano IE-05

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion"

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, contratista no sube a la torre para verificar amarrre en el pararrayos. sin embargo se verifica en el pozo 3 el amarre con conector AB'),
  ('C-3776', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia luminaria externa del shelter no operativa

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-3777', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que falta instalar cuello de ganso

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-3796', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: no se logra visualizar el ripio por exceso de vegetacion en el interior del nodo

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-3797', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que las dimensiones de la barra EGB difiere de lo indicado en plano IE-03

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-3800', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia etiquetas en cables de barras no coinciden con planos IE-03, IE-04, IE-06 

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion"

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, identificacion de cables de barras no estan de acuerdo a planos asbuilt'),
  ('C-3802', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia etiquetas en cables de barras no coinciden con planos IE-03, IE-04, IE-06 

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, identificacion de cables de barras no estan de acuerdo a planos asbuilt'),
  ('C-3806', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que falta instalar cuello de ganso

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-3807', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia medidor sin rejilla

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-75-2725', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan declaracion jurado donde indican que "Estos efectos principalmente son de carácter estético, asociados a las condiciones climáticas de la región del Amazonas, sin que ello comprometa la integridad estructural ni la funcionalidad de los elementos estructurales", sin embargo para la subsanacion de la observacion se requieren fotografias del correcto pintado de los muros del nodo por lo tanto se mantiene la observacion

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia muros con desprendimiento de pintura

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion"

Luis Cuzcano (15-04-2026), Mediante carta N° GL-0472-2026/GNP.
Presentan sustento técnico, en el cual, indican que la presencia de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.


Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-75-2726', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan declaracion jurado donde indican que "Estos efectos principalmente son de carácter estético, asociados a las condiciones climáticas de la región del Amazonas, sin que ello comprometa la integridad estructural ni la funcionalidad de los elementos estructurales", sin embargo para la subsanacion de la observacion se requieren fotografias del correcto pintado de los muros del nodo por lo tanto se mantiene la observacion

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia muros con desprendimiento de pintura

Luis Cuzcano (15-04-2026), Mediante carta N° GL-0472-2026/GNP.
Presentan sustento técnico, en el cual, indican que la presencia de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-75-2740', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que falta instalar candados

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, hay un candado'),
  ('H1-OC-75-2742', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia vegetacion al interior del nodo, el cual se debe limpiar para verificar el ripio

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-75-2745', '01/09/2026 Alberto Llavilla GL-02102-2026/GNP: No presentan planos de torre

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: no presentan planos de torre

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-75-2748', 'Alberto Llavilla GL-01657-2026/GNP 24/07/2026: Presentan sustento del uso del clamp para el cable de paararrayos sin embargo NO PRESENTAN PLANOS (IE-05), ya que esta fue la observacion: "aisladores instalados en torre no están acorde a planos ie-05", para subsanar la observacion se requiere
-PLANO IE-05 ACTUALIZADO CON EL TIPO DE AISLADOR INSTALADO EN CAMPO

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que los aisladores instalados en campo no coinciden con plano IE-05

4/6/2026 Jaime Albarran: Se revisa la carta GL-01264-2026/GNP y se verifica planos, sin embargo los aisladores instalados en campo no esta de acuerdo a planos 

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-75-2750', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan declaracion jurada donde indican que "no afectan estructuralmente a la torre debido a que la protección principal está garantizada por el  galvanizado en caliente, el cual continúa cumpliendo su función anticorrosiva" sin embargo para la subsanacion de la observacion se requiere evidencia fotografica actualizada de la torre con la pintura en buen estado

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que torre cuenta con moho y se requiere retoques de pintura

Jaime Albarran 31/03/2026: Se revisa la carta GL-00472-2026/GNP y se verifica que el contratista sustento sobre el pintado de la torre el cual indica que no afectan a la estrucuralmente a la torre,  sin embargo se requiere reporte fotografico donde se evidencie el correcto acabado de pintura de la torre.

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-75-2764', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que falta instalar cuello de ganso


7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-75-2765', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que no se implemento dren frances para evitar el empozamiento de agua al rededor del nodo

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-SH-75-201', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia muros con desprendimiento de pintura

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-SP-75-229', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-SP-75-230', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que falta jumpers en escalerillas

7/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('OCI-0701', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan declaracion jurado donde indican que "Estos efectos principalmente son de carácter estético, asociados a las condiciones climáticas de la región del Amazonas, sin que ello comprometa la integridad estructural ni la funcionalidad de los elementos estructurales", sin embargo para la subsanacion de la observacion se requieren fotografias del correcto pintado de los muros del nodo por lo tanto se mantiene la observacion

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia humedad y desprendimiento de pintura en muros exteriores al nodo.

19/06/2026 Alberto Llavilla GL-01264-2026/GNP: adjuntan las mismas acreditaciones presentadas en la carta anterior, la observacion se mantiene.

16/01/2026 Luis Cuzcano, Mediante  carta N° GL-02424-2025/GN.
Presentan sustento técnico, en el cual, indican que la presencia  de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.'),
  ('OCI-0702', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan declaracion jurado donde indican que "Estos efectos principalmente son de carácter estético, asociados a las condiciones climáticas de la región del Amazonas, sin que ello comprometa la integridad estructural ni la funcionalidad de los elementos estructurales", sin embargo para la subsanacion de la observacion se requieren fotografias del correcto pintado de los muros del nodo por lo tanto se mantiene la observacion

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia humedad y desprendimiento de pintura en muros interiores al nodo.

19/06/2026 Alberto Llavilla GL-01264-2026/GNP: adjuntan las mismas acreditaciones presentadas en la carta anterior, la observacion se mantiene.

16/01/2026 Luis Cuzcano, Mediante  carta N° GL-02424-2025/GN.
Presentan sustento técnico, en el cual, indican que la presencia  de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.'),
  ('OCI-0704', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que shelter si se encuentra implementado pero en la parte baja le falta el neopreno'),
  ('OCI-0706', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia conectores AB en todos los pozos con presencia de oxido'),
  ('OCI-0710', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que reflectores no funcionan'),
  ('C-3821', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el cable de pararrayo se encuentra asegurado con una abrazadera de bajada para torre pero en el plano IE-06 no se muestra el detalle de este tipo de accesorio.'),
  ('C-3823', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el cable de pararrayo se encuentra asegurado con una abrazadera de bajada para torre pero en el plano IE-06 no se muestra el detalle de este tipo de accesorio.'),
  ('C-3831', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo

Anderson Vasquez (18/6/2026)(GL-01077-2026/GNP): En dicha carta adjuntan las mismas acreditaciones de la evaluación anterior

Anderson Vasquez (20/08/2025): Se revisó las acreditaciones adjuntas en la carta GL-01764-2025/GNP, en la cual presentan fotografías con fecha 09/01/2025, en las cuales se evidencia que el cableado de los equipos ODU se encuentran etiquetados.
Sin embargo, no adjuntan fotografías del sellado de tuberías'),
  ('C-3840', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el extintor se encuentra pero no tiene fecha de vencimiento vigente'),
  ('C-3857', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidenció que el cable de acometida no se encuentra asegurado ni sellado en el ingreso a la tubería. Adicionalmente, la caja de PVC del medidor está sobrepuesta dentro del nicho del murete debido a que el vano supera las dimensiones de la caja. Se requiere asegurar y sellar el ingreso del cable, así como adecuar el nicho para el correcto empotramiento de la caja'),
  ('C-3861', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los diagramas no cuentan con nombre del nodo y firma del especialista'),
  ('C-3862', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los diagramas no cuentan con nombre del nodo y firma del especialista'),
  ('C-3864', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los diagramas no cuentan con nombre del nodo y firma del especialista'),
  ('C-3865', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la luz de emergencia no se encuentra operativa'),
  ('C-3866', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que uno de los reflectores no cuenta con prensaestopa por lo cual deja ingresar el agua de lluviass ademas tambien se evidencio que los reflectores no fucionan'),
  ('C-3877', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la barra AGB y EGB (barra rack al interior del shelter) no se encuentran en la posiciion que indica los planos de instalaciones elctricas

29/05/2026 Jaime Albarran: Se evalua carta GL-01264-2026/GNP y se verifica estudio de resistividad con fotos de la implementacion de los pozos a tierra. Sin embargo no se muestra ubicacion de los pozos a tierra ni fotos delas medidas de la varilla'),
  ('C-3881', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la cantidad de cables y el etiquetado no coinciden con los planos presentados, presentar fotos de las etiquetas y planos de insstalaciones electricas actualizados, los planos a revisar son IE-03, IE-04 y IE-07'),
  ('C-3883', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el jumper de conexion entre el marco y la puerta de ingreso al nodo esta rota en el lado del conector'),
  ('C-3885', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el jumper de conexion entre el marco y la puerta de ingreso al nodo esta rota en el lado del conector'),
  ('C-3886', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la cantidad de cables y el etiquetado no coinciden con los planos presentados, presentar fotos de las etiquetas y planos de insstalaciones electricas actualizados, los planos a revisar son IE-03, IE-04 y IE-07'),
  ('H1-OC-100-1645', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la parte interna y externa del nodo tiene exceso de maleza

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-100-1647', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que todos los muros del nodo se enceuntran tarrajeados y intados sin embargo se tiene presencia de moho y desprendimiento de pintura'),
  ('H1-OC-100-1648', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que todos los muros del nodo se enceuntran tarrajeados y intados sin embargo se tiene presencia de moho y desprendimiento de pintura'),
  ('H1-OC-100-1649', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que todos los muros del nodo se enceuntran tarrajeados y intados sin embargo se tiene presencia de moho y desprendimiento de pintura

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-100-1651', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que todos los muros del nodo se enceuntran tarrajeados y intados sin embargo se tiene presencia de moho y desprendimiento de pintura

Luis Cuzcano (15-04-2026), Mediante carta N° GL-0472-2026/GNP.
Presentan sustento técnico, en el cual, indican que la presencia de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.'),
  ('H1-OC-100-1652', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que todos los muros del nodo se enceuntran tarrajeados y intados sin embargo se tiene presencia de moho y desprendimiento de pintura

Luis Cuzcano (15-04-2026), Mediante carta N° GL-0472-2026/GNP.
Presentan sustento técnico, en el cual, indican que la presencia de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.'),
  ('H1-OC-100-1656', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la pintura de la puerta se encuentra en buen estado

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-100-1657', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la pintura de la puerta se encuentra en buen estado

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-100-1659', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la parte interna del nodo tiene exceso de maleza, se requiere limpieza de toda el area y posterior medicion del espesor uniforme del ripio

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-100-1660', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la parte interna del nodo tiene exceso de maleza'),
  ('H1-OC-100-1662', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que falta instalar entre jumpers de escalerillass horizontales y vertical

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-100-1666', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los soportes de la escalerilla rack se encuentran embebidos en los dados de concreto sin embargo en el plano de estructuras E-07 indica que deben ser adosados con pernos de anclaje'),
  ('H1-OC-100-1668', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los pedestales de la torre sienen presencia de moho'),
  ('H1-OC-100-1670', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que fueron cambiados algunos pernos en la montante de la torre, todavia esta pendiente cambiar los demas pernos

25/08/2026 Jaime Albarran: Se revisa la carta GL-01880-2026/GNP y se verifica que no presentan evidencia fotografica de la perneria de la base de la torre, ya que la observacion hace referencia que no cuena con 3 hilos libres de acuerdo a la norma


Jaime Albarran 7/4/2026: Se revisa la carta GL-00472-2026/GNP y se verifica: 
- Declaracion jurada por falta de torque.  Se requiere las pruebas realizadas en campo con el equipo  para la validacion correspondientes 
Sin embargo no se presente evidencia fotografica de la perneria de la base de la torre, ya que la observacion hace referencia que no cuena con 3 hilos libres de acuerdo a la norma


Carta GL-01878-2024/GNP. Se evidenncio el cambio de perneria, pendiente evidenciar con video el ajuste correcto de perneria (torque).'),
  ('H1-OC-100-1671', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el cable de pararrayo se encuentra asegurado con una abrazadera de bajada para torre pero en el plano IE-06 no se muestra el detalle.

4/6/2026 Jaime Albarran: Se revisa la carta GL-01264-2026/GNP y se verifica planos, sin embargo los aisladores instalados en campo no esta de acuerdo a planos'),
  ('H1-OC-100-1674', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la parte interna y externa del nodo tiene exceso de vegetacion ademas tambien se evidencio residuos (cajas, palsticos, etc) afuera del nodo

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-100-1683', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidenció que la caja de PVC del medidor está sobrepuesta dentro del nicho del murete debido a que el vano supera las dimensiones de la caja. Se requiere adecuar el nicho para el correcto empotramiento de la caja

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-100-1687', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la parte interna del nodo tiene exceso de vegretacin por lo cual no se puede verificar si el terreno esta nivelado

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-100-1688', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el jumper de la escalerilla se encuentra roto del lado del terminal

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-100-1689', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que loss dados de concreto de las barras tienen presencia de moho

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-SP-100-171', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el cable de pararrayos en el lado del pozo tiene presencia de oxido

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-SP-100-173', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que se instalo el tubo de proteccion al cable de puesta a tierra de las barras RF, solo en el primero tramo, falta instalar en los demas tramos del cable

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H2-COB-50-1', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('H2-COB-50-2', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('H2-COB-50-3', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo'),
  ('H3-HS-100-317', '21/03/2025 Eduardo: La falta de etiquetado, no afecta la funcionalidad se baja la criticidad.
Luis Cuzcano 15/03/2025 se avaluó acreditaciones fechados el 01/03/2025 en fotografias se visualiza peinado de cableado electrico en gabinete.
Sin embargo no presentan acreditacion de etiquetado de cableado de acometida a la llegada a ITM en gabinete, por lo cual la observacion se mantiene.'),
  ('C-3912', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logro subir a torre para verificar la correcta instalacion de los equipos y el cableado en la torre

10/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, contratista no cuenta con arnes para subir a la torre'),
  ('C-3913', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logro subir a torre para verificar la correcta instalacion de los equipos y el cableado en la torre

10/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, contratista no cuenta con arnes para subir a la torre'),
  ('C-3939', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el mastil de acometida se enceuntra instalado pero no cuenta con templadoss y tampoco cuenta con pusta a tierra

10/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observación'),
  ('C-3952', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la luz de emergencia no funciona

10/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observación'),
  ('C-3953', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la luz de emergencia no funciona

10/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observación'),
  ('C-3959', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las conexiones en las barras MGB y SGB no conciden con los planos de instalaciones electricas IE-03, IE-04 y IE-06

10/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observación, barra SGB Y MGB identificacion de cables de puesta a tierra no esta de acuerdo a planos'),
  ('C-3962', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las conexiones en las barras MGB y SGB no conciden con los planos de instalaciones electricas IE-03, IE-04 y IE-06

10/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observación, barra SGB Y MGB identificacion de cables de puesta a tierra no esta de acuerdo a planos'),
  ('H1-OC-100-1696', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo

Anderson Vasquez(GL-01880-2026)(7/9/2026): En dicha carta adjuntan DECLARACIÓN JURADA POR FALTA DE CERTIFICADO DE CALIBRACIÓN .
Sin embargo, en la carta anterior (GL-01077-2026/GNP) el CONTRATISTA, presentó el protoloco de verticalidad de la torre con su respectivo certificado de calibración del equipo topográfico, quejando pendiente el panel fotográfico

Anderson Vasquez (12/6/2026)(GL-01077-2026/GNP): En dicha carta adjuntan  protocolo de verticalidad y certificado de calibración
Sin embargo, no adjuntan panel fotográfico

Jaime Albarran 9/4/2026: Se revisa la carta GL-00472-2026/GNP y se verifica:
- Declaracion jurada por falta de Protocolo de verticalidad.
Sin embargo se reguiere el protocolo de verticaliad, certificado de calibracion de equipo y reporte fotografico'),
  ('H1-OC-100-1706', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

10/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion
 
 Evidenciaron fotográficamente que la cimentación de cerco no esta anclado sobre la platea producto de la ampliación de área del cerco, se requiere presentar planos actualizados firmado.'),
  ('H1-OC-100-1708', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que todos los muros del nodo tiene presencia de moho y desprendiemiento de pintura

Luis Cuzcano (13-04-2026), Mediante carta N° GL-0472-2026/GNP.
Presentan sustento técnico, en el cual, indican que la presencia de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

10/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, pintura de muros y vigas presenta salitre y descascaramiento de pintura'),
  ('H1-OC-100-1709', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se lograron ubicar las tubieras de drenaje

10/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-1710', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio quelas juntas entre los dado de la barras y lo sobrecimientos no cuetan con sikaflex

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

10/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-1722', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que falta instalar el terminal tipo C en la escalerilla horizontal segun se plasma en el detalle "TERMINAL DE ESCALERILLA RACK" en el plano de estructuras E-07

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

10/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-1724', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que faltan contratuercas en las J, en los angulos y en los pernos de anclaje, a corde a lo que se indica en los planos de esctructuras E-07

10/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-1728', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la torre de telecomunicaciones se encuentra acorde a planos de estructuras metlaicas de la torre presentados

10/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-1729', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que se requiere pintado de la torre en distintas areas que presentam desprendimiento de pintura y quiñes

Jaime Albarran 31/03/2026: Se revisa la carta GL-00472-2026/GNP y se verifica que el contratista sustento sobre el pintado de la torre el cual indica que no afectan a la estrucuralmente a la torre,  sin embargo se requiere reporte fotografico donde se evidencie el correcto acabado de pintura de la torre.
10/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-1743', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio no existe un dren pluvial alrededor del nodo para evitar el empozamiento de aguas de lluvia

28/4/2026 Alberto Llavilla GL-01077-2026/GNP: adjuntan las mismas acreditaciones presentadas en la carta anterior

17/4/2026 Alberto Llavilla GL-00472-2026/GNP: presentan certificado digital de busqueda catastral en el SINABIP y escritura publica del terreno sin embargo las observacion indica que se evidencio acumulación de agua en los alrededores del nodo, se requiere implementar un drenaje exterior que evite el empozamiento de aguas pluviales y deterioro de las estructuras, posterior a esto en campo seevidencio  la construcción de un canal natural con pendiente para evacuación de aguas en el lado derecho e izquierdo del nodo, sin embargo, el canal habilitado en el lateral derecho del nodo esta dentro del área de terceros, sustentar a fin de garantizar que no se tendrá ningún conflicto que pueda generar que dicha construcción sea inhabilitada y esto ocasione daños en el nodo

10/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion
 
 24/7/2024: En campo se verifico la construcción de un canal natural con pendiente para evacuación de aguas en el lado derecho e izquierdo del nodo, sin embargo, el canal habilitado en el lateral derecho del nodo esta dentro del área de terceros, sustentar a fin de garantizar que no se tendrá ningún conflicto que pueda generar que dicha construcción sea inhabilitada.'),
  ('H1-OC-100-1750', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que no se puede verificar la nivelacion del terreno porque se tiene exceso de vegetacion en el interior, primero se debera realizar la limpieza interna del nodo y luego verificar la nivelacion

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

10/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-SP-100-177', '25/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el cable de puesta a tierra de las barras RF no cuentan con tubo de proteccion de inicio a fin

4/5/2026 Alberto Llavilla GL-01077-2026/GNP: Presentan video del 29 de nero del 2025, donde claramente se aprecia que la tuberia no cuenta coon proteccion de tubo PVC, la proteccion debe ser desde inicio hasta la ultima barra RF de la torre.

19/01/2026 Alberto Llavilla GL-2024-2025: Presentan video del 29 de nero del 2025, donde claramente se aprecia que la tuberia no cuenta coon proteccion de tubo PVC, la proteccion debe ser desde inicio hasta la ultima barra RF de la torre.

10/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica cable de puesta a tierra no cuenta con tuberia de PVC segun planos IE-05'),
  ('C-3982', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el extintor se encuentra instalado pero no cuenta con fecha de vencimiento vigente

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion, ubicación no acorde a plano e instalar tuberia conduit rigida'),
  ('C-3983', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el extintor se encuentra instalado pero no cuenta con fecha de vencimiento vigente

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion, ubicación no acorde a plano e instalar tuberia conduit rigida'),
  ('C-3993', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que la luminaria al interior del shelter no se encuentra operativa

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('C-3995', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el tubo por donde ingresa el cable de acometida esta fijada al mastil con cinta aislante, el tubo por donde ingresa el cable NO es cuello de ganso, para la subsanacion de la observacion se requierem cambiar el tubo por donde ingresa el cable, este debe ser cuello de ganso, sellar la entrada para evitar ingreso de agua y asegurar el tubo al mastil con cintilos metalicos y cintillos negros con preteccion UV

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('C-4005', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que la luz de emergencia no funciona

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion, luz de emergencia no es el aprobado en PTA'),
  ('C-4006', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que la luz de emergencia no funciona

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion, luz de emergencia no es el aprobado en PTA'),
  ('C-4007', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las cajas de los pozos son de PVC pero en plano IE-03 indica que son de concreto

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion, falta señalizacion'),
  ('C-4012', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las etiquetas en los cables en las barras se encuentran en blanco, recordaar que las conexiones en las barras deberan coincidir con los planos IE-03, IE-04 y IE-06

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('C-4013', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las etiquetas en los cables en las barras se encuentran en blanco, recordaar que las conexiones en las barras deberan coincidir con los planos IE-03, IE-04 y IE-06

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('C-4014', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el tubo por donde ingresa el cable de acometida esta fijada al mastil con cinta aislante, el tubo por donde ingresa el cable NO es cuello de ganso, para la subsanacion de la observacion se requierem cambiar el tubo por donde ingresa el cable, este debe ser cuello de ganso, sellar la entrada para evitar ingreso de agua y asegurar el tubo al mastil con cintilos metalicos y cintillos negros con preteccion UV

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('C-4015', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el medidor si cuenta con ITM pero es de 32A, se debera cambiar por uno de 40A o superior

Anderson Vasquez (8/5/2026)(GL-01077-2026/GNP): En dicha carta adjuntan fotografías con fecha 16/12/2024.
Se requiere acreditaciones actuales

Luis Cuzcano (12/09/25)
Visita en campo:
Se mantiene observacion, ITM de 32 A se requiere de 40 A

7/7/2025 Alberto Llavilla: No presentan probatorios nuevos (mismos probatorios de la ultima revision), la observacion se mantiene.

Se revisa acreditaciones, fotografias  georeferenciadas fechadas el 16/12/2024,  se visualiza ITM Bticino instalado, sin embargo la imagen esta borroza no se puede distinguir el Amperaje, por lo que la observacion se mantiene.'),
  ('H1-OC-100-1761', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el nodo se encuentra retirado aproximadamente a 30 metros de la trocha carrozable más próxima. El tramo de acceso presenta una topografía accidentada en pendiente descendente y carece de un sendero habilitado que brinde condiciones seguras de tránsito. Asimismo, por acción de las aguas pluviales, el terreno se torna lodoso y resbaladizo, generando un alto riesgo de caídas. Para la subsanacion de la osbervacion se requiere habilitar un camino seguro hacia el nodo y tambien presentar el plano de servidumbre de acceso donde se muestre el camino hacia la trocha carrozable.'),
  ('H1-OC-100-1762', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo

Gustavo Roncal (07/05/2026) cartas  GL-01077-2026/GNP: De la inspeccion en gabinete se verifica acreditacion, Gilat debe presentar un informe tecnico con foto sustentando que el sobrecimiento es mayor de 30cm. falta rellenar. Continua la observacion.'),
  ('H1-OC-100-1766', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidenció que la pintura de las columnas, sobrecimientos y vigas tiene de moho y la pintura no es gris

Luis Cuzcano (13-04-2026), Mediante carta N° GL-0472-2026/GNP: Presentan fotografias fechadas 28/04/2024, sin embargo de vicita en campo  el 12/09/2025  se evidenció acabado de pintura no uniforme en columnas internas.
Observacion se mantiene.

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('H1-OC-100-1768', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidenció queno fue aplicado sekalex en las juntas de dilatacion de los dados de las barras y los sobrecimientos

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('H1-OC-100-1776', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidenció que la parte interna del nodo tiene presencia de maleza, primero se requiere limpieza y posterior mente evidencia la pendiente hacia las tuberias de drenaje

Gustavo Roncal (05/05/2026) cartas  GL-01077-2026/GNP: De la inspeccion en gabinete se verifica acreditacion, Gilat no presenta sustentos probatorios. Continua la observacion.

Sonia Haro (08-07-25): 
*Las fotos adjuntas muestran que la medición de la pendiente mínima hacia las tuberías de drenaje se realizó incorrectamente. Además, las tuberías no están instaladas en el área medida.


16/7/2024: Se verifico en campo que terreno no cumple con pendiente mínima hacia las tuberías de drenaje'),
  ('H1-OC-100-1787', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidenció que la pintura de la torre tiene presencia de moho, se requiere limpieza y pintado en las zonas donde presente golpes y quiñes

Jaime Albarran 31/03/2026: Se revisa la carta GL-00472-2026/GNP y se verifica que el contratista sustento sobre el pintado de la torre el cual indica que no afectan a la estrucuralmente a la torre,  sin embargo se requiere reporte fotografico donde se evidencie el correcto acabado de pintura de la torre.

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('H1-OC-100-1788', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidenció que el dado de soporte de la escalerilla peatonal no tiene acabados y tiene presencia de moho

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Luis Cuzcano (09/09/25)
 Visita en campo: 0027-2025-MTC/24.10-CSM
 Se mantiene observacion'),
  ('H1-OC-100-1789', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervisión en campo, se evidenció que el dado de soporte de la escalerilla no se encuentra correctamente instalada porque existe un espacio entre la escalerilla y el dado de concreto

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Luis Cuzcano (09/09/25)
 Visita en campo: 0027-2025-MTC/24.10-CSM
 Se mantiene observacion'),
  ('H1-OC-100-1798', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el tubo por donde ingresa el cable de acometida esta fijada al mastil con cinta aislante, el tubo por donde ingresa el cable NO es cuello de ganso, para la subsanacion de la observacion se requierem cambiar el tubo por donde ingresa el cable, este debe ser cuello de ganso, sellar la entrada para evitar ingreso de agua y asegurar el tubo al mastil con cintilos metalicos y cintillos negros con preteccion UV

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Luis Cuzcano (09/09/25)
 Visita en campo: 0027-2025-MTC/24.10-CSM
 Se mantiene observacion'),
  ('H1-OC-100-1801', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que no fue construido un dren pluvial al rededor del nodo para evitar el empozamiento de agua por aguas de lluvia

Luis Cuzcano (12/09/25)
Visita en campo:
Se mantiene observacion.

Sonia Haro 16/7/2024 En campo se verifico que el canal natural no esta debidamente conformado y no tiene pendiente para evitar acumulacion.'),
  ('H1-OC-100-1804', '30/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: No se realizo la verificacion en campo

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

Se adjuntaron sustento de las lloronas, sin embargo esta pendiente presentar el informe fotografico de los rellenos internos de los MC (corte 4-4) y la instalacion de los filtro de grava de  1/2"-3/4".'),
  ('H1-SH-100-90', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que la parte interna del shelter se encuentra en buen estado

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('H1-SH-100-91', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que los pernos y tuercas de las barras al interior del shelter tiene npresencia de oxido y no tienen grasa conductiva

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('H1-SP-100-181', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las cajas de los pozos son de PVC pero en plano IE-03 indica que son de concreto

5/11/2026 Alberto Llavilla GL-02584-2026/GNP: Presentan planos de instalaciones electricas donde se evindencia que en el plano IE-03 las cajas de registro de los pozos son de concreto pero en la supervision en campo se evidencio que las cajas de registro son de PVC, corregir planos y presentar nuevamente, se mantiene la observacion.

Luis Cuzcano (12/09/25)
 Visita en campo:
 Se subsana'),
  ('H1-SP-100-182', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio el cable de puesta a tierra de las barras RF en torre no cuenta con tubo de proteccion de inicio a fin


Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Luis Cuzcano (09/09/25)
 Visita en campo: 0027-2025-MTC/24.10-CSM
 Se mantiene observacion'),
  ('H1-SP-100-184', '29/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las barras RF en torre no cuentan con grasa conductiva, ademas faltan pernos en las barras, tambien cambiar pernos oxidados en las barras.

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Luis Cuzcano (09/09/25)
 Visita en campo: 0027-2025-MTC/24.10-CSM
 Se mantiene observacion'),
  ('C-4048', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logro validar el funcionamiento del parlante'),
  ('C-4059', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que cable de acometida no se enceuntra asegurado a mastil, tubo de ingreso de cable no esta sellado y mastil no cuenta con puesta a tierra'),
  ('C-4079', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las cajas de los pozos a tierra son de PVC sin embargo en el plano IE-03 indica que las cajas son de concreto'),
  ('C-4082', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las barras RF en torre no cuentan con grasa conductiva'),
  ('C-4084', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el tubo conduit del parlante no tiene puesta a tierra y no fueron instalados los jumpers en las hojas del porton de ingreso'),
  ('C-4085', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la barra SGB tiene 6 conexiones pero en planos solo figura 5,los cables en la barra MGB y SGB tienen las etiquetas en blanco'),
  ('H1-OC-100-1822', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que no fue cconstruida la escalera del acceso al nodo.

17/4/2026 Jaime Albarran: Se revisa la carta GL-00472-2026/GNP y se verifica que no se cargaron acreditaciones. Se mantiene observacion

Sonia Haro (09-07-25): 
*Se adjunto declaración jurada fechada en 2024, firmada por la propietaria, en la que se compromete a “gestionar” la regularización de la documentación necesaria para los trámites de formalización del área de servidumbre. No obstante, es indispensable la emisión de la documentación saneada que defina claramente el área y el uso de la servidumbre de acceso al nodo.
*Se adjunto planos actualizados indicando que el acceso será a través de una servidumbre.



Digbert Aldana (16.08.24) Contratado no presentó sustento técnico de la escalera de acceso.'),
  ('H1-OC-100-1829', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que no fue instalado el tirador interno

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-100-1830', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las bisagras se encuentra instaladas sin indicios de oxido

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-100-1831', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que no fue instalado la bocina en el piso de la losa de ingreso

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-100-1832', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la pintura de la puerta del nodo se esta desprendiendo junto con la masilla y tambien presenta indicios de oxido

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-100-1834', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la pintura de la puerta del nodo se esta desprendiendo junto con la masilla y tambien presenta indicios de oxido

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-100-1837', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el area aldedor donde se encuentran instalados los pozos presentan hundimiento de terreno

Eduardo Tamariz - 3/11/2026 - Carta GL-2584-2026/GNP: La observación corresponde al patio interno; sin embargo, de las evidencias adjuntadas, solo se visualiza una fotografía en la que no se aprecia la pendiente hacia los drenajes. Por lo tanto, no se acredita la subsanación. Se mantiene la observación. Se recomienda subsanar en campo

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

De acuerdo al comentario de la visita en campo, el terreno cuenta con pendiente sin embargo está pendiente evidenciar de la reparación de la tubería rota y falta planos As built de acuerdo a lo instalado en campo.
* Digbert Aldana (16.08.24) Existe pendiente en las tuberías de drenaje sin embargo el contratado debe reparar la tubería rota y actualizar planos As built de acuerdo a lo instalado en campo.'),
  ('H1-OC-100-1839', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la parte interna del nodo tiene presencia de vegetacion

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-100-1840', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que e las dimenciones de la losa de ingreso al nodo (1.11x1.54), no coincide con  los planos de estructuras y en los planos de arqutectura presentados no figura la dimensiones'),
  ('H1-OC-100-1845', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que falta aplicar pintura en zonas donde tiene quiñes y rayones

Jaime Albarran 31/03/2026: Se revisa la carta GL-00472-2026/GNP y se verifica que el contratista sustento sobre el pintado de la torre el cual indica que no afectan a la estrucuralmente a la torre,  sin embargo se requiere reporte fotografico donde se evidencie el correcto acabado de pintura de la torre.'),
  ('H1-OC-100-1855', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que falta fijar cuello de ganso a mastil.

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-100-1857', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que no fue cconstruida la escalera del acceso al nodo

Eduardo Tamariz - 3/11/2026 - Carta GL-2584-2026/GNP: El contratado sustenta que ya no es necesaria la escalera de acceso, dado que el acceso al nodo se realizará por la servidumbre perpetua (Declaración Jurada del 20/08/2024 e Informe Técnico del 19/08/2024). Sin embargo, no se adjuntó la aprobación de DIOP del cambio respecto a lo indicado en planos. Asimismo, en las fotografías no se visualiza el camino de servidumbre habilitado; por el contrario, durante la supervisión los alrededores del nodo se encontraban con abundante maleza. Por lo tanto, no se acredita la subsanación. Se mantiene la observación.

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

Digbert Aldana (16.08.24) Contratado no presentó sustento técnico de la escalera de acceso.'),
  ('H1-OC-100-1858', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que no fue cconstruida la escalera del acceso al nodo

Eduardo Tamariz - 3/11/2026 - Carta GL-2584-2026/GNP: El contratado sustenta que ya no es necesaria la escalera de acceso, dado que el acceso al nodo se realizará por la servidumbre perpetua (Declaración Jurada del 20/08/2024 e Informe Técnico del 19/08/2024). Sin embargo, no se adjuntó la aprobación de DIOP del cambio respecto a lo indicado en planos. Asimismo, en las fotografías no se visualiza el camino de servidumbre habilitado; por el contrario, durante la supervisión los alrededores del nodo se encontraban con abundante maleza. Por lo tanto, no se acredita la subsanación. Se mantiene la observación.

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

Digbert Aldana (16.08.24) Contratado no presentó sustento técnico de la escalera de acceso.'),
  ('H1-OC-100-1859', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la parte posterior del nodo tiene un talud sin embargo el pie del talud no tiene el angulo de 45° 

Gustavo Roncal (08/05/2026) cartas  GL-01077-2026/GNP: De la inspeccion en gabinete se verifica acreditacion, Gilat presenta estudio de mecanica de suelos y informe sustento talud en reposo, Gilat debe suavizar el talud del terreno por seguridad de derrumbes y huaycos. Continua la observacion.

Sonia Haro (09-07-25): 
*Informe técnico observado: En el ítem 3 (Antecedentes) se hacer mención a otro nodo, presentar informe correspondiente al nodo en evaluación.


(16.08.24) Sustento técnico presentado hace mención a otro nodo.'),
  ('H1-OC-100-1862', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el area aldedor donde se encuentran instalados los pozos presentan hundimiento de terreno

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-100-1864', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el dado al costado de la losa del shelter no tiene acabados

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-SH-100-94', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que no fue instalada la bandeja movible en el rack al interior del shelter

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-SP-100-185', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las cajas de los pozos a tierra son de pvc pero en planos indica que son de concreto, crregir planos y presentar actualizacion'),
  ('H1-SP-100-186', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que solo el tramo inicial llevar tubo pvc de proteccion, falta instalar el tubo de pvc en todo el recorrido del cable de puesta a tierra de las barras RF

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Protocolo de medición no tiene esquema y distancia entre pozos a fin de evidenciar que la distancia “D” tomada en campo haya sido la correcta, Falta presentar certificado de calibración vigente del equipo usado en campo.'),
  ('C-4104', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia tubo de proteccion instalado. Plano IE-05 indica asiladores ceramicos para cable de pararrayo pero en campo se encontro otro tipo de aisladores'),
  ('C-4106', 'Anderson Vasquez(GL-02584-2026)(11/11/2026): En dicha carta adjuntan fotografías con fechas anteriores a la ultima visita de supervisión en campo realizada por  PRONATEL, en la cual se mantuvo la observación.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia cable acerado y conector AB, se encuentran oxidados

Anderson Vasquez (15/6/2026)(GL-01264-2026/GNP): En dicha carta adjuntan fotogrfías con fecha 12/2/2025, las cuales son las mismas acreditaciones de la evaluación anterior

14/01/2026 Luis Cuzcano se realizo evaluacion de acreditaciones presentadas mediante carta N° GL-2424-2025/GNP.
Fotografias presentadas, muestra el conector cubierto de grasa conductiva y el cable tambien, por lo que no se puede evidenciar si se realizo un cambio de conector y cable.
Observacion se mantiene.

24/02/2025 Alberto Llavilla Adjuntan fotografia del conector AB y el cable
Sin embargo se observa lo siguiente:
La fotografia muestra el conector cubierto de grasa conductiva y el cable tambien, por lo que no se puede evidenciar si se realizo un cambio de conector y cable'),
  ('C-4110', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: no se realizaron pruebas de autonomia

14/01/2026 Luis Cuzcano se realizo evaluacion de acreditaciones presentadas mediante carta N° GL-2424-2025/GNP.
No presentaron acreditaciones.

12/03/2025 Alberto Llavilla Adjuntan capturas de pantalla de la descarga de baterias
Sin embargo se observa lo siguiente:
No adjuntan videos de la descarga de baterias en campo'),
  ('C-4115', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia sensor de puerta abierta en shelter no instalado'),
  ('C-4116', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: extintor se encuentra instalado pero no tiene gabinete (gabinete debe tener puesta a tierra), ademas de tener la fecha de vencimiento no vigente

14/01/2026 Luis Cuzcano se realizo evaluacion de acreditaciones presentadas mediante carta N° GL-2424-2025/GNP.
No presentaron acreditaciones.

07/03/2025 Anderson Vasquez Se revisó las acreditaciones de la octava entrega, donde se verificó que el extintor instalado se encuentra vigente.
Sin embargo, la observación persiste; debido a que el extintor no cuenta con señalitica ni gabinete'),
  ('C-4117', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: extintor se encuentra instalado pero no tiene gabinete (gabinete debe tener puesta a tierra), ademas de tener la fecha de vencimiento no vigente

14/01/2026 Luis Cuzcano se realizo evaluacion de acreditaciones presentadas mediante carta N° GL-2424-2025/GNP.
No presentaron acreditaciones.

07/03/2025 Anderson Vasquez Se revisó las acreditaciones de la octava entrega, donde se verificó que el extintor instalado se encuentra vigente.
Sin embargo, la observación persiste; debido a que el extintor no cuenta con señalitica ni gabinete. Asimismo, debe adjuntar plano asbuilt para verificar la ubicación de la instalación'),
  ('C-4131', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia luminaria externa, no instalada'),
  ('C-4140', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia cables sin terminales en TG'),
  ('C-4145', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia cajas de paso sin tapa y las que tienen tapas no son hermeticas'),
  ('C-4147', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia cajas de paso sin tapa y las que tienen tapas no son hermeticas'),
  ('C-4148', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia reflectores no instalados'),
  ('C-4149', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia Tomacorrientes e interruptores externos, pendiente de instalación'),
  ('C-4150', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia reflectores no instalados'),
  ('C-4151', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia reflectores no instalados'),
  ('C-4152', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia reflectores no instalados'),
  ('C-4153', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia Tomacorrientes e interruptores externos, pendiente de instalación'),
  ('C-4154', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia Equipo de luz de emergencia, no instalado'),
  ('C-4155', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia Equipo de luz de emergencia, no instalado'),
  ('C-4156', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia Tomacorrientes e interruptores externos, pendiente de instalación'),
  ('C-4157', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia reflectores no instalados'),
  ('C-4158', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia Equipo de luz de emergencia, no instalado'),
  ('C-4164', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que planos no muestran el detalle correcto de las barras, tampoco muestran la ubicacion de las barras, planos IE-03, IE-04'),
  ('C-4165', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que cables en pozos, no cuentan con identificación'),
  ('C-4166', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que cables en tomacorrientes, reflectores y luz de emergencia no cuentan con etiqueta de identificacion'),
  ('C-4167', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que identificacion en cables de barras no coincide con planos IE-03, IE-04, IE-06'),
  ('C-4168', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia Mástil de la cámara PTZ, no cuenta con conexión al SPAT'),
  ('C-4170', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que identificacion en cables de barras no coincide con planos IE-03, IE-04, IE-06'),
  ('H1-OC-50-2309', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia muros, columnas, vigas y sobrecimientos con moho y desprendimiento de pintura'),
  ('H1-OC-50-2310', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia muros, columnas, vigas y sobrecimientos con moho y desprendimiento de pintura'),
  ('H1-OC-50-2314', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia soldaduras en puerta con presencia de oxido'),
  ('H1-SF-100-75', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que sensor final de carrera no fue instalado en shelter'),
  ('OCI-0347', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que falta dren frances alrededor del nodo para evitar el empozamiento de agua

16/04/2025 Jaime Albarran:  Se revisa la carta GL-00698-2025/GNP y se verfica las siguientes acreditaciones:
- Sustento tecnico sobre la falta de drenaje pluvial al rededor del Nodo
Asi mismo mediante el Informe N° I000157-2025-MTC/24-DIOP-CING, la DIOP presenta los resultados de la evaluación a la Carta GL-00675-2025/GNP, indicando lo siguiente: "El Contratado presentó en su informe que la observación del drenaje pluvial alrededor del nodo no aplica. En ese sentido, se brinda opinión favorable al sustento con respecto al drenaje pluvial ya que según su Estudio de Mecánica de Suelos, el nodo no presenta niveles de agua que pueda afectar la estructura ni la funcionalidad de la misma. (...)". Por lo cual se mantiene la observacion quedando pendiente la subsanación en campo de acuerdo a los planos As Bult


04/04/2025 Leslie Soto: Mediante el Informe N° I000157-2025-MTC/24-DIOP-CING, la DIOP presenta los resultados de la evaluación a la Carta GL-00675-2025/GNP, indicando lo siguiente: "El Contratado presentó en su informe que la observación del drenaje pluvial alrededor del nodo no aplica. En ese sentido, se brinda opinión favorable al sustento con respecto al drenaje pluvial ya que según su Estudio de Mecánica de Suelos, el nodo no presenta niveles de agua que pueda afectar la estructura ni la funcionalidad de la misma. (...)"

Por lo tanto queda pendiente la subsanación de la observación en campo de acuerdo a los Planos As Builts presentados. 

25/03/2025 Jheferson Galoc: Informe 025-2023-MTC/24.10.04: Se mantiene la observación

Informe 017-2023-MTC/24.10.04: Observación se mantiene

Informe 356-2023-MTC/24.10: Se tiene contrapendiente a lado derecho de nodo donde requiere drenaje, aguas deben ser conducidas sin afectar a propietarios colindantes

Jaime Albarran Carta 02873-2024: Se verifica acreditaciones de fecha 30/09/2025  con las fotos del la subsanacion del murete del medidor electrico correspondiente al voladizo. 
Sin embargo queda pendiente las acrditaciones de la falta de drenaje pluvial alrededor del nodo'),
  ('OCI-0351', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia pedestales con presencia de moho y sin pintar

Jheferson Galoc 29/01/2025 Mediante la carta GL-01068-2024 el contratado indica lo siguiente "NO APLICA / Se entrego en buenas condiciones, el deterioro es propio del tiempo transcurrido, corresponde a la etapa de operación" asimismo, no se evidencia que se haya remitido, a la DSP,  evidencia de la subsanación, por lo cual, de acuerdo a los argumentos planteados por el Contratado corresponde a la DIOP evaluar los argumentos

Informe 025-2023-MTC/24.10.04: Se mantiene la observación

Informe 017-2023-MTC/24.10.04: Observación se mantiene

Informe 356-2023-MTC/24.10: Se mantiene'),
  ('OCI-0353', '19/06/2026 Alberto Llavilla GL-01264-2026/GNP: no presentan acreditaciones

19/05/2025 Jaime Albarran: : Mediante el Informe N° I000157-2025-MTC/24-DIOP-CING, la DIOP presenta los resultados de la evaluación a la Carta GL-00675-2025/GNP, indicando lo siguiente: "El Contratado presentó en su informe que la observación del distanciamiento de los pernos no aplica. En ese sentido, se brinda opinión favorable al sustento con respecto al hilo expuesto en el torque del perno en el pedestal de la torre, además de que no afecta la uniformidad del torque aplicado ni la resistencia de la unión atornillada.(...)"

Por lo tanto queda pendiente la subsanación de la observación en campo de acuerdo a los Planos As Builts presentados. 

16/04/2025 Jaime Albarran: Mendiante acreditación de la carta GL-00698-2025/GNP se verifica las siguientes acrditaciones: 
- Sustento tecnico de la observación
- Asi mismo segun informe  Informe N° I000157-2025-MTC/24-DIOP-CING la DIOP presenta los resultados de la evaluación a la Carta GL-00688-2025/GNP, indicando lo siguiente: "El Contratado presentó en su informe que la observación será corregida en la etapa de operación. En ese sentido, se brinda opinión favorable al sustento con respecto al perno en el pedestal de la torre, ya que no presenta un riesgo estructural porque ha sido ejecutado según lo aprobado en su Propuesta inicial. (...)". Con respecto a la subsanación se realizara en la etapa de operacion, por lo cual se mantiene la observación.

04/04/2025 Leslie Soto: Mediante el Informe N° I000157-2025-MTC/24-DIOP-CING, la DIOP presenta los resultados de la evaluación a la Carta GL-00688-2025/GNP, indicando lo siguiente: "El Contratado presentó en su informe que la observación será corregida en la etapa de operación. En ese sentido, se brinda opinión favorable al sustento con respecto al perno en el pedestal de la torre, ya que no presenta un riesgo estructural porque ha sido ejecutado según lo aprobado en su Propuesta inicial. (...)"

Por lo tanto queda pendiente la subsanación de la observación en la etapa de operación.

Informe 025-2023-MTC/24.10.04: Se mantiene la observación.
No se verificó torque por no tener la herramienta

Informe 017-2023-MTC/24.10.04: Observación se mantiene, No se verificó torque por no tener la herramienta

Informe 356-2023-MTC/24.10: No se verificó torque por no tener la herramienta

Jaime Albarran 24/01/2025 Carta 02873-2024: Se mantiene la observación.No se verifica acreditaciones con la utilizacion de  torque.'),
  ('OCI-0356', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia cable de pararrayo y conector AB con oxido

16/01/2026 Luis Cuzcano, Mediante  carta N° GL-02424-2025/GN contratado presentó fotografias de Pozo N° 03 y N° 01 sin embargo no se logra visualizar el estado de la varilla, cable desnudo y conectores AB debido a que estan bañados de grasa, asi mismo no presentan acreditaciones del proceso de tratamiento de retiro de oxido.
Por lo expuesto se mantiene la observacion.

Jheferson Galoc 29/01/2025 Mediante la carta GL-01068-2024 el contratado indica lo siguiente "NO APLICA / Se entrego en buenas condiciones, el deterioro es propio del tiempo transcurrido, corresponde a la etapa de operación" asimismo, no se evidencia que se haya remitido, a la DSP,  evidencia de la subsanación, por lo cual, de acuerdo a los argumentos planteados por el Contratado corresponde a la DIOP evaluar los argumentos

Informe 025-2023-MTC/24.10.04: Se mantiene la observación

Informe 017-2023-MTC/24.10.04: Observación se mantiene

Informe 356-2023-MTC/24.10: Se mantiene'),
  ('OCI-0361', '15/06/2026 Alberto Llavilla GL-01264-2026/GNP: No pre sentan acreditaciones, la observacion se mantiene.

29/5/2026 Alberto Llavilla GL-01077-2026/GNP: no presentan acreditaciones

04/04/2025 Leslie Soto: Mediante el Informe N° I000157-2025-MTC/24-DIOP-CING, la DIOP presenta los resultados de la evaluación a la Carta GL-00688-2025/GNP, indicando lo siguiente: "El Contratado presentó en su informe que la observación del distanciamiento de los pernos no aplica. En ese sentido, se brinda opinión favorable al sustento con respecto al hilo expuesto en el torque del perno en el pedestal de la torre, torque, además de que no afecta la uniformidad del torque aplicado ni la resistencia de la unión atornillada. (...)"

Por lo tanto queda pendiente la subsanación de la observación en campo contrastando los Planos As Builts presentados.

Jheferson Galoc 29/01/2025 Mediante la carta GL-01068-2024 el contratado indica lo siguiente "NO APLICA / Se esta duplicando la observación en la fila 270" asimismo, no se evidencia que se haya remitido, a la DSP,  evidencia de la subsanación, por lo cual, de acuerdo a los argumentos planteados por el Contratado corresponde a la DIOP evaluar los argumentos

Informe 025-2023-MTC/24.10.04: Se mantiene la observación

Informe 017-2023-MTC/24.10.04: Observación se mantiene

Informe 356-2023-MTC/24.10: Se mantiene'),
  ('D-3332', '16/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las barras MGB y SGB no se encuentran instaladas en el nodo, a demas los cables de puesta a tierra fueron cortados.

15/12/2025 Alberto Llavilla (Supervision Campo): Se evidencio que las barras no se encuentran instaladas en el nodo y hay cables de puesta a tierra cortados

6/9/2025 Alberto Llavilla (Supervisión Campo 030-2025-MTC/24.10-CSM): Se evidencio que los cables puesta a tierra y barras del nodo fueron robadas, el sistema de puesta a tierra del nodo esta comprometido.
 
 28/02/2025 Anderson Vasquez: Se revisó las acreditaciones del sexto grupo; en el cual se evidencia la instalación de las barras equipotenciales.
 Sin embargo, la observación persiste; debido a que el contratado no adjuntó planos eléctricos para verificar la ubicación de instalación, tipo y cantidad de las barras borneras equipotenciales"'),
  ('D-3335', '16/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las barras MGB y SGB no se encuentran instaladas en el nodo, a demas los cables de puesta a tierra fueron cortados.

15/12/2025 Alberto Llavilla (Supervision Campo): Se evidencio que las barras no se encuentran instaladas en el nodo y hay cables de puesta a tierra cortados

6/9/2025 Alberto Llavilla (Supervisión Campo 030-2025-MTC/24.10-CSM): Se evidencio que los cables puesta a tierra y barras del nodo fueron robadas, el sistema de puesta a tierra del nodo esta comprometido.
 
 28/02/2025 Anderson Vasquez: Se revisó las acreditaciones del sexto grupo; en el cual se evidencia la identificación de los cables en las barras equipotenciales
 Sin embargo, la observación persiste; debido a que el contratado no adjuntó planos eléctricos y plano unifilar para verificar la información adjunta en las etiquetas de los cables""'),
  ('D-3337', '16/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que las barras MGB y SGB no se encuentran instaladas en el nodo, a demas los cables de puesta a tierra fueron cortados.

15/12/2025 Alberto Llavilla (Supervision Campo): Se evidencio que las barras no se encuentran instaladas en el nodo y hay cables de puesta a tierra cortados

6/9/2025 Alberto Llavilla (Supervisión Campo 030-2025-MTC/24.10-CSM): Se evidencio que los cables puesta a tierra y barras del nodo fueron robadas, el sistema de puesta a tierra del nodo esta comprometido.
 
 28/02/2025 Anderson Vasquez: Se revisó las acreditaciones del sexto grupo; en el cual se evidencia la identificación de los cables en las barras equipotenciales
 Sin embargo, la observación persiste; debido a que el contratado no adjuntó planos eléctricos y plano unifilar para verificar la información adjunta en las etiquetas de los cables""'),
  ('D-3340', '16/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo no se conto con el instrumento para realizar las mediciones a los pozos a tierra, tambien se reviso acreditaciones presentadas por gilat pero tampoco se encontro evidencias de las mediciones, por lo tanto para la subsanacion de la observacion se requiere videos de 3 mediciones en 3 angulos distintos para cada medicion.

15/12/2025 Alberto Llavilla (Supervision Campo): Se evidencio que las barras no se encuentran instaladas en el nodo y hay cables de puesta a tierra cortados

6/9/2025 Alberto Llavilla (Supervisión Campo 030-2025-MTC/24.10-CSM): Se evidencio que los cables puesta a tierra y barras del nodo fueron robadas, el sistema de puesta a tierra del nodo esta comprometido.
 
 27/02/2025 Alberto Llavilla: Presentan protocolo spat y certificado de calibracion
 Sin embargo se observa lo siguiente:
 No presentan videos de la medicion de los pozos en los tres angulos y en las 3 distancias para cada angulo'),
  ('D-3349', '16/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el extintor se encuentra instalado pero los planos de seguridad presentados no muestran ningun extintor en ninguna de sus laminas, tampoco aparece en la leyenda del plano S-01, para la subsanacion de la observacion se requiere la presentacion de planos actualizados.'),
  ('H1-OC-75-2786', '16/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el acceo al nodo esta cubierto de maleza, lo cual dificulta el transito tampoco presentaron plano servidumbre de paso, para la subsanacion de la observacion se requiere la limpieza de la zona de transito para el acceo al nodo y el plano de acceso al nodo donde se evidencie el camino desde la trocha carrozable.'),
  ('H1-OC-75-2795', '16/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el plano de estructuras E-03 no muestra el detalle de como debe ir instalado los soportes de concertina sobre el porton de ingreso al nodo, en campo se evidencio que los 2 soportes se encuentran soldados, para la subsanacion se la observacion se requiere que presentan planos actualizados.

6/9/2025 Alberto Llavilla (Supervisión Campo 030-2025-MTC/24.10-CSM): Se evidencio que los soportes no fueron instalados correctamente'),
  ('H1-OC-75-2826', '16/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que la parte psoterior del nodo tiene empozamiento de agua, se requiere la implementacion de un dren pluvial en los laterales y parte posterior del nodo para la evacuacion de aguas empozadas, presentar fotos y videos para la correccion de la osbervacion

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-SP-75-233', '16/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el cable de puesta a tierra de las barras en torre no se encuentra instalado por lo tanto tampoco tiene tubo de proteccion, para la subsanacion de la observacion se requiere fotografias de la instalacion del cable de puesta a atierra en las 3 barras de la torre con su tubo de proteccion'),
  ('H1-SP-75-234', '16/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo se evidencio que el cable de puesta a tierra de las barras en torre no se encuentra instalado por lo tanto tampoco tiene tubo de proteccion, para la subsanacion de la observacion se requiere fotografias de la instalacion del cable de puesta a atierra en las 3 barras de la torre con su tubo de proteccion'),
  ('C-4208', '27/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
OBS se mantiene.

Luis Cuzcano (11/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('C-4220', '27/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
Identificacion no acorde a plano, 
OBS se mantiene. 

Luis Cuzcano (11/09/25)
Visita en campo:
Presintos no son de tipo banderilla
Se mantiene observacion.'),
  ('C-4222', '27/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
Identificacion no acorde a plano, 
OBS se mantiene. 

Luis Cuzcano (11/09/25)
Visita en campo:
Presintos no son de tipo banderilla
Se mantiene observacion.'),
  ('C-4224', '27/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
OBS se mantiene. 

Luis Cuzcano (11/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('H1-OC-100-2330', '27/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
OBS se mantiene.


Anderson Vasquez(GL-01880-2026)(7/9/2026): En dicha carta no adjuntan acreditaciones

Anderson Vasquez (12/6/2026)(GL-01077-2026/GNP): En dicha carta adjuntan  protocolo de verticalidad con panel fotográfico
SIn embargo, no adjuntan el  certificado de calibración

Jaime Albarran 9/4/2026: Se revisa la carta GL-00472-2026/GNP y se verifica:
- Declaracion jurada por falta de Protocolo de verticalidad.
Sin embargo se reguiere el protocolo de verticaliad, certificado de calibracion de equipo y reporte fotografico'),
  ('H1-OC-100-2336', '27/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
OBS se mantiene.

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Luis Cuzcano (09/09/25)
 Visita en campo: 0027-2025-MTC/24.10-CSM
 Se mantiene observacion'),
  ('H1-OC-100-2339', '08/12/2026 Luis Cuzcano GL-02584-2026/GNP: Presentan la misma acreditacion de carta anterior. Asimismo en visita al nodo el 27/11/26 se detecta fisuras y mal acabado de tarrajeo en columnas de porton.
OBS se mantiene.

27/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
OBS se mantiene.

Eduardo Tamariz - 3/11/2026 - Carta GL-2584-2026/GNP: Del documento acreditado (Sustento Técnico, noviembre 2025), se visualiza que el contratado sustenta la no intervención respecto al embolsamiento de la pintura, sin evidenciar su corrección. Dicho sustento no acredita la subsanación, toda vez que el embolsamiento corresponde a un defecto del acabado de la pintura. Se mantiene la observación.

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

Luis Cuzcano (11/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('H1-OC-100-2341', '27/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
OBS se mantiene.'),
  ('H1-OC-100-2351', '11/12/2026 Luis Cuzcano GL-02584-2026/GNP: Presentan fotografias fechadas 27/10/25 donde se visualiza la falta de terminal tipo C en escalerilla horizontal. Condicion que tambien se advierte en visita al nodo el 27/11/26.
OBS se mantiene.

27/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
OBS se mantiene.

Gustavo Roncal (05/05/2026) cartas  GL-01077-2026/GNP: De la inspeccion en gabinete se verifica acreditacion, Gilat no presenta foto del terminal tipo C en la escalerilla rack. Continua la observacion.

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

Luis Cuzcano (11/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('H1-OC-100-2368', '27/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
OBS se mantiene.

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Luis Cuzcano (09/09/25)
 Visita en campo: 0027-2025-MTC/24.10-CSM
 Se mantiene observacion'),
  ('H1-OC-100-2370', '27/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
OBS se mantiene.

Anderson Vasquez(GL-01264-2026)(16/10/2026): En dicha carta adjuntan Estudio de Mecánica de Suelos (EMS), memoria de cálculo para lso muros de contención M-1 y M-2.
Sin embargo, se observó que:
* Las figuras de dichos muros descritas en las memorias de cálculo, no tienen la misma estructura indicada en el plano asbuilt
* El factor de compresión de concreto de los muros de contención M-1 y M-2, no se indican en el plano de estructura ni en las memorias de cálculo

Jheferson Galoc 30/06/2026: el contratado remite documentación que tiene que ser contrastada con información de campo.'),
  ('H1-OC-100-2373', '27/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
OBS se mantiene.

Luis Cuzcano-(13/10/26)-(GL-02102-2026/GNP):
Presentan Memoria de calculo de muro de contension M1 y M2.
Sin embargo la observacion requiere Reporte del proceso constructivo de los muros de contencion M-1 y M-2.
Observacion se mantiene.

no presentó'),
  ('H1-OC-100-2375', '12/12/2026 Luis Cuzcano GL-02584-2026/GNP: Pendiente presentar reporte el mejoramiento realizado en cimentacion de muro de contención (20cm de over de 4" a 6" y 70cm de relleno controlado tipo GP).

27/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
OBS se mantiene.

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

GL-01930-2024/GNP. Muestra fotos donde se evidencia la colocacion del over y el material'),
  ('H1-OC-100-2382', '27/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
OBS se mantiene.

Luis Cuzcano (11/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('H1-SP-100-234', '12/12/2026 Luis Cuzcano GL-02584-2026/GNP: Presentan fotos del pozo sin embargo la observacion hace referecia a que falta un splitbolt en el cable de pararrayo en la parte donde termina la proteccion del tubo de PVC (a 1.80m de altura), la observacion se mantiene

27/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
OBS se mantiene.

4/5/2026 Alberto Llavilla GL-01077-2026/GNP: Presentan fotos del pozo sin embargo la observacion hace referecia a que falta un splitbolt en el cable de pararrayo en la parte donde termina la proteccion del tubo de PVC (a 1.80m de altura), la observacion se mantiene

19/01/2026 Alberto Llavilla GL-2024-2025:  La observacion hace referecia a que faltaa un splitbolt en el cable de pararrayo en la parte donde termina la proteccion del tubo de PVC, la observacion se mantiene

Luis Cuzcano (11/09/25)
 Visita en campo:
 Se mantiene observacion'),
  ('H1-SP-100-237', '27/11/2026 Luis Cuzcano N° 0056-2026-MTC/24.10-CSM IN SITU
OBS se mantiene.

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Luis Cuzcano (09/09/25)
 Visita en campo: 0027-2025-MTC/24.10-CSM
 Se mantiene observacion'),
  ('C-4233', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: Sin registro de verificación desde el NOC

23/7/2025 Alberto Llavilla (Supervisión en campo): Al abrir el shelter se verifico una temperatura de 30°C y se visualizo que el equipo no proporciona el aire frio para regular la temperatura al interior del shelter. Ademas se tiene el data log del rectificador donde se verifica la temperatura a lo largo del dia y se evidencia que la temperatura llega hasta 33°C.
 
 02/04/2025 Leslie Soto: Se ha teniendo en consideración la respuesta brindada por la Dirección de Ingeniería y Operaciones, a través del Memorando N° I002259-2025-MTC/24-DIOP, donde precisa que, la lectura del valor de temperatura señalado en el Protocolo de Climatización corresponde al parámetro que se visualiza de manera remota en el MULTISITE MONITOR, sin embargo desde el Terminal de Monitoreo de PRONATEL se verifica un registro de temperatura de 29°C, el cual se encuentra fuera del valor permitido (26°C).
 
 Roger Vega (12/03/2025): Presentaron en la carpeta "Probatorio complementario" captura del gestor del rectificador eltek con registro de temperatura de bateria, sin embargo la evaluacion que se realiza es al equipo de climatizacion por lo que es requerido contar con el registro de los valores del equipo de AA desde el NOC. Se mantiene la observacion.
 
 Anderson Vasquez (14/2/2025): Se revisó las acreditaciones del cuarto grupo; en el cual se evidencia la temperatura del shelter, in situ. Sin embargo la observación persiste, debido a que el item solicita realizar la prueba desde el NOC'),
  ('C-4249', '23/7/2025 Alberto Llavilla: Observación se mantiene. No se logro subir a torre para verificar las series de los equipos instalados.'),
  ('C-4250', '23/7/2025 Alberto Llavilla: Observación se mantiene. No se logro subir a torre para verificar la correcta instalacion de equipos y cableado.'),
  ('C-4251', '23/7/2025 Alberto Llavilla: Observación se mantiene. No se logro subir a torre para verificar el cableado de puesta a tierra del equipamiento y del cableado SFTP instalado.'),
  ('C-4252', '23/7/2025 Alberto Llavilla: Observación se mantiene. No se logro subir a torre para verificar el cableado SFTP instalado y su etiquetado.'),
  ('C-4253', '23/7/2025 Alberto Llavilla: Observación se mantiene. No se logro acceder a los equipos microondas instalados.'),
  ('C-4254', '23/7/2025 Alberto Llavilla: Observación se mantiene. No se logro acceder a los equipos microondas instalados.'),
  ('C-4256', '01/09/2026 Alberto Llavilla GL-02102-2026/GNP: no presentan acreditaciones

4/7/2025 Alberto Llavilla: Observación se mantiene. No se logro acceder a los equipos microondas instalados.'),
  ('C-4259', '23/7/2025 Alberto Llavilla: Observación se mantiene. No se logro realizar la prueba de todas las alarmas de energia dentro del shelter.'),
  ('C-4260', '23/7/2025 Alberto Llavilla: Observación se mantiene. No se logro realizar la prueba de descarga de baterias.'),
  ('C-4272', '23/7/2025 Alberto Llavilla: Observación se mantiene. Se verifica conectividad hacia la dirección IP del controlador de seguridad: No se logro acceder a los equipos.'),
  ('C-4273', '23/7/2025 Alberto Llavilla: Observación se mantiene. Se verifica una alarma cuando el sensor de aniego detecta inundación en el Shelter: No se logro acceder a los equipos.'),
  ('C-4274', '23/7/2025 Alberto Llavilla: Observación se mantiene. Se verifica una alarma cuando el sensor de puerta abierta detecta apertura de la puerta del Shelter: No se logro acceder a los equipos.'),
  ('C-4275', '23/7/2025 Alberto Llavilla: Observación se mantiene. Se verifica conectividad hacia la dirección IP del controlador de seguridad: No se logro acceder a los equipos.'),
  ('C-4277', '23/7/2025 Alberto Llavilla: Observación se mantiene. Se verifica una alarma cuando el sensor de puerta abierta detecta apertura de la puerta del Shelter: No se logro acceder a los equipos.'),
  ('C-4328', '23/7/2025 Alberto Llavilla: Observación se mantiene: Ubicación de Pozos a Tierra - De acuerdo a estudio de Resistividad y Planos'),
  ('C-4333', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que detalle en planos IE-03, IE-04 no coinciden con barras en campo

23/7/2025 Alberto Llavilla: No presentan planos AsBuilt actualizados para la validacion en campo.'),
  ('C-4339', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que etiquetas en cables de barras no coinciden con planos presentados

23/7/2025 Alberto Llavilla: No presentan planos AsBuilt actualizados para la validacion en campo.'),
  ('H1-OC-100-2388', 'Luis Cuzcano (11/11/26)-(GL-02584-2026/GNP):
Presentan protocolo de verticalidad y certificado de calibración
SIn embargo, no adjuntan panel fotográfico.

Anderson Vasquez (12/6/2026)(GL-01077-2026/GNP): En dicha carta adjuntan  protocolo de verticalidad y certificado de calibración
SIn embargo, no adjuntan panel fotográfico

Jaime Albarran 9/4/2026: Se revisa la carta GL-00472-2026/GNP y se verifica:
- Declaracion jurada por falta de Protocolo de verticalidad.
Sin embargo se reguiere el protocolo de verticaliad, certificado de calibracion de equipo y reporte fotografico'),
  ('H1-OC-100-2396', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan declaracion jurado donde indican que "Estos efectos principalmente son de carácter estético, asociados a las condiciones climáticas de la región del Amazonas, sin que ello comprometa la integridad estructural ni la funcionalidad de los elementos estructurales", sin embargo para la subsanacion de la observacion se requieren fotografias del correcto pintado de los muros del nodo por lo tanto se mantiene la observacion

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidecia muros con embolsamiento y descascaramiento de pintura

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.'),
  ('H1-OC-100-2397', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan declaracion jurado donde indican que "Estos efectos principalmente son de carácter estético, asociados a las condiciones climáticas de la región del Amazonas, sin que ello comprometa la integridad estructural ni la funcionalidad de los elementos estructurales", sin embargo para la subsanacion de la observacion se requieren fotografias del correcto pintado de los muros del nodo por lo tanto se mantiene la observacion

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidecia muros con embolsamiento y descascaramiento de pintura

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.'),
  ('H1-OC-100-2398', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidecia que Falta liberar en su totalidad las juntas de dilatación entre de losa de ingreso, dados de barras, losa Shelter y luego aplicar sikaflex.'),
  ('H1-OC-100-2401', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidecia descascarmaiento de pintura y oxido en la puerta'),
  ('H1-OC-100-2402', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidecia descascarmaiento de pintura y oxido en la puerta'),
  ('H1-OC-100-2415', 'Alberto Llavilla GL-01657-2026/GNP 24/07/2026: Presentan sustento del uso del clamp para el cable de paararrayos sin embargo NO PRESENTAN PLANOS (IE-05), ya que esta fue la observacion: "Actualizar en planos IE5 el detalle del tipo de aislador instalado en campo.", para subsanar la observacion se requiere
-PLANO IE-05 ACTUALIZADO CON EL TIPO DE AISLADOR INSTALADO EN CAMPO

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que no fue actualizado planos IE-05 el detalle del tipo de aislador de cable de pararrayos instalado en campo.

4/6/2026 Jaime Albarran: Se revisa la carta GL-01264-2026/GNP y se verifica planos, sin embargo los aisladores instalados en campo no esta de acuerdo a planos'),
  ('H1-OC-100-2416', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan declaracion jurada donde indican que "no afectan estructuralmente a la torre debido a que la protección principal está garantizada por el  galvanizado en caliente, el cual continúa cumpliendo su función anticorrosiva" sin embargo para la subsanacion de la observacion se requiere evidencia fotografica actualizada de la torre con la pintura en buen estado

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que torre requiere retoque de pintura

Jaime Albarran 31/03/2026: Se revisa la carta GL-00472-2026/GNP y se verifica que el contratista sustento sobre el pintado de la torre el cual indica que no afectan a la estrucuralmente a la torre,  sin embargo se requiere reporte fotografico donde se evidencie el correcto acabado de pintura de la torre.'),
  ('H1-SP-100-242', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 04/07/2026: se evidencia que falta instalar jumper entre escalerillas.

23/7/2025 Alberto Llavilla: Observación se mantiene'),
  ('D-4113', 'Anderson Vasquez(14/9/2025): Se realizó la visita en campo. Donde se evidenció que el shelter presenta manchas y moho'),
  ('D-4120', 'Anderson Vasquez(14/9/2025): Se realizó la visita en campo. Donde se evidenció que falta sellar cuello de ganso'),
  ('D-4130', 'Anderson Vasquez(14/9/2025): Se realizó la visita en campo. Donde se evidenció que existen tuberías por encima del nivel del ripio'),
  ('D-4132', 'Anderson Vasquez(14/9/2025): Se realizó la visita en campo. Donde se evidenció que los circuitos, no cuentan con etiquetado de identificación en cajas de pase'),
  ('D-4133', 'Anderson Vasquez(14/9/2025): Se realizó la visita en campo. Donde se evidenció que las luminarias de patio no se encuentran operativas'),
  ('D-4137', 'Anderson Vasquez(14/9/2025): Se realizó la visita en campo. Donde se evidenció que las luminarias de patio no se encuentran operativas'),
  ('D-4146', 'Anderson Vasquez(14/9/2025): Se realizó la visita en campo. Donde se evidenció que la barra AGB, no cuenta con conexión de cables a tierra'),
  ('D-4149', 'Anderson Vasquez(14/9/2025): Se realizó la visita en campo. Donde se evidenció que los cables a tierra ubicados en las cajas de pase, no se encuentran identificadas'),
  ('D-4150', 'Anderson Vasquez(14/9/2025): Se realizó la visita en campo. Donde se evidenció que:
 * Las barras borneras MGB-1 y MGB-1 no estan deacuerdo a lo indicado en el plano unifilar
 * La barra AGB, no cuenta con conexión de cables a tierra'),
  ('D-4155', 'Anderson Vasquez(14/9/2025): Se realizó la visita en campo. Donde se evidenció que existen tuberías instaladas por encima del ripio'),
  ('D-4156', 'Anderson Vasquez(14/9/2025): Se realizó la visita en campo. Donde se evidenció que:
 * Las barras borneras MGB-1 y MGB-1 no estan deacuerdo a lo indicado en el plano unifilar
 * La barra AGB, no cuenta con conexión de cables a tierra'),
  ('D-4158', 'Anderson Vasquez(14/9/2025): Se realizó la visita en campo. Donde se evidenció que los conectores AB, se encuentran oxidados'),
  ('D-4165', 'Anderson Vasquez(14/9/2025): Se realizó la visita en campo. Donde se evidenció que el cuello de ganso no se encuentra sellado'),
  ('D-4166', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP:  presentan fotos de las barras RF en torre con etiquetas en sus cables de tierra queda pendiente presentar evidencia fotografica de la puesta a tierra de los equipos en la torre, se debe presentar fotos de las puestas a tierra con etiquetas legibles de los equipos outdoor en la torre, por lo tanto la observacion se mantiene

4/5/2026 Alberto Llavilla GL-01077-2026/GNP: presentan fotos de las barras RF en torre la observacion corresponde al protocolo de pruebas por lo tanto la observacion hace referencia a la puesta a tierra de los equipos en la torre, se debe presentar fotos de las puestas a tierra con etiquetas legibles de los equipos outdoor en la torre.

15/1/2026 Alberto Llavilla GL-2024-2025: La observacion corresponde al protocolo de pruebas por lo tanto la observacion hace referencia a la puesta a tierra de los equipos en la torre, se debe presentar fotos de las puestas a tierra con etiquetas legibles de los equipos outdoor en la torre.

ALLAVILLA  24/3/2025 - presentan fotos de las barras rf pero no se aprecia la puesta a tierra desde los equipos en la torre y sus etiquetas legibles hasta la barra rf

ALLAVILLA  20/2/2025 - La observacion indica quelas etiquetas de las antenas son borrosas y no cuentqa con puesta a tierra'),
  ('D-4168', 'Anderson Vasquez(GL-02584-2026)(12/11/2026): En dicha carta adjuntan las mismas fotografías enviadas anteriormente en el link del BLOQUE 1

Anderson Vasquez (8/5/2026)(GL-01077-2026/GNP): En dicha carta adjuntan las mismas acreditaciones de la evaluación anterior

Anderson Vasquez (15/7/2025): Se reviso el link del BLOQUE 1. Donde adjunta capturas de pantalla, con fecha 26/6/2025, de los parametros de configuración. Sin embargo, no acreditan la capacidad de enlace de la  IAO AM-0271-IE01

Jheferson Galoc 31/03/2025 mediante las acreditaciones remitidas se evidencia la IAO AM-0271-IE01 en linea con niveles de recpción, sin embargo esta pendiente la verficaicón de otros parametros de configuración

05/02/2025 Leslie Soto: Se revisa acreditaciones de fecha 08 de enero de 2025, la observación se mantiene, no se cuenta con información respecto a la IAO AM-0271-IE01 (Nivel de Recepción; Capacidad de Enlace)'),
  ('D-4174', 'Jaime Albarran 30/11/2026: Se revisa la carta GL-02584-2026/GNP y se verifica instalacion de extntor segun planos

Anderson Vasquez (6/6/2026)(GL-01264-2026/GNP): En dicha carta adjuntan las mismas acreditaciones de la evaluación anterior

Anderson Vasquez (1/4/2026)(GL-00472-2026/GNP): En dicha carta adjuntan plano asbuilt
Sin embargo, no adjuntan fotografías respecto a la instalación del extintor de incendios"

Anderson Vasquez(14/9/2025): Se realizó la visita en campo. Donde se evidenció que:
 * El extintor de incendios, no se encuentra ubicado según plano asbuilt
 * El extintor se encuentra vigente
 * El extintor de incendios no cuenta con señaletica ni gabinete'),
  ('D-4175', '15/1/2026 Alberto Llavilla GL-2024-2025: No presentan evidencias para la subsanacion del item.
Se deben presentar planos y fotos del extintor con fecha de vencimiento vigente, señaletica y gabinete (el gabinete deben contar con puesta a tierra)

Anderson Vasquez(14/9/2025): Se realizó la visita en campo. Donde se evidenció que:
 * El extintor de incendios, no se encuentra ubicado según plano asbuilt
 * El extintor se encuentra vigente
 * El extintor de incendios no cuenta con señaletica ni gabinete
 
 Anderson Vasquez (6/3/2025): Se revisó las acreditaciones de la octava entrega, donde se verificó que el extintor instalado se encuentra vigente.
 Sin embargo, la observación persiste; debido a que el extintor no cuenta con señalitica ni gabinete'),
  ('H1-OC-25-1519', 'Ricardo Rosadio (08-01-2026): Gilat NO adjunta sustento en carta GL-2424-2025/GNP

Falta adjuntar sustento fotografico de las medidas tomadas en campo para poder verificar los medidas indicadas en los planos asbuilt'),
  ('H1-OC-25-1524', 'Ricardo Rosadio (08-01-2026): Gilat NO adjunta sustento en carta GL-2424-2025/GNP

Falta adjuntar sustento fotografico de las medidas tomadas en campo para poder verificar los medidas indicadas en los planos asbuilt'),
  ('H1-OC-25-1525', 'Ricardo Rosadio (08-01-2026): Gilat NO adjunta sustento en carta GL-2424-2025/GNP

Falta adjuntar sustento fotografico de las medidas tomadas en campo para poder verificar los medidas indicadas en los planos asbuilt'),
  ('H1-OC-25-1526', 'Ricardo Rosadio (08-01-2026): Gilat NO adjunta sustento en carta GL-2424-2025/GNP

Falta adjuntar sustento fotografico de las medidas tomadas en campo para poder verificar los medidas indicadas en los planos asbuilt'),
  ('H1-OC-25-1532', 'Ricardo Rosadio (08-01-2026): Gilat NO adjunta sustento en carta GL-2424-2025/GNP

Anderson Vasquez(14/9/2025): Se realizó la visita en campo. Donde se evideció que la losa de ingreso presenta quiñes
 
Sonia Haro (GL-2800-2021): Gilat NO adjunta sustento'),
  ('H1-OC-25-1533', 'Ricardo Rosadio (08-01-2026): Gilat NO adjunta sustento en carta GL-2424-2025/GNP

No se adjuntan sustento fotografico de las medicones realizadad en campo para poder revisar las medidas acotadas en los planos asbuilt'),
  ('H1-OC-25-1535', 'Luis Cuzcano (05/11/2026) : Se evalua carta GL-02584-2026/GNP: Contratado presenta sustento general sobre el pintado de la torre el cual indica que no afectan a la estrucuralmente a la torre,  sin embargo se requiere reporte fotografico actualizado, donde se evidencie el correcto acabado de pintura de la torre.

Jaime Albarran 31/03/2026: Se revisa la carta GL-00472-2026/GNP y se verifica que el contratista sustento sobre el pintado de la torre el cual indica que no afectan a la estrucuralmente a la torre,  sin embargo se requiere reporte fotografico donde se evidencie el correcto acabado de pintura de la torre.

Ricardo Rosadio (08-01-2026): Gilat NO adjunta sustento en carta GL-2424-2025/GNP

Anderson Vasquez(14/9/2025): Se realizó la visita en campo. Donde se evideció que la torre requiere aplicar pintura
 
 Sonia Haro (GL-2800-2021):  Se requiere adjuntar videos donde se visualice el retoque de pintura y mediciones /Se requiere supervisión presencial'),
  ('H2-IAO-25-275', 'Anderson Vasquez(GL-02584-2026)(5/11/2026): En dicha carta adjuntan las mismas acreditaciones de la carta anterior evaluada

Anderson Vasquez (18/6/2026)(GL-01077-2026/GNP): En dicha carta adjuntan las mismas acreditaciones de la evaluación anterior

Eduardo Tamariz(01/12/2025): Se verifico que los valores SPAT de los pozos 1 y 2 estan correctos segun las acreditaciones enviadas, sin embargo, no se encuentra sustentada la observación referente al sangrado del SPAT para el aterramiento del mástil. Se solicita la corrección de esta instalación o, en su defecto, el sustento técnico documentado que justifique su diseño actual.

24/3/2025 Jaime Albarran: "Se revisa la carta GL-00314-2025/GNP y se verifica las siguientes acreditaciones:
- Medicion del pozo 1 menor a 5 ohms
- Medición del pozo 2 menor a 5 ohms
- Certificado de calibración
- Fotos Panoramicas del SPAT "
Sin embargo no se observa evidencia de la observacion: Se observa la derivación de la conexión del SPAT (sangrado) para aterramiento del mástil, está a una altura muy baja y propenso a ser daña por posible inundación producto de lluvias" . Se mantiene observación'),
  ('C-4385', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logro validar e funcionamiento de la chapa electrica porque los lectoress de tarjeta no funcionan ademas la puerta se encuentra descuadrada

Luis Cuzcano (25-05-2026) GL-01077-2026/GNP: 
Presentan fotografias de cerradura.
Sin embargo la observacion se refiere a problemas en la funcionalidad, por lo que se solicita video de operatividad de la Cerradura electromecanica.
Observacion se mantiene.

14/01/2026 Luis Cuzcano se realizo evaluacion de acreditaciones presentadas mediante carta N° GL-2424-2025/GNP.
Presentan fotografias de cerradura.
Sin embargo la observacion se refiere a problemas en la funcionalidad, por lo que se solicita video de operatividad de la Cerradura electromecanica.
Observacion se mantiene.'),
  ('C-4389', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los lectores de tarjeta se encuentran averiados

Luis Cuzcano (25-05-2026) GL-01077-2026/GNP: .
Acreditacion no corresponde al ITEM.
Se solicita video de prueba de El lector RFID de salida a través de una tarjeta RFID autorizada permite la apertura de la puerta principal.
Observacion se mantiene.

14/01/2026 Luis Cuzcano se realizo evaluacion de acreditaciones presentadas mediante carta N° GL-2424-2025/GNP.
Acreditacion no corresponde al ITEM.
Se solicita video de prueba de El lector RFID de salida a través de una tarjeta RFID autorizada permite la apertura de la puerta principal.
Observacion se mantiene.'),
  ('C-4400', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los lectores de tarjeta se encuentran averiados

Anderson Vasquez (3/6/2026)(GL-01077-2026/GNP): En dicha carta adjuntan las mismas acreditaciones de la evaluación anterior

Anderson Vasquez (7/5/2026)(GL-01077-2026/GNP): En dicha carta adjuntan las mismas acreditaciones de las evaluaciones anteriores

Anderson Vasquez (15/7/2025): Se revisó el link del BLOQUE 1. Donde adjunta captura de pantalla, con fecha 27/1/2025, del registro de intento de salida con tarjeta no autorizada Sin embargo, el protocolo solicita registro de ingreso atraves de una tarjeta autorizada

Jheferson Galoc 28/03/2025 mediante el gestor DSS se evidencia la integración del nodo y el reporte de alarmas 

Luis Cuzcano 19/03/2025 acreditacion insuficiente, es necesario pantallazo del gestor DSS desde el NOC del registro de intentos de ingresos con tarjeta RFID no autorizado, por lo que la observacion se mantiene.

Luis Cuzcano 22/1/2025 Se revisa acreditaciones, fotografias y videos georeferenciadas fechadas el 05/01/2025, acreditaciones insuficientes, se necesita pantallazo del gestor DSS desde el NOC del registro de intentos de ingresos con tarjeta RFID no autorizado, por lo que la observacion se mantiene."

Roger Vega (24/03/2025): presentaron en la carpeta "Probatorio complementario" una captura de pantalla desde el DSS (gestor del NOC) donde no se aprecia un registro de ingreso (IN) con tarjeta valida (valid swipe), en la hora que se llevo a cabo la prueba 12:53 del 18/12/2024 (hora y fecha en la cual se realizo la prueba en campo). Se registra eventos de intento de  salida invalida (OUT) desde las 13:02. Se mantiene la observacion.

Luis Cuzcano (15/01/2025):Se revisa acreditaciones, video y fotografias  georeferenciadas fechadas el 18/12/2024, acreditaciones enviadas muestran apertura de puerta principal mediante tarjet RFID autorizada, sin embargo el item hece referencia al registro de estos eventos en el gestor, se necesita pantallazos desde el NOC, para validar este registro.'),
  ('C-4427', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la ubicacion de la barra AGB y EGB no coinciden con los planos presentados'),
  ('C-4430', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la cantidad de cables y etiquetas instalada sen las barras borneras no coinciden con planos presentados, los planos a revisar son IE-03, IE.04 y IE.06'),
  ('C-4434', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la cantidad de cables y etiquetas instalada sen las barras borneras no coinciden con planos presentados, los planos a revisar son IE-03, IE.04 y IE.06'),
  ('H1-OC-75-2947', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que todos los muros, columnas, vigas y sobrecimientos del nodo se encuentran tarrajeadas pero la pintura se esta desprendiendo y presentan moho

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-75-2948', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que todos los muros, columnas, vigas y sobrecimientos del nodo se encuentran tarrajeadas pero la pintura se esta desprendiendo y presentan moho

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-75-2950', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que todos los muros, columnas, vigas y sobrecimientos del nodo se encuentran tarrajeadas pero la pintura se esta desprendiendo y presentan moho

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-75-2951', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que todos los muros, columnas, vigas y sobrecimientos del nodo se encuentran tarrajeadas pero la pintura se esta desprendiendo y presentan moho

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-75-2952', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que todos los muros, columnas, vigas y sobrecimientos del nodo se encuentran tarrajeadas pero la pintura se esta desprendiendo y presentan moho'),
  ('H1-OC-75-2953', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que todos los muros, columnas, vigas y sobrecimientos del nodo se encuentran tarrajeadas pero la pintura se esta desprendiendo y presentan moho

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-75-2954', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los sobrecimientos exteriores no se encuentran expuestos'),
  ('H1-OC-75-2955', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que todos los muros, columnas, vigas y sobrecimientos del nodo se encuentran tarrajeadas pero la pintura se esta desprendiendo y presentan moho

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-75-2956', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que todos los muros, columnas, vigas y sobrecimientos del nodo se encuentran tarrajeadas pero la pintura se esta desprendiendo y presentan moho

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-75-2957', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que todos los muros, columnas, vigas y sobrecimientos del nodo se encuentran tarrajeadas pero la pintura se esta desprendiendo y presentan moho

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-75-2958', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que todos los muros, columnas, vigas y sobrecimientos del nodo se encuentran tarrajeadas pero la pintura se esta desprendiendo y presentan moho

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-75-2959', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que todos los muros, columnas, vigas y sobrecimientos del nodo se encuentran tarrajeadas pero la pintura se esta desprendiendo y presentan moho

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-75-2960', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las tuberias de drenaje estan rotas'),
  ('H1-OC-75-2963', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el porton de ingreso fue insstalado a corde a planos presentados

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-75-2967', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la masilla de lapuerta se esta deprendiendo junto con la pintura

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-OC-75-2968', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la masilla de lapuerta se esta deprendiendo junto con la pintura

Anderson Vasquez (14/4/2026)(GL-00472-2026/GNP): En dicha carta adjuntan sustento de la puerta en el cual indica: Se determina que los elementos están cumpliendo adecuadamente su función, sin representar riesgo para la operación de la infraestructura, por lo tanto, no es necesario ejecutar labores de mantenimiento o recubrimiento en las puertas de ingreso en este momento.
Sin embargo, se requiere fotos donde se muestre la subsanación respecto a la mejora del masillado de la puerta principal'),
  ('H1-OC-75-2970', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logro validar e funcionamiento de la chapa electrica porque los lectoress de tarjeta no funcionan ademas la puerta se encuentra descuadrada'),
  ('H1-OC-75-2972', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logro evidenciar si el terreno se encuentra nivelado por esceso de vegetacion en el interior'),
  ('H1-OC-75-2974', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que no presentan planos de estructuras metalicas de la torre para verificar

19/8/2026 Jaime Albarran: Se revisa la carta GL-01657-2026/GNP y se verifica fotos y video de la torre con las diagonales completas'),
  ('H1-OC-75-2976', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que no presentan planos de estructuras metalicas de la torre para verificar'),
  ('H1-OC-75-2977', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio la torre tiene pressencia de moho y hongos, se requiere limpieza y repintado (en las zonas donde se necesite)

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.'),
  ('H1-SF-100-80', '24/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logro validar e funcionamiento de la chapa electrica porque los lectoress de tarjeta no funcionan ademas la puerta se encuentra descuadrada

Luis Cuzcano (25-05-2026) GL-01077-2026/GNP: Presentan fotografias georeferenciadas de instalacion de cerradura electromagnetica, sin embargo no presentan video de operatividad.
Observacion se mantiene. 

18/8/2025 Jaime Albarran: Se revisa acreditaciones y se verifica que no se cargaron acreditaciones de la operatividad de la cerradura electromagnetica'),
  ('C-4477', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 03/07/2026: no se logro verificar parametros

31/03/2025 Jheferson Galoc a traves de la información remitida del enlace microondas, se evidencia las siguientes caracteristicas RSS (HBS RSS -67 dBm SU -59dBm) Capacidad de Canal (DL 107 Mbps UL89.9 Mbps) por lo cual la capacidad requerida en el SiZing para el nodo correspondiente (39 Mbps) ha sido superada ampliamente, sin embargo aun se requiere atender la diferencia entre el nivel de recepción encontrado en campo y el nivel de recepción planificado

28/03/2025. Mentor Chauca: Se realiza la supervison en campo y se observa que el nivel de RSS es de -62dBm, sin embargo el calculo de diseño indica -51.83dBm, por lo que el estado de OBSERVADO se mantiene.

21/03/2025 Alberto Llavilla: Se revisó las acreditaciones adjuntas en el grupo 13, donde presentan una potencia de recepción de -67 dBm, es distinto al cálculo de diseño (-51.83 dBm)'),
  ('H1-OC-100-2440', 'Anderson Vasquez(GL-01880-2026)(7/9/2026): En dicha carta no adjuntan acreditaciones

Anderson Vasquez (12/6/2026)(GL-01077-2026/GNP): En dicha carta adjuntan  protocolo de verticalidad con panel fotográfico
SIn embargo, no adjuntan el  certificado de calibración

Jaime Albarran 9/4/2026: Se revisa la carta GL-00472-2026/GNP y se verifica:
- Declaracion jurada por falta de Protocolo de verticalidad.
Sin embargo se reguiere el protocolo de verticaliad, certificado de calibracion de equipo y reporte fotografico'),
  ('H1-OC-100-2449', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 03/07/2026: se evidencio columas del porton se encuentran en mal estado, tarrajeo se esta desprendiendo y presenta fisuras

Informe contempla fotos sin codificacion ni coordenadas del nodo a fin de corroborar  que pertenecen al nodo, asi como la fecha, segun la ultima visita del 20-07-24 las columnas seguian presentando fisramientos a pesar de haber sido resanadas antes'),
  ('H1-OC-100-2450', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 03/07/2026: se evidencio columas del porton se encuentran en mal estado, tarrajeo se esta desprendiendo y presenta fisuras'),
  ('H1-OC-100-2451', 'Anderson Vasquez(GL-02584-2026)(10/11/2026): En dicha carta adjuntan ficha técnica del ladrillo utilizado en campo. No adjuntan fotografías de la subsanación de eflorescencia

Anderson Vasquez(GL-01264-2026)(12/10/2026): En dicha carta adjuntan fotografías del año 2024. Se requieren probatorios posteriores a la fecha de la ultima supervisión en campo

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 03/07/2026: se evidencio muros, columnas y vigas con  salitre, desprendimiento y embolsamiento de pintura

Jheferson Galoc 30/06/2026: el contratado remitio documentación que debe ser corroborada con información de campo'),
  ('H1-OC-100-2452', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 03/07/2026: se evidencio muros, columnas y vigas con  salitre, desprendimiento y embolsamiento de pintura'),
  ('H1-OC-100-2453', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan declaracion jurado donde indican que "Estos efectos principalmente son de carácter estético, asociados a las condiciones climáticas de la región del Amazonas, sin que ello comprometa la integridad estructural ni la funcionalidad de los elementos estructurales", sin embargo para la subsanacion de la observacion se requieren fotografias del correcto pintado de los muros del nodo por lo tanto se mantiene la observacion

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 03/07/2026: se evidencio muros, columnas y vigas con  salitre, desprendimiento y embolsamiento de pintura

Luis Cuzcano (17/04/26) mediante carta GL-0161-2026/GNP: 
Presentan sustento técnico, en el cual, indican que la presencia de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.

13/12/2025 Alberto Llavilla (Supervision Campo): Se evidencia embolsamiento de pintura en las paredes internas y externas alrededor de todas las paredes del nodo'),
  ('H1-OC-100-2455', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 03/07/2026: se evidencio que juntas de dilatacionm en muros no tienen sikaflex'),
  ('H1-OC-100-2458', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan una imagen del plano IE-03, lo cual no tiene nada que ver con la observacion, se requiere fotografias actuales de la pintura del porton de ingreso al nodo en optimas condiciones, por lo tanto la observacion se mantiene.

Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 03/07/2026: se evidencia pintura desprendiendose del porton

Gustavo Roncal (06/05/2026) cartas  GL-01077-2026/GNP: De la inspeccion en gabinete se verifica acreditacion, Gilat no presenta sustento probatorio. Continua la observacion.

16/4/2026 Alberto Llavilla GL-00472-2026/GNP: presentan una imagen del plano de instalaciones electricas lo cual no tiene nada que ver con la observacion, para la subsanacion de la observacion se requiere fotos actuales del correcto pintado de la puerta de ingreso

13/12/2025 Alberto Llavilla (Supervision Campo): Se evidencia embolsamiento, eflorescencia y desprendimiento de pinturaen las paredes internas y externas alrededor de todas las paredes del nodo5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan'),
  ('H1-OC-100-2494', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 03/07/2026: se evidencia que drenaje pluvial alrededor del nodo no fue construido'),
  ('H1-OC-100-2507', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 03/07/2026: se evidencio columas del porton se encuentran en mal estado, tarrajeo se esta desprendiendo y presenta fisuras'),
  ('H2-IAO-75-249', 'Luis Cuzcano(07/04/2025) mediante carta GL-0657-2025/GNP contratado presentó como  acreditacion :
* Constancia de Fuerza Mayor firmado el 04/03/2025 por representante del Centro de Salud SACHAPOYAS, informando que por Reconstruccion del Establecimiento, desmontaron los equipos (Mastil, Antena, SPAT y equipamiento del proyecto).
Por lo que a la fecha continua el IAO sin servicio.'),
  ('H2-IAO-75-250', 'Luis Cuzcano(07/04/2025) mediante carta GL-0657-2025/GNP contratado presentó como  acreditacion :
* Constancia de Fuerza Mayor firmado el 04/03/2025 por representante del Centro de Salud SACHAPOYAS, informando que por Reconstruccion del Establecimiento, desmontaron los equipos (Mastil, Antena, SPAT y equipamiento del proyecto).
Por lo que a la fecha continua el IAO sin servicio.'),
  ('H2-IAO-75-251', 'Luis Cuzcano(07/04/2025) mediante carta GL-0657-2025/GNP contratado presentó como  acreditacion :
* Constancia de Fuerza Mayor firmado el 04/03/2025 por representante del Centro de Salud SACHAPOYAS, informando que por Reconstruccion del Establecimiento, desmontaron los equipos (Mastil, Antena, SPAT y equipamiento del proyecto).
Por lo que a la fecha continua el IAO sin servicio.'),
  ('H2-IAO-75-252', 'Luis Cuzcano(07/04/2025) mediante carta GL-0657-2025/GNP contratado presentó como  acreditacion :
* Constancia de Fuerza Mayor firmado el 04/03/2025 por representante del Centro de Salud SACHAPOYAS, informando que por Reconstruccion del Establecimiento, desmontaron los equipos (Mastil, Antena, SPAT y equipamiento del proyecto).
Por lo que a la fecha continua el IAO sin servicio.'),
  ('H2-IAO-75-257', 'Luis Cuzcano(07/04/2025) mediante carta GL-0657-2025/GNP contratado presentó como  acreditacion :
* Pantallazos de pruebas fechados el 19/05/2024 de Ping con 60 paquetes enviados desde el IAO al:
 -Servidor del NOC de ACCESO IP. 172.17.60.21. (Latencia Promedio 23ms, Packetloss 0%) 
- Servidor DNS de Google 8.8.8.8 (Latencia Promedio 67ms, Packetloss 0%).
Sin embargo en los pantallazos no existe ninguna evidencia que certifique que estan pruebas pertenescan del IAO AM-0273-IE01.
Por lo expuesto la observacion se mantiene.'),
  ('C-4701', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 03/07/2026: Se evidencio palno IE-04 indica que las cajas de los pozos son cuadradas y de concreto pero en campo se evidencio que son circulares y de pvc'),
  ('C-4705', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 03/07/2026: se evidencio que plano IE-03 no muestra a que pozo se conecta las barras'),
  ('C-4708', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 03/07/2026: se evidencio que cables en barras no cuentan con identificacion'),
  ('C-4710', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 03/07/2026: se evidencio que cables en barras no cuentan con identificacion'),
  ('H1-OC-100-2513', 'Anderson Vasquez(GL-01880-2026)(7/9/2026): En dicha carta no adjuntan acreditaciones

Anderson Vasquez (12/6/2026)(GL-01077-2026/GNP): En dicha carta adjuntan  protocolo de verticalidad con panel fotográfico
SIn embargo, no adjuntan el  certificado de calibración

Jaime Albarran 9/4/2026: Se revisa la carta GL-00472-2026/GNP y se verifica:
- Declaracion jurada por falta de Protocolo de verticalidad.
Sin embargo se reguiere el protocolo de verticaliad, certificado de calibracion de equipo y reporte fotografico'),
  ('H1-OC-100-2560', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 03/07/2026: se evidencia canal en el frontis del nodo donde se acumula el agua de lluvia'),
  ('H1-OC-100-2563', 'Alberto Llavilla 0043-2026-MTC/24.10-CSM (Supervision campo) 03/07/2026: se evidencia canal en el frontis del nodo donde se acumula el agua de lluvia, falta realizar limpieza en el frontis del nodo'),
  ('H2-IAO-75-263', 'Luis Cuzcano (20/07/26) carta GL-01657-2026/GNP:
Presentan un pantallazo fechado 04/06/26 del status ON LINE del Acces Point de la IAO.
Se considera acreditacion insuficiente, es necesario pantallazo del tráfico en tiempo real del AP (Tx/Rx, throughput).

Luis Cuzcano(07/04/2025) mediante carta GL-0657-2025/GNP contratado presentó como  acreditacion :
* Constancia de Fuerza Mayor firmado el 04/03/2025 por representante del Centro de Salud de Pona Alta, informando que por Reconstruccion del Establecimiento, desmontaron los equipos (Mastil, Antena, SPAT y equipamiento del proyecto).
Por lo que a la fecha continua el IAO sin servicio.'),
  ('H2-IAO-75-264', 'Anderson Vasquez(GL-02584-2026)(5/11/2026): En dicha carta adjuntan las mismas acreditaciones de la carta anterior evaluada

4/5/2026 Alberto Llavilla GL-01077-2026/GNP: presentan las mismas fotos y video de la carta anterior, se mantiene la observacion

Alberto Llavilla 05/01/2026 GL-2024-2025: Adjuntan fotos y video de mastil con el pararrayos y el cable instalado, asi mismo hacen referencia al radio de curvatura del cable de pararayos, sin embargo la observacion indica "Radio de protección del pararrayo no cubre equipos", se debe presentar video donde se evidencie que los equipos internos (switch, computadoras, etc) se encuentran entro del radio de proteccion del pararrayos (parrayos en techo y equipos internos, exactamente debajo del parrrayos), la observacion se mantiente.'),
  ('C-4728', '11/09/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo, sin embargo no se cuenta con llave del shelter para las pruebas'),
  ('C-4738', '11/09/2025 Jaime Albarran (028-2025-MTC/24.10-CSM):Se evalua en campo y se verica:
 Barra MGB identificacion de cables no esta de acuerdo a planos.
 Barra SGB 2 identificacion de cables no esta de acuerdo a planos.
 Barra SGB1 identificacion de cables no esta de acuerdo a planos.
 Barra EGB no permite verificar, no se cuenta con llave del shelter'),
  ('H1-OC-100-2687', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan un documento "aseguramiento y control de la calidad metales ingenieria y construccion" sin embargo:
➜El documento presentado hace referencia a una inspeccion de espesores de recubrimiento de la pintura pero esta fue realizada cuando la torre no estaba armada en campo; se debe presentar un protocolo de las pruebas ejecutadas de medicion de eps en campo, se debe realizar nuevamente y presentar el protocolo con el certificado de calibracion del equipo utilizado, asi mismo si la pintura ya no se encuentra en optimas condiciones se debe realizar el pintado nuevamente y presentar evidencias

26/05/2026 Alberto Llavilla GL-01077-2026/GNP: presentan un documento "aseguramiento y control de la calidad metales ingenieria y construccion" sin embargo:
➜El documento presentado hace referencia a una inspeccion de espesores de recubrimiento de la pintura pero esta fue realizada cuando la torre no estaba armada en campo; se debe presentar un protocolo de las pruebas ejecutadas de medicion de eps en campo, se debe realizar nuevamente y presentar el protocolo con el certificado de calibracion del equipo utilizado, asi mismo si la pintura ya no se encuentra en optimas condiciones se debe realizar el pintado nuevamente y presentar evidencias


16/4/2026 Jaime Albarran:  Se revisa acreditaciones de la carta GL-00161-2026/GNP y se verifica: declaracion jurada de Espesor de pelicula seca firmado por el Ing Jhonatan Fernandez Rodriguez en el cual indica: O que las torres del proyecto cumplieron con las especificaciones técnicas, controles de calidad y protocolos de medición de espesor de película seca (EPS) exigidos, cualquier observación posterior obedece a condiciones ambientales y al tiempo de servicio, siendo los futuros retoques parte del mantenimiento periódico programable

Sin embargo se requiere las pruebas realizadas en campo con el equipo para la validacion correspondientes'),
  ('H1-OC-100-2708', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan un documento "aseguramiento y control de la calidad metales ingenieria y construccion" sin embargo:
➜El documento presentado hace referencia a una inspeccion de espesores de recubrimiento de la pintura pero esta fue realizada cuando la torre no estaba armada en campo; para la subsanacion de la observacion se debe presentar un protocolo de las pruebas ejecutadas de medicion de eps en campo, por lo tanto se debe realizar nuevamente y presentar el protocolo con el certificado de calibracion del equipo utilizado, asi mismo si la pintura ya no se encuentra en optimas condiciones se debe realizar el pintado nuevamente y presentar evidencias

26/05/2026 Alberto Llavilla GL-01077-2026/GNP: presentan un documento "aseguramiento y control de la calidad metales ingenieria y construccion" sin embargo:
➜El documento presentado hace referencia a una inspeccion de espesores de recubrimiento de la pintura pero esta fue realizada cuando la torre no estaba armada en campo; se debe presentar un protocolo de las pruebas ejecutadas de medicion de eps en campo, se debe realizar nuevamente y presentar el protocolo con el certificado de calibracion del equipo utilizado, asi mismo si la pintura ya no se encuentra en optimas condiciones se debe realizar el pintado nuevamente y presentar evidencias

Jaime Albarran 10/4/2026: Se revisa la carta GL-00472-2026/GNP y se verifica DJ de EPS.
Sin embargo se requiere informe y protocolo de EPS con la informacion levantada en campo

11/09/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se realiza la revisión en campo y se verifica que el contratista no presenta información.'),
  ('H1-OC-100-2709', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan un documento "aseguramiento y control de la calidad metales ingenieria y construccion" sin embargo:
➜El documento presentado hace referencia a una inspeccion de espesores de recubrimiento de la pintura pero esta fue realizada cuando la torre no estaba armada en campo; para la subsanacion de la observacion se debe presentar un protocolo de las pruebas ejecutadas de medicion de eps en campo, por lo tanto se debe realizar nuevamente y presentar el protocolo con el certificado de calibracion del equipo utilizado, asi mismo si la pintura ya no se encuentra en optimas condiciones se debe realizar el pintado nuevamente y presentar evidencias

26/05/2026 Alberto Llavilla GL-01077-2026/GNP: presentan un documento "aseguramiento y control de la calidad metales ingenieria y construccion" sin embargo:
➜El documento presentado hace referencia a una inspeccion de espesores de recubrimiento de la pintura pero esta fue realizada cuando la torre no estaba armada en campo; se debe presentar un protocolo de las pruebas ejecutadas de medicion de eps en campo, se debe realizar nuevamente y presentar el protocolo con el certificado de calibracion del equipo utilizado, asi mismo si la pintura ya no se encuentra en optimas condiciones se debe realizar el pintado nuevamente y presentar evidencias

Jaime Albarran 10/4/2026: Se revisa la carta GL-00472-2026/GNP y se verifica DJ de EPS.
Sin embargo se requiere informe y protocolo de EPS con la informacion levantada en campo

11/09/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se realiza la revisión en campo y se verifica que el contratista no presenta información.'),
  ('H1-OC-100-2710', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan un documento "aseguramiento y control de la calidad metales ingenieria y construccion" sin embargo:
➜El documento presentado hace referencia a una inspeccion de espesores de recubrimiento de la pintura pero esta fue realizada cuando la torre no estaba armada en campo; para la subsanacion de la observacion se debe presentar un protocolo de las pruebas ejecutadas de medicion de eps en campo, por lo tanto se debe realizar nuevamente y presentar el protocolo con el certificado de calibracion del equipo utilizado, asi mismo si la pintura ya no se encuentra en optimas condiciones se debe realizar el pintado nuevamente y presentar evidencias

26/05/2026 Alberto Llavilla GL-01077-2026/GNP: presentan un documento "aseguramiento y control de la calidad metales ingenieria y construccion" sin embargo:
➜El documento presentado hace referencia a una inspeccion de espesores de recubrimiento de la pintura pero esta fue realizada cuando la torre no estaba armada en campo; se debe presentar un protocolo de las pruebas ejecutadas de medicion de eps en campo, se debe realizar nuevamente y presentar el protocolo con el certificado de calibracion del equipo utilizado, asi mismo si la pintura ya no se encuentra en optimas condiciones se debe realizar el pintado nuevamente y presentar evidencias

Jaime Albarran 10/4/2026: Se revisa la carta GL-00472-2026/GNP y se verifica DJ de EPS.
Sin embargo se requiere informe y protocolo de EPS con la informacion levantada en campopo

11/09/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se realiza la revisión en campo y se verifica que el contratista no presenta información.'),
  ('H1-OC-100-2720', 'Luis Cuzcano (11/11/26)-(GL-02584-2026/GNP):
Presentan, informe de viabilida de muro pircado, Gilat debe considera y diseñar una contencion mas estable debido al desnivel de 2.00m y a las lluvias de la zona. Continua la observacion.

Gustavo Roncal (17/04/2026) cartas  GL-00161-2026/GNP: De la inspeccion en gabinete, se verifica acreditacion, Gilat presenta, informe de viabilida de muro pircado, Gilat debe considera y diseñar una contencion mas estable debido al desnivel de 2.00m y a las lluvias. Continua la observacion.

03/11/2025 Ricardo Rosadio: 
No presentan sustento del que el muro empircado soporta las cargas que ejerce el terreno 

11/09/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se realiza la revisión en campo y se verifica no presenta muros de contencion'),
  ('H1-OC-100-2723', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

11/09/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se realiza la revisión en campo y se verifica que se mantiene observacion'),
  ('H1-SH-100-136', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

11/09/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se realiza la revisión en campo y se verifica que la chapa de puerta del shelter de baterias esta operativo, sin embargo la chapa de la puerta del shelter que pertenece a los equipos no se puede validar ya que el contratista no cuenta con la llave'),
  ('B-1382', '06/01/2026 Luis Cuzcano se realizo evaluacion de acreditaciones presentadas mediante carta N° GL-2424-2025/GNP.
No presentan acreditacion.

18/03/2025 ALLAVILLA - Adjuntan capturas de pantalla de la descarga de baterias
Sin embargo se observa lo siguiente:
No adjuntan videos de la descarga de baterias en campo
9/3/2025 AVASQUEZ - Se revisó las acreditaciones de la octava entrega, donde se evidencia captura de pantalla, del resultado de una simulación de descarga.
Sin embargo la observación persiste; debido a que se debe realizar el proceso de descarga real de las baterias y adjuntar consolidado brindado por el gestor ELTEK de las 4 horas de descarga'),
  ('B-1383', 'Luis Cuzcano (13-11-2026) GL-02584-2026/GNP: Presentan:
* Data sheet de bateria CSB 12580 12V 580W.
* Carta de Delta, como sustento técnico sin firma de profesional especialista.
En dicho documento, consideran bateria  modelo CSB 12580 12V, lo cual difiere con lo instalado en el nodo, que es el modelo SSIFP48100A de 48V.
Asi mismo actualizar en planos de IIEE  distribución de las cargas y  la funcionalidad de los 02 bancos de baterías, de 06 y 07 baterías y si estas deben conmutar o no.

Luis Cuzcano (27-05-2026) GL-01077-2026/GNP: No presentan nueva acreditacion  

06/01/2026 Luis Cuzcano se realizo evaluacion de acreditaciones presentadas mediante carta N° GL-2424-2025/GNP.
Presentan informe técnico de solucion de energia de respaldo en el NOC.
Sin embargo la observacion hace referencia a la solucion de energia de respaldo para el nodo AM-0286-A01  REP-AM111 que usa baterias de otro modelo al usado en el NOC asi mismo las cantidades varian.
Por lo expuesto la observacion se mantiene.'),
  ('H1-OC-100-2733', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan declaracion jurada donde indican que "debido al tiempo transcurrido desde la ejecución de esta documentación y a un traspapelado  y/o extravío parcial de la documentación técnica generada durante la etapa de ejecución de obra, no contamos con esta documentación" sin embargo para la subsanacion de la observacion se requiere el protocolo de EPS, por lo tanto la observacion se mantiene

26/05/2026 Alberto Llavilla GL-01077-2026/GNP: adjunan las mismas acreditaciones presentadas en la carta anterior

16/4/2026 Jaime Albarran:  Se revisa acreditaciones de la carta GL-00161-2026/GNP y se verifica: declaracion jurada de Espesor de pelicula seca firmado por el Ing Jhonatan Fernandez Rodriguez en el cual indica: O que las torres del proyecto cumplieron con las especificaciones técnicas, controles de calidad y protocolos de medición de espesor de película seca (EPS) exigidos, cualquier observación posterior obedece a condiciones ambientales y al tiempo de servicio, siendo los futuros retoques parte del mantenimiento periódico programable

Sin embargo se requiere las pruebas realizadas en campo con el equipo para la validacion correspondientes'),
  ('H1-OC-100-2760', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan declaracion jurada donde Gilat indica que "Que, debido al tiempo transcurrido desde la ejecución de esta documentación y a un traspapelado y/o extravío parcial de la documentación técnica generada durante la etapa de ejecución de obra, no contamos con esta documentación" sin embargo para la subsanacion de la observacion se requiere el protocolo de EPS on fotografias de las pruebas realizadas, por lo tanto se mantiene la observacion

26/05/2026 Alberto Llavilla GL-01077-2026/GNP: adjunan las mismas acreditaciones presentadas en la carta anterior

Jaime Albarran 8/04/2026: Se revisa la carta GL-00472-2026/GNP y se verifica que el contratista presenta:
- Declaracion de EPS en el cual indica: Que las torres del proyecto cumplieron con las 
especificaciones técnicas, controles de calidad y protocolos de medición de espesor de película seca (EPS) 
exigidos, cualquier observación posterior obedece a condiciones ambientales y al tiempo de servicio, 
siendo los futuros retoques parte del mantenimiento periódico programa
- Sin embargo se requiere el protocolo EPS y el informe de los resultados en campo para la validación'),
  ('H1-OC-100-2761', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan declaracion jurada donde Gilat indica que "Que, debido al tiempo transcurrido desde la ejecución de esta documentación y a un traspapelado y/o extravío parcial de la documentación técnica generada durante la etapa de ejecución de obra, no contamos con esta documentación" sin embargo para la subsanacion de la observacion se requiere el protocolo de EPS on fotografias de las pruebas realizadas, por lo tanto se mantiene la observacion

26/05/2026 Alberto Llavilla GL-01077-2026/GNP: adjunan las mismas acreditaciones presentadas en la carta anterior

Jaime Albarran 8/04/2026: Se revisa la carta GL-00472-2026/GNP y se verifica que el contratista presenta:
- Declaracion de EPS en el cual indica: Que las torres del proyecto cumplieron con las 
especificaciones técnicas, controles de calidad y protocolos de medición de espesor de película seca (EPS) 
exigidos, cualquier observación posterior obedece a condiciones ambientales y al tiempo de servicio, 
siendo los futuros retoques parte del mantenimiento periódico programa
- Sin embargo se requiere el protocolo EPS y el informe de los resultados en campo para la validación'),
  ('H1-OC-100-2762', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan declaracion jurada donde Gilat indica que "Que, debido al tiempo transcurrido desde la ejecución de esta documentación y a un traspapelado y/o extravío parcial de la documentación técnica generada durante la etapa de ejecución de obra, no contamos con esta documentación" sin embargo para la subsanacion de la observacion se requiere el protocolo de EPS on fotografias de las pruebas realizadas, por lo tanto se mantiene la observacion

26/05/2026 Alberto Llavilla GL-01077-2026/GNP: adjunan las mismas acreditaciones presentadas en la carta anterior
Jaime Albarran 8/04/2026: Se revisa la carta GL-00472-2026/GNP y se verifica que el contratista presenta:
- Declaracion de EPS en el cual indica: Que las torres del proyecto cumplieron con las 
especificaciones técnicas, controles de calidad y protocolos de medición de espesor de película seca (EPS) 
exigidos, cualquier observación posterior obedece a condiciones ambientales y al tiempo de servicio, 
siendo los futuros retoques parte del mantenimiento periódico programa
- Sin embargo se requiere el protocolo EPS y el informe de los resultados en campo para la validación'),
  ('C-4771', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, contratista no puede abrir el shelter para validar, puerta presenta descuadre'),
  ('C-4781', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion
 
 25/2/2025        Anderson Vasquez (GL-0786-2025/GNP): Se revisó las acreditaciones adjuntas en la sexta entrega, en la cual se observa la conexión del cable acerado.
 Sin embargo, la observación persiste; debido a que las fotos presentadas muestra el cable acerado cubierto de grasa conductiva, la cual no se aprecia si el cable acerado fue cambiado o se le dio mantenimiento para quitar el oxido.'),
  ('C-4782', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-4790', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-4798', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, contratista no puede abrir el shelter para validar, puerta presenta descuadre'),
  ('C-4799', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-4801', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene informacio'),
  ('C-4808', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, caja de pase en columna sin tapa'),
  ('C-4810', '8/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observación'),
  ('C-4811', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-4812', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-4813', '12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que contratista no cuenta con escalera para verificar la identifiacion del cableado en cajas de paso de luminarias'),
  ('C-4814', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, barra MGB Y SGB identifiacion de cables de puesta a tierra no coincide con planos'),
  ('C-4815', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, barra MGB Y SGB identifiacion de cables de puesta a tierra no coincide con planos'),
  ('C-4817', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-50-2406', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-50-2410', 'Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, pintura en muro presenta desprendimiento'),
  ('H1-OC-50-2411', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, no ser puede verificar por excesiva vegetación'),
  ('H1-OC-50-2412', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-50-2413', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-50-2414', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-50-2415', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observación'),
  ('H1-OC-50-2416', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-50-2417', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-50-2418', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-50-2420', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-50-2422', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se ha instalado terminal C, sin embargo falta pintar'),
  ('H1-OC-50-2423', '5/11/2026 Alberto Llavilla GL-02584-2026/GNP: presentan planos de torre y de instalaciones electricas pero no presentan evidencia fotografica de la dimensiones de pedestales (largo, ancho y desplante con respecto del terreno) acorde a planos As-built por lo tanto la observacion se mantiene

22/06/2026 Alberto Llavilla GL-01264-2026/GNP: presentan planos de torre y de instalaciones electricas pero no presentan fotos de la dimensiones de pedestales (largo, ancho y desplante con respecto del terreno) acorde a planos As-built

13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-50-2425', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-50-2427', 'Luis Cuzcano (06/11/26)-(GL-02584-2026/GNP): Fotografias presentadas le corresponden a otro nodo AM-0204-A01 JOSE OLAYA.

14/08/2026 Jaime Albarran: Se revisa carta GL-01657-2026/GNP y se verifica acreditaciones del nodo limpio 

13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-50-2436', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-50-2438', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-50-2439', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-50-2440', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-SH-50-103', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, contratista no puede abrir el sheter para validar, puerta presenta descuadre'),
  ('H1-SH-50-97', '13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observación'),
  ('H1-SH-50-98', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, contratista no puede abrir el sheter para validar, puerta presenta descuadre'),
  ('H1-SH-50-99', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-SP-50-142', 'Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

13/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observación'),
  ('C-4824', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que no fue instalada la barra masa del shelter

13/01/2026 Luis Cuzcano se realizo evaluacion de acreditaciones presentadas mediante carta N° GL-2424-2025/GNP.
No presentan acreditaciones.

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion
 
 07/03/2025 Leslie Soto: A la foto descrita lineas abajo adjuntan sustento técnico respecto a la Puesta a tierra chasis del Shelter , 02 videos iguales correspondientes al nodo AM-0083-01_SAN ISIDRO y un video correspondiente al nodo AM-0243-A01_NUEVA YORK. Pendiente probatorios correspondientes al nodo.
 06/03/2025 Leslie Soto: Adjuntan una (01) fotografía donde se visualiza dos terminales de puesta a tierra conectados a la Barra Masa del Shelter, la cual no acredita la continuidad entre la barra masa del shelter y el chasis del aire acondicionado, entre el chasis del shelter a la barra masa y la continuidad de estos elementos al Sistema de Pozo a Tierra, de acuerdo al Sustento Técnico presentado.'),
  ('C-4826', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el cable de pararrayo se encuentra asegurado con una abrazadera de bajada para torre pero en el plano IE-06 no se muestra el detalle de este tipo de accesorio, para la subsanacion de la observacion se requiere actualizar plano IE-06 con el detalle del aislador correcto

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-4827', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el cable de pararrayo se encuentra asegurado con una abrazadera de bajada para torre pero en el plano IE-06 no se muestra el detalle de este tipo de accesorio, para la subsanacion de la observacion se requiere actualizar plano IE-06 con el detalle del aislador correcto

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-4846', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la luminaria externa del shelter no se encuentra operativa

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-4848', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que el tomacorriente al interior del shelter se encuentra en mal estado

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-4860', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio la existencia de 3 pozos a tierra pero en los planos de instalacioness electricas indica que existen 4 pozos a tierra, tampoco se presento estudio de reistividad para validar la cantidad de pozos diseñados para el sistema

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, estudio de resistividad indica indica nro de pozos indica 3 pozos en campo se ha instalado 4 pozos. Asi mismo las fotos de la implementacion no corresponden al nodo'),
  ('C-4861', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los planos de instalaciones electricas muestran las ubicaciones incorrectas de las barras en el nodo, ademas algunas barras no tienen descripcion o nombre incorrecto

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, identificacion de barras equipotenciales se encuentran en blanco, no permite validar en el plano'),
  ('C-4862', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio la existencia de 3 pozos a tierra pero en los planos de instalacioness electricas indica que existen 4 pozos a tierra, tampoco se presento estudio de reistividad para validar la cantidad de pozos diseñados para el sistema. Tambien se tiene que en el pozo 3 existen dos conexiones, la primera es del pararrayo y la otra de una barra bornera, en el pozo 2 no tiene cables de puesta a tierra y en el pozo 1 tiene2 cables de puesta a tierra


12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, identificacion de barras equipotenciales se encuentran en blanco, no permite validar en el plano'),
  ('C-4864', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las etiquetas de los cables en las barras borneras se encuentran en blanco

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, contratista presenta planos sin embargo cables de barra equipotencial tienen identificacion borrada'),
  ('C-4866', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que falta instalar la barra masa del shelter

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('C-4867', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las etiquetas de los cables en las barras borneras se encuentran en blanco

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, contratista presenta planos sin embargo cables de barra equipotencial tienen identificacion borrada'),
  ('H1-OC-100-3027', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la escalera de acceso al nodo no tiene un acceso correcto porque no llega al nivel de la trocha, se requiere adecuar el acceso para el correcto acceso al nodo

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion
 
 Digbert Aldana (16.08.24) Contratado no presentó plano As built actualizado. Con fotografías de las mediciones de las longitudes de la escalera y pontón.
  -------------------------------------------------------------------------------------
  En campo se evidencio que la observacion aun esta pendiente subsanar.'),
  ('H1-OC-100-3031', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que falta instalar una puesta a tierra del porton de ingreso

Anderson Vasquez (15/4/2026)(GL-00472-2026/GNP): En dicha carta adjuntan fotografías con fecha 26/4/2025, en las cuales se aprecia que se mantiene la observación

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-3033', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que todos muros del nodo tienen presencia de eflorescencia salina, embolsamiento y desprendimiento de pintura

Luis Cuzcano(14/04/2026), Mediante  carta N° GL-0161-2026/GNP.
Presentan sustento técnico, en el cual, indican que la presencia  de moho, hongos, eflorescencias salinas, desprendimiento o embolsamiento de pintura, son efectos principalmente de carácter estético, asociados a las condiciones climáticas de la región del Amazonas y no comprometen la integridad estructural y funcional de los elementos estructurales. por lo que no es necesario ejecutar labores de mantenimiento o recubrimiento en los muros, muretes, columnas y vigas de concreto armado en este momento.
Asimismo, no se evidencia que se haya remitido, a la DSP, probatorios de subsanación, por lo cual, de acuerdo al sustento remitido por el Contratado corresponde a la DIOP evaluar los argumentos.

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion
 
 
 Sonia Haro (09-07-25): 
 *Las fotos adjuntas no son válidas, ya que datan del 15 de julio de 2024. Durante la última supervisión, realizada el 17 de julio de 2024, se evidenció que los muros continúan presentando salitre agresivo.
 *Se deberá de presentar sustento fotográfico del proceso del tratamiento del salitre, aplicación de aditivos (adjuntar ficha técnica) y acabado final.
 
 Digbert Aldana (16.08.24) Contratado no presentó informe del proceso de tratamiento del salitre, aplicación de aditivos y acabado final. Se hallaron puntos donde los muros no han recibido tratamiento los cuáles fueron señalados a supervisor de Gilat. Las vistas fotográficas deben mostrar un acabado de pintura con tonos regulares en todos los muros, columnas, vigas y sobrecimientos.
  -------------------------------------------------------------------------------------
  Se verifico en campo que los ladrillos aun presentan salitre parte interna y externa.
  Fotos de acreditaciones es de 15-7-24 (fecha anterior a supervisión)'),
  ('H1-OC-100-3035', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que todos muros del nodo tienen presencia de eflorescencia salina, embolsamiento y desprendimiento de pintura

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-3036', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, no se logro ubicar las tuberias de drenaje

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, no se puede verificar por exceso de vegetación'),
  ('H1-OC-100-3037', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las juntas de dilatacion entre los dados y los sobrecimientos no tienen sikaflex

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-3038', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que falta instalar alambre y entorcharlo a la concertina en todo el perimetro del nodo

Anderson Vasquez (16/4/2026)(GL-00472-2026/GNP): En dicha carta adjuntan fotografías con fecha 24/02/2024 
Sin embargo, personal de PRONATEL, realizó la observación  el día 26/4/2024
Se requiere acreditaciones actuales

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-3039', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que existe una parte donde unos palos estan aplastando la concertina

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-3042', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la intura de la puerta del nodo se esta desprendiendo

15/4/2026 Alberto Llavilla GL-00472-2026/GNP: presentan fotos del 9/10/2023 sin embargo la observacion fue evidenciada durante la supervision del nodo el 26/4/2024, ademas duurante la ultima supervision el 12/9/2025 se verifico que no fue subsanada la observacion, presentar fotos actuales de la puerta correctamante pintada

Eduardo Tamariz (19/01/2026) GL-2424-2025/GNP: La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-3043', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la intura de la puerta del nodo se esta desprendiendo

Anderson Vasquez (14/4/2026)(GL-00472-2026/GNP): En dicha carta adjuntan fotografías con fecha 9/10/2023
Sin embargo, la observación incial fue realizada el día 26/4/2024
Se requiere acreditaciones actuales

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-3045', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que todo la parte interna del nodo tiene exceso de vegetacion

Luis Cuzcano (13-04-2026) GL-0472-2026/GNP: Fotografias presentadas como acreditacion son fechadas el 15/07/2024. Sin embargo en  visita en campo por parte de PRONATEL (12/09/2025), se evidenció vegetacion interna en patio. 

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-3046', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los laterales y parte superior de losa, presenta musgos y hongos

Jaime Albarran 16/4/2026: Se revisa la carta GL-00472-2026/GNP y se verifica que no presentan acreditaciones 


Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-3054', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los pedestales de la torre tienen presencia de moho

Jaime Albarran: 31/3/2026: Se revisa la carta GL-00472-2026/GNP y se verifica presenta sustento de la presencia de hongos, en el cual indica indica que no afecta la estructura. Sin embargo no presenta reporte fotograficos de la subsanacion

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-3056', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los pernos de la torre no tienen 3 hilos libres como mínimo de acuerdo a norma.

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion
 
 Digbert Aldana (16.08.24) Contratado no presentó evidencia fotográfica con el reemplazo de los pernos cortos.
  -------------------------------------------------------------------------------------
  En campo se evidencio que la observacion aun esta pendiente subsanar.'),
  ('H1-OC-100-3058', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la pintura de la torre presenta desprendimientos y rayones, requiere retoque de pintura previa limpieza general.

Jheferson Galoc - 09/10/2026 (GL-02102-2026/GNP): Mediante la carta en referencia, el Contratado no presentó evidencias que acrediten la subsanación de la observación, limitándose a remitir una nota en la que señala que esta se encuentra en proceso de atención. Al no constituir evidencia de la ejecución de acciones correctivas ni permitir verificar la subsanación, la observación no se considera reportada como avance correspondiente al quinto trimestre del periodo acordado en la Vigésimo Primera Adenda.

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-OC-100-3069', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la escalera de acceso al nodo no tiene un acceso correcto porque no llega al nivel de la trocha, se requiere adecuar el acceso para el correcto acceso al nodo

Gustavo Roncal (05/05/2026) cartas  GL-01077-2026/GNP: De la inspeccion en gabinete se verifica acreditacion, Gilat no presenta sustento probatorio, el problema es que la escalera de acceso no conecta directamente con el camino peatonal existente de acuerdo a planos, se tiene un canal natural que pasa por el frontis del nodo mas un desnivel regular, obstaculizando el acceso directo al nodo. Continua la observacion.

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion
 
 Digbert Aldana (16.08.24) Contratado no presentó planos As built actualizado. Con fotografías de las mediciones de las longitudes de la escalera y pontón.
  -------------------------------------------------------------------------------------
  En campo se evidencio que la observacion aun esta pendiente subsanar.'),
  ('H1-OC-100-3070', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio queno fue implementado el dren pluvial para evitar el empozamiento de aguas por lluvia

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion
 
 Digbert Aldana (16.08.24) Contratado no presentó evidencia fotográfica de las excavaciones para dar pendiente a la cuneta ubicada en el lado posterior del nodo.
  -------------------------------------------------------------------------------------
  En campo se evidencio que el canal natural no esta debidamente conformado y no tiene pendiente para evitar la acumulacion de las aguas pluviales. 
  Foto de acreditacion tiene fecha 15-07-24 (anterior a supervision)'),
  ('H1-OC-100-3072', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que la escalera de acceso al nodo no tiene un acceso correcto porque no llega al nivel de la trocha, se requiere adecuar el acceso para el correcto acceso al nodo

Gustavo Roncal (06/05/2026) cartas  GL-01077-2026/GNP: De la inspeccion en gabinete se verifica acreditacion, Gilat no presenta sustento probatorio, el problema es que la escalera de acceso no conecta directamente con el camino peatonal existente de acuerdo a planos, se tiene un canal natural que pasa por el frontis del nodo mas un desnivel regular, obstaculizando el acceso directo al nodo. Continua la observacion.

Eduardo Tamariz (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion
 
 Digbert Aldana (16.08.24) Contratado no presentó As built actualizado. Con fotografías de las mediciones de las longitudes de la escalera y pontón.
  -------------------------------------------------------------------------------------
  En campo se evidencio que la observacion aun esta pendiente subsanar.'),
  ('H1-OC-100-3073', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que los taludes posterior y lateral no cumple con los 45° de inclinacion

Gustavo Roncal (08/05/2026) cartas  GL-01077-2026/GNP: De la inspeccion en gabinete se verifica acreditacion, Gilat presenta estudio de mecanica de suelos y informe sustento talud en reposo, Gilat debe suavizar el talud del terreno por seguridad de derrumbes y huaycos. Continua la observacion.

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, no se tiene acceso a la parte lateral y posterior
 
 Sonia Haro (09-07-25): 
 *Se adjunto informe técnico firmado el cual incluye evidencia fotográfica con fechas de 2023 y 2024, es indispensable adjuntar fotografías actualizadas que permitan corroborar la estabilidad del talud y la ausencia de deslizamientos recientes.
 * Según plano indica una "CANALETA DE CORONA", Este tipo de canaleta se instala en la parte alta de un talud para interceptar y desviar el agua superficial antes de que escurra por la pendiente, evitando la erosión del talud, en el informe no se adjunta evidencia de lo mencionado.
 *No se adjunta planos asbuilt.
 
 
 
 Digbert Aldana (16.08.24) Contratado no presentó estudio de análisis de estabilidad de taludes sustentando los tramos izquierdo y posterior del nodo firmado por especialista.
  -------------------------------------------------------------------------------------
  En campo se evidencio que la observación aún está pendiente subsanar.'),
  ('H1-OC-100-3082', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las dimensiones de los dados para los soportes de los paneles solares no estan acorde a los planos presentados

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-SH-100-161', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio quelas juntas de fabricacion de la parte psoterior del shelter no se enceuntran selladass

Juan Chinchay (7/4/2026): No subsanada.  Se evaluó la evidencia presentada en la carta GL-00472-2026/GNP y esta es inválida. La foto presentada (27/10/2023) no levanta la observación reportada en campo el 12/9/2025. Presentar sustento real y con trazabilidad cronológica.

Eduardo Tamariz GL-2424-2025/GNP (19/01/2026): La observación identificada requiere ser verificada y subsanada mediante inspección en campo, a fin de constatar físicamente el cumplimiento de las condiciones técnicas observadas y asegurar la conformidad con el alcance del proyecto y la normativa aplicable.

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion'),
  ('H1-SH-100-163', '17/12/2026 Alberto Llavilla GL-02897-2026/GNP: Presentan acreditaciones las cuales son insuficientes para subsnar la observacion, tambien se superviso en campo y se evidencio que la observacion se mantiene

28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que no fue instalada la barra masa al interior del shelter

8/5/2026 Jaime Albarran: Se revisa la carta GL-01077-2026/GNP y se verifica que presenta una foto de fecha 26/02/2025 el cual es anterior a la utlima supervision del 12/09/2025.

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica barra EGB instalada en shelter , sin embargo hay cables de puesta a tierra sueltos del aire acondicionado, puerta y masa de shelter.'),
  ('H1-SH-100-164', '28/11/2026 Alberto Llavilla 0054-2026-MTC/24.10-CSM: Durante la supervision en campo, se evidencio que las barras al interior del shelter se encuentran sin grasa conductiva

12/9/2025 Jaime Albarran (028-2025-MTC/24.10-CSM): Se evalua en campo y se verifica que se mantiene observacion, barra EGB sin grasa conductiva')
) AS v(id_obs, comentario)
WHERE o.id_obs = v.id_obs;
