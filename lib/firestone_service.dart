import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class FirestoneService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  //Crear notas

  Future<void> addNote(String text, String category) async{//este text es la variable que le pasa el usuario
    await _db.collection('notes').add({
      'text': text,//Campo de texto
      'category': category,
      //si ocuparamos mas datos podemos agregar mas campos como descripcion, titulo, etc
      'createdAt': DateTime.now(), //Campo para decir que este fue creado en tal fecha y hora
    });

}
//Leer notas
  Stream<QuerySnapshot> getNotesStream() {//cuando es una base de datos en tiempo real se usa stream, el querysnapshot es para obtener los datos
    return _db.collection('notes').orderBy('createdAt', descending: true).snapshots();//ordenar por fecha de creacion, el mas reciente primero, si ponemos false seria lo contrario
  }
//Crear notas
  Future<void> updatedNote(String id, String text, String category) async {
    await _db.collection('notes').doc(id).update({'text': text, 'category': category},);//aqui se actualiza el campo de texto,mediante el id que se le pasa
  }
//Eliminar notas
  Future<void> deleteNote(String id) async {
    await _db.collection('notes').doc(id).delete();//aqui se elimina la nota
}
}

