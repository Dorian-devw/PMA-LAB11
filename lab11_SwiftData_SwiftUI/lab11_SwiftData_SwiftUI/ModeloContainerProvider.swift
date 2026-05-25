import Foundation
import SwiftData

@MainActor // Garantiza que esta clase se ejecute en el hilo principal (UI-safe)
class ModelContainerProvider {

    // Patrón Singleton: compartimos una única instancia del contenedor en toda la app
    static let shared = ModelContainerProvider()

    let container: ModelContainer // Este es el contenedor principal de SwiftData

    private init() {
        // Definimos el esquema con la(s) clase(s) modelo que queremos persistir (en este caso, Alumno)
        let schema = Schema([
            Alumno.self,
            Producto.self
        ])

        do {
            // Configuramos dónde y cómo se guardará la base de datos SQLite
            let config = ModelConfiguration(
                "AlumnosData", // Nombre del contenedor (base de datos)
                schema: schema,
                url: FileManager.default
                    .urls(for: .applicationSupportDirectory, in: .userDomainMask)
                    .first!
                    .appendingPathComponent("AlumnosData.sqlite")
            )

            // Creamos el contenedor real con el esquema y la configuración definida
            container = try ModelContainer(for: schema, configurations: [config])
        } catch {
            // Si algo falla al inicializar, detenemos la app con un mensaje de error
            fatalError("Error al inicializar ModelContainer: \(error)")
        }
    }
}
