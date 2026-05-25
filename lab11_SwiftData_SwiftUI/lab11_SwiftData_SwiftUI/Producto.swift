//
//  Producto.swift
//  lab11_SwiftData_SwiftUI
//
//  Created by Tecsup on 25/05/26.
//

import Foundation
import SwiftData

@Model
class Producto {

    var idProducto: UUID
    var nombre: String
    var precio: Double
    var stock: Int
    var categoria: String

    // Imagen guardada como Data
    var imagen: Data?

    init(
        idProducto: UUID = UUID(),
        nombre: String,
        precio: Double,
        stock: Int,
        categoria: String,
        imagen: Data? = nil
    ) {

        self.idProducto = idProducto
        self.nombre = nombre
        self.precio = precio
        self.stock = stock
        self.categoria = categoria
        self.imagen = imagen
    }
}
