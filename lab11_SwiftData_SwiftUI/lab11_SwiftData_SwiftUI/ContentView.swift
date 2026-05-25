import SwiftUI
import SwiftData // Importamos SwiftData para consultar y manipular datos persistentes

struct ContentView: View {

    @Environment(\.modelContext) private var modelContext
    // Acceso al contexto del modelo (insertar, borrar, guardar)

    @Query(sort: \Alumno.apellido) private var alumnos: [Alumno]
    // Consulta automática de todos los alumnos ordenados por apellido

    @State private var alumnoSeleccionado: Alumno?
    // Estado para saber qué alumno está seleccionado en la lista

    @State private var mostrarFormulario = false
    // Controla cuándo se muestra el formulario para crear un nuevo alumno

    var body: some View {

        NavigationSplitView {

            // Vista dividida entre lista y detalle, ideal para iPad y Mac
            List(selection: $alumnoSeleccionado) {

                ForEach(alumnos) { alumno in

                    NavigationLink(value: alumno) {

                        VStack(alignment: .leading) {

                            Text("\(alumno.apellido), \(alumno.nombre)")
                                .font(.headline)

                            Text("DNI: \(alumno.dni)")
                                .font(.subheadline)
                        }
                    }
                }
                .onDelete(perform: deleteAlumnos)
                // Permite eliminar alumnos con swipe o modo edición
            }
            .navigationTitle("📘 Alumnos")
            // Título de lista

            .toolbar {

                ToolbarItem(placement: .navigationBarTrailing) {

                    EditButton()
                    // Botón para activar modo edición en la lista
                }

                ToolbarItem {

                    Button {
                        mostrarFormulario = true
                        // Muestra el formulario para agregar alumno

                    } label: {

                        Label("Nuevo Alumno", systemImage: "plus")
                        // Icono + texto
                    }
                }
            }

        } detail: {

            // Vista del panel derecho (detalle del alumno)

            if let alumno = alumnoSeleccionado {

                VStack(alignment: .leading, spacing: 10) {

                    Text("📄 Detalles del Alumno")
                        .font(.title2)

                    Text("Nombre: \(alumno.nombre)")
                    Text("Apellido: \(alumno.apellido)")
                    Text("DNI: \(alumno.dni)")
                }
                .padding()

            } else {

                Text("Selecciona un alumno")
                // Cuando no hay selección activa
            }
        }

        // Muestra el formulario como hoja flotante (sheet)
        .sheet(isPresented: $mostrarFormulario) {

            NuevoAlumnoView()
        }
    }

    // Función para eliminar uno o más alumnos desde la lista
    private func deleteAlumnos(offsets: IndexSet) {

        withAnimation {

            for index in offsets {

                modelContext.delete(alumnos[index])
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}
