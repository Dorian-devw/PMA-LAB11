import SwiftUI
import SwiftData

struct NuevoAlumnoView: View {

    @Environment(\.modelContext) private var modelContext // Accedemos al contexto del modelo (insertar, guardar, eliminar)
    @Environment(\.dismiss) private var dismiss // Permite cerrar esta vista (como si fuera un "volver")

    @State private var apellido = "" // Estado para el campo "Apellido"
    @State private var nombre = "" // Estado para el campo "Nombre"
    @State private var dni = "" // Estado para el campo "DNI"

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Datos del Alumno")) {
                    TextField("Apellido", text: $apellido) // Campo para ingresar apellido
                    TextField("Nombre", text: $nombre)    // Campo para ingresar nombre
                    TextField("DNI", text: $dni)           // Campo para ingresar DNI
                        .keyboardType(.numberPad)         // Teclado numérico
                }
            }

            Button("Guardar Alumno") {
                // Creamos un nuevo objeto Alumno con los datos ingresados
                let nuevoAlumno = Alumno(apellido: apellido, nombre: nombre, dni: dni)

                // Lo insertamos en el contexto de SwiftData
                modelContext.insert(nuevoAlumno)

                // Guardamos los cambios inmediatamente para asegurar persistencia
                do {
                    try modelContext.save()
                } catch {
                    print("Error al guardar alumno: \(error)")
                }

                // Cerramos el formulario y volvemos a la pantalla anterior
                dismiss()
            }
            .disabled(apellido.isEmpty || nombre.isEmpty || dni.isEmpty) // Desactiva el botón si hay campos vacíos
            .navigationTitle("Nuevo Alumno") // Título en la barra de navegación

            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss() // Botón que cierra el formulario sin guardar
                    }
                }
            }
        }
    }
}
