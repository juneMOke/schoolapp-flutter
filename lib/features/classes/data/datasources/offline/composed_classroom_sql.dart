/// La classe où l'élève se trouve, pour la ligne membre [m] : son dernier
/// transfert de ce poste encore en attente, sinon le miroir du serveur.
///
/// Toute lecture qui nomme la classe d'un élève passe par elle : deux écrans
/// ne doivent pas le montrer dans deux classes.
String composedClassroomSql(String m) =>
    '''
    COALESCE(
      (SELECT t.to_classroom_id FROM classroom_transfers t
         WHERE t.student_id = $m.student_id
           AND t.academic_year_id = $m.academic_year_id
           AND t.sync_status <> 'SYNCED'
         ORDER BY t.transferred_at DESC LIMIT 1),
      $m.classroom_id
    )''';
