//
//  EditarProductoView.swift
//  lab11_SwiftData_SwiftUI
//
//  Created by Tecsup on 25/05/26.
//

import SwiftUI
import PhotosUI
import SwiftData

struct EditarProductoView: View {

    @Environment(\.dismiss) private var dismiss

    var producto: Producto

    @State private var nombre: String
    @State private var precio: String
    @State private var stock: String
    @State private var categoria: String

    @State private var selectedItem: PhotosPickerItem?
    @State private var imageData: Data?

    init(producto: Producto) {

        self.producto = producto

        _nombre = State(initialValue: producto.nombre)
        _precio = State(initialValue: "\(producto.precio)")
        _stock = State(initialValue: "\(producto.stock)")
        _categoria = State(initialValue: producto.categoria)

        _imageData = State(initialValue: producto.imagen)
    }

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

                Section(header: Text("Editar Producto")) {

                    TextField("Nombre", text: $nombre)

                    TextField("Precio", text: $precio)
                        .keyboardType(.decimalPad)

                    TextField("Stock", text: $stock)
                        .keyboardType(.numberPad)

                    TextField("Categoría", text: $categoria)
                }
            }

            Button("Actualizar Producto") {

                producto.nombre = nombre
                producto.precio = Double(precio) ?? 0
                producto.stock = Int(stock) ?? 0
                producto.categoria = categoria
                producto.imagen = imageData

                dismiss()
            }

            .navigationTitle("Editar")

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
