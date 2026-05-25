# Laboratorio 11 — Persistencia de datos en iOS

**Curso:** Programación de Aplicaciones Móviles (PMA)  
**Fecha:** 25 de mayo de 2026  
**Tema:** Almacenamiento local con **Core Data** (UIKit) y **SwiftData** (SwiftUI)

---

## Descripción general

En este laboratorio se trabajaron dos enfoques para guardar información de forma persistente en dispositivos iOS: el modelo clásico con **Core Data** en una app **UIKit**, y el enfoque moderno con **SwiftData** en una app **SwiftUI**. En ambos casos se implementó el ciclo completo de datos: **crear, leer, actualizar y eliminar** (CRUD).

El repositorio contiene dos proyectos Xcode independientes:

| Proyecto | Framework UI | Persistencia | Caso de uso |
|----------|--------------|--------------|-------------|
| `lab11_CoreData_UIKit` | UIKit + Storyboard | Core Data | Agenda de contactos |
| `lab11_SwiftData_SwiftUI` | SwiftUI | SwiftData | Registro de alumnos y catálogo de productos |

---

## Estructura del repositorio

```
PMA-LAB11/
├── lab11_CoreData_UIKit/          # App UIKit + Core Data
│   └── lab11_CoreData_UIKit/
│       ├── ViewController.swift
│       ├── AppDelegate.swift
│       ├── lab11_CoreData_UIKit.xcdatamodeld/
│       └── Base.lproj/Main.storyboard
│
└── lab11_SwiftData_SwiftUI/       # App SwiftUI + SwiftData
    └── lab11_SwiftData_SwiftUI/
        ├── lab11_SwiftData_SwiftUIApp.swift
        ├── ContentView.swift          # Vista de alumnos
        ├── ProductoView.swift         # Vista principal de productos
        ├── Alumno.swift / Producto.swift
        ├── NuevoAlumno.swift / NuevoProductoView.swift / EditarProductoView.swift
        └── ModeloContainerProvider.swift
```

---

## Parte 1: Core Data con UIKit (`lab11_CoreData_UIKit`)

### Objetivo

Construir una aplicación de **agenda de contactos** que guarde nombre, teléfono y dirección en una base de datos local usando **Core Data**, mostrando los registros en un `UITableView`.

### Modelo de datos

Se definió la entidad **Contacto** en el archivo `.xcdatamodeld` con los atributos:

| Atributo | Tipo | Descripción |
|----------|------|-------------|
| `nombre` | String | Nombre del contacto |
| `telefono` | String | Número telefónico |
| `direccion` | String | Dirección |

La generación de clases está activada (`codeGenerationType="class"`), por lo que Xcode crea automáticamente la clase `Contacto` conforme a `NSManagedObject`.

### Configuración del stack de Core Data

En `AppDelegate.swift` se configuró el contenedor persistente:

- `NSPersistentContainer(name: "lab11_CoreData_UIKit")` carga el modelo Core Data.
- `persistentContainer.viewContext` es el contexto principal para lectura y escritura en la interfaz.
- El método `saveContext()` persiste los cambios cuando el contexto tiene modificaciones pendientes.

### Lógica en `ViewController.swift`

#### Conexión al contexto

La función `conexion()` obtiene el `NSManagedObjectContext` desde el `AppDelegate`:

```swift
func conexion() -> NSManagedObjectContext {
    let delegate = UIApplication.shared.delegate as! AppDelegate
    return delegate.persistentContainer.viewContext
}
```

#### Leer contactos (Read)

`cargarInfoCoreData()` ejecuta un `NSFetchRequest<Contacto>` y llena el arreglo `contactos`, que alimenta la tabla.

#### Crear contacto (Create)

El botón **Agregar** (`agregarContacto`) abre un `UIAlertController` con tres campos de texto. Al confirmar:

1. Se crea un objeto con `NSEntityDescription.insertNewObject(forEntityName: "Contacto", into: contexto)`.
2. Se asignan `nombre`, `telefono` y `direccion`.
3. Se llama a `contexto.save()`.
4. Se recarga la tabla en el hilo principal con `DispatchQueue.main.async`.

#### Mostrar en la tabla

- `numberOfRowsInSection` devuelve `contactos.count`.
- `cellForRowAt` muestra el nombre en `textLabel` y teléfono + dirección en `detailTextLabel`.

#### Eliminar contacto (Delete)

Al deslizar una fila hacia la izquierda (`commit editingStyle: .delete`):

1. `contexto.delete(contactoEliminar)`
2. `contexto.save()`
3. Se actualiza el arreglo local y la fila con animación (`deleteRows`).

### Interfaz

La UI se diseñó en **Main.storyboard**: un `UITableView` enlazado al outlet `TablaContacto` y un botón para agregar contactos.

---

## Parte 2: SwiftData con SwiftUI (`lab11_SwiftData_SwiftUI`)

### Objetivo

Explorar **SwiftData** (introducido en iOS 17) como alternativa más simple a Core Data, integrada con **property wrappers** de SwiftUI (`@Query`, `@Environment(\.modelContext)`).

El proyecto incluye **dos modelos de dominio** y varias pantallas de ejemplo.

### Configuración global: `ModelContainerProvider`

En lugar de usar solo el contenedor por defecto, se implementó un **Singleton** que:

- Define un `Schema` con `Alumno.self` y `Producto.self`.
- Guarda la base SQLite en `Application Support/AlumnosData.sqlite`.
- Expone `ModelContainerProvider.shared.container` para toda la app.

En `lab11_SwiftData_SwiftUIApp.swift` la ventana principal carga:

```swift
WindowGroup {
    ProductoView()
}
.modelContainer(ModelContainerProvider.shared.container)
```

> **Nota:** `ContentView` (alumnos) también está implementada y lista para usarse cambiando la vista raíz en el `App`.

---

### Módulo A: Gestión de alumnos

#### Modelo `Alumno.swift`

Clase anotada con `@Model`:

| Propiedad | Tipo | Descripción |
|-----------|------|-------------|
| `idAlunno` | UUID | Identificador único |
| `apellido` | String | Apellido |
| `nombre` | String | Nombre |
| `dni` | String | Documento de identidad |

#### Vista `ContentView.swift`

- **`@Query(sort: \Alumno.apellido)`** — consulta automática ordenada por apellido.
- **`NavigationSplitView`** — lista a la izquierda y detalle a la derecha (apto para iPad/Mac).
- **Crear:** botón «+» abre `NuevoAlumnoView` en un `.sheet`.
- **Leer:** cada fila muestra apellido, nombre y DNI; al seleccionar se ven los detalles.
- **Eliminar:** swipe o `EditButton` con `onDelete` → `modelContext.delete`.

#### Vista `NuevoAlumnoView.swift`

Formulario con `TextField` para apellido, nombre y DNI. Al guardar:

```swift
let nuevoAlumno = Alumno(apellido: apellido, nombre: nombre, dni: dni)
modelContext.insert(nuevoAlumno)
try modelContext.save()
dismiss()
```

El botón se deshabilita si algún campo está vacío.

---

### Módulo B: Catálogo de productos (pantalla principal)

#### Modelo `Producto.swift`

| Propiedad | Tipo | Descripción |
|-----------|------|-------------|
| `idProducto` | UUID | Identificador |
| `nombre` | String | Nombre del producto |
| `precio` | Double | Precio en soles |
| `stock` | Int | Cantidad en inventario |
| `categoria` | String | Categoría (ej. electrónica, ropa) |
| `imagen` | Data? | Imagen serializada como `Data` |

#### Vista `ProductoView.swift`

- Lista de productos con `@Query(sort: \Producto.nombre)`.
- Muestra miniatura (desde `Data` → `UIImage`), nombre, categoría, precio y stock.
- **Crear:** sheet con `NuevoProductoView`.
- **Actualizar:** al tocar un producto se abre `EditarProductoView` con `.sheet(item:)`.
- **Eliminar:** mismo patrón que alumnos con `onDelete`.

#### Vista `NuevoProductoView.swift`

- Integra **`PhotosPicker`** para elegir imagen de la galería.
- Convierte la imagen a `Data` con `loadTransferable(type: Data.self)`.
- Guarda el producto con `modelContext.insert` y `save()`.

#### Vista `EditarProductoView.swift`

- Inicializa los `@State` con los valores actuales del producto.
- Permite cambiar imagen y campos de texto.
- Al actualizar, modifica directamente las propiedades del objeto `@Model` (SwiftData detecta los cambios al cerrar la vista).

---

## Comparación: Core Data vs SwiftData

| Aspecto | Core Data (UIKit) | SwiftData (SwiftUI) |
|---------|-------------------|---------------------|
| Definición del modelo | Editor visual `.xcdatamodeld` | Clases Swift con `@Model` |
| Consultas | `NSFetchRequest` manual | `@Query` declarativo |
| Contexto | `NSManagedObjectContext` | `modelContext` vía `@Environment` |
| Crear registros | `NSEntityDescription.insertNewObject` | `modelContext.insert(objeto)` |
| UI típica | UITableView, UIAlertController | List, Form, NavigationStack |
| Curva de aprendizaje | Más verboso, más control | Menos código, más integrado con SwiftUI |

---

## Requisitos para ejecutar

- **Xcode 15+** (recomendado Xcode 16 para SwiftData estable).
- **iOS 17+** para el proyecto SwiftData.
- Simulador o dispositivo físico con permisos de galería (para `PhotosPicker` en productos).

### Pasos

1. Abrir `lab11_CoreData_UIKit.xcodeproj` o `lab11_SwiftData_SwiftUI.xcodeproj` en Xcode.
2. Seleccionar un simulador (por ejemplo iPhone 16).
3. Presionar **Run** (⌘R).

---

## Archivos clave por funcionalidad

### Core Data — UIKit

| Archivo | Rol |
|---------|-----|
| `AppDelegate.swift` | Stack de Core Data (`persistentContainer`) |
| `ViewController.swift` | CRUD de contactos y tabla |
| `lab11_CoreData_UIKit.xcdatamodeld` | Esquema de la entidad Contacto |

### SwiftData — SwiftUI

| Archivo | Rol |
|---------|-----|
| `ModeloContainerProvider.swift` | Contenedor y ruta SQLite personalizada |
| `Alumno.swift` / `Producto.swift` | Modelos persistentes |
| `ContentView.swift` | CRUD de alumnos |
| `ProductoView.swift` | Lista principal de productos |
| `NuevoProductoView.swift` / `EditarProductoView.swift` | Alta y edición con imagen |


---

*Laboratorio desarrollado en el marco del curso PMA — Tecsup, 2026.*
