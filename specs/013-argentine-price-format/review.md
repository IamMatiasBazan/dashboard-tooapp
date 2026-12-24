# Revisión de regresiones

Se ejecutó la suite de Flutter en una copia temporal de HEAD con dependencias locales y en el árbol actual. Ambos registraron los mismos siete fallos.

Dos archivos no compilan en la VM por importaciones de dart:js_interop. Los demás casos corresponden a accesibilidad y adaptación de pantallas. La prueba nueva de formato pasa.

Queda pendiente revisar la plataforma de pruebas y los casos de accesibilidad en una entrega independiente.