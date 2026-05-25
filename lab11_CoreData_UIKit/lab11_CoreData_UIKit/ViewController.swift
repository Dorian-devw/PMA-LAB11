import UIKit
import CoreData

class ViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
    // Outlet conectado al UITableView del storyboard
    @IBOutlet weak var TablaContacto: UITableView!
    
    // Arreglo que almacena los contactos obtenidos desde Core Data
    var contactos = [Contacto]()

    // Método requerido por UITableViewDataSource
    // Define el número de filas en la tabla
    func tableView(_ tableView: UITableView,
                   numberOfRowsInSection section: Int) -> Int {

        return contactos.count // Devuelve la cantidad de contactos
    }

    // Método requerido por UITableViewDataSource
    // Configura cada celda de la tabla
    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        // Reutiliza una celda con identificador "Cell"
        let celda = TablaContacto.dequeueReusableCell(
            withIdentifier: "Cell",
            for: indexPath
        )

        // Configura el texto principal con el nombre del contacto
        celda.textLabel?.text = contactos[indexPath.row].nombre

        // Configura el texto secundario con teléfono y dirección
        celda.detailTextLabel?.text =
            "\(contactos[indexPath.row].telefono ?? "") | \(contactos[indexPath.row].direccion ?? "")"

        return celda
    }
    
    // Función que obtiene el contexto de Core Data
    // para realizar operaciones de lectura y escritura
    func conexion() -> NSManagedObjectContext {

        // Obtiene el delegado de la aplicación
        // para acceder al contenedor persistente
        let delegate = UIApplication.shared.delegate as! AppDelegate

        // Retorna el contexto principal
        return delegate.persistentContainer.viewContext
    }

    // Método llamado al cargar la vista
    override func viewDidLoad() {
        super.viewDidLoad()

        // Carga los datos almacenados en Core Data
        cargarInfoCoreData()
    }
    
    @IBAction func agregarContacto(_ sender: Any) {
        // Crear una alerta con tres campos de texto para nombre, teléfono y dirección
        let alert = UIAlertController(title: "Agregar Contacto", message: "Nuevo Contacto", preferredStyle: .alert)

        alert.addTextField { nombreAlert in
            nombreAlert.placeholder = "Nombre"
        }
        alert.addTextField { telefonoAlert in
            telefonoAlert.placeholder = "Teléfono"
        }
        alert.addTextField { direccionAlert in
            direccionAlert.placeholder = "Direccion"
        }

        // Acción que se ejecuta al presionar "Aceptar"
        let actionAceptar = UIAlertAction(title: "Aceptar", style: .default) { (_) in
            // Obtiene los valores ingresados en los campos, sale si alguno es nil
            guard let nombreAlert = alert.textFields?.first?.text else { return }
            guard let telefonoAlert = alert.textFields?[1].text else { return }
            guard let direccionAlert = alert.textFields?.last?.text else { return }

            // Obtiene el contexto para guardar el nuevo contacto
            let contexto = self.conexion()

            // Crea un nuevo objeto Contacto en el contexto
            let entidadContacto = NSEntityDescription.insertNewObject(forEntityName: "Contacto", into: contexto) as! Contacto

            // Asigna los valores ingresados al objeto
            entidadContacto.nombre = nombreAlert
            entidadContacto.telefono = telefonoAlert
            entidadContacto.direccion = direccionAlert

            do {
                try contexto.save()
                print("✅ Contacto guardado: \(nombreAlert)")

                //stellungen de los cambios a Core Data y parte salirThreadMain cuestión
                DispatchQueue.main.async {
                    self.cargarInfoCoreData()
                    self.TablaContacto.reloadData() // Asegura esto se llame en el hilo principal
                    print("✅ Tabla recargada. Número de contactos actualizados: \(self.contactos.count)")
                }
            } catch {
                print("❌ Error al guardar contacto: \(error.localizedDescription)")
            }

            // Actualiza la tabla para reflejar los nuevos datos
            self.TablaContacto.reloadData()
        }

        // Acción para cancelar la inserción, no realiza ninguna acción
        let actionCancelar = UIAlertAction(title: "Cancelar", style: .default, handler: nil)

        // Agrega las acciones a la alerta
        alert.addAction(actionAceptar)
        alert.addAction(actionCancelar)

        // Presenta la alerta en pantalla
        present(alert, animated: true, completion: nil)
    }
    
    // Función que carga los contactos almacenados en Core Data y actualiza el arreglo local
    func cargarInfoCoreData() {
        let contexto = conexion()
        let fetchRequest: NSFetchRequest<Contacto> = Contacto.fetchRequest()

        do {
            // Ejecuta la consulta y asigna el resultado al arreglo contactos
            contactos = try contexto.fetch(fetchRequest)
        } catch {
            print("Error al cargar la BD")
        }
    }

    // Función para eliminar un contacto específico dado el índice en la tabla
    func eliminarContacto(at indexPath: IndexPath) {
        let contexto = conexion()
        let contactoEliminar = contactos[indexPath.row]
        contexto.delete(contactoEliminar) // Elimina el objeto del contexto

        do {
            try contexto.save() // Guarda los cambios en Core Data
            contactos.remove(at: indexPath.row) // Elimina el contacto del arreglo local
            TablaContacto.deleteRows(at: [indexPath], with: .automatic) // Actualiza la UI con animación
        } catch {
            print("Error al eliminar: \(error)")
        }
    }

    // Método para permitir la eliminación de filas en la tabla deslizando hacia la izquierda
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            eliminarContacto(at: indexPath) // Llama a la función de eliminación
        }
    }
}
