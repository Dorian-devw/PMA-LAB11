//
//  NuevoProductoView.swift
//  lab11_SwiftData_SwiftUI
//
//  Created by Tecsup on 25/05/26.
//

import SwiftUI
import PhotosUI
import SwiftData

struct NuevoProductoView: View {

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var nombre = ""
    @State private var precio = ""
    @State private var stock = ""
    @State private var categoria = ""

    @State private var selectedItem: PhotosPickerItem?
    @State private var imageData: Data?

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Imagen")) {
                    PhotosPicker(
                        selection: $selectedItem,
                        matching: .images
                    ) {
                        if let imageData,
                           let uiImage = UIImage(data: imageData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFit()
                                .frame(height: 200)

                        } else {

                            Label("Seleccionar Imagen", systemImage: "photo")
                        }
                    }
                    .onChange(of: selectedItem) {

                        Task {

                            if let data = try? await selectedItem?.loadTransferable(type: Data.self) {

                                imageData = data
                            }
                        }
                    }
                }

                Section(header: Text("Datos del Producto")) {

                    TextField("Nombre", text: $nombre)

                    TextField("Precio", text: $precio)
                        .keyboardType(.decimalPad)

                    TextField("Stock", text: $stock)
                        .keyboardType(.numberPad)

                    TextField("Categoría", text: $categoria)
                }
            }

            Button("Guardar Producto") {

                let producto = Producto(

                    nombre: nombre,

                    precio: Double(precio) ?? 0,

                    stock: Int(stock) ?? 0,

                    categoria: categoria,

                    imagen: imageData
                )

                modelContext.insert(producto)

                do {

                    try modelContext.save()

                } catch {

                    print(error)
                }

                dismiss()
            }

            .navigationTitle("Nuevo Producto")

            .toolbar {

                ToolbarItem(placement: .cancellationAction) {

                    Button("Cancelar") {

                        dismiss()
                    }
                }
            }
        }
    }
}
