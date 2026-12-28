/// Le nom court d'un enseignant, pour une case de la grille.
///
/// « Mme Kashala Ngalula » → « Kashala » : le mot qui suit la civilité. Sans
/// civilité, le serveur écrit prénom, post-nom, nom : c'est le dernier mot.
String teacherShortName(String label) {
  final words = label.trim().split(RegExp(r'\s+'));
  if (words.length < 2) return label.trim();
  return _titles.contains(words.first.toLowerCase().replaceAll('.', ''))
      ? words[1]
      : words.last;
}

const _titles = {
  'm',
  'mr',
  'mme',
  'mlle',
  'abbé',
  'abbe',
  'père',
  'pere',
  'sœur',
  'soeur',
  'frère',
  'frere',
  'pasteur',
  'dr',
  'prof',
};
