//
//  Alumno.swift
//  lab11_SwiftData_SwiftUI
//
//  Created by Tecsup on 25/05/26.
//

import Foundation
import SwiftData

@Model
class Alumno {
    var idAlunno: UUID
    var apellido: String
    var nombre: String
    var dni: String
    
    init(idAlunno: UUID = UUID(), apellido: String, nombre: String, dni: String) {
        self.idAlunno = idAlunno
        self.apellido = apellido
        self.nombre = nombre
        self.dni = dni
    }
}
