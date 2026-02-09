# Documentación de Firebase Database - Smart RAEE

## Estructura de la Base de Datos

### Colección: `usuario`
Documentos que representan usuarios del sistema.

**Campos:**
- `email`: String - Email del usuario
- `rol`: String - Rol del usuario ('OPERADOR', 'ANALISTA', 'ANALISTA_GESTOR')
- `ppmBr`: Boolean - Permiso PPM BR
- `gestor`: String (ID del documento) - Referencia al gestor asignado
- `fcmKey`: String - Token de Firebase Cloud Messaging

**Claims de Firebase Auth:**
- `rol`: String - Rol del usuario
- `ppmBr`: Boolean - Permiso PPM BR
- `gestor`: String - ID del gestor asignado (solo para analistas)

### Colección: `gestor`
Documentos que representan gestores de residuos.

**Campos:**
- `razonSocial`: String - Nombre de la empresa gestora
- `sede`: String - Sede de la empresa
- `estado`: Number - Estado del gestor

### Colección: `analisis`
Documentos que representan análisis de muestras.

**Campos:**
- `id`: String - ID único del análisis
- `aparato`: String - ID del aparato analizado
- `color`: String - Color de la muestra
- `fechaHora`: Timestamp - Fecha y hora del análisis
- `estado`: Number - Estado del análisis (0: Pendiente, 1: En proceso, 2: Completado)
- `gestor`: String - ID del gestor
- `version`: Number - Versión del análisis
- `fraccion`: Map - Datos de fracciones (si aplica)
- `pprBr`: Number - Valor PPR BR

## Flujo de Login y Redirecciones (NUEVO)

### 1. Autenticación
- Usuario ingresa email y contraseña
- Se valida con Firebase Auth
- Se obtienen los claims del token

### 2. Verificación de Rol y Redirección

#### Para OPERADOR:
- Redirección directa a `ListadoAparatosPage`
- No requiere gestor asignado

#### Para ANALISTA:
- **Redirección directa a `ListadoGestoresPage`** para selección de gestor
- **Después de seleccionar gestor**: Redirección a `ListadoMuestrasPage`

#### Para otros roles:
- Redirección a `NoDisponiblePage`

### 3. Flujo Completo para Analista

```
1. Login → Usuario ANALISTA autenticado
2. Redirección automática → ListadoGestoresPage
3. Selección de gestor → Asignación en Firestore + SecurityBloc
4. Redirección automática → ListadoMuestrasPage
5. Carga de análisis → Consulta por gestor seleccionado
```

### 4. Consultas Firebase Ejecutadas

#### Durante Login:
1. `FirebaseAuth.signInWithEmailAndPassword()` - Autenticación
2. `User.getIdTokenResult()` - Obtener claims
3. `FirebaseFirestore.collection("usuario").doc(uid).set()` - Actualizar FCM key

#### Durante Selección de Gestor:
1. `FirebaseFirestore.collection("gestor").snapshots()` - Obtener lista de gestores
2. `FirebaseFirestore.collection("usuario").doc(uid).update()` - Asignar gestor al usuario
3. `SecurityBloc.updateUserGestor()` - Actualizar usuario local
4. `User.getIdToken(true)` - Forzar refresh de claims

#### Durante Carga de Análisis:
1. `FirebaseFirestore.collection("analisis").where().where().orderBy()` - Obtener análisis por gestor y estado
2. `FirebaseFirestore.collection("aparato").doc(aparatoId).get()` - Obtener datos del aparato

## Validaciones Críticas

### 1. Gestor Asignado
- Los analistas deben seleccionar un gestor antes de continuar
- La selección se guarda en Firestore y se actualiza en SecurityBloc

### 2. Claims de Firebase
- Los claims se actualizan después de asignar gestor
- Se fuerza refresh del token para incluir el nuevo gestor

### 3. Estado de Conexión
- Verificar conexión a internet antes de autenticación
- Manejar timeouts en consultas
- Mostrar estados de carga y error apropiados

## Problemas Comunes y Soluciones

### 1. Usuario sin gestor asignado
**Síntoma**: Analista redirigido a selección de gestor
**Solución**: Seleccionar gestor desde la pantalla de selección

### 2. Claims desactualizados
**Síntoma**: Redirección incorrecta
**Solución**: Se fuerza refresh del token después de asignar gestor

### 3. Timeout en consultas
**Síntoma**: Pantalla de carga infinita
**Solución**: Implementar timeouts y manejo de errores

### 4. No hay análisis disponibles
**Síntoma**: Pantalla vacía en ListadoMuestrasPage
**Solución**: Verificar que existan análisis para el gestor seleccionado

## Mejoras Implementadas

### 1. Flujo Simplificado
- ✅ Redirección directa a selección de gestor para analistas
- ✅ Eliminación de verificaciones complejas en main.dart
- ✅ Flujo más predecible y fácil de debuggear

### 2. Mejor UX
- ✅ Pantallas de carga informativas
- ✅ Mensajes de error descriptivos
- ✅ Estados vacíos con iconos y explicaciones
- ✅ Header informativo en selección de gestor

### 3. Logging Mejorado
- ✅ Logs detallados en cada paso del proceso
- ✅ Información de consultas Firebase
- ✅ Trazabilidad completa del flujo

## Recomendaciones de Seguridad

1. Validar roles en el servidor
2. Usar reglas de Firestore para restringir acceso
3. Implementar rate limiting en login
4. Logging de intentos de login fallidos
5. Validar permisos de gestor en consultas de análisis 