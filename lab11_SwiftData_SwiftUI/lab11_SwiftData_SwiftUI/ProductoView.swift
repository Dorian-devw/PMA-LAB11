//
//  ProductoView.swift
//  lab11_SwiftData_SwiftUI
//
//  Created by Tecsup on 25/05/26.
//



import SwiftUI
import SwiftData

struct ProductoView: View {

    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Producto.nombre)
    private var productos: [Producto]
    @State private var mostrarFormulario = false
    // Producto seleccionado para editar
    @State private var productoEditar: Producto?
    var body: some View {
        NavigationStack {
            List {
                ForEach(productos) { producto in
                    Button {
                        productoEditar = producto
                    } label: {
                        HStack(spacing: 15) {
                            // Imagen
                            if let imageData = producto.imagen,
                               let uiImage = UIImage(data: imageData) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 70, height: 70)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            } else {
                                Image(systemName: "photo")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 70, height: 70)
                                    .padding(10)
                            }
                            VStack(alignment: .leading) {
                                Text(producto.nombre)
                                    .font(.headline)
                                Text("Categoría: \(producto.categoria)")
                                Text("Precio: S/ \(producto.precio, specifier: "%.2f")")
                                Text("Stock: \(producto.stock)")
                            }
                        }
                    }
                }
                .onDelete(perform: deleteProductos)
            }
            .navigationTitle("🛒 Productos")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                }
                ToolbarItem {
                    Button {
                        mostrarFormulario = true
                    } label: {
                        Label("Nuevo", systemImage: "plus")
                    }
                }
            }

            // CREAR
            .sheet(isPresented: $mostrarFormulario) {
                NuevoProductoView()
            }
            // UPDATE
            .sheet(item: $productoEditar) { producto in
                EditarProductoView(producto: producto)
            }
        }
    }

    private func deleteProductos(offsets: IndexSet) {

        withAnimation {

            for index in offsets {

                modelContext.delete(productos[index])
            }
        }
    }
}

#Preview {

    ProductoView()
}
